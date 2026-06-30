require "rails_helper"

RSpec.describe Account, type: :model do
  def create_account(balance: 10_050, blocked_balance: 0)
    user = User.create!(email: "owner-#{SecureRandom.hex(4)}@example.com")
    currency = Currency.create!(name: "US Dollar #{SecureRandom.hex(4)}", symbol: "$", decimals: 2)

    described_class.create!(user:, currency:, balance:, blocked_balance:)
  end

  def insufficient_funds_message(account)
    "Специально не перехватил для наглядности:\nInsufficient funds: account = #{account.id}"
  end

  it "belongs to user and currency" do
    user = User.create!(email: "owner@example.com")
    currency = Currency.create!(name: "US Dollar", symbol: "$", decimals: 2)
    account = described_class.new(user:, currency:, balance: 10_050)

    expect(account).to be_valid
  end

  it "requires balance" do
    account = described_class.new(balance: nil)

    expect(account).not_to be_valid
    expect(account.errors[:balance]).to include("can't be blank")
  end

  it "requires non-negative integer balance" do
    user = User.create!(email: "owner@example.com")
    currency = Currency.create!(name: "US Dollar", symbol: "$", decimals: 2)
    account = described_class.new(user:, currency:, balance: -1)

    expect(account).not_to be_valid
    expect(account.errors[:balance]).to include("must be greater than or equal to 0")
  end

  describe "#lock_funds!" do
    it "moves funds from available balance to blocked balance" do
      account = create_account(balance: 10_050, blocked_balance: 1_000)

      expect { account.lock_funds!(2_500) }
        .to change { account.reload.balance }.from(10_050).to(7_550)
        .and change { account.reload.blocked_balance }.from(1_000).to(3_500)
    end

    it "returns the reloaded account" do
      account = create_account(balance: 10_050)

      expect(account.lock_funds!(2_500)).to eq(account)
      expect(account.balance).to eq(7_550)
      expect(account.blocked_balance).to eq(2_500)
    end

    it "rejects non-positive amounts" do
      account = create_account(balance: 10_050)

      expect { account.lock_funds!(0) }
        .to raise_error(ArgumentError, "amount must be positive")
      expect { account.lock_funds!(-1) }
        .to raise_error(ArgumentError, "amount must be positive")
    end

    it "does not change balances when available funds are insufficient" do
      account = create_account(balance: 1_000, blocked_balance: 500)

      expect { account.lock_funds!(1_001) }
        .to raise_error(StandardError, insufficient_funds_message(account))
        .and change { account.reload.balance }.by(0)
        .and change { account.reload.blocked_balance }.by(0)
    end
  end

  describe "#capture_funds!" do
    it "writes off funds from blocked balance" do
      account = create_account(balance: 7_550, blocked_balance: 2_500)

      expect { account.capture_funds!(2_500) }
        .to change { account.reload.balance }.by(0)
        .and change { account.reload.blocked_balance }.from(2_500).to(0)
    end

    it "returns the reloaded account" do
      account = create_account(balance: 7_550, blocked_balance: 2_500)

      expect(account.capture_funds!(2_500)).to eq(account)
      expect(account.balance).to eq(7_550)
      expect(account.blocked_balance).to eq(0)
    end

    it "rejects non-positive amounts" do
      account = create_account(balance: 7_550, blocked_balance: 2_500)

      expect { account.capture_funds!(0) }
        .to raise_error(ArgumentError, "amount must be positive")
      expect { account.capture_funds!(-1) }
        .to raise_error(ArgumentError, "amount must be positive")
    end

    it "does not change balances when blocked funds are insufficient" do
      account = create_account(balance: 7_550, blocked_balance: 2_500)

      expect { account.capture_funds!(2_501) }
        .to raise_error(StandardError, insufficient_funds_message(account))
        .and change { account.reload.balance }.by(0)
        .and change { account.reload.blocked_balance }.by(0)
    end
  end

  describe "#release_funds!" do
    it "moves funds from blocked balance back to available balance" do
      account = create_account(balance: 7_550, blocked_balance: 2_500)

      expect { account.release_funds!(2_500) }
        .to change { account.reload.balance }.from(7_550).to(10_050)
        .and change { account.reload.blocked_balance }.from(2_500).to(0)
    end

    it "returns the reloaded account" do
      account = create_account(balance: 7_550, blocked_balance: 2_500)

      expect(account.release_funds!(2_500)).to eq(account)
      expect(account.balance).to eq(10_050)
      expect(account.blocked_balance).to eq(0)
    end

    it "rejects non-positive amounts" do
      account = create_account(balance: 7_550, blocked_balance: 2_500)

      expect { account.release_funds!(0) }
        .to raise_error(ArgumentError, "amount must be positive")
      expect { account.release_funds!(-1) }
        .to raise_error(ArgumentError, "amount must be positive")
    end

    it "does not change balances when blocked funds are insufficient" do
      account = create_account(balance: 7_550, blocked_balance: 2_500)

      expect { account.release_funds!(2_501) }
        .to raise_error(StandardError, insufficient_funds_message(account))
        .and change { account.reload.balance }.by(0)
        .and change { account.reload.blocked_balance }.by(0)
    end
  end

  describe "#release_funds" do
    it "releases blocked funds with the non-bang service-facing name" do
      account = create_account(balance: 7_550, blocked_balance: 2_500)

      expect { account.release_funds!(2_500) }
        .to change { account.reload.balance }.from(7_550).to(10_050)
        .and change { account.reload.blocked_balance }.from(2_500).to(0)
    end
  end
end
