class Product < ApplicationRecord
  monetize :price_cents, allow_nil: true

  enum :set, [:red, :green, :blue, :yellow, :pink, :purple, :orange ]

  has_one :reservation, dependent: :destroy
end
