defmodule Shop do
  defstruct products: %{}, carts: %{}

  def new, do: %__MODULE__{}

  def add_product(%__MODULE__{} = _shop, %Product{} = _product) do
    :todo
  end

  def new_cart(%__MODULE__{} = _shop, _user) do
    :todo
  end

  def add_to_cart(%__MODULE__{} = _shop, _user, _product_id, _qty) do
    :todo
  end

  def cart_total(%__MODULE__{} = _shop, _user) do
    :todo
  end

  def checkout(%__MODULE__{} = _shop, _user) do
    :todo
  end
end
