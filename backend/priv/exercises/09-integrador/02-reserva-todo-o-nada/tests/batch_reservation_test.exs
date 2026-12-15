defmodule BatchReservationTest do
  use ExUnit.Case

  setup do
    cats = %{
      "platea" => %{capacity: 10, available: 4, reserved: 6, sold: 0},
      "campo" => %{capacity: 20, available: 2, reserved: 0, sold: 18}
    }

    {:ok, cats: cats}
  end

  test "mueve available -> reserved cuando alcanza en todas las categorías", %{cats: cats} do
    assert {:ok, next} = BatchReservation.hold(cats, %{"platea" => 3, "campo" => 2})
    assert next["platea"] == %{capacity: 10, available: 1, reserved: 9, sold: 0}
    assert next["campo"] == %{capacity: 20, available: 0, reserved: 2, sold: 18}
  end

  test "rechaza sin efectos parciales si falla una categoría o no existe", %{cats: cats} do
    assert BatchReservation.hold(cats, %{"platea" => 2, "campo" => 5}) == {:error, :insufficient}
    assert BatchReservation.hold(cats, %{"platea" => 1, "palco" => 1}) == {:error, :unknown_category}
  end
end
