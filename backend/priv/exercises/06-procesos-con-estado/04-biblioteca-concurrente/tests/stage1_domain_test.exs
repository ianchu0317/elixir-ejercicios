defmodule LibraryStage1Test do
  use ExUnit.Case

  test "reglas puras de reserva, duplicados y devolución" do
    lib = Library.new(%{"otp-101" => 1})
    assert Library.available(lib, "otp-101") == 1

    assert {:ok, lib} = Library.reserve(lib, "otp-101", "ana")
    assert Library.available(lib, "otp-101") == 0
    assert Library.reserve(lib, "otp-101", "ana") == {:error, :already_borrowed}
    assert Library.reserve(lib, "otp-101", "luis") == {:error, :no_copies}
    assert Library.reserve(lib, "fantasma", "ana") == {:error, :unknown_book}

    assert Library.return_book(lib, "otp-101", "luis") == {:error, :not_borrowed}
    assert {:ok, lib} = Library.return_book(lib, "otp-101", "ana")
    assert Library.available(lib, "otp-101") == 1
  end
end
