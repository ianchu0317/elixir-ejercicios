defmodule RoomClusterTest do
  use ExUnit.Case

  @tag :capture_log
  test "crea salas a demanda de forma idempotente y aísla fallos entre salas" do
    id = System.unique_integer([:positive])
    reg = :"room_reg_#{id}"
    sup = :"room_sup_#{id}"

    start_supervised!({RoomCluster, [registry: reg, dyn_sup: sup]})

    assert {:ok, r1} = RoomCluster.ensure_room(sup, reg, "rock-night", 2)
    assert {:ok, ^r1} = RoomCluster.ensure_room(sup, reg, "rock-night", 2)
    assert {:ok, _r2} = RoomCluster.ensure_room(sup, reg, "jazz-club", 5)

    assert RoomCluster.join(reg, "rock-night", "ana") == :ok
    assert RoomCluster.join(reg, "rock-night", "luis") == :ok
    assert RoomCluster.join(reg, "rock-night", "sol") == {:error, :full}
    assert RoomCluster.join(reg, "jazz-club", "mora") == :ok

    # Si crashea rock-night, jazz-club conserva su estado y rock-night se reinicia limpia
    ref = Process.monitor(r1)
    Process.exit(r1, :kill)
    assert_receive {:DOWN, ^ref, :process, ^r1, :killed}, 300
    Process.sleep(40)

    assert RoomCluster.occupants(reg, "jazz-club") == 1
    assert RoomCluster.occupants(reg, "rock-night") == 0
    assert [{new_r1, _}] = Registry.lookup(reg, "rock-night")
    assert new_r1 != r1
  end
end
