defmodule BookLoader do
  def load_csv(path) do
    path
    |> File.stream!()
    # Completar con Stream.drop(1), Stream.map(...) y Map.new()
    |> Enum.to_list()
  end
end
