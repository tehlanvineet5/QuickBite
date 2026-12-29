module Admin
  class IngredientsController < BaseController
    before_action :set_ingredient, only: [ :edit, :update, :destroy ]

    def index
      @all_ingredients = Ingredient.order(name: :asc).load

      @q = Ingredient.ransack(params[:q])

      @ingredients = if params[:q].blank?
        @all_ingredients
      else
        @q.result.order(name: :asc).load
      end
    end

    def new
      @ingredient = Ingredient.new
    end

    def create
      @ingredient = Ingredient.new(ingredient_params)

      if @ingredient.save
        redirect_to admin_ingredients_path,
                    notice: "Ingredient created successfully.",
                    status: :see_other
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @ingredient.update(ingredient_params)
        redirect_to admin_ingredients_path,
                    notice: "Ingredient updated successfully.",
                    status: :see_other
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @ingredient.destroy
        redirect_to admin_ingredients_path,
                    notice: "Ingredient deleted successfully.",
                    status: :see_other
      else
        redirect_to admin_ingredients_path,
                    alert: @ingredient.errors.full_messages.to_sentence,
                    status: :see_other
      end
    end

    private

    def set_ingredient
      @ingredient = Ingredient.find(params[:id])
    end

    def ingredient_params
      params.require(:ingredient).permit(
        :name,
        :unit,
        :pricing_quantity,
        :price,
        :dietary_type
      )
    end
  end
end
