class User < ApplicationRecord
  DEFAULT_CURRENCY = "RUB".freeze

  has_many :accounts, dependent: :destroy
  has_many :orders, dependent: :destroy

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: true
  validates :name, length: { maximum: 255 }, allow_blank: true

  def account_for(currency = nil)
    currency = DEFAULT_CURRENCY if currency.blank?
    currency = Currency.find_by_name(currency) if currency.is_a?(String)
    accounts.find { |account| account.currency == currency }
  end
end
