FactoryBot.define do
  factory :rule do
    sequence(:name) { |n| "Rule #{n}" }
    priority { 0 }
  end

  factory :buy_x_get_discount_rule, parent: :rule, class: 'BuyXGetDiscountRule' do
    name { "Buy 2 Get 5% Discount" }
    properties do
      {
        'required_quantity' => 2,
        'discount_percentage' => 5.0,
        'sets' => ['orange', 'pink', 'green']
      }
    end
    priority { 0 }

    trait :buy_3_get_10_percent do
      name { "Buy 3 Get 10% Discount" }
      properties do
        {
          'required_quantity' => 3,
          'discount_percentage' => 10.0,
          'sets' => ['red', 'blue', 'yellow']
        }
      end
    end

    trait :high_discount do
      name { "Buy 5 Get 20% Discount" }
      properties do
        {
          'required_quantity' => 5,
          'discount_percentage' => 20.0,
          'sets' => ['purple', 'orange']
        }
      end
    end

    trait :all_sets do
      name { "Buy 2 Get 15% Discount (All Sets)" }
      properties do
        {
          'required_quantity' => 2,
          'discount_percentage' => 15.0,
          'sets' => ['red', 'green', 'blue', 'yellow', 'pink', 'purple', 'orange']
        }
      end
    end
  end

  factory :member_get_discount_rule, parent: :rule, class: 'MemberGetDiscountRule' do
    name { "Member Get 10% Discount" }
    properties do
      {
        'percentage' => 10.0
      }
    end
    priority { 1 }

    trait :high_discount do
      name { "Member Get 20% Discount" }
      properties do
        {
          'percentage' => 20.0
        }
      end
    end

    trait :low_discount do
      name { "Member Get 5% Discount" }
      properties do
        {
          'percentage' => 5.0
        }
      end
    end
  end

  # Legacy alias for backward compatibility
  factory :buy_2_get_5_percent_discount_rule, parent: :buy_x_get_discount_rule
end
