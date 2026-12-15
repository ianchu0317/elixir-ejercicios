defmodule SafeRunner do
  def run_isolated(fun, timeout_ms \\ 1_000) when is_function(fun, 0) do
    _ = {fun, timeout_ms}
    :todo
  end
end
