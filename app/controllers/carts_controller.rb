class CartsController < ApplicationController
  before_action :set_cart

  def show
  end

  def dropdown
  end

  def calculate
  end

  private

    def set_cart
      @cart = current_user.cart
      @cart ||= Cart.create(user: current_user)
    end
end
