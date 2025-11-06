class Calculator
  def self.calculate(cart_or_price_context, rules = [])

    context = if cart_or_price_context.is_a?(PriceContext)
                cart_or_price_context
              else
                PriceContext.new(cart_or_price_context)
              end

    rules = [] if rules.nil?          
    rules.each do |rule|
      context = rule.apply(context)
    end

    Result.new(context)
  end
end