defmodule WalletSupervisor do
  use Supervisor

  def start_link({name_a, name_b}) do
    Supervisor.start_link(__MODULE__, {name_a, name_b})
  end

  @impl true
  def init({_name_a, _name_b}) do
    # Completar con los dos child_spec de WalletWorker
    Supervisor.init([], strategy: :one_for_one)
  end
end
