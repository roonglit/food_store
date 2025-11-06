class CartsController < ApplicationController
  before_action :set_cart

  def show
  end

  def dropdown
  end

  def calculate
    @cart.card_number = params[:card_number] 

    rules = Rule.order(:priority)

    @result = Calculator.calculate(@cart, rules)
  end

  private

    def set_cart
      if current_user.cart.present?
        @cart = Cart.joins(cart_items: [:product]).where(user: current_user).first
      else
        @cart = Cart.create(user: current_user)
      end
    end
end
