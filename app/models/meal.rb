class Meal < ApplicationRecord
  has_many :meal_ingredients, inverse_of: :meal,
                              dependent: :restrict_with_error
  has_many :ingredients, through: :meal_ingredients
  has_many :cart_items, dependent: :restrict_with_error

  has_many_attached :images

  accepts_nested_attributes_for :meal_ingredients, allow_destroy: true

  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :description, presence: true

  validates :markup_percentage, presence: true, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 999.99
  }

  validate :at_least_one_ingredient
  validate :unique_recipe_ingredients
  validate :positive_selling_price, if: :active?
  validate :validate_images

  after_save_commit :broadcast_customer_catalogue

  def ingredient_cost
    total = 0

    remaining_recipes.each do |recipe|
      total += recipe.ingredient.price_for(recipe.quantity)
    end

    total
  end

  def selling_price
    price_with_markup(ingredient_cost)
  end

  def price_with_markup(cost)
    markup = cost * markup_percentage / 100

    (cost + markup).round(2)
  end

  def dietary_type
    remaining_recipes.each do |recipe|
      if recipe.ingredient.non_vegetarian?
        return "non_vegetarian"
      end
    end

    "vegetarian"
  end

  def self.ransackable_attributes(auth_object = nil)
    [ "name", "description", "active", "markup_percentage" ]
  end

  def self.ransackable_associations(auth_object = nil)
    [ "ingredients" ]
  end

  private

  def broadcast_customer_catalogue
    Turbo::StreamsChannel.broadcast_refresh_to(
      "customer_catalogue"
    )
  end

  def at_least_one_ingredient
    if remaining_recipes.empty?
      errors.add(:base, "Meal must have at least one ingredient")
    end
  end

  def unique_recipe_ingredients
    ingredient_ids = []

    remaining_recipes.each do |recipe|
      next if recipe.ingredient_id.nil?

      if ingredient_ids.include?(recipe.ingredient_id)
        errors.add(:base, "Meal cannot contain duplicate ingredients")
        return
      end

      ingredient_ids << recipe.ingredient_id
    end
  end

  def positive_selling_price
    return if errors.any?

    if selling_price <= 0
      errors.add(:base, "Selling price must be greater than zero")
    end
  end

  def remaining_recipes
    meal_ingredients.reject do |recipe|
      recipe.marked_for_destruction?
    end
  end

  def validate_images
    if images.empty?
      errors.add(:images, "must have at least one image")
    end

    images.each do |image|
      validate_image_type(image)
      validate_image_size(image)
    end
  end

  def validate_image_type(image)
    allowed_types = [ "image/jpeg", "image/png" ]

    unless allowed_types.include?(image.content_type)
      errors.add(:images, "must be JPEG or PNG")
    end
  end

  def validate_image_size(image)
    if image.byte_size > 2.megabytes
      errors.add(:images, "must be smaller than or equal to 2 MB")
    end
  end
end
