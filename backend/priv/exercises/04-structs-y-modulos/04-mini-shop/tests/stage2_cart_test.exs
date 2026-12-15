defmodule ShopStage2Test do
  use ExUnit.Case

  test "acumula cantidades en el carrito, rechaza productos inexistentes y calcula el total" do
    shop =
      Shop.new()
      |> Shop.add_product(%Product{id: :mate, name: "Mate", price: 5000, stock: 5})
      |> Shop.add_product(%Product{id: :yerba, name: "Yerba", price: 3000, stock: 5})
      |> Shop.new_cart("ana")

    assert {:ok, shop} = Shop.add_to_cart(shop, "ana", :mate, 1)
    assert {:ok, shop} = Shop.add_to_cart(shop, "ana", :mate, 1)
    assert {:ok, shop} = Shop.add_to_cart(shop, "ana", :yerba, 2)
    assert Shop.add_to_cart(shop, "ana", :fantasma, 1) == {:error, :unknown_product}

    assert Shop.cart_total(shop, "ana") == 16_000
  end
end
