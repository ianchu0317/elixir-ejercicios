defmodule CrowdSimulatorTest do
  use ExUnit.Case

  test "ejecuta clientes en paralelo y cuenta éxitos y errores exactos" do
    summary =
      CrowdSimulator.simulate(50, fn i ->
        Process.sleep(10)
        if i <= 12, do: :ok, else: {:error, :rejected}
      end)

    assert summary == %{ok: 12, errors: 38}
  end
end
