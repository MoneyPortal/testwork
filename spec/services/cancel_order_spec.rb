require "rails_helper"

RSpec.describe CancelOrder, type: :service do
  def create_currency(name: User::DEFAULT_CURRENCY)
    Currency.create!(name:, symbol: "RUB", decimals: 2)
  end

  def create_order(
    balance: 10_000,
    blocked_balance: 0,
    product_price: 2_500,
    quantity: 2,
    with_account: true,
    status: nil
  )
    currency = create_currency
    user = User.create!(email: "customer-#{SecureRandom.hex(4)}@example.com")
    account = Account.create!(user:, currency:, balance:, blocked_balance:) if with_account
    product = Product.create!(name: "Coffee #{SecureRandom.hex(4)}", price: product_price, currency:)
    order = Order.create!(user:)
    order.update!(status:) if status
    OrderProduct.create!(order:, product:, quantity:)

    [ order, account ]
  end

  def insufficient_funds_message(account)
    "Специально не перехватил для наглядности:\nInsufficient funds: account = #{account.id}"
  end

  it "cancels a created order without moving funds" do
    order, account = create_order

    expect { described_class.new(order).call }
      .to change { order.reload.status }.from("created").to("cancelled")
      .and change { account.reload.balance }.by(0)
      .and change { account.reload.blocked_balance }.by(0)
      .and change { LedgerTransfer.count }.by(0)
  end

  it "cancels a pending order and releases blocked funds" do
    order, account = create_order(balance: 5_000, blocked_balance: 5_000, status: "pending")

    expect { described_class.new(order).call }
      .to change { order.reload.status }.from("pending").to("cancelled")
      .and change { account.reload.balance }.from(5_000).to(10_000)
      .and change { account.reload.blocked_balance }.from(5_000).to(0)
      .and change { LedgerTransfer.count }.by(0)
  end

  it "rejects orders that cannot be cancelled" do
    order, account = create_order(status: "succeeded")

    expect { described_class.new(order).call }
      .to raise_error(CancelOrder::InvalidOrderStatus,
        "Wrong order status: order = #{order.id}, expected = created or pending, actual = succeeded")

    expect(order.reload.status).to eq("succeeded")
    expect(account.reload.balance).to eq(10_000)
    expect(account.blocked_balance).to eq(0)
  end

  it "rejects cancellation when the user has no default-currency account" do
    order, = create_order(with_account: false)

    expect { described_class.new(order).call }
      .to raise_error(StandardError, "User account undefined: order = #{order.id}")

    expect(order.reload.status).to eq("created")
    expect(LedgerTransfer.count).to eq(0)
  end

  it "rolls back the order status when blocked funds cannot be released" do
    order, account = create_order(balance: 5_000, blocked_balance: 4_999, status: "pending")

    expect { described_class.new(order).call }
      .to raise_error(StandardError, insufficient_funds_message(account))

    expect(order.reload.status).to eq("pending")
    expect(account.reload.balance).to eq(5_000)
    expect(account.blocked_balance).to eq(4_999)
  end
end
