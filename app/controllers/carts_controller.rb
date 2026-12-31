class CartsController < ApplicationController
  before_action :authenticate_user!

  def show
    @cart = current_user.cart

    return unless @cart

    CartAvailability.new(@cart).validate!

    if @cart.total_quantity > @cart.location.pickup_capacity
      raise ArgumentError, "Pickup capacity exceeded"
    end
  rescue ArgumentError => error
    @cart_error = error.message
  end

  def change_location
    location = Location.find(params[:location_id])

    current_user.with_lock do
      cart = current_user.cart

      if cart && cart.location_id != location.id

        if cart.cart_items.any? && params[:confirm_clear] != "1"
          raise ArgumentError, "Please confirm clearing your cart"
        end

        cart.cart_items.destroy_all
        cart.update!(location: location)
      end
    end

    cookies.permanent.signed[:pickup_location_id] = location.id

    redirect_to root_path(
      location_id: location.id,
      dietary_type: params[:dietary_type]
    ), status: :see_other
  rescue ArgumentError => error
    redirect_to root_path, alert: error.message, status: :see_other
  end
end
