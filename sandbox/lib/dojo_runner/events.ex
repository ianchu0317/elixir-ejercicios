defmodule DojoRunner.Events do
  @moduledoc "Escribe eventos JSON (uno por línea) en un archivo, sin buffer."
  use GenServer

  def start_link(path), do: GenServer.start_link(__MODULE__, path, name: __MODULE__)

  def emit(map), do: GenServer.call(__MODULE__, {:emit, map}, :infinity)

  def close, do: GenServer.call(__MODULE__, :close, :infinity)

  @impl true
  def init(path) do
    {:ok, file} = :file.open(String.to_charlist(path), [:append, :raw, :binary])
    {:ok, file}
  end

  @impl true
  def handle_call({:emit, map}, _from, file) do
    line = Jason.encode_to_iodata!(sanitize(map), escape: :unicode_safe)
    :ok = :file.write(file, [line, ?\n])
    {:reply, :ok, file}
  end

  def handle_call(:close, _from, nil), do: {:reply, :ok, nil}

  def handle_call(:close, _from, file) do
    :file.close(file)
    {:reply, :ok, nil}
  end

  # Garantiza UTF-8 válido y tipos serializables.
  defp sanitize(map) when is_map(map) and not is_struct(map),
    do: Map.new(map, fn {k, v} -> {k, sanitize(v)} end)

  defp sanitize(list) when is_list(list), do: Enum.map(list, &sanitize/1)
  defp sanitize(bin) when is_binary(bin), do: String.replace_invalid(bin, "?")
  defp sanitize(v) when is_number(v) or is_boolean(v) or is_nil(v), do: v
  defp sanitize(v) when is_atom(v), do: Atom.to_string(v)
  defp sanitize(v), do: inspect(v)
end
