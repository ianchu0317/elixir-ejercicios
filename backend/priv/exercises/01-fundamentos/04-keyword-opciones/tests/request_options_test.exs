defmodule RequestOptionsTest do
  use ExUnit.Case

  test "timeout_ms usa el valor provisto o 5000 por defecto" do
    assert RequestOptions.timeout_ms(timeout: 1200) == 1200
    assert RequestOptions.timeout_ms(retries: 1) == 5000
    assert RequestOptions.timeout_ms([]) == 5000
  end

  test "with_defaults pisa solo las claves que pasa el usuario" do
    merged = RequestOptions.with_defaults(retries: 0, ssl: false)
    assert Keyword.get(merged, :timeout) == 5000
    assert Keyword.get(merged, :retries) == 0
    assert Keyword.get(merged, :ssl) == false
  end
end
