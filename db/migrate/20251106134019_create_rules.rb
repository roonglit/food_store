class CreateRules < ActiveRecord::Migration[8.1]
  def change
    create_table :rules do |t|
      t.string :name
      t.string :type, null: false
      t.json :properties, default: {}
      t.boolean :active, default: true

      t.timestamps
    end

    add_index :rules, :type
    add_index :rules, :active
  end
end
