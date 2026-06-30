require "rails_helper"

RSpec.describe Currency, type: :model do
  it "requires core attributes" do
    currency = described_class.new

    expect(currency).not_to be_valid
    expect(currency.errors[:name]).to include("can't be blank")
    expect(currency.errors[:symbol]).to include("can't be blank")
  end

  it "requires non-negative integer decimals" do
    currency = described_class.new(name: "US Dollar", symbol: "$", decimals: -1)

    expect(currency).not_to be_valid
    expect(currency.errors[:decimals]).to include("must be greater than or equal to 0")
  end
end
