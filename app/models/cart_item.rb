class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product

  def price_cents
    (product.price_cents || 0) * (quantity || 0)
  end
end
