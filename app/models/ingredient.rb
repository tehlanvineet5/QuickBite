class Ingredient < ApplicationRecord
  enum :dietary_type, {
    vegetarian: 0,
    non_vegetarian: 1
  }, validate: true

  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true, uniqueness: { case_sensitive: false }

  validates :price_per_portion, presence: true, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 99_999_999.99
  }

  validates :extra_allowed, inclusion: { in: [ true, false ] }
end
