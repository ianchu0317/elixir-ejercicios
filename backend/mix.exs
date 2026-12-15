defmodule Dojo.MixProject do
  use Mix.Project

  def project do
    [
      app: :dojo,
      version: "0.1.0",
      elixir: "~> 1.17",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      aliases: [test: "test --no-start"]
    ]
  end

  def application do
    [extra_applications: [:logger, :crypto], mod: {Dojo.Application, []}]
  end

  defp deps do
    [
      {:plug_cowboy, "~> 2.7"},
      {:jason, "~> 1.4"},
      {:exqlite, "~> 0.27"},
      {:yaml_elixir, "~> 2.11"}
    ]
  end
end
