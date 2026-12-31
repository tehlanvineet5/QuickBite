class HomeController < ApplicationController
  def index
    @cart = current_user&.cart
    @cart_has_items = @cart.present? && @cart.cart_items.any?

    @locations = Location.order(name: :asc).load
    @location = selected_location
    @dietary_type = selected_dietary_type
    @available_quantities = {}
    @meals = available_meals
  end

  private

  def selected_location
    return @cart.location if @cart_has_items

    location = find_location(params[:location_id])

    if location
      cookies.permanent.signed[:pickup_location_id] = location.id
      return location
    end

    find_location(cookies.signed[:pickup_location_id]) ||
      @locations.find(&:default_location?) ||
      @locations.first
  end

  def find_location(id)
    @locations.find do |location|
      location.id.to_s == id.to_s
    end
  end

  def selected_dietary_type
    allowed_types = [ "all", "vegetarian", "non_vegetarian" ]

    if allowed_types.include?(params[:dietary_type])
      params[:dietary_type]
    else
      "all"
    end
  end

  def available_meals
    return [] unless @location

    availability = MealAvailability.new(@location)

    Meal.where(active: true)
        .with_attached_images
        .includes(meal_ingredients: :ingredient)
        .order(name: :asc)
        .select do |meal|
          next false unless matches_dietary_type?(meal)

          quantity = availability.available_quantity(meal)

          @available_quantities[meal.id] = quantity

          quantity.positive?
        end
  end

  def matches_dietary_type?(meal)
    @dietary_type == "all" || meal.dietary_type == @dietary_type
  end
end
