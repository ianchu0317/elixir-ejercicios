defmodule StockInvariantTest do
  use ExUnit.Case

  test "acepta estados consistentes de varias categorías" do
    cats = %{
      "platea" => %{capacity: 50, available: 20, reserved: 10, sold: 20},
      "campo" => %{capacity: 200, available: 0, reserved: 0, sold: 200}
    }

    assert StockInvariant.valid_categories?(cats) == true
  end

  test "rechaza desbalances, valores negativos compensados y map vacío" do
    refute StockInvariant.valid_categories?(%{})

    refute StockInvariant.valid_categories?(%{
             "platea" => %{capacity: 50, available: 20, reserved: 10, sold: 19}
           })

    refute StockInvariant.valid_categories?(%{
             "platea" => %{capacity: 50, available: -2, reserved: 12, sold: 40}
           })
  end
end
