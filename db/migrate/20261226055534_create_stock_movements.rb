class CreateStockMovements < ActiveRecord::Migration[8.1]
  def change
    create_table :stock_movements do |t|
      t.references :inventory, null: false, foreign_key: true
      t.references :user, null: true, foreign_key: true

      t.integer :movement_type, null: false
      t.decimal :quantity_change, precision: 12, scale: 3, null: false
      t.decimal :balance_after, precision: 12, scale: 3, null: false
      t.string :reason, null: false

      t.datetime :created_at, null: false
    end

    add_check_constraint :stock_movements,
                         "movement_type IN (0, 1, 2)",
                         name: "stock_movements_type_check"

    add_check_constraint :stock_movements,
                         "balance_after >= 0",
                         name: "stock_movements_balance_check"

    add_check_constraint :stock_movements,
                         "(movement_type = 0 AND quantity_change > 0) OR
                          (movement_type IN (1, 2) AND quantity_change < 0)",
                         name: "stock_movements_quantity_change_check"
  end
end
