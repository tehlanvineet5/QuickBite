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

  validates :quantity, :extra_quantity,
          whole_number: true,
          if: -> { ingredient&.piece? }

  def extra_price
    return 0 unless extra_allowed?

    cost = ingredient.price_for(extra_quantity)

    meal.price_with_markup(cost)
  end
end
