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
  product.amount = Money.new(5000, "THB") # 50 THB
  product.save!
end

Product.find_or_initialize_by(set: :green) do |product|
  product.name = "Green Product"
  product.amount = Money.new(4000, "THB") # 40 THB
  product.save!
end

Product.find_or_initialize_by(set: :blue) do |product|
  product.name = "Blue Product"
  product.amount = Money.new(3000, "THB") # 30 THB
  product.save!
end

Product.find_or_initialize_by(set: :yellow) do |product|
  product.name = "Yellow Product"
  product.amount = Money.new(5000, "THB") # 50 THB
  product.save!
end

Product.find_or_initialize_by(set: :pink) do |product|
  product.name = "Pink Product"
  product.amount = Money.new(8000, "THB") # 80 THB
  product.save!
end

Product.find_or_initialize_by(set: :purple) do |product|
  product.name = "Purple Product"
  product.amount = Money.new(9000, "THB") # 90 THB
  product.save!
end

Product.find_or_initialize_by(set: :orange) do |product|
  product.name = "Orange Product"
  product.amount = Money.new(12000, "THB") # 120 THB
  product.save!
end