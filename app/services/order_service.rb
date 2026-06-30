class OrderService
  InvalidOrderStatus = Class.new(StandardError)

  private

  def raise_invalid_status!(expected_status)
    raise InvalidOrderStatus,
      "Wrong order status: order = #{@order.id}, expected = #{expected_status}, actual = #{@order.status}"
  end
end
