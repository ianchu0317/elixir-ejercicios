defmodule LastTicketBoxTest do
  use ExUnit.Case

  test "bajo Task.async_stream solo un comprador gana la última unidad" do
    {:ok, srv} = LastTicketBox.start_link(1)

    results =
      1..50
      |> Task.async_stream(fn i -> LastTicketBox.buy(srv, "u_#{i}", 1) end, max_concurrency: 50)
      |> Enum.map(fn {:ok, res} -> res end)

    assert Enum.count(results, &(&1 == {:ok, 0})) == 1
    assert Enum.count(results, &(&1 == {:error, :sold_out})) == 49

    snap = LastTicketBox.snapshot(srv)
    assert snap.available == 0
    assert map_size(snap.buyers) == 1
  end

  test "impide que el mismo usuario compre dos veces" do
    {:ok, srv} = LastTicketBox.start_link(5)
    assert LastTicketBox.buy(srv, "ana", 2) == {:ok, 3}
    assert LastTicketBox.buy(srv, "ana", 1) == {:error, :duplicate_buyer}
    assert LastTicketBox.snapshot(srv).available == 3
  end
end
