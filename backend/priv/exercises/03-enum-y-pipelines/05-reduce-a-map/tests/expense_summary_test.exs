defmodule ExpenseSummaryTest do
  use ExUnit.Case

  test "acumula montos por categoría" do
    data = [
      %{category: :food, amount: 100},
      %{category: :bus, amount: 50},
      %{category: :food, amount: 250}
    ]

    assert ExpenseSummary.totals_by_category([]) == %{}
    assert ExpenseSummary.totals_by_category(data) == %{food: 350, bus: 50}
  end
end
