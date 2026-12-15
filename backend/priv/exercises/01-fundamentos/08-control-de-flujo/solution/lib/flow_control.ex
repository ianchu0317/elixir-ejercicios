defmodule FlowControl do
  def parse_http(response) do
    case response do
      {:ok, %{status: 200, body: body}} -> {:ok, body}
      {:ok, %{status: code}} when code >= 500 -> {:retry, code}
      {:ok, %{status: code}} -> {:client_error, code}
      {:error, reason} -> {:down, reason}
    end
  end

  def battery_label(pct) do
    cond do
      pct >= 80 -> :full
      pct >= 20 -> :normal
      pct > 0 -> :low
      true -> :empty
    end
  end

  def has_custom_note?(order) do
    if Map.get(order, :note) != nil, do: true, else: false
  end
end
