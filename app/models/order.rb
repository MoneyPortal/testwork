class Order < ApplicationRecord
  include AASM

  STATUSES = %w[created pending succeeded failed cancelled refunded].freeze

  belongs_to :user
  has_many :order_products, dependent: :destroy
  has_many :ledger_transfers, dependent: :nullify
  has_many :products, through: :order_products

  validates :status, presence: true, inclusion: { in: STATUSES }

  def total_quantity
    order_products.sum(&:quantity)
  end

  def total_amount
    order_products.sum { |order_product| order_product.quantity * order_product.product.price }
  end

  aasm column: :status do
    state :created, initial: true
    state :pending
    state :succeeded
    state :failed
    state :cancelled
    state :refunded

    event :pend do
      transitions from: :created, to: :pending
    end

    event :succeed do
      transitions from: :pending, to: :succeeded
    end

    event :fail do
      transitions from: :pending, to: :failed
    end

    event :cancel do
      transitions from: %i[created pending], to: :cancelled
    end

    event :refund do
      transitions from: :succeeded, to: :refunded
    end
  end
end
