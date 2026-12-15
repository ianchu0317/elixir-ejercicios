defmodule ExpiringHoldsTest do
  use ExUnit.Case

  test "devuelve el stock al expirar y rechaza confirmaciones tardías" do
    {:ok, srv} = ExpiringHolds.start_link(10)

    assert {:ok, h1} = ExpiringHolds.reserve(srv, 4, 45)
    assert ExpiringHolds.counts(srv) == %{available: 6, reserved: 4, sold: 0}

    Process.sleep(80)
    assert ExpiringHolds.counts(srv) == %{available: 10, reserved: 0, sold: 0}
    assert ExpiringHolds.confirm(srv, h1) == {:error, :expired}
  end

  test "si se confirma a tiempo el timer posterior no altera sold ni available" do
    {:ok, srv} = ExpiringHolds.start_link(10)

    assert {:ok, h1} = ExpiringHolds.reserve(srv, 3, 60)
    assert ExpiringHolds.confirm(srv, h1) == :ok
    assert ExpiringHolds.counts(srv) == %{available: 7, reserved: 0, sold: 3}

    Process.sleep(90)
    assert ExpiringHolds.counts(srv) == %{available: 7, reserved: 0, sold: 3}
    assert ExpiringHolds.confirm(srv, 9999) == {:error, :not_found}
  end
end
