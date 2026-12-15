defmodule CrowdSimulator do
  def simulate(n_clients, action_fun) when n_clients >= 0 and is_function(action_fun, 1) do
    _ = {n_clients, action_fun}
    :todo
  end
end
