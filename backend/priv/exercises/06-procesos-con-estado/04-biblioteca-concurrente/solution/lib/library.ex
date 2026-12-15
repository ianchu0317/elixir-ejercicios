defmodule Library do
  defstruct books: %{}, loans: MapSet.new()

  def new(books_map) when is_map(books_map) do
    %__MODULE__{books: books_map, loans: MapSet.new()}
  end

  def available(%__MODULE__{books: books}, isbn) do
    Map.get(books, isbn, 0)
  end

  def reserve(%__MODULE__{books: books, loans: loans} = lib, isbn, user) do
    cond do
      not Map.has_key?(books, isbn) ->
        {:error, :unknown_book}

      MapSet.member?(loans, {user, isbn}) ->
        {:error, :already_borrowed}

      books[isbn] <= 0 ->
        {:error, :no_copies}

      true ->
        next_books = Map.update!(books, isbn, &(&1 - 1))
        {:ok, %{lib | books: next_books, loans: MapSet.put(loans, {user, isbn})}}
    end
  end

  def return_book(%__MODULE__{books: books, loans: loans} = lib, isbn, user) do
    if MapSet.member?(loans, {user, isbn}) do
      next_books = Map.update!(books, isbn, &(&1 + 1))
      {:ok, %{lib | books: next_books, loans: MapSet.delete(loans, {user, isbn})}}
    else
      {:error, :not_borrowed}
    end
  end
end
