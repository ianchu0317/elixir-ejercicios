defmodule SalesPipeline do
  def top_buyers(orders, limit) do
    orders
    |> Enum.filter(&(&1.status == :paid))
    |> Enum.reduce(%{}, fn order, acc ->
      spent = order_total(order.items)
      Map.update(acc, order.user, spent, &(&1 + spent))
    end)
    |> Enum.sort_by(fn {user, total} -> {-total, user} end)
    |> Enum.take(limit)
  end

  defp order_total(items) do
    Enum.reduce(items, 0, fn item, sum -> sum + item.qty * item.unit_price end)
  end
end
