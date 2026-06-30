# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

user = User.find_or_create_by!(email: "ivan.petrov@example.ru") do |user|
  user.name = "Иван Петров"
end

[
  { name: "USDT", symbol: "$", decimals: 6 },
  { name: "RUB", symbol: "₽", decimals: 2 }
].each do |attributes|
  currency = Currency.find_or_initialize_by(name: attributes[:name])
  currency.assign_attributes(attributes)
  currency.save!
end

rub = Currency.find_by!(name: "RUB")
rub_initial_amount = 800_000

rub_account = Account.find_or_initialize_by(user:, currency: rub)
rub_account.balance = rub_initial_amount if rub_account.new_record?
rub_account.save!

LedgerTransfer.find_or_create_by!(
  account: rub_account,
  order: nil,
  amount: rub_initial_amount
)

[
  { name: "Кофе в зернах", price: 129_000, image_path: "/picsum-images/random-01.jpg" },
  { name: "Зеленый чай", price: 69_000, image_path: "/picsum-images/random-02.jpg" },
  { name: "Керамическая кружка", price: 89_000, image_path: "/picsum-images/random-03.jpg" },
  { name: "Дорожный термос", price: 199_000, image_path: "/picsum-images/random-04.jpg" },
  { name: "Шоколад ручной работы", price: 54_000, image_path: "/picsum-images/random-05.jpg" },
  { name: "Подарочный набор", price: 249_000, image_path: "/picsum-images/random-06.jpg" },
  { name: "Хлопковый шоппер", price: 79_000, image_path: "/picsum-images/random-07.jpg" },
  { name: "Ароматическая свеча", price: 119_000, image_path: "/picsum-images/random-08.jpg" },
  { name: "Наркотики", price: 65_000, image_path: "/picsum-images/random-09.jpg" },
  { name: "Настольный органайзер", price: 149_000, image_path: "/picsum-images/random-10.jpg" }
].each do |attributes|
  product = Product.find_or_initialize_by(name: attributes[:name])
  product.assign_attributes(attributes.merge(currency: rub))
  product.save!
end
