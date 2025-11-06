class CartItemsController < ApplicationController
  before_action :set_cart
  before_action :set_cart_item, only: %i[ update ]

  def create
    # find cart item which contains the product id or create a new one
    @cart_item = @cart.cart_items.where(product_id: cart_item_params[:product_id]).first_or_create

    @cart_item.quantity = @cart_item.quantity + 1

    @cart_item.save
  end

  def update
    if cart_item_params[:quantity].to_i == 0
      @cart_item.destroy
    else
      @cart_item.update(cart_item_params)
    end
  end

  private

    def cart_item_params
      item_params = params.expect(cart_item: [ :product_id, :quantity ])
      item_params[:quantity] = 0 if item_params[:quantity].to_i < 0
      item_params
    end

    def set_cart
      @cart = current_user.cart
      @cart ||= Cart.create(user: current_user)
    end

    def set_cart_item
      @cart_item = @cart.cart_items.find(params[:id])
    end
end
