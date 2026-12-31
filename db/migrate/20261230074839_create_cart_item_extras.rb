class CreateCartItemExtras < ActiveRecord::Migration[8.1]
  def change
    create_table :cart_item_extras do |t|
      t.references :cart_item, null: false,
                              foreign_key: true, index: false

      t.references :ingredient, null: false, foreign_key: true
      t.integer :applied_quantity, null: false

      t.timestamps
    end

    add_index :cart_item_extras,
              [ :cart_item_id, :ingredient_id ],
              unique: true

    add_check_constraint :cart_item_extras,
                         "applied_quantity > 0",
                         name: "cart_item_extras_applied_quantity_positive"
  end
end
