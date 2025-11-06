class CartsController < ApplicationController
  def show
  end

  def dropdown
    @cart = current_user.cart
    @cart ||= Cart.create(user: current_user)
  end
end
