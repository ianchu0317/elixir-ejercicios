defmodule EventExtractor do
  def primary_speaker({:event, %{title: title, speakers: [first | _]}}) do
    {title, first}
  end

  def matches_venue?(event, expected_venue) do
    match?({:event, %{venue: ^expected_venue}}, event)
  end
end
