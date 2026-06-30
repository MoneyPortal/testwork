class ProcessOrder < OrderService
  def initialize(order)
    @order = order
    @total_amount = order.total_amount
    @account = order.user.account_for
  end

  def call
    validate_order!

    pend_order_and_block_funds

    # хотим что-то проверить на 3-й стороне
    # (по-хорошему это делается асинхронно)
    resp = StargateIntegration.what_about_my_order?(@order)

    if resp[:success]
      succeed_order_and_capture_funds
    else
      fail_order_and_return_funds
    end

    resp[:success]
  end

  private

  def pend_order_and_block_funds
    @order.with_lock do
      raise_invalid_status!(:created) unless @order.created?

      @account.lock_funds!(@total_amount)
      @order.pend!
    end
  end

  def succeed_order_and_capture_funds
    @order.with_lock do
      raise_invalid_status!(:pending) unless @order.pending?

      @account.capture_funds!(@total_amount)
      @account.ledger_transfers.create!(amount: @total_amount, order: @order)
      @order.succeed!
    end
  end

  def fail_order_and_return_funds
    @order.with_lock do
      raise_invalid_status!(:pending) unless @order.pending?

      @account.release_funds!(@total_amount)
      @order.fail!
    end
  end

  def validate_order!
    raise_invalid_status!(:created) unless @order.created?
    raise StandardError, "User account undefined: order = #{@order.id}" if @account.nil?
  end
end
