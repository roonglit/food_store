class Result
  attr_reader :original_price_cents, :final_price_cents, :applied_rules, :total_savings_cents, :metadata

  def initialize(price_context)
    @original_price_cents = price_context.original_price_cents
    @final_price_cents = price_context.current_price_cents
    @applied_rules = price_context.applied_rules
    @total_savings_cents = price_context.original_price_cents - price_context.current_price_cents
    @metadata = price_context.metadata
  end

  def discounted_items
    @metadata[:discounted_items] || []
  end

  def member_discount_cents
    @metadata[:member_discount_cents] || 0
  end

  def breakdown
    return "No discounts applied" if applied_rules.empty?
    
    applied_rules.map.with_index do |rule, index|
      "#{index + 1}. #{rule[:name]} - #{rule[:type]}: #{format_rule(rule)}"
    end.join("\n")
  end
  
  def savings_percentage
    return 0 if original_price_cents.zero?
    ((total_savings_cents / original_price_cents) * 100).round(2)
  end

  private

  def format_rule(rule)
    details = rule.except(:type, :previous_price, :new_price)
    details.map { |k, v| "#{k}: #{v}" }.join(", ")
  end
end