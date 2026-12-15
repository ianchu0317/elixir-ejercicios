defmodule DojoRunner.IOCollector do
  @moduledoc """
  Servidor de IO que reemplaza al group leader mientras corren los tests.

  Como los tests corren de a uno (`max_cases: 1`), atribuye cada `IO.puts` /
  `IO.inspect` al test que está corriendo en ese momento. Lo que se imprime
  fuera de un test va a la clave `:general`.
  """

  @max_bytes 16_000

  def start do
    spawn(fn -> loop(%{current: :general, buffers: %{}}) end)
  end

  def set_current(pid, key), do: call(pid, {:set_current, key})
  def take(pid, key), do: call(pid, {:take, key})

  defp call(pid, msg) do
    ref = make_ref()
    send(pid, {:dojo, self(), ref, msg})

    receive do
      {^ref, reply} -> reply
    after
      5_000 -> ""
    end
  end

  defp loop(state) do
    receive do
      {:io_request, from, reply_as, request} ->
        {reply, state} = io_request(request, state)
        send(from, {:io_reply, reply_as, reply})
        loop(state)

      {:dojo, from, ref, {:set_current, key}} ->
        send(from, {ref, :ok})
        loop(%{state | current: key})

      {:dojo, from, ref, {:take, key}} ->
        {data, buffers} = Map.pop(state.buffers, key, [])
        send(from, {ref, data |> Enum.reverse() |> IO.iodata_to_binary()})
        current = if state.current == key, do: :general, else: state.current
        loop(%{state | buffers: buffers, current: current})

      _other ->
        loop(state)
    end
  end

  defp io_request({:put_chars, _enc, chars}, state), do: {:ok, append(state, chars)}
  defp io_request({:put_chars, chars}, state), do: {:ok, append(state, chars)}

  defp io_request({:put_chars, _enc, m, f, a}, state) do
    {:ok, append(state, apply(m, f, a))}
  rescue
    _ -> {{:error, :put_chars}, state}
  end

  defp io_request({:requests, reqs}, state) do
    Enum.reduce(reqs, {:ok, state}, fn req, {_, st} -> io_request(req, st) end)
  end

  defp io_request({:get_line, _, _}, state), do: {:eof, state}
  defp io_request({:get_line, _}, state), do: {:eof, state}
  defp io_request({:get_chars, _, _, _}, state), do: {:eof, state}
  defp io_request({:get_chars, _, _}, state), do: {:eof, state}
  defp io_request({:get_until, _, _, _, _, _}, state), do: {:eof, state}
  defp io_request({:get_until, _, _, _, _}, state), do: {:eof, state}
  defp io_request(:getopts, state), do: {[binary: true, encoding: :unicode], state}
  defp io_request({:setopts, _}, state), do: {:ok, state}
  defp io_request({:get_geometry, _}, state), do: {{:error, :enotsup}, state}
  defp io_request(_, state), do: {{:error, :request}, state}

  defp append(state, chars) do
    bin = IO.chardata_to_string(chars)
    key = state.current
    buf = Map.get(state.buffers, key, [])
    size = IO.iodata_length(buf)

    buf =
      cond do
        size >= @max_bytes -> buf
        size + byte_size(bin) > @max_bytes -> ["\n… (salida recortada)\n", binary_part(bin, 0, @max_bytes - size) | buf]
        true -> [bin | buf]
      end

    %{state | buffers: Map.put(state.buffers, key, buf)}
  rescue
    _ -> state
  end
end
