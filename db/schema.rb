# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_26_055534) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "ingredients", force: :cascade do |t|
    t.string "name", null: false
    t.integer "unit", null: false
    t.decimal "pricing_quantity", precision: 12, scale: 3, null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.integer "dietary_type", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((name)::text)", name: "index_ingredients_on_lower_name", unique: true
    t.check_constraint "dietary_type = ANY (ARRAY[0, 1])", name: "ingredients_dietary_type_check"
    t.check_constraint "price >= 0::numeric", name: "ingredients_price_check"
    t.check_constraint "pricing_quantity > 0::numeric", name: "ingredients_pricing_quantity_check"
    t.check_constraint "unit <> 2 OR pricing_quantity = trunc(pricing_quantity)", name: "ingredients_piece_quantity_check"
    t.check_constraint "unit = ANY (ARRAY[0, 1, 2])", name: "ingredients_unit_check"
  end

  create_table "inventories", force: :cascade do |t|
    t.bigint "location_id", null: false
    t.bigint "ingredient_id", null: false
    t.decimal "quantity", precision: 12, scale: 3, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ingredient_id"], name: "index_inventories_on_ingredient_id"
    t.index ["location_id", "ingredient_id"], name: "index_inventories_on_location_id_and_ingredient_id", unique: true
    t.check_constraint "quantity >= 0::numeric", name: "inventories_quantity_check"
  end

  create_table "locations", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.text "address", null: false
    t.time "opening_time", null: false
    t.time "closing_time", null: false
    t.integer "pickup_capacity", default: 20, null: false
    t.boolean "default_location", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((name)::text)", name: "index_locations_on_LOWER_name", unique: true
    t.index ["default_location"], name: "index_locations_on_single_default", unique: true, where: "(default_location = true)"
    t.index ["slug"], name: "index_locations_on_slug", unique: true
    t.check_constraint "closing_time > opening_time", name: "locations_operating_hours_check"
    t.check_constraint "pickup_capacity >= 1 AND pickup_capacity <= 100", name: "locations_pickup_capacity_check"
  end

  create_table "stock_movements", force: :cascade do |t|
    t.bigint "inventory_id", null: false
    t.bigint "user_id"
    t.integer "movement_type", null: false
    t.decimal "quantity_change", precision: 12, scale: 3, null: false
    t.decimal "balance_after", precision: 12, scale: 3, null: false
    t.string "reason", null: false
    t.datetime "created_at", null: false
    t.index ["inventory_id"], name: "index_stock_movements_on_inventory_id"
    t.index ["user_id"], name: "index_stock_movements_on_user_id"
    t.check_constraint "balance_after >= 0::numeric", name: "stock_movements_balance_check"
    t.check_constraint "movement_type = 0 AND quantity_change > 0::numeric OR (movement_type = ANY (ARRAY[1, 2])) AND quantity_change < 0::numeric", name: "stock_movements_quantity_change_check"
    t.check_constraint "movement_type = ANY (ARRAY[0, 1, 2])", name: "stock_movements_type_check"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "unconfirmed_email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name", null: false
    t.string "role", default: "customer", null: false
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.check_constraint "role::text = ANY (ARRAY['customer'::character varying, 'admin'::character varying]::text[])", name: "users_role_check"
  end

  add_foreign_key "inventories", "ingredients"
  add_foreign_key "inventories", "locations"
  add_foreign_key "stock_movements", "inventories"
  add_foreign_key "stock_movements", "users"
end
