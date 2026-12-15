defmodule SelectiveMailboxDemoTest do
  use ExUnit.Case

  test "predice cómo funciona el receive selectivo sobre el buzón" do
    DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
      SelectiveMailboxDemo.run()
    end)
  end
end
