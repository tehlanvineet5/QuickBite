class Ingredient < ApplicationRecord
  enum :unit, {
    gram: 0,
    millilitre: 1,
    piece: 2
  }, validate: true

  enum :dietary_type, {
    vegetarian: 0,
    non_vegetarian: 1
  }, validate: true

  normalizes :name, with: ->(name) { name.strip }

  has_many :inventories, dependent: :restrict_with_error

  validates :name, presence: true,
                   uniqueness: { case_sensitive: false }

  validates :pricing_quantity, presence: true, numericality: {
    greater_than: 0,
    less_than_or_equal_to: 999_999_999.999
  }

  validates :price, presence: true, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 99_999_999.99
  }

  validate :whole_number_pricing_quantity, if: :piece?

  validate :prevent_unit_change, on: :update

  def price_for(quantity)
    quantity = BigDecimal(quantity.to_s)

    unless quantity.finite? && quantity.positive?
      raise ArgumentError, "Quantity must be a positive number"
    end

    if piece? && quantity.frac.nonzero?
      raise ArgumentError, "Quantity must be a whole number for piece-based ingredients"
    end

    price * quantity / pricing_quantity
  end

  private

  def whole_number_pricing_quantity
    return if pricing_quantity.blank?

    unless pricing_quantity.finite? && pricing_quantity.frac.zero?
      errors.add(:pricing_quantity, "must be a whole number for piece-based ingredients")
    end
  end

  def prevent_unit_change
    if will_save_change_to_unit? && inventories.exists?
      errors.add(:unit, "cannot be changed when inventory exists")
    end
  end
end
