class MealAvailability
  def initialize(location)
    @stock = location.inventories
                     .pluck(:ingredient_id, :quantity)
                     .to_h
  end

  def available_quantity(meal)
    return 0 unless meal.active?

    quantities = []

    meal.meal_ingredients.each do |recipe|
      available = @stock.fetch(recipe.ingredient_id, 0)

      quantities << (available / recipe.quantity).floor
    end

    quantities.min || 0
  end

  def available?(meal)
    available_quantity(meal).positive?
  end
end
