defmodule OrderDesk do
  @moduledoc "Solución de referencia."

  def describe_result({:ok, 0}), do: "Orden gratuita"
  def describe_result({:ok, total}) when total > 0, do: "Orden aprobada por $#{total}"
  def describe_result({:error, :no_stock}), do: "Sin stock"
  def describe_result({:error, reason}) when is_atom(reason), do: "Error: #{reason}"

  def shipping_cost(%{country: "AR", weight: w}) when w <= 1, do: 500
  def shipping_cost(%{country: "AR", weight: w}) when w <= 5, do: 1200
  def shipping_cost(%{country: "AR"}), do: 3000
  def shipping_cost(%{}), do: :not_available

  def first_two_items(%{items: [first, second | _]}), do: {first, second}
  def first_two_items(%{items: [only]}), do: {only, nil}
  def first_two_items(%{items: []}), do: :empty
end
