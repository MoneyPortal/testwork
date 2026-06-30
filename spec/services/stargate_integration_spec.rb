require "rails_helper"

RSpec.describe StargateIntegration, type: :service do
  def create_order_with_product(name:)
    currency = Currency.create!(name: "RUB", symbol: "RUB", decimals: 2)
    user = User.create!(email: "customer-#{SecureRandom.hex(4)}@example.com")
    order = Order.create!(user:)
    product = Product.create!(name:, price: 1_500, currency:)
    OrderProduct.create!(order:, product:, quantity: 1)

    order
  end

  it "returns a positive response for an order without котики products" do
    order = create_order_with_product(name: "Плюшевый мишка")

    allow(described_class).to receive(:sleep)

    expect(described_class.what_about_my_order?(order)).to eq(success: true)
  end

  it "returns a negative response when the order includes котики products" do
    order = create_order_with_product(name: "Плюшевые КОТИКИ")

    allow(described_class).to receive(:sleep)

    expect(described_class.what_about_my_order?(order)).to eq(success: false)
  end
end
