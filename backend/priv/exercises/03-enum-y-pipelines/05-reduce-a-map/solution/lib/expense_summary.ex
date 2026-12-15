defmodule ExpenseSummary do
  def totals_by_category(expenses) do
    Enum.reduce(expenses, %{}, fn expense, acc ->
      Map.update(acc, expense.category, expense.amount, &(&1 + expense.amount))
    end)
  end
end
