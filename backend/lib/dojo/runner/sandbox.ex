defmodule Dojo.Runner.Sandbox do
  @moduledoc """
  Ejecuta un trabajo en una VM de Elixir nueva, como proceso del SO separado.

  Garantías:
  - directorio temporal propio, borrado al terminar;
  - usuario sin privilegios (`setpriv`) si `DOJO_SANDBOX_USER` está definido;
  - timeout doble: `timeout -s KILL` (que mata a todo su grupo de procesos) y un
    timer en la plataforma que hace `kill -KILL -<pgid>` como respaldo;
  - límite de memoria: heap máximo por proceso Erlang dentro de la VM y un
    watchdog que mide el RSS de todo el grupo de procesos y lo mata si se pasa;
  - salida de stdout/stderr recortada para que no llene la memoria de la plataforma.
  """
  require Logger

  @max_output 64_000
  @watch_interval 100

  @type job :: %{
          files: %{String.t() => String.t()},
          compile: [String.t()],
          tests: [String.t()],
          timeout_ms: pos_integer(),
          memory_mb: pos_integer()
        }

  @spec run(job) :: map()
  def run(job) do
    dir = Path.join(Dojo.Config.runs_dir(), "run-" <> random_id())
    File.mkdir_p!(dir)

    try do
      prepare!(dir, job)
      execute(dir, job)
    after
      File.rm_rf(dir)
    end
  end

  # --- preparación -----------------------------------------------------------

  defp prepare!(dir, job) do
    for {path, content} <- job.files do
      target = safe_join!(dir, path)
      File.mkdir_p!(Path.dirname(target))
      File.write!(target, content)
    end

    words = div(job.memory_mb * 1024 * 1024, :erlang.system_info(:wordsize))

    File.write!(
      Path.join(dir, "job.json"),
      Jason.encode!(%{
        compile: job.compile,
        tests: job.tests,
        test_timeout_ms: job.timeout_ms,
        max_heap_words: words,
        events_file: "events.jsonl"
      })
    )

    if user = Dojo.Config.sandbox_user() do
      File.chmod!(dir, 0o700)
      {_, 0} = System.cmd("chown", ["-R", "#{user}:#{user}", dir])
    end
  end

  defp safe_join!(dir, path) do
    if Path.type(path) != :relative or ".." in Path.split(path) do
      raise ArgumentError, "ruta inválida: #{inspect(path)}"
    end

    Path.join(dir, path)
  end

  # --- ejecución -------------------------------------------------------------

  defp execute(dir, job) do
    os_timeout_ms = job.timeout_ms + 2_000
    secs = Float.ceil(os_timeout_ms / 1000) |> trunc() |> max(2)
    run_script = Path.join(Dojo.Config.sandbox_dir(), "runner/run.exs")

    inner = ["timeout", "-s", "KILL", "#{secs}s", Dojo.Config.elixir_executable(), run_script, "job.json"]

    {exe, args} =
      case Dojo.Config.sandbox_user() do
        nil ->
          {System.find_executable("timeout"), tl(inner)}

        user ->
          {System.find_executable("setpriv"),
           ["--reuid=#{user}", "--regid=#{user}", "--clear-groups", "--no-new-privs", "--" | inner]}
      end

    env = [
      {~c"HOME", String.to_charlist(dir)},
      {~c"DOJO_SANDBOX_DIR", String.to_charlist(Dojo.Config.sandbox_dir())},
      {~c"MIX_ENV", false},
      {~c"ERL_CRASH_DUMP_SECONDS", ~c"0"},
      {~c"ELIXIR_ERL_OPTIONS", ~c"+sbwt none +sbwtdcpu none +sbwtdio none"},
      {~c"LANG", ~c"C.UTF-8"}
    ]

    started = System.monotonic_time(:millisecond)

    port =
      Port.open({:spawn_executable, exe}, [
        :binary,
        :exit_status,
        :stderr_to_stdout,
        :use_stdio,
        args: args,
        cd: dir,
        env: env
      ])

    os_pid = Port.info(port, :os_pid) |> elem(1)
    hard_timer = Process.send_after(self(), {:hard_timeout, port}, os_timeout_ms + 2_000)
    send(self(), {:watch, port})

    state = %{port: port, os_pid: os_pid, output: [], size: 0, limit_bytes: job.memory_mb * 1024 * 1024, killed: nil}
    state = loop(state)

    Process.cancel_timer(hard_timer)
    flush_watch(port)
    kill_group(os_pid)
    elapsed = System.monotonic_time(:millisecond) - started

    timed_out =
      state.killed == :timeout or (state.exit_status in [124, 137] and elapsed >= job.timeout_ms and state.killed == nil)

    %{
      exit_status: state.exit_status,
      elapsed_ms: elapsed,
      timed_out: timed_out,
      memory_exceeded: state.killed == :memory,
      peak_rss: Map.get(state, :peak_rss, 0),
      output: state.output |> Enum.reverse() |> IO.iodata_to_binary() |> String.replace_invalid("?"),
      events: read_events(Path.join(dir, "events.jsonl"))
    }
  end

  defp loop(%{port: port} = state) do
    receive do
      {^port, {:data, data}} ->
        loop(collect_output(state, data))

      {^port, {:exit_status, status}} ->
        Map.put(state, :exit_status, status)

      {:watch, ^port} ->
        rss = group_rss(state.os_pid)
        state = Map.update(state, :peak_rss, rss, &max(&1, rss))

        if rss > state.limit_bytes and state.killed == nil do
          kill_group(state.os_pid)
          loop(%{state | killed: :memory})
        else
          Process.send_after(self(), {:watch, port}, @watch_interval)
          loop(state)
        end

      {:hard_timeout, ^port} ->
        kill_group(state.os_pid)
        loop(%{state | killed: state.killed || :timeout})
    end
  end

  defp collect_output(%{size: size} = state, _data) when size >= @max_output, do: state

  defp collect_output(state, data) do
    room = @max_output - state.size
    chunk = if byte_size(data) > room, do: binary_part(data, 0, room) <> "\n… (salida recortada)", else: data
    %{state | output: [chunk | state.output], size: state.size + byte_size(chunk)}
  end

  defp flush_watch(port) do
    receive do
      {:watch, ^port} -> flush_watch(port)
      {:hard_timeout, ^port} -> flush_watch(port)
    after
      0 -> :ok
    end
  end

  defp kill_group(os_pid) when is_integer(os_pid) do
    # `timeout` se pone como líder de su propio grupo; matamos todo el grupo.
    System.cmd("kill", ["-KILL", "--", "-#{os_pid}"], stderr_to_stdout: true)
    :ok
  end

  # Suma el RSS (en bytes) de todos los procesos del grupo `pgid` leyendo /proc.
  defp group_rss(pgid) do
    case File.ls("/proc") do
      {:ok, entries} ->
        page = 4096

        Enum.reduce(entries, 0, fn entry, acc ->
          with true <- numeric?(entry),
               {:ok, stat} <- File.read("/proc/#{entry}/stat"),
               [_, rest] <- String.split(stat, ") ", parts: 2),
               fields = String.split(rest, " "),
               ^pgid <- fields |> Enum.at(2) |> String.to_integer(),
               rss_pages <- fields |> Enum.at(21) |> String.to_integer() do
            acc + rss_pages * page
          else
            _ -> acc
          end
        end)

      _ ->
        0
    end
  end

  defp numeric?(<<c, _::binary>>) when c in ?0..?9, do: true
  defp numeric?(_), do: false

  defp read_events(path) do
    case File.read(path) do
      {:ok, content} ->
        content
        |> String.split("\n", trim: true)
        |> Enum.flat_map(fn line ->
          case Jason.decode(line) do
            {:ok, ev} -> [ev]
            _ -> []
          end
        end)

      _ ->
        []
    end
  end

  defp random_id, do: :crypto.strong_rand_bytes(8) |> Base.url_encode64(padding: false)
end
