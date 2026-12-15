defmodule SafeRunnerTest do
  use ExUnit.Case

  test "devuelve {:ok, resultado} y no deja mensajes :DOWN sueltos en el buzón" do
    assert SafeRunner.run_isolated(fn -> Enum.sum(1..10) end) == {:ok, 55}
    refute_receive {:DOWN, _, _, _, _}, 30
  end

  test "captura crashes y exits anormales sin tumbar al proceso llamador" do
    assert {:crashed, {%RuntimeError{message: "boom"}, _stack}} =
             SafeRunner.run_isolated(fn -> raise "boom" end)

    assert {:crashed, :bad_input} =
             SafeRunner.run_isolated(fn -> exit(:bad_input) end)

    assert Process.alive?(self())
  end

  test "corta y mata al worker si supera el timeout" do
    assert SafeRunner.run_isolated(fn -> Process.sleep(5_000) end, 60) == {:error, :timeout}
    refute_receive {:DOWN, _, _, _, _}, 30
  end
end
