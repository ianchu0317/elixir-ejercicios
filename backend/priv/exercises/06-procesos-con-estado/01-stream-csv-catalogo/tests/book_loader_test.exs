defmodule BookLoaderTest do
  use ExUnit.Case

  test "descarta encabezado y arma el map de libros por ISBN" do
    path = Path.join(System.tmp_dir!(), "books_#{System.unique_integer([:positive])}.csv")

    File.write!(path, """
    isbn,title,copies
    978-1,Elixir in Action,4
    978-2,Designing Elixir Systems with OTP,2
    """)

    on_exit(fn -> File.rm(path) end)

    assert BookLoader.load_csv(path) == %{
             "978-1" => %{title: "Elixir in Action", copies: 4},
             "978-2" => %{title: "Designing Elixir Systems with OTP", copies: 2}
           }
  end
end
