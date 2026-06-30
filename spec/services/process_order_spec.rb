require "rails_helper"

RSpec.describe ProcessOrder, type: :service do
  def create_currency(name: User::DEFAULT_CURRENCY)
    Currency.create!(name:, symbol: "RUB", decimals: 2)
  end

  def create_order(balance: 10_000, product_name: nil, product_price: 2_500, quantity: 2, with_account: true, status: nil)
    currency = create_currency
    user = User.create!(email: "customer-#{SecureRandom.hex(4)}@example.com")
    account = Account.create!(user:, currency:, balance:, blocked_balance: 0) if with_account
    product = Product.create!(name: product_name || "Coffee #{SecureRandom.hex(4)}", price: product_price, currency:)
    order = Order.create!(user:)
    order.update!(status:) if status
    OrderProduct.create!(order:, product:, quantity:)

    [ order, account ]
  end

  def insufficient_funds_message(account)
    "Специально не перехватил для наглядности:\nInsufficient funds: account = #{account.id}"
  end

  it "succeeds the order, captures blocked funds, and records a ledger transfer" do
    order, account = create_order

    allow(StargateIntegration)
      .to receive(:what_about_my_order?)
      .with(order)
      .and_return(success: true)

    expect { expect(described_class.new(order).call).to be(true) }
      .to change { order.reload.status }.from("created").to("succeeded")
      .and change { account.reload.balance }.from(10_000).to(5_000)
      .and change { account.reload.blocked_balance }.by(0)
      .and change { account.ledger_transfers.count }.by(1)

    transfer = account.ledger_transfers.last
    expect(transfer.order).to eq(order)
    expect(transfer.amount).to eq(5_000)
  end

  it "fails the order and returns blocked funds when the external check rejects it" do
    order, account = create_order

    allow(StargateIntegration)
      .to receive(:what_about_my_order?)
      .with(order)
      .and_return(success: false)

    expect { expect(described_class.new(order).call).to be(false) }
      .to change { order.reload.status }.from("created").to("failed")
      .and change { account.reload.balance }.by(0)
      .and change { account.reload.blocked_balance }.by(0)
      .and change { LedgerTransfer.count }.by(0)
  end

  it "fails the order when StargateIntegration returns a negative response for котики products" do
    order, account = create_order(product_name: "Плюшевые КОТИКИ")

    allow(StargateIntegration).to receive(:sleep)

    expect { expect(described_class.new(order).call).to be(false) }
      .to change { order.reload.status }.from("created").to("failed")
      .and change { account.reload.balance }.by(0)
      .and change { account.reload.blocked_balance }.by(0)
      .and change { LedgerTransfer.count }.by(0)
  end

  it "does not call the external integration for an order with a wrong status" do
    order, account = create_order(status: "pending")

    expect(StargateIntegration).not_to receive(:what_about_my_order?)

    expect { described_class.new(order).call }
      .to raise_error(ProcessOrder::InvalidOrderStatus,
        "Wrong order status: order = #{order.id}, expected = created, actual = pending")

    expect(order.reload.status).to eq("pending")
    expect(account.reload.balance).to eq(10_000)
    expect(account.blocked_balance).to eq(0)
  end

  it "does not call the external integration when the user has no default-currency account" do
    order, = create_order(with_account: false)

    expect(StargateIntegration).not_to receive(:what_about_my_order?)

    expect { described_class.new(order).call }
      .to raise_error(StandardError, "User account undefined: order = #{order.id}")

    expect(order.reload.status).to eq("created")
    expect(LedgerTransfer.count).to eq(0)
  end

  it "leaves the order untouched and skips integration when funds cannot be blocked" do
    order, account = create_order(balance: 4_999)

    expect(StargateIntegration).not_to receive(:what_about_my_order?)

    expect { described_class.new(order).call }
      .to raise_error(StandardError, insufficient_funds_message(account))

    expect(order.reload.status).to eq("created")
    expect(account.reload.balance).to eq(4_999)
    expect(account.blocked_balance).to eq(0)
    expect(LedgerTransfer.count).to eq(0)
  end

  it "rolls back the success transaction when ledger transfer creation fails" do
    order, account = create_order

    allow(StargateIntegration)
      .to receive(:what_about_my_order?)
      .with(order)
      .and_return(success: true)
    allow_any_instance_of(LedgerTransfer)
      .to receive(:save!)
      .and_raise(ActiveRecord::RecordInvalid.new(LedgerTransfer.new))

    expect { described_class.new(order).call }
      .to raise_error(ActiveRecord::RecordInvalid)
      .and change { order.reload.status }.from("created").to("pending")
      .and change { account.reload.balance }.from(10_000).to(5_000)
      .and change { account.reload.blocked_balance }.from(0).to(5_000)
      .and change { LedgerTransfer.count }.by(0)
  end
end
