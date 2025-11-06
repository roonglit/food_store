class CartItemsController < ApplicationController
  before_action :set_cart

  def create
    # find cart item which contains the product id or create a new one
    @cart_item = @cart.cart_items.where(product_id: cart_item_params[:product_id]).first_or_create

    @cart_item.quantity = @cart_item.quantity + 1

    @cart_item.save
  end

  private

    def cart_item_params
      params.expect(cart_item: [ :product_id ])
    end

    def set_cart
      @cart = current_user.cart
      @cart ||= Cart.create(user: current_user)
    end
end
