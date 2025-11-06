# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
Product.find_or_initialize_by(set: :red) do |product|
  product.name = "Red Product"
  product.description = "Description for Red Product"
  product.price = Money.new(5000, "THB") # 50 THB
  product.cover = "https://picsum.photos/seed/red/400/400"
  product.save!
end

Product.find_or_initialize_by(set: :green) do |product|
  product.name = "Green Product"
  product.description = "Description for Green Product"
  product.price = Money.new(4000, "THB") # 40 THB
  product.cover = "https://picsum.photos/seed/green/400/400"
  product.save!
end

Product.find_or_initialize_by(set: :blue) do |product|
  product.name = "Blue Product"
  product.description = "Description for Blue Product"
  product.price = Money.new(3000, "THB") # 30 THB
  product.cover = "https://picsum.photos/seed/blue/400/400"
  product.save!
end

Product.find_or_initialize_by(set: :yellow) do |product|
  product.name = "Yellow Product"
  product.description = "Description for Yellow Product"
  product.price = Money.new(5000, "THB") # 50 THB
  product.cover = "https://picsum.photos/seed/yellow/400/400"
  product.save!
end

Product.find_or_initialize_by(set: :pink) do |product|
  product.name = "Pink Product"
  product.description = "Description for Pink Product"
  product.price = Money.new(8000, "THB") # 80 THB
  product.cover = "https://picsum.photos/seed/pink/400/400"
  product.save!
end

Product.find_or_initialize_by(set: :purple) do |product|
  product.name = "Purple Product"
  product.description = "Description for Purple Product"
  product.price = Money.new(9000, "THB") # 90 THB
  product.cover = "https://picsum.photos/seed/purple/400/400"
  product.save!
end

Product.find_or_initialize_by(set: :orange) do |product|
  product.name = "Orange Product"
  product.description = "Description for Orange Product"
  product.price = Money.new(12000, "THB") # 120 THB
  product.cover = "https://picsum.photos/seed/orange/400/400"
  product.save!
end

BuyXGetDiscountRule.find_or_initialize_by(name: "Buy 2 Get 5% Discount") do |rule|
  rule.properties = { 'required_quantity' => 2, 'discount_percentage' => 5.0, 'sets' => [:orange, :pink, :green] }
  rule.priority = 0
  rule.save!
end

MemberGetDiscountRule.find_or_initialize_by(name: "Member Get 10% Discount") do |rule|
  rule.properties = { 'percentage' => 10 }
  rule.priority = 1
  rule.save!
end