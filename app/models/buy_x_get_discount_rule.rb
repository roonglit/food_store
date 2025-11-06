class BuyXGetDiscountRule < Rule
  attribute :properties, :json, default: -> {
    { 'required_quantity' => 2, 'discount_percentage' => 5.0, 'sets' => [:orange, :pink, :green] }
  }

  def required_quantity
    properties['required_quantity'].to_i
  end

  def discount_percentage
    properties['discount_percentage'].to_f
  end

  def sets
    properties['sets'].map(&:to_s)
  end

  protected

  def transform(context)
    @context = context
    @context.cart.cart_items.each do |cart_item|
      transform_for_item(cart_item)
    end
    @context
  end

  def transform_for_item(cart_item)
    return unless sets.include?(cart_item.product.set)

    quantity = cart_item.quantity || 0
    return if quantity < required_quantity

    sets = quantity / required_quantity
    discounted_amount_cents = ((cart_item.product.price_cents * required_quantity) * (discount_percentage / 100.0) * sets).to_i
    previous_price_cents = @context.current_price_cents

    @context.current_price_cents = @context.current_price_cents - discounted_amount_cents

    @context.applied_rules << {
      name: self.name,
      type: "Buy X Get Discount Rule",
      discounted_amount_cents: discounted_amount_cents,
      previous_price_cents: previous_price_cents,
      new_price_cents: @context.current_price_cents,
    }

    @context.metadata[:discounted_items] = [] if @context.metadata[:discounted_items].nil?
    @context.metadata[:discounted_items] << { 
      name: cart_item.product.name,
      discounted_amount_cents: discounted_amount_cents
    }
  end
end