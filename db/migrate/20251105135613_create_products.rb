class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :name
      t.string :description
      t.string :cover
      t.integer :set, default: 0
      t.monetize :amount

      t.timestamps
    end
  end
end
