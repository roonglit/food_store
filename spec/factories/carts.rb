FactoryBot.define do
  factory :cart do
    association :user
    card_number { "" }

    trait :with_card_number do
      card_number { "1234567890" }
    end

    trait :with_items do
      after(:create) do |cart|
        create_list(:cart_item, 2, cart: cart)
      end
    end
  end
end