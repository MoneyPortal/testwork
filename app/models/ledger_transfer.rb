class LedgerTransfer < ApplicationRecord
  belongs_to :order, optional: true
  belongs_to :account

  validates :amount, presence: true,
    numericality: { only_integer: true }
end
