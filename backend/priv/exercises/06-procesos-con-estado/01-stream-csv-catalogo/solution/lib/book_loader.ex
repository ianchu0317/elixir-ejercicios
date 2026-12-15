defmodule BookLoader do
  def load_csv(path) do
    path
    |> File.stream!()
    |> Stream.drop(1)
    |> Stream.map(&String.trim/1)
    |> Stream.reject(&(&1 == ""))
    |> Stream.map(fn line ->
      [isbn, title, copies] = String.split(line, ",")
      {isbn, %{title: title, copies: String.to_integer(copies)}}
    end)
    |> Map.new()
  end
end
