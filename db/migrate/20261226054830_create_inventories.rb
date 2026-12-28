class CreateInventories < ActiveRecord::Migration[8.1]
  def change
    create_table :inventories do |t|
      t.references :location, null: false, foreign_key: true, index: false
      t.references :ingredient, null: false, foreign_key: true
      t.decimal :quantity, precision: 12, scale: 3, default: 0, null: false

      t.timestamps
    end

    add_index :inventories, [ :location_id, :ingredient_id ], unique: true

    add_check_constraint :inventories,
                         "quantity >= 0",
                         name: "inventories_quantity_check"
  end
end
