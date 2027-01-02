module Admin
  class MealsController < BaseController
    before_action :set_meal, only: [ :show, :edit, :update ]
    before_action :load_ingredients, only: [ :new, :edit ]

    def index
      @q = Meal.ransack(params[:q])

      @meals = @q.result(distinct: true)
                 .with_attached_images
                 .preload(meal_ingredients: :ingredient)
                 .order(name: :asc)
                 .load
    end

    def show
    end

    def new
      @meal = Meal.new
      @meal.meal_ingredients.build
    end

    def create
      @meal = Meal.new(meal_params)

      if @meal.save
        redirect_to admin_meal_path(@meal),
                    notice: "Meal created successfully.",
                    status: :see_other
      else
        load_ingredients
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @meal.update(meal_params)
        redirect_to admin_meal_path(@meal),
                    notice: "Meal updated successfully.",
                    status: :see_other
      else
        load_ingredients
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def set_meal
      @meal = Meal.with_attached_images
                  .includes(meal_ingredients: :ingredient)
                  .find(params[:id])
    end

    def load_ingredients
      @ingredients = Ingredient.order(name: :asc)
    end

    def meal_params
      attributes = params.require(:meal).permit(
        :name,
        :description,
        :markup_percentage,
        :active,
        images: [],
        meal_ingredients_attributes: [
          :id,
          :ingredient_id,
          :quantity,
          :extra_allowed,
          :extra_quantity,
          :_destroy
        ]
      )

      validate_image_ids!(attributes[:images])

      attributes
    end

    def validate_image_ids!(images)
      return if images.blank?

      allowed_ids = @meal ? @meal.images_blobs.ids : []

      images.each do |image|
        next unless image.is_a?(String)
        next if image.blank?

        blob = ActiveStorage::Blob.find_signed(image)

        unless blob && allowed_ids.include?(blob.id)
          raise ActionController::BadRequest, "Invalid image"
        end
      end
    end
  end
end
