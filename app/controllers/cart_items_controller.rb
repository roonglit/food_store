class CartItemsController < ApplicationController
  before_action :set_cart

  def create
  end

  private

    def cart_item_params
      params.expect(cart_item: [ :product_id ])
    end

    def set_cart
      @cart = Cart.first
      @cart ||= Cart.create
    end
end
