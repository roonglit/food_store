class AddCardNumberToCarts < ActiveRecord::Migration[8.1]
  def change
    add_column :carts, :card_number, :string, default: ""
  end
end
