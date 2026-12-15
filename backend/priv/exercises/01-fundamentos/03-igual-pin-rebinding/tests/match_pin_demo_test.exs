defmodule MatchPinDemoTest do
  use ExUnit.Case

  test "predice match, rebinding y pin" do
    DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
      MatchPinDemo.run()
    end)
  end
end
