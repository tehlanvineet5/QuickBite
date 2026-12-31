class CartAvailability
  def initialize(cart)
    @cart = cart
  end

  def required_quantities
    quantities = Hash.new(0)

    @cart.cart_items.each do |item|
      add_regular_quantities(item, quantities)
      add_extra_quantities(item, quantities)
    end

    quantities
  end

  def sufficient_stock?
    required = required_quantities

    available = Inventory.where(
      location_id: @cart.location_id,
      ingredient_id: required.keys
    ).pluck(:ingredient_id, :quantity).to_h

    required.all? do |id, quantity|
      available.fetch(id, 0) >= quantity
    end
  end

  def validate!
    @cart.cart_items.each do |item|
      unless item.meal.active?
        raise ArgumentError, "#{item.meal.name} is no longer available"
      end
    end

    unless sufficient_stock?
      raise ArgumentError, "Insufficient stock for selected meals"
    end

    true
  end

  private

  def add_regular_quantities(item, quantities)
    item.meal.meal_ingredients.each do |recipe|
      quantities[recipe.ingredient_id] += recipe.quantity * item.quantity
    end
  end

  def add_extra_quantities(item, quantities)
    item.cart_item_extras.each do |extra|
      recipe = item.meal.meal_ingredients.find do |recipe|
        recipe.ingredient_id == extra.ingredient_id
      end

      unless recipe&.extra_allowed?
        raise ArgumentError, "Selected extra is no longer available for #{item.meal.name}"
      end

      quantities[extra.ingredient_id] += recipe.extra_quantity * extra.applied_quantity
    end
  end
end
