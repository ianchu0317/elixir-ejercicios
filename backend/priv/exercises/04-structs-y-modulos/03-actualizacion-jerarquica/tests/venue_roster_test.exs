defmodule VenueRosterTest do
  use ExUnit.Case
  alias VenueRoster.Section

  test "descuenta lugares en la sección indicada conservando las demás" do
    venue = %VenueRoster{
      sections: %{
        "platea" => %Section{name: "platea", free: 50},
        "campo" => %Section{name: "campo", free: 200}
      }
    }

    updated = VenueRoster.occupy(venue, "platea", 4)
    assert updated.sections["platea"].free == 46
    assert updated.sections["campo"].free == 200
  end
end
