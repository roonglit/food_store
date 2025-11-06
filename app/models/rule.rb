class Rule < ApplicationRecord
  def apply(cart_context)
    transform(cart_context)
  end

  private

  def transform(cart_context)
    raise NotImplementedError, "Subclasses must implement the transform method"
  end
end
