defmodule RoomCluster do
  use Supervisor

  def start_link(opts) do
    Supervisor.start_link(__MODULE__, opts)
  end

  @impl true
  def init(_opts) do
    Supervisor.init([], strategy: :one_for_all)
  end

  def ensure_room(_sup_name, _reg_name, _room_id, _capacity) do
    :todo
  end

  def join(_reg_name, _room_id, _user) do
    :todo
  end

  def occupants(_reg_name, _room_id) do
    :todo
  end
end
