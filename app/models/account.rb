class Account < ApplicationRecord
  belongs_to :user
  belongs_to :currency
  has_many :ledger_transfers, dependent: :destroy

  validates :balance, presence: true,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :blocked_balance, presence: true,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  def lock_funds!(amount)
    move_funds!(amount, from: :balance, to: :blocked_balance)
  end

  def capture_funds!(amount)
    decrease_funds!(amount, from: :blocked_balance)
  end

  def release_funds!(amount)
    move_funds!(amount, from: :blocked_balance, to: :balance)
  end

  private

  def move_funds!(amount, from:, to:)
    update_funds!(
      amount,
      guard: from,
      assignments: "#{from} = #{from} - ?, #{to} = #{to} + ?",
      values: [ amount, amount ]
    )
  end

  def decrease_funds!(amount, from:)
    update_funds!(
      amount,
      guard: from,
      assignments: "#{from} = #{from} - ?",
      values: [ amount ]
    )
  end

  def update_funds!(amount, guard:, assignments:, values:)
    raise ArgumentError, "amount must be positive" if amount <= 0

    affected_rows =
      self.class
        .where(id: id)
        .where("#{guard} >= ?", amount)
        .update_all([ "#{assignments}, updated_at = ?", *values, Time.current ])

    raise StandardError, "Специально не перехватил для наглядности:\nInsufficient funds: account = #{id}" if affected_rows.zero?

    reload
  end
end
