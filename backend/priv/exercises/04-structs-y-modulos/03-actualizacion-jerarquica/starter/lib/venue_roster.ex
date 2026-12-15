defmodule VenueRoster do
  defmodule Section do
    defstruct [:name, :free]
  end

  defstruct sections: %{}

  def occupy(%__MODULE__{} = venue, section_name, qty) do
    current = venue[:sections][section_name][:free]
    put_in(venue[:sections][section_name][:free], current - qty)
  end
end
