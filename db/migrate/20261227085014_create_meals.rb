class CreateMeals < ActiveRecord::Migration[8.1]
  def change
    create_table :meals do |t|
      t.string :name, null: false
      t.text :description, null: false
      t.decimal :markup_percentage, precision: 5, scale: 2,
                                    null: false, default: 0
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :meals, "LOWER(name)", unique: true

    add_check_constraint :meals,
                         "markup_percentage >= 0",
                         name: "meals_markup_percentage_non_negative"
  end
end
