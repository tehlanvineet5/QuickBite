class CreateLocations < ActiveRecord::Migration[8.1]
  def change
    create_table :locations do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.text :address, null: false
      t.time :opening_time, null: false
      t.time :closing_time, null: false
      t.integer :pickup_capacity, null: false, default: 20
      t.boolean :default_location, null: false, default: false

      t.timestamps null: false
    end

    add_index :locations, "LOWER(name)", unique: true
    add_index :locations, :slug, unique: true

    add_index :locations, :default_location,
              unique: true,
              where: "default_location = TRUE",
              name: "index_locations_on_single_default"

    add_check_constraint :locations,
                         "pickup_capacity BETWEEN 1 AND 100",
                         name: "locations_pickup_capacity_check"

    add_check_constraint :locations,
                         "closing_time > opening_time",
                         name: "locations_operating_hours_check"
  end
end
