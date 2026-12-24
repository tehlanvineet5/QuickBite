class AddRoleToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :role, :string, default: "customer", null: false

    add_check_constraint :users,
                         "role IN ('customer', 'admin')",
                         name: "users_role_check"
  end
end
