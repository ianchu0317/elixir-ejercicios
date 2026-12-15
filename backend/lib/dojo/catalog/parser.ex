defmodule Dojo.Catalog.Parser do
  @moduledoc """
  Lee la estructura de carpetas de `priv/exercises` y arma módulos y ejercicios.

      <NN-modulo>/module.md          frontmatter (title, readings) + teoría
      <NN-modulo>/questions.md       cada "## " es una pregunta; el cuerpo, la respuesta
      <NN-modulo>/<NN-slug>/exercise.md
                         starter/  tests/  solution/  bugs/<id>/
  """

  alias Dojo.Catalog.{Exercise, CourseModule}

  @types ~w(predict complete implement find_bug project write_tests)

  def load_all(root) do
    root
    |> list_dirs()
    |> Enum.filter(&File.exists?(Path.join(&1, "module.md")))
    |> Enum.map(&load_module/1)
  end

  def load_module(dir) do
    id = Path.basename(dir)
    {meta, body} = dir |> Path.join("module.md") |> File.read!() |> split_frontmatter()

    exercises =
      dir
      |> list_dirs()
      |> Enum.filter(&File.exists?(Path.join(&1, "exercise.md")))
      |> Enum.map(&load_exercise(&1, id))
      |> Enum.sort_by(&{&1.order, &1.slug})

    %CourseModule{
      id: id,
      title: meta["title"] || id,
      summary: meta["summary"],
      readings: List.wrap(meta["readings"]),
      theory: String.trim(body),
      questions: load_questions(dir, id),
      exercises: exercises
    }
  end

  def load_exercise(dir, module_id) do
    slug = Path.basename(dir)
    id = "#{module_id}/#{slug}"
    {meta, body} = dir |> Path.join("exercise.md") |> File.read!() |> split_frontmatter()
    {statement, hints} = split_hints(body)

    type = to_string(meta["type"] || "implement")

    %Exercise{
      id: id,
      module_id: module_id,
      slug: slug,
      dir: dir,
      title: meta["title"] || slug,
      type: type,
      order: parse_order(meta["order"], slug),
      statement: statement,
      hints: hints,
      timeout_ms: meta["timeout_ms"],
      memory_mb: meta["memory_mb"],
      show_tests: meta["show_tests"] == true,
      readonly: List.wrap(meta["readonly"]),
      main_file: meta["main_file"],
      stages: parse_stages(meta["stages"]),
      bugs: load_bugs(dir, meta["bugs"]),
      starter: read_tree(Path.join(dir, "starter")),
      tests: read_tree(Path.join(dir, "tests")),
      solution: read_tree(Path.join(dir, "solution")),
      problems: validate_meta(type, hints)
    }
  end

  # --- frontmatter -----------------------------------------------------------

  def split_frontmatter(text) do
    text = String.replace(text, "\r\n", "\n")

    case Regex.run(~r/\A---\n(.*?)\n---\n?(.*)\z/s, text) do
      [_, yaml, body] -> {parse_yaml(yaml), body}
      _ -> {%{}, text}
    end
  end

  defp parse_yaml(yaml) do
    case YamlElixir.read_from_string(yaml) do
      {:ok, map} when is_map(map) -> map
      _ -> %{}
    end
  end

  @doc "Separa el enunciado de las secciones `## Pista N`."
  def split_hints(body) do
    parts = Regex.split(~r/^## +Pista +\d+[^\n]*\n/m, body, include_captures: false)

    case parts do
      [statement | hints] -> {String.trim(statement), Enum.map(hints, &String.trim/1)}
      [] -> {"", []}
    end
  end

  # --- preguntas -------------------------------------------------------------

  defp load_questions(dir, module_id) do
    path = Path.join(dir, "questions.md")

    if File.exists?(path) do
      {_meta, body} = path |> File.read!() |> split_frontmatter()

      body
      |> String.split(~r/^## +/m, trim: true)
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))
      |> Enum.with_index(1)
      |> Enum.map(fn {chunk, i} ->
        [question | rest] = String.split(chunk, "\n", parts: 2)
        %{id: "#{module_id}/q#{i}", question: String.trim(question), answer: rest |> Enum.join() |> String.trim()}
      end)
    else
      []
    end
  end

  # --- archivos --------------------------------------------------------------

  @doc "Lee recursivamente un directorio y devuelve %{ruta_relativa => contenido}."
  def read_tree(dir) do
    if File.dir?(dir) do
      dir
      |> Path.join("**/*")
      |> Path.wildcard(match_dot: false)
      |> Enum.filter(&File.regular?/1)
      |> Map.new(fn path -> {Path.relative_to(path, dir), File.read!(path)} end)
    else
      %{}
    end
  end

  defp load_bugs(dir, meta_bugs) do
    titles =
      meta_bugs
      |> List.wrap()
      |> Map.new(fn
        %{"id" => id} = b -> {to_string(id), b["title"] || to_string(id)}
        other -> {to_string(other), to_string(other)}
      end)

    dir
    |> Path.join("bugs")
    |> list_dirs()
    |> Enum.map(fn bug_dir ->
      id = Path.basename(bug_dir)
      %{id: id, title: Map.get(titles, id, id), files: read_tree(bug_dir)}
    end)
  end

  defp parse_stages(nil), do: []

  defp parse_stages(stages) when is_list(stages) do
    Enum.map(stages, fn s ->
      %{id: to_string(s["id"]), title: s["title"] || to_string(s["id"]), tests: List.wrap(s["tests"])}
    end)
  end

  defp parse_order(n, _slug) when is_integer(n), do: n

  defp parse_order(s, _slug) when is_binary(s) do
    case Integer.parse(s) do
      {n, ""} -> n
      _ -> 999
    end
  end

  defp parse_order(_, slug) do
    case Integer.parse(slug) do
      {n, _} -> n
      :error -> 999
    end
  end

  defp validate_meta(type, hints) do
    []
    |> add_if(type not in @types, "tipo desconocido: #{type}")
    |> add_if(length(hints) not in [2, 3], "se esperaban 2 o 3 pistas (## Pista 1..2/3), hay #{length(hints)}")
  end

  defp add_if(list, true, msg), do: [msg | list]
  defp add_if(list, false, _), do: list

  defp list_dirs(dir) do
    case File.ls(dir) do
      {:ok, names} ->
        names
        |> Enum.sort()
        |> Enum.reject(&String.starts_with?(&1, "."))
        |> Enum.map(&Path.join(dir, &1))
        |> Enum.filter(&File.dir?/1)

      _ ->
        []
    end
  end
end
