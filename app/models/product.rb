class Product < ApplicationRecord
  monetize :amount_cents, allow_nil: true

  enum :set, [:red, :green, :blue, :yellow, :pink, :purple, :orange ]
end
