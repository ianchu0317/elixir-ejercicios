defmodule BasicTypesDemo do
  def run do
    result = {:ok, 250, :ars}
    nums = [10, 20, 30]
    user = %{name: "Mora", role: :student}

    IO.inspect(elem(result, 1))
    IO.inspect(tl(nums))
    IO.inspect([0 | nums])
    IO.inspect(user.name)
    IO.inspect(user[:email])
  end
end
