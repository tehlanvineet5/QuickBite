class MealIngredient < ApplicationRecord
  belongs_to :meal
  belongs_to :ingredient

  validates :ingredient_id, uniqueness: { scope: :meal_id }

  validates :quantity, presence: true, numericality: {
    greater_than: 0,
    less_than_or_equal_to: 999_999_999.999
  }

  validates :extra_quantity, presence: true, numericality: {
    greater_than: 0,
    less_than_or_equal_to: 999_999_999.999
  }, if: :extra_allowed?

  validates :extra_quantity, absence: true, unless: :extra_allowed?

  validate :whole_number_quantities, if: -> { ingredient&.piece? }

  def extra_price
    return 0 unless extra_allowed?

    cost = ingredient.price_for(extra_quantity)
    markup = cost * meal.markup_percentage / 100

    (cost + markup).round(2)
  end

  private

  def whole_number_quantities
    [ :quantity, :extra_quantity ].each do |attribute|
      value = public_send(attribute)
      next if value.nil?

      unless value.finite? && value.frac.zero?
        errors.add(attribute, "must be a whole number for piece-based ingredients")
      end
    end
  end
end
