defmodule SlugBuilder do
  def normalize_tags(raw) do
    ","
    |> String.split(raw)
    |> Enum.reject(&(&1 == ""))
    |> Enum.map(&String.trim/1)
    |> Enum.map(&String.downcase/1)
    |> Enum.uniq()
    |> Enum.join("/")
  end
end
