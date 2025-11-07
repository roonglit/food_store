class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :authenticate_user!
  # before_action :set_cart, unless: :devise_controller?

  private

  # def set_cart
  #   p "Setting cart for user #{current_user.id}" 
  #   p "Current cart: #{current_user.cart&.id || 'none'}"
  #   if current_user.cart.present?
  #     @cart = current_user.cart
  #   else
  #     @cart = Cart.create(user: current_user)
  #   end
  # end
end
