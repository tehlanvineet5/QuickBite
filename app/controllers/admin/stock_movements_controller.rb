module Admin
  class StockMovementsController < BaseController
    before_action :set_inventory

    def new
      @stock_movement = @inventory.stock_movements.build
    end

    def create
      attributes = movement_params

      @stock_movement = StockMovement.new(
        inventory: @inventory,
        movement_type: attributes[:movement_type],
        reason: attributes[:reason]
      )

      @quantity = attributes[:quantity]

      begin
        @inventory.record_movement!(
          movement_type: attributes[:movement_type],
          quantity: @quantity,
          user: current_user,
          reason: @stock_movement.reason
        )
      rescue ArgumentError => error
        @inventory.reload
        @stock_movement.errors.add(:base, error.message)

        return render :new, status: :unprocessable_entity
      rescue ActiveRecord::RecordInvalid => error
        @inventory.reload

        error.record.errors.full_messages.each do |message|
          @stock_movement.errors.add(:base, message)
        end

        return render :new, status: :unprocessable_entity
      end

      redirect_to admin_inventory_path(@inventory),
                  notice: "Stock movement recorded successfully.",
                  status: :see_other
    end

    private

    def set_inventory
      @inventory = Inventory.includes(:location, :ingredient)
                            .find(params[:inventory_id])
    end

    def movement_params
      params.require(:stock_movement).permit(
        :movement_type,
        :quantity,
        :reason
      )
    end
  end
end
