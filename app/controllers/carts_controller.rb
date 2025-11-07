class CartsController < ApplicationController
  before_action :set_cart

  def show
  end

  def dropdown
  end

  def calculate
    @cart = Cart.includes(cart_items: :product).where(id: @cart.id).first
    @cart.card_number = params[:card_number]

    rules = Rule.order(:priority)

    @result = Calculator.calculate(@cart, rules)
  end

  private

    def set_cart
      @cart = current_user.cart
      @cart ||= Cart.create(user: current_user)
    end
end
