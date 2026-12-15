defmodule StockInvariant do
  def valid_categories?(categories) when is_map(categories) and map_size(categories) > 0 do
    Enum.all?(categories, fn {_name, cat} ->
      non_neg_int?(cat.capacity) and
        non_neg_int?(cat.available) and
        non_neg_int?(cat.reserved) and
        non_neg_int?(cat.sold) and
        cat.capacity == cat.available + cat.reserved + cat.sold
    end)
  end

  def valid_categories?(_), do: false

  defp non_neg_int?(n), do: is_integer(n) and n >= 0
end
