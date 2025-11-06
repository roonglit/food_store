class MemberGetDiscountRule < Rule
  attribute :properties, :json, default: -> {
    { 'percentage' => 10 }
  }

  validates :properties, presence: true
  validate :percentage_must_be_valid

  def percentage
    properties['percentage'] || 0
  end

  protected

  def transform(context)
    return context if context.cart.card_number.blank?

    discount_percentage = percentage
    discount_amount_cents = (context.current_price_cents * (discount_percentage / 100.0)).to_i
    previous_price_cents = context.current_price_cents

    context.current_price_cents = context.current_price_cents - discount_amount_cents

    context.applied_rules << {
      name: self.name,
      type: "Percentage Discount",
      percentage: discount_percentage,
      discount_amount_cents: discount_amount_cents,
      previous_price_cents: previous_price_cents,
      new_price_cents: context.current_price_cents
    }

    context.metadata[:member_discount_cents] = discount_amount_cents
    
    context
  end

  private
  
  def percentage_must_be_valid
    if percentage <= 0 || percentage > 100
      errors.add(:percentage, "must be between 0 and 100")
    end
  end
end