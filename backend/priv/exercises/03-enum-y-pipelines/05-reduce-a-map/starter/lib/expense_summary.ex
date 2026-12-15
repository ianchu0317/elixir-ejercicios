defmodule ExpenseSummary do
  def totals_by_category(expenses) do
    Enum.reduce(expenses, %{}, fn _expense, _acc ->
      :todo
    end)
  end
end
