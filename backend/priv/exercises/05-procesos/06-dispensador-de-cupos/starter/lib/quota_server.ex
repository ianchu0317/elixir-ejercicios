defmodule QuotaServer do
  @moduledoc """
  Servidor de cupos implementado a mano con spawn, send y receive
  (sin GenServer ni Agent).
  """

  def start(initial) when is_integer(initial) and initial >= 0 do
    _ = initial
    raise "TODO: implementá start/1"
  end

  def claim(server, amount \\ 1) when is_integer(amount) and amount > 0 do
    _ = {server, amount}
    raise "TODO: implementá claim/2"
  end

  def release(server, amount \\ 1) when is_integer(amount) and amount > 0 do
    _ = {server, amount}
    raise "TODO: implementá release/2"
  end

  def available(server) do
    _ = server
    raise "TODO: implementá available/1"
  end
end
