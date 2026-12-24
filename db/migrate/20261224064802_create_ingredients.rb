class CreateIngredients < ActiveRecord::Migration[8.1]
  def change
    create_table :ingredients do |t|
      t.string :name, null: false
      t.decimal :price_per_portion, precision: 10, scale: 2, null: false
      t.integer :dietary_type, null: false
      t.boolean :extra_allowed, default: false, null: false

      t.timestamps
    end

    add_index :ingredients, "LOWER(name)",
              unique: true,
              name: "index_ingredients_on_lower_name"

    add_check_constraint :ingredients,
                         "price_per_portion >= 0",
                         name: "ingredients_price_per_portion_check"

    add_check_constraint :ingredients,
                         "dietary_type IN (0, 1)",
                         name: "ingredients_dietary_type_check"
  end
end
