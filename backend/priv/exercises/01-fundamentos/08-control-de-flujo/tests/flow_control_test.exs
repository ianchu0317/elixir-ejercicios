defmodule FlowControlTest do
  use ExUnit.Case

  test "parse_http clasifica respuestas exitosas, errores 4xx, 5xx y caídas" do
    assert FlowControl.parse_http({:ok, %{status: 200, body: "ok"}}) == {:ok, "ok"}
    assert FlowControl.parse_http({:ok, %{status: 503, body: ""}}) == {:retry, 503}
    assert FlowControl.parse_http({:ok, %{status: 404, body: ""}}) == {:client_error, 404}
    assert FlowControl.parse_http({:error, :econnrefused}) == {:down, :econnrefused}
  end

  test "battery_label evalúa rangos con cond" do
    assert FlowControl.battery_label(95) == :full
    assert FlowControl.battery_label(50) == :normal
    assert FlowControl.battery_label(5) == :low
    assert FlowControl.battery_label(0) == :empty
  end

  test "has_custom_note? distingue nil/ausente de valores truthy como string vacío o 0" do
    assert FlowControl.has_custom_note?(%{id: 1}) == false
    assert FlowControl.has_custom_note?(%{id: 1, note: nil}) == false
    assert FlowControl.has_custom_note?(%{id: 1, note: ""}) == true
    assert FlowControl.has_custom_note?(%{id: 1, note: 0}) == true
  end
end
