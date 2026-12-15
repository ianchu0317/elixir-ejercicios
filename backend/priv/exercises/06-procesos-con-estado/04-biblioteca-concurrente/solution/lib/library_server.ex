defmodule LibraryServer do
  def start(books_map) when is_map(books_map) do
    lib = Library.new(books_map)
    spawn(fn -> loop(lib) end)
  end

  def reserve(server, isbn, user), do: call(server, {:reserve, isbn, user})
  def return_book(server, isbn, user), do: call(server, {:return, isbn, user})
  def available(server, isbn), do: call(server, {:available, isbn})

  defp call(server, msg) do
    ref = make_ref()
    send(server, {msg, self(), ref})

    receive do
      {^ref, reply} -> reply
    after
      2_000 -> exit(:timeout)
    end
  end

  defp loop(lib) do
    receive do
      {{:reserve, isbn, user}, caller, ref} ->
        case Library.reserve(lib, isbn, user) do
          {:ok, next_lib} ->
            send(caller, {ref, :ok})
            loop(next_lib)

          {:error, _} = err ->
            send(caller, {ref, err})
            loop(lib)
        end

      {{:return, isbn, user}, caller, ref} ->
        case Library.return_book(lib, isbn, user) do
          {:ok, next_lib} ->
            send(caller, {ref, :ok})
            loop(next_lib)

          {:error, _} = err ->
            send(caller, {ref, err})
            loop(lib)
        end

      {{:available, isbn}, caller, ref} ->
        send(caller, {ref, Library.available(lib, isbn)})
        loop(lib)

      _other ->
        loop(lib)
    end
  end
end
