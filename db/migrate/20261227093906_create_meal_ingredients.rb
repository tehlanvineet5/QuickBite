class CreateMealIngredients < ActiveRecord::Migration[8.1]
  def change
    create_table :meal_ingredients do |t|
      t.references :meal, null: false, foreign_key: true, index: false
      t.references :ingredient, null: false, foreign_key: true

      t.decimal :quantity, precision: 12, scale: 3, null: false
      t.boolean :extra_allowed, null: false, default: false
      t.decimal :extra_quantity, precision: 12, scale: 3

      t.timestamps
    end

    add_index :meal_ingredients, [ :meal_id, :ingredient_id ],
              unique: true

    add_check_constraint :meal_ingredients,
                         "quantity > 0",
                         name: "meal_ingredients_quantity_positive"
  end
end
