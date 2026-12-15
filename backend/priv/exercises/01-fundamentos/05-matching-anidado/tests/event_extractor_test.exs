defmodule EventExtractorTest do
  use ExUnit.Case

  test "primary_speaker extrae título y primer orador ignorando claves extra" do
    ev = {:event, %{title: "OTP en vivo", speakers: ["Ana", "Luis"], capacity: 120}}
    assert EventExtractor.primary_speaker(ev) == {"OTP en vivo", "Ana"}
  end

  test "matches_venue? compara con el venue esperado" do
    ev = {:event, %{title: "OTP en vivo", venue: "Aula 300"}}
    assert EventExtractor.matches_venue?(ev, "Aula 300") == true
    assert EventExtractor.matches_venue?(ev, "Aula 101") == false
  end
end
