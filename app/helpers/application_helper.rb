module ApplicationHelper
  def format_money(amount, currency)
    return "0 RUB" unless currency

    number_to_currency(
      amount.to_i / (10.0 ** currency.decimals),
      unit: currency.symbol,
      precision: currency.decimals,
      delimiter: " ",
      separator: ",",
      format: "%n %u"
    )
  end
end
