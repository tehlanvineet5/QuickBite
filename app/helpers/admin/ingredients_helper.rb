module Admin
  module IngredientsHelper
    def ingredient_unit_symbol(ingredient)
      {
        "gram" => "g",
        "millilitre" => "ml",
        "piece" => "pc"
      }.fetch(ingredient.unit)
    end
  end
end
