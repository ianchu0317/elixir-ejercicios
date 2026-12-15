defmodule Dojo.Catalog.CourseModule do
  @moduledoc "Un módulo del curso (una página de la app)."
  defstruct [:id, :title, :summary, readings: [], theory: "", questions: [], exercises: []]
end

defmodule Dojo.Catalog.Exercise do
  @moduledoc "Un ejercicio cargado desde disco."
  defstruct [
    :id,
    :module_id,
    :slug,
    :dir,
    :title,
    :type,
    :order,
    :statement,
    :timeout_ms,
    :memory_mb,
    :main_file,
    show_tests: false,
    hints: [],
    readonly: [],
    stages: [],
    bugs: [],
    starter: %{},
    tests: %{},
    solution: %{},
    problems: []
  ]

  @doc "Archivos que el alumno puede ver (starter), en orden: editables primero."
  def visible_files(%__MODULE__{} = ex) do
    ex.starter
    |> Enum.map(fn {path, content} -> %{path: path, content: content, readonly: path in ex.readonly} end)
    |> Enum.sort_by(&{&1.path != ex.main_file, &1.readonly, &1.path})
  end

  def editable_paths(%__MODULE__{} = ex), do: Map.keys(ex.starter) -- ex.readonly

  @doc "Solución que se muestra al alumno: solo los archivos que existen en el starter."
  def reference_solution(%__MODULE__{} = ex) do
    ex.solution
    |> Map.take(Map.keys(ex.starter))
    |> Enum.map(fn {path, content} -> %{path: path, content: content} end)
    |> Enum.sort_by(& &1.path)
  end
end
