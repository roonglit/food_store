FactoryBot.define do
  factory :reservation do
    association :product
    association :user
    reserved_at { Time.current }
    expires_at { 1.hour.from_now }

    trait :expired do
      reserved_at { 2.hours.ago }
      expires_at { 1.hour.ago }
    end
  end
end
