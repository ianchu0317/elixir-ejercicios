defmodule WaitingRoomTest do
  use ExUnit.Case

  test "mantiene orden FIFO, evita duplicados y permite reingresar tras salir" do
    r0 = WaitingRoom.new()
    assert {:empty, ^r0} = WaitingRoom.pop_next(r0)

    assert {:ok, r1} = WaitingRoom.enqueue(r0, "ana")
    assert {:ok, r2} = WaitingRoom.enqueue(r1, "luis")
    assert {:already_queued, ^r2} = WaitingRoom.enqueue(r2, "ana")

    assert WaitingRoom.position(r2, "ana") == {:ok, 1}
    assert WaitingRoom.position(r2, "luis") == {:ok, 2}
    assert WaitingRoom.position(r2, "sol") == :not_found

    assert {:ok, "ana", r3} = WaitingRoom.pop_next(r2)
    assert WaitingRoom.position(r3, "ana") == :not_found
    assert WaitingRoom.position(r3, "luis") == {:ok, 1}

    # Una vez que ana salió de la fila, puede volver a anotarse al final
    assert {:ok, r4} = WaitingRoom.enqueue(r3, "ana")
    assert WaitingRoom.position(r4, "ana") == {:ok, 2}
  end
end
