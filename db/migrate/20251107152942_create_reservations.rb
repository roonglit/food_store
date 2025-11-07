class CreateReservations < ActiveRecord::Migration[8.1]
  def change
    create_table :reservations do |t|
      t.integer :product_id, null: false
      t.integer :user_id, null: false
      t.datetime :reserved_at, null: false
      t.datetime :expires_at, null: false

      t.timestamps
    end
    add_index :reservations, :product_id, unique: true
    add_index :reservations, :user_id
    add_foreign_key :reservations, :products
    add_foreign_key :reservations, :users
  end
end
