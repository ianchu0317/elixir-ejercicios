defmodule LibraryStage2Test do
  use ExUnit.Case

  test "LibraryServer mantiene estado entre operaciones" do
    srv = LibraryServer.start(%{"elixir" => 2})
    assert LibraryServer.available(srv, "elixir") == 2

    assert LibraryServer.reserve(srv, "elixir", "u1") == :ok
    assert LibraryServer.reserve(srv, "elixir", "u1") == {:error, :already_borrowed}
    assert LibraryServer.available(srv, "elixir") == 1

    assert LibraryServer.return_book(srv, "elixir", "u1") == :ok
    assert LibraryServer.available(srv, "elixir") == 2
  end
end
