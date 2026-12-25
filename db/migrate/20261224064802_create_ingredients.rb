class CreateIngredients < ActiveRecord::Migration[8.1]
  def change
    create_table :ingredients do |t|
      t.string :name, null: false
      t.integer :unit, null: false
      t.decimal :pricing_quantity, precision: 12, scale: 3, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.integer :dietary_type, null: false

      t.timestamps
    end

    add_index :ingredients, "LOWER(name)",
              unique: true,
              name: "index_ingredients_on_lower_name"

    add_check_constraint :ingredients,
                         "unit IN (0, 1, 2)",
                         name: "ingredients_unit_check"

    add_check_constraint :ingredients,
                         "pricing_quantity > 0",
                         name: "ingredients_pricing_quantity_check"

    add_check_constraint :ingredients,
                         "price >= 0",
                         name: "ingredients_price_check"

    add_check_constraint :ingredients,
                         "dietary_type IN (0, 1)",
                         name: "ingredients_dietary_type_check"

    add_check_constraint :ingredients,
                         "unit != 2 OR pricing_quantity = TRUNC(pricing_quantity)",
                         name: "ingredients_piece_quantity_check"
  end
end
