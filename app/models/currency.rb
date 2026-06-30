class Currency < ApplicationRecord
  has_many :accounts, dependent: :restrict_with_exception

  validates :name, presence: true, uniqueness: true
  validates :symbol, presence: true
  validates :decimals, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
