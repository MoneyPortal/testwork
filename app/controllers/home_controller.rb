class HomeController < ApplicationController
  def index
    @current_user = current_user
    @rub_currency = Currency.find_by(name: "RUB")
    @rub_account = @current_user&.account_for(@rub_currency)
    @current_order = @current_user&.orders&.includes(order_products: { product: :currency })&.find_by(status: "created")
    @products = Product.includes(:currency).order(:name)
  end
end
