defmodule WalletSupervisor do
  use Supervisor

  def start_link({name_a, name_b}) do
    Supervisor.start_link(__MODULE__, {name_a, name_b})
  end

  @impl true
  def init({name_a, name_b}) do
    children = [
      Supervisor.child_spec({WalletWorker, [name: name_a, initial: 100]}, id: name_a),
      Supervisor.child_spec({WalletWorker, [name: name_b, initial: 100]}, id: name_b)
    ]

    Supervisor.init(children, strategy: :one_for_one)
  end
end
