class CancelOrder < OrderService
  def initialize(order)
    @order = order
    @total_amount = order.total_amount
    @account = order.user.account_for
  end

  def call
    @order.with_lock do
      validate_order!

      if @order.pending?
        cancel_pending_order_and_release_funds
      else
        @order.cancel!
      end
    end
  end

  private

  def cancel_pending_order_and_release_funds
    @account.release_funds!(@total_amount)
    @order.cancel!
  end

  def validate_order!
    raise_invalid_status!("created or pending") unless @order.created? || @order.pending?
    raise StandardError, "User account undefined: order = #{@order.id}" if @account.nil?
  end
end
