defmodule Product do
  @enforce_keys [:id, :name, :price, :stock]
  defstruct [:id, :name, :price, :stock]
end

defmodule Cart do
  @enforce_keys [:user]
  defstruct [:user, items: %{}]
end
