class Cart < ApplicationRecord
  belongs_to :user
  has_many :cart_items

  def total_price_cents
    cart_items.sum(&:price_cents)
  end
end
