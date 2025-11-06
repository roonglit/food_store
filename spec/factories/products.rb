FactoryBot.define do
  factory :product do
    sequence(:name) { |n| "Product #{n}" }
    description { "A sample product description" }
    price { Money.new(5000, "THB") } # 50 THB
    cover { "https://picsum.photos/seed/#{name.parameterize}/400/400" }
    set { :red }

    trait :red_set do
      set { :red }
      name { "Red Product" }
      price { Money.new(2000, "THB") }
      cover { "https://picsum.photos/seed/red/400/400" }
    end

    trait :green_set do
      set { :green }
      name { "Green Product" }
      price { Money.new(4000, "THB") }
      cover { "https://picsum.photos/seed/green/400/400" }
    end

    trait :blue_set do
      set { :blue }
      name { "Blue Product" }
      price { Money.new(3000, "THB") }
      cover { "https://picsum.photos/seed/blue/400/400" }
    end

    trait :yellow_set do
      set { :yellow }
      name { "Yellow Product" }
      price { Money.new(5000, "THB") }
      cover { "https://picsum.photos/seed/yellow/400/400" }
    end

    trait :pink_set do
      set { :pink }
      name { "Pink Product" }
      price { Money.new(8000, "THB") }
      cover { "https://picsum.photos/seed/pink/400/400" }
    end

    trait :purple_set do
      set { :purple }
      name { "Purple Product" }
      price { Money.new(9000, "THB") }
      cover { "https://picsum.photos/seed/purple/400/400" }
    end

    trait :orange_set do
      set { :orange }
      name { "Orange Product" }
      price { Money.new(12000, "THB") }
      cover { "https://picsum.photos/seed/orange/400/400" }
    end
  end
end