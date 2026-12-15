defmodule CatalogView do
  def available_labels(products) do
    products
    |> Enum.filter(&(&1.stock > 0))
    |> Enum.map(&"#{&1.name} ($#{&1.price})")
  end
end
