class CartItemsController < ApplicationController
  before_action :set_cart
  before_action :set_cart_item, only: %i[ update ]
  before_action :reserve_red_product, only: %i[ create ]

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

    def reserve_red_product
      product = Product.find(cart_item_params[:product_id])

      # Check reservation for red products
      if product.red?
        reservation = product.reservation
 
        if reservation && !reservation.expired?
          # Active reservation exists
          if reservation.user_id != current_user.id
            # Someone else has it reserved
            @error_message = "Red Set is currently reserved by another customer. Please try again later."
            render :create
            return
          end
          # else: current_user already has the reservation, allow them to continue
        else
          reservation&.destroy if reservation&.expired?

          product.create_reservation!(
            user: current_user,
            reserved_at: Time.current,
            expires_at: 1.hour.from_now
          )
        end
      end
    end
end
