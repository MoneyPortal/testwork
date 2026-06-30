class StargateIntegration
  BAD_WORD = "котики".freeze

  def self.what_about_my_order?(order)
    sleep((rand(10) + 1) / 10.0)

    product_names = order.products.pluck(:name).map(&:downcase)
    success = product_names.none? { |name| name.include?(BAD_WORD) }

    { success: }
  end
end
