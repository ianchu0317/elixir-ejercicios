defmodule Library do
  defstruct books: %{}, loans: MapSet.new()

  def new(books_map) when is_map(books_map) do
    %__MODULE__{books: books_map, loans: MapSet.new()}
  end

  def available(%__MODULE__{} = _lib, _isbn) do
    :todo
  end

  def reserve(%__MODULE__{} = _lib, _isbn, _user) do
    :todo
  end

  def return_book(%__MODULE__{} = _lib, _isbn, _user) do
    :todo
  end
end
