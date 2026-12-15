defmodule Dojo.Catalog do
  @moduledoc """
  Catálogo de módulos y ejercicios, cargado de disco al iniciar.
  Se guarda en `:persistent_term` porque se lee mucho y casi nunca cambia.
  """
  use GenServer
  require Logger

  alias Dojo.Catalog.Parser

  @key {__MODULE__, :modules}

  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  def reload, do: GenServer.call(__MODULE__, :reload, 30_000)

  def modules, do: :persistent_term.get(@key, [])

  def get_module(id), do: Enum.find(modules(), &(&1.id == id))

  def exercises, do: Enum.flat_map(modules(), & &1.exercises)

  def get_exercise(id), do: Enum.find(exercises(), &(&1.id == id))

  @doc "Ejercicio anterior y siguiente (para navegar)."
  def neighbors(id) do
    ids = Enum.map(exercises(), & &1.id)

    case Enum.find_index(ids, &(&1 == id)) do
      nil -> {nil, nil}
      i -> {if(i > 0, do: Enum.at(ids, i - 1)), Enum.at(ids, i + 1)}
    end
  end

  @doc "Carga el catálogo sin proceso (para mix tasks)."
  def load!(dir \\ Dojo.Config.exercises_dir()) do
    mods = Parser.load_all(dir)
    :persistent_term.put(@key, mods)
    mods
  end

  @impl true
  def init(opts) do
    mods = load!(Keyword.get(opts, :dir, Dojo.Config.exercises_dir()))
    count = mods |> Enum.map(&length(&1.exercises)) |> Enum.sum()
    Logger.info("Catálogo cargado: #{length(mods)} módulos, #{count} ejercicios")

    for ex <- Enum.flat_map(mods, & &1.exercises), p <- ex.problems do
      Logger.warning("Ejercicio #{ex.id}: #{p}")
    end

    {:ok, opts}
  end

  @impl true
  def handle_call(:reload, _from, opts) do
    {:reply, load!(Keyword.get(opts, :dir, Dojo.Config.exercises_dir())), opts}
  end
end
