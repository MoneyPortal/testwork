require "rails_helper"

RSpec.describe Order, type: :model do
  it "belongs to user" do
    user = User.create!(email: "customer@example.com")
    order = described_class.new(user:)

    expect(order).to be_valid
  end

  it "starts with created status" do
    order = described_class.new

    expect(order.status).to eq("created")
    expect(order).to be_created
  end

  it "allows only known statuses" do
    order = described_class.new(status: "unknown")

    expect(order).not_to be_valid
    expect(order.errors[:status]).to include("is not included in the list")
  end

  it "moves through payment statuses" do
    user = User.create!(email: "customer@example.com")
    order = described_class.create!(user:)

    order.pend!
    order.succeed!
    order.refund!

    expect(order).to be_refunded
  end

  it "can be cancelled from created or pending" do
    user = User.create!(email: "customer@example.com")
    order = described_class.create!(user:)

    order.cancel!

    expect(order).to be_cancelled
  end

  it "can fail from pending" do
    user = User.create!(email: "customer@example.com")
    order = described_class.create!(user:)

    order.pend!
    order.fail!

    expect(order).to be_failed
  end
end
