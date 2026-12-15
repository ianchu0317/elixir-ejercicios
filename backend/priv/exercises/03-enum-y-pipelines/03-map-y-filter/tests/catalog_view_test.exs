defmodule CatalogViewTest do
  use ExUnit.Case

  test "filtra productos sin stock y formatea las etiquetas" do
    items = [
      %{name: "Mate", price: 4500, stock: 4},
      %{name: "Termo", price: 18000, stock: 0},
      %{name: "Bombilla", price: 1500, stock: 12}
    ]

    assert CatalogView.available_labels(items) == ["Mate ($4500)", "Bombilla ($1500)"]
    assert CatalogView.available_labels([]) == []
  end
end
