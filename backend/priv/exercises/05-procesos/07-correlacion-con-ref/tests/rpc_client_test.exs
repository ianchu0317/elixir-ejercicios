defmodule RpcClientTest do
  use ExUnit.Case

  test "una respuesta tardía tras un timeout no contamina la siguiente consulta" do
    server = RpcClient.start_server(%{slow: "VALOR_VIEJO", fast: "VALOR_ACTUAL"}, %{slow: 90})

    # La primera consulta vence a los 30 ms, pero el servidor responderá ~60 ms después
    assert RpcClient.query(server, :slow, 30) == {:error, :timeout}
    Process.sleep(80)

    # Ahora el buzón ya recibió la respuesta tardía de :slow; :fast debe devolver su propio valor
    assert RpcClient.query(server, :fast, 300) == {:ok, "VALOR_ACTUAL"}
  end
end
