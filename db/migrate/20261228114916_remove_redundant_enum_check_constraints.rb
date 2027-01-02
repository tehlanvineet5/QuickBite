class RemoveRedundantEnumCheckConstraints < ActiveRecord::Migration[8.1]
  def change
    remove_check_constraint :stock_movements,
                            "movement_type IN (0, 1, 2)",
                            name: "stock_movements_type_check"

    remove_check_constraint :ingredients,
                            "dietary_type IN (0, 1)",
                            name: "ingredients_dietary_type_check"
  end
end
