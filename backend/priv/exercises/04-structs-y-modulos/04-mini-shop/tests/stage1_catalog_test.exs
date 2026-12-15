defmodule ShopStage1Test do
  use ExUnit.Case

  test "crea tienda vacía y registra productos por id" do
    p = %Product{id: :mate, name: "Mate", price: 5000, stock: 3}
    shop = Shop.new() |> Shop.add_product(p)

    assert shop.products[:mate] == p
  end
end
