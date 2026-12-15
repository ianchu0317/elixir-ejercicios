defmodule StockInvariant do
  def valid_categories?(categories) when is_map(categories) do
    Enum.all?(categories, fn {_name, cat} ->
      cat.capacity == cat.available + cat.reserved + cat.sold
    end)
  end
end
