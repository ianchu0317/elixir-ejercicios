defmodule StructDemo do
  defmodule Member do
    defstruct [:name, role: :guest]
  end

  def badge(%Member{name: name, role: role}), do: "#{name}:#{role}"
  def badge(%{}), do: "not_a_member"

  def run do
    m = %Member{name: "Ana"}
    promoted = %{m | role: :vip}

    IO.inspect(m.role)
    IO.inspect(badge(promoted))
    IO.inspect(badge(%{name: "Beto", role: :vip}))
  end
end
