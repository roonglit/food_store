class CreateCartItems < ActiveRecord::Migration[8.1]
  def change
    create_table :cart_items do |t|
      t.belongs_to :cart
      t.references :product, null: false, foreign_key: true
      t.string :quantity

      t.timestamps
    end
  end
end
