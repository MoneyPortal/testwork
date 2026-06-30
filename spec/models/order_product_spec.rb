require "rails_helper"

RSpec.describe OrderProduct, type: :model do
  it "belongs to order and product" do
    user = User.create!(email: "customer@example.com")
    currency = Currency.create!(name: "US Dollar", symbol: "$", decimals: 2)
    product = Product.create!(name: "Coffee", price: 500, currency:)
    order = Order.create!(user:)
    order_product = described_class.new(order:, product:, quantity: 2)

    expect(order_product).to be_valid
  end

  it "requires positive integer quantity" do
    order_product = described_class.new(quantity: 0)

    expect(order_product).not_to be_valid
    expect(order_product.errors[:quantity]).to include("must be greater than 0")
  end
end
