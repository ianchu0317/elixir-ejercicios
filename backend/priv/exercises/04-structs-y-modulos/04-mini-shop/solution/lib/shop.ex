defmodule Shop do
  defstruct products: %{}, carts: %{}

  def new, do: %__MODULE__{}

  def add_product(%__MODULE__{} = shop, %Product{} = product) do
    %{shop | products: Map.put(shop.products, product.id, product)}
  end

  def new_cart(%__MODULE__{} = shop, user) do
    %{shop | carts: Map.put(shop.carts, user, %Cart{user: user})}
  end

  def add_to_cart(%__MODULE__{} = shop, user, product_id, qty) when qty > 0 do
    if Map.has_key?(shop.products, product_id) do
      cart = Map.fetch!(shop.carts, user)
      updated_cart = %{cart | items: Map.update(cart.items, product_id, qty, &(&1 + qty))}
      {:ok, %{shop | carts: Map.put(shop.carts, user, updated_cart)}}
    else
      {:error, :unknown_product}
    end
  end

  def cart_total(%__MODULE__{} = shop, user) do
    cart = Map.fetch!(shop.carts, user)

    Enum.reduce(cart.items, 0, fn {id, qty}, acc ->
      acc + shop.products[id].price * qty
    end)
  end

  def checkout(%__MODULE__{} = shop, user) do
    cart = Map.fetch!(shop.carts, user)

    enough? =
      Enum.all?(cart.items, fn {id, qty} ->
        shop.products[id].stock >= qty
      end)

    if enough? do
      total = cart_total(shop, user)

      updated_products =
        Enum.reduce(cart.items, shop.products, fn {id, qty}, prods ->
          Map.update!(prods, id, fn p -> %{p | stock: p.stock - qty} end)
        end)

      cleared_carts = Map.put(shop.carts, user, %{cart | items: %{}})
      {:ok, total, %{shop | products: updated_products, carts: cleared_carts}}
    else
      {:error, :insufficient_stock}
    end
  end
end
