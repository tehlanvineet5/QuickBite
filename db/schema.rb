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

ActiveRecord::Schema[8.1].define(version: 2026_12_30_074839) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "cart_item_extras", force: :cascade do |t|
    t.bigint "cart_item_id", null: false
    t.bigint "ingredient_id", null: false
    t.integer "applied_quantity", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cart_item_id", "ingredient_id"], name: "index_cart_item_extras_on_cart_item_id_and_ingredient_id", unique: true
    t.index ["ingredient_id"], name: "index_cart_item_extras_on_ingredient_id"
    t.check_constraint "applied_quantity > 0", name: "cart_item_extras_applied_quantity_positive"
  end

  create_table "cart_items", force: :cascade do |t|
    t.bigint "cart_id", null: false
    t.bigint "meal_id", null: false
    t.integer "quantity", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cart_id"], name: "index_cart_items_on_cart_id"
    t.index ["meal_id"], name: "index_cart_items_on_meal_id"
    t.check_constraint "quantity > 0", name: "cart_items_quantity_positive"
  end

  create_table "carts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "location_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["location_id"], name: "index_carts_on_location_id"
    t.index ["user_id"], name: "index_carts_on_user_id", unique: true
  end

  create_table "ingredients", force: :cascade do |t|
    t.string "name", null: false
    t.integer "unit", null: false
    t.decimal "pricing_quantity", precision: 12, scale: 3, null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.integer "dietary_type", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((name)::text)", name: "index_ingredients_on_lower_name", unique: true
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

  create_table "meal_ingredients", force: :cascade do |t|
    t.bigint "meal_id", null: false
    t.bigint "ingredient_id", null: false
    t.decimal "quantity", precision: 12, scale: 3, null: false
    t.boolean "extra_allowed", default: false, null: false
    t.decimal "extra_quantity", precision: 12, scale: 3
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ingredient_id"], name: "index_meal_ingredients_on_ingredient_id"
    t.index ["meal_id", "ingredient_id"], name: "index_meal_ingredients_on_meal_id_and_ingredient_id", unique: true
    t.check_constraint "quantity > 0::numeric", name: "meal_ingredients_quantity_positive"
  end

  create_table "meals", force: :cascade do |t|
    t.string "name", null: false
    t.text "description", null: false
    t.decimal "markup_percentage", precision: 5, scale: 2, default: "0.0", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((name)::text)", name: "index_meals_on_LOWER_name", unique: true
    t.check_constraint "markup_percentage >= 0::numeric", name: "meals_markup_percentage_non_negative"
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

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "cart_item_extras", "cart_items"
  add_foreign_key "cart_item_extras", "ingredients"
  add_foreign_key "cart_items", "carts"
  add_foreign_key "cart_items", "meals"
  add_foreign_key "carts", "locations"
  add_foreign_key "carts", "users"
  add_foreign_key "inventories", "ingredients"
  add_foreign_key "inventories", "locations"
  add_foreign_key "meal_ingredients", "ingredients"
  add_foreign_key "meal_ingredients", "meals"
  add_foreign_key "stock_movements", "inventories"
  add_foreign_key "stock_movements", "users"
end
