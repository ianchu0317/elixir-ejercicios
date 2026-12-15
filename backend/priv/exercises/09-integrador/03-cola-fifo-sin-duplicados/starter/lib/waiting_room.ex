defmodule WaitingRoom do
  defstruct q: :queue.new(), members: MapSet.new()

  def new, do: %__MODULE__{}

  def enqueue(%__MODULE__{} = room, user) do
    _ = {room, user}
    :todo
  end

  def position(%__MODULE__{} = room, user) do
    _ = {room, user}
    :todo
  end

  def pop_next(%__MODULE__{} = room) do
    _ = room
    :todo
  end
end
