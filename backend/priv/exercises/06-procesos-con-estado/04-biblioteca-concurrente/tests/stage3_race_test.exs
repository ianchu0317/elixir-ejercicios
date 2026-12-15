defmodule LibraryStage3Test do
  use ExUnit.Case

  test "100 clientes concurrentes por 10 copias producen 10 éxitos y 90 rechazos" do
    srv = LibraryServer.start(%{"concurrent-book" => 10})

    results =
      DojoTest.Concurrency.race(100, fn i ->
        LibraryServer.reserve(srv, "concurrent-book", "user_#{i}")
      end)

    oks = Enum.count(results, &(&1 == :ok))
    nos = Enum.count(results, &(&1 == {:error, :no_copies}))

    assert oks == 10
    assert nos == 90
    assert LibraryServer.available(srv, "concurrent-book") == 0
  end
end
