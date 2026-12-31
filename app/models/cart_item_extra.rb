class CartItemExtra < ApplicationRecord
  belongs_to :cart_item
  belongs_to :ingredient

  validates :ingredient_id, uniqueness: {
    scope: :cart_item_id
  }

  validates :applied_quantity, numericality: {
    only_integer: true,
    greater_than: 0
  }

  validate :applied_quantity_within_limit
  validate :ingredient_extra_allowed

  def total_price
    recipe = cart_item.meal.meal_ingredients.find_by!(
      ingredient_id: ingredient_id,
      extra_allowed: true
    )

    recipe.extra_price * applied_quantity
  end

  private

  def applied_quantity_within_limit
    return unless applied_quantity && cart_item&.quantity

    if applied_quantity > cart_item.quantity
      errors.add(:applied_quantity, "cannot exceed meal quantity")
    end
  end

  def ingredient_extra_allowed
    return unless cart_item&.meal

    allowed = cart_item.meal.meal_ingredients.exists?(
      ingredient_id: ingredient_id,
      extra_allowed: true
    )

    unless allowed
      errors.add(:ingredient, "is not allowed as an extra")
    end
  end
end
