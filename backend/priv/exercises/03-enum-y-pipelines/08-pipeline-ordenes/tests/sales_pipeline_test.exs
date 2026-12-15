defmodule SalesPipelineTest do
  use ExUnit.Case

  test "calcula top compradores ignorando órdenes no pagadas y desempatando por nombre" do
    orders = [
      %{user: "sol", status: :paid, items: [%{qty: 2, unit_price: 500}]},
      %{user: "ana", status: :paid, items: [%{qty: 1, unit_price: 1000}]},
      %{user: "luis", status: :cancelled, items: [%{qty: 9, unit_price: 9000}]},
      %{user: "fran", status: :paid, items: [%{qty: 3, unit_price: 800}, %{qty: 1, unit_price: 100}]}
    ]

    assert SalesPipeline.top_buyers(orders, 2) == [{"fran", 2500}, {"ana", 1000}]
    assert SalesPipeline.top_buyers(orders, 5) == [{"fran", 2500}, {"ana", 1000}, {"sol", 1000}]
  end
end
