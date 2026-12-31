class CartItemsController < ApplicationController
  before_action :authenticate_user!

  def new
    @meal = Meal.where(active: true)
                .includes(meal_ingredients: :ingredient)
                .find(params[:meal_id])

    @location = Location.find(params[:location_id])
    @quantity = params[:quantity].to_i

    @maximum_quantity = [
      MealAvailability.new(@location).available_quantity(@meal),
      @location.pickup_capacity
    ].min

    unless @quantity.between?(1, @maximum_quantity)
      return redirect_to root_path, alert: "Invalid meal quantity"
    end

    @extra_recipes = @meal.meal_ingredients.select(&:extra_allowed?)
  end

  def create
    attributes = cart_item_params
    location = Location.find(attributes[:location_id])
    meal = Meal.where(active: true).find(attributes[:meal_id])

    current_user.with_lock do
      cart = find_or_create_cart!(location)

      item = cart.cart_items.create!(
        meal: meal,
        quantity: attributes[:quantity]
      )

      add_extras!(item, attributes[:extras] || {})
      validate_cart!(cart)
    end

    redirect_to cart_path, notice: "Meal added to cart.",
                           status: :see_other
  rescue ArgumentError, ActiveRecord::RecordInvalid => error
    redirect_to root_path, alert: error.message, status: :see_other
  end

  def update
    attributes = cart_item_params

    current_user.with_lock do
      cart = Cart.find_by!(user_id: current_user.id)
      item = cart.cart_items.find(params[:id])

      raise ArgumentError, "Meal is no longer available" unless item.meal.active?

      item.update!(quantity: attributes[:quantity])

      item.cart_item_extras.destroy_all
      add_extras!(item, attributes[:extras] || {})

      validate_cart!(cart)
    end

    redirect_to cart_path, notice: "Cart updated successfully.",
                           status: :see_other
  rescue ArgumentError, ActiveRecord::RecordInvalid => error
    redirect_to cart_path, alert: error.message, status: :see_other
  end

  def destroy
    current_user.with_lock do
      cart = Cart.find_by!(user_id: current_user.id)
      item = cart.cart_items.find(params[:id])

      item.destroy!
    end

    redirect_to cart_path,
                notice: "Meal removed from cart.",
                status: :see_other
  end

  private

  def find_or_create_cart!(location)
    cart = current_user.cart ||
           current_user.create_cart!(location: location)

    if cart.location_id != location.id
      raise ArgumentError, "Please clear your cart before changing location" if cart.cart_items.any?

      cart.update!(location: location)
    end

    cart
  end

  def add_extras!(item, extras)
    extras.each do |ingredient_id, quantity|
      next if quantity.to_s == "0"

      item.cart_item_extras.create!(
        ingredient_id: ingredient_id,
        applied_quantity: quantity
      )
    end
  end

  def validate_cart!(cart)
    CartAvailability.new(cart.reload).validate!

    if cart.total_quantity > cart.location.pickup_capacity
      raise ArgumentError, "Pickup capacity exceeded"
    end
  end

  def cart_item_params
    params.require(:cart_item).permit(
      :meal_id,
      :location_id,
      :quantity,
      extras: {}
    )
  end
end
