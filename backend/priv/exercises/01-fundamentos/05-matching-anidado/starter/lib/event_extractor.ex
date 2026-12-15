defmodule EventExtractor do
  def primary_speaker(event) do
    # Desestructurá {:event, %{title: ..., speakers: [first | _]}}
    _ = event
    :todo
  end

  def matches_venue?(event, expected_venue) do
    # Usá ^expected_venue para verificar si el venue coincide
    _ = {event, expected_venue}
    false
  end
end
