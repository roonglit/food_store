class PriceContext
  attr_accessor :cart, :original_price_cents, :current_price_cents, :applied_rules, :metadata

  def initialize(cart, metadata = {})
    @cart = cart
    @original_price_cents = cart.total_price_cents
    @current_price_cents = cart.total_price_cents
    @applied_rules = []
    @metadata = metadata
  end
end