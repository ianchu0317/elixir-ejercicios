defmodule ShopStage3Test do
  use ExUnit.Case

  test "checkout descuenta stock y vacía carrito, o rechaza todo si falta stock de un ítem" do
    shop =
      Shop.new()
      |> Shop.add_product(%Product{id: :mate, name: "Mate", price: 5000, stock: 2})
      |> Shop.add_product(%Product{id: :yerba, name: "Yerba", price: 3000, stock: 1})
      |> Shop.new_cart("ana")
      |> Shop.new_cart("luis")

    {:ok, shop} = Shop.add_to_cart(shop, "ana", :mate, 1)
    {:ok, shop} = Shop.add_to_cart(shop, "ana", :yerba, 1)
    assert {:ok, 8000, shop} = Shop.checkout(shop, "ana")
    assert shop.products[:mate].stock == 1
    assert shop.products[:yerba].stock == 0
    assert Shop.cart_total(shop, "ana") == 0

    {:ok, shop} = Shop.add_to_cart(shop, "luis", :mate, 1)
    {:ok, shop} = Shop.add_to_cart(shop, "luis", :yerba, 1)
    assert Shop.checkout(shop, "luis") == {:error, :insufficient_stock}
  end
end
