FactoryBot.define do
  factory :cart_item do
    association :cart
    association :product
    quantity { 1 }

    trait :multiple_quantity do
      quantity { 3 }
    end

    trait :high_quantity do
      quantity { 5 }
    end
  end
end