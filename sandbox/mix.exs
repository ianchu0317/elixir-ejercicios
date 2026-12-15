defmodule DojoSandbox.MixProject do
  use Mix.Project

  # Proyecto "sandbox": se compila una sola vez al construir la imagen.
  # El código del alumno corre en una VM nueva que agrega estos ebin al code path
  # (cowboy, jason, gun y los helpers DojoRunner/DojoTest).
  def project do
    [
      app: :dojo_sandbox,
      version: "0.1.0",
      elixir: "~> 1.17",
      start_permanent: false,
      deps: deps()
    ]
  end

  def application do
    [extra_applications: [:logger, :ex_unit]]
  end

  defp deps do
    [
      {:jason, "~> 1.4"},
      {:cowboy, "~> 2.12"},
      {:gun, "~> 2.1"}
    ]
  end
end
