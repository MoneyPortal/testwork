class OrdersController < ApplicationController
  def index
    @current_user = current_user
    @rub_currency = Currency.find_by(name: "RUB")
    @rub_account = @current_user&.account_for(@rub_currency)
    @current_order = @current_user&.orders&.includes(order_products: { product: :currency })&.find_by(status: "created")
    @orders = @current_user.orders.includes(order_products: { product: :currency }).order(created_at: :desc)
  end

  def create
    product = Product.find(params[:product_id])

    Order.transaction do
      order = current_user.orders.find_or_create_by!(status: "created")
      order_product = order.order_products.find_or_initialize_by(product:)

      order_product.quantity = order_product.persisted? ? order_product.quantity + 1 : 1
      order_product.save!
    end

    redirect_to root_path, notice: "Товар добавлен в заказ.", status: :see_other
  end

  def buy
    order = current_user.orders.find(params[:id])
    ProcessOrder.new(order).call

    redirect_to orders_path, notice: "Заказ оплачен.", status: :see_other
  rescue => e
    redirect_to orders_path, alert: e.message, status: :see_other
  end

  def cancel
    order = current_user.orders.find(params[:id])
    CancelOrder.new(order).call

    redirect_to orders_path, notice: "Заказ отменен.", status: :see_other
  end
end
