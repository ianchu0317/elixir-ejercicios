defmodule WaitingRoom do
  defstruct q: :queue.new(), members: MapSet.new()

  def new, do: %__MODULE__{}

  def enqueue(%__MODULE__{q: q, members: members} = room, user) do
    if MapSet.member?(members, user) do
      {:already_queued, room}
    else
      {:ok, %{room | q: :queue.in(user, q), members: MapSet.put(members, user)}}
    end
  end

  def position(%__MODULE__{q: q, members: members}, user) do
    if MapSet.member?(members, user) do
      idx = q |> :queue.to_list() |> Enum.find_index(&(&1 == user))
      {:ok, idx + 1}
    else
      :not_found
    end
  end

  def pop_next(%__MODULE__{q: q, members: members} = room) do
    case :queue.out(q) do
      {:empty, _} ->
        {:empty, room}

      {{:value, user}, next_q} ->
        {:ok, user, %{room | q: next_q, members: MapSet.delete(members, user)}}
    end
  end
end
