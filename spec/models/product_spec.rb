require "rails_helper"

RSpec.describe Product, type: :model do
  it "belongs to currency" do
    currency = Currency.create!(name: "US Dollar", symbol: "$", decimals: 2)
    product = described_class.new(name: "Coffee", price: 500, currency:)

    expect(product).to be_valid
  end

  it "requires name" do
    product = described_class.new(name: nil)

    expect(product).not_to be_valid
    expect(product.errors[:name]).to include("can't be blank")
  end

  it "requires price" do
    product = described_class.new(price: nil)

    expect(product).not_to be_valid
    expect(product.errors[:price]).to include("can't be blank")
  end

  it "requires non-negative integer price" do
    currency = Currency.create!(name: "US Dollar", symbol: "$", decimals: 2)
    product = described_class.new(name: "Coffee", price: -1, currency:)

    expect(product).not_to be_valid
    expect(product.errors[:price]).to include("must be greater than or equal to 0")
  end
end
