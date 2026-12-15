defmodule VenueRoster do
  defmodule Section do
    defstruct [:name, :free]
  end

  defstruct sections: %{}

  def occupy(%__MODULE__{} = venue, section_name, qty) do
    updated_sections =
      Map.update!(venue.sections, section_name, fn %Section{} = sec ->
        %{sec | free: sec.free - qty}
      end)

    %{venue | sections: updated_sections}
  end
end
