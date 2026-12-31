class Ingredient < ApplicationRecord
  enum :unit, {
    gram: 0,
    millilitre: 1,
    piece: 2
  }, validate: true

  enum :dietary_type, {
    vegetarian: 0,
    non_vegetarian: 1
  }, validate: true

  normalizes :name, with: ->(name) { name.strip }

  has_many :inventories, dependent: :restrict_with_error

  has_many :meal_ingredients, dependent: :restrict_with_error
  has_many :meals, through: :meal_ingredients
  has_many :cart_item_extras, dependent: :restrict_with_error

  validates :name, presence: true,
                   uniqueness: { case_sensitive: false }

  validates :pricing_quantity, presence: true, numericality: {
    greater_than: 0,
    less_than_or_equal_to: 999_999_999.999
  }

  validates :price, presence: true, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 99_999_999.99
  }

  validates :pricing_quantity, whole_number: true, if: :piece?

  validate :prevent_unit_change, on: :update

  after_update_commit :broadcast_meal_prices, if: :pricing_changed?

  after_update_commit :broadcast_customer_catalogue, if: :customer_catalogue_changed?

  def self.ransackable_attributes(auth_object = nil)
    [ "name", "unit", "dietary_type", "price" ]
  end

  def self.ransackable_associations(auth_object = nil)
    []
  end

  def price_for(quantity)
    quantity = validate_pricing_amount!(quantity)

    price * quantity / pricing_quantity
  end

  private

  def prevent_unit_change
    return unless will_save_change_to_unit?

    if inventories.exists? || meal_ingredients.exists?
      errors.add(:unit, "cannot be changed when inventory or recipes exist")
    end
  end

  def pricing_changed?
    saved_change_to_price? || saved_change_to_pricing_quantity?
  end

  def broadcast_meal_prices
    meals.includes(meal_ingredients: :ingredient).each do |meal|
      broadcast_meal_partial(meal, :selling_price)
      broadcast_meal_partial(meal, :ingredient_cost)
      broadcast_extra_prices(meal)
    end
  end

  def broadcast_meal_partial(meal, partial_name)
    html = ApplicationController.render(
      partial: "admin/meals/#{partial_name}",
      locals: { meal: meal }
    )

    Turbo::StreamsChannel.broadcast_replace_to(
      "admin_meals",
      target: "#{partial_name}_meal_#{meal.id}",
      html: html
    )
  end

  def broadcast_extra_prices(meal)
    meal.meal_ingredients.each do |recipe|
      next unless recipe.ingredient_id == id
      next unless recipe.extra_allowed?

      broadcast_extra_price(recipe)
    end
  end

  def broadcast_extra_price(recipe)
    html = ApplicationController.render(
      partial: "admin/meals/extra_price",
      locals: { recipe: recipe }
    )

    Turbo::StreamsChannel.broadcast_replace_to(
      "admin_meals",
      target: "extra_price_meal_ingredient_#{recipe.id}",
      html: html
    )
  end

  def validate_pricing_amount!(quantity)
    quantity = BigDecimal(quantity.to_s)

    unless quantity.finite? && quantity.positive?
      raise ArgumentError, "Quantity must be a positive number"
    end

    if piece? && quantity.frac.nonzero?
      raise ArgumentError, "Quantity must be a whole number for piece-based ingredients"
    end

    quantity
  end

  def customer_catalogue_changed?
    pricing_changed? || saved_change_to_dietary_type?
  end

  def broadcast_customer_catalogue
    Turbo::StreamsChannel.broadcast_refresh_to(
      "customer_catalogue"
    )
  end
end
