module Admin
  class InventoriesController < BaseController
    before_action :set_inventory, only: :show
    before_action :load_form_options, only: [ :new ]

    def index
      @locations = Location.order(name: :asc).load

      @q = Inventory.ransack(params[:q])

      @inventories = @q.result
                       .includes(:location, :ingredient)
                       .order(id: :desc)
                       .load
    end

    def new
      @inventory = Inventory.new
    end

    def create
      @inventory = Inventory.new(inventory_params)

      if @inventory.save
        redirect_to admin_inventory_path(@inventory),
                    notice: "Inventory created successfully.",
                    status: :see_other
      else
        load_form_options
        render :new, status: :unprocessable_entity
      end
    end

    def show
      @stock_movements = @inventory.stock_movements
                                   .includes(:user)
                                   .order(created_at: :desc, id: :desc)
                                   .load
    end

    private

    def set_inventory
      @inventory = Inventory.includes(:location, :ingredient).find(params[:id])
    end

    def load_form_options
      @locations = Location.order(name: :asc).load
      @ingredients = Ingredient.order(name: :asc).load
    end

    def inventory_params
      params.require(:inventory).permit(:location_id, :ingredient_id)
    end
  end
end
