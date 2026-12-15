defmodule Dojo.ProgressApiTest do
  use ExUnit.Case
  import Plug.Test
  import Plug.Conn

  alias Dojo.Router

  setup do
    tmp = Path.join(System.tmp_dir!(), "dojo-test-#{System.unique_integer([:positive])}")
    File.mkdir_p!(tmp)
    db_path = Path.join(tmp, "test.sqlite3")

    start_supervised!({Task.Supervisor, name: Dojo.RunnerTasks})
    start_supervised!({Dojo.Runner.Pool, max: 2})
    start_supervised!(Dojo.Catalog)
    start_supervised!({Dojo.Store, path: db_path})

    on_exit(fn -> File.rm_rf(tmp) end)
    :ok
  end

  defp call_json(method, path, body \\ nil) do
    conn =
      if body do
        conn(method, path, Jason.encode!(body))
        |> put_req_header("content-type", "application/json")
      else
        conn(method, path)
      end
      |> Router.call(Router.init([]))

    {conn.status, Jason.decode!(conn.resp_body)}
  end

  test "flujo completo: autoguardado, pistas, bloqueo de solución, corrida y export/import" do
    {200, summary} = call_json(:get, "/api/modules")
    assert summary["total"] >= 2
    assert summary["solved"] == 0

    ex_path = "/api/exercises/01-fundamentos/01-mesa-de-ordenes"
    {200, ex} = call_json(:get, ex_path)
    assert ex["solution"] == nil
    assert ex["progress"]["status"] == "pending"

    # Solución bloqueada sin confirmar y con <3 fallos
    {403, _} = call_json(:post, "#{ex_path}/solution", %{})

    # Pedir pista 1
    {200, h1} = call_json(:post, "#{ex_path}/hints/next", %{})
    assert length(h1["hints"]) == 1
    assert h1["progress"]["hints_used"] == 1

    # 3 intentos fallidos desbloquean la solución sin confirmación extra
    for _ <- 1..3 do
      {200, r} = call_json(:post, "#{ex_path}/run", %{"files" => %{}})
      assert r["result"]["status"] == "failed"
    end

    {200, sol_resp} = call_json(:post, "#{ex_path}/solution", %{})
    assert [%{"path" => "lib/order_desk.ex", "content" => sol_code}] = sol_resp["solution"]
    assert sol_resp["progress"]["solution_viewed_at"] != nil

    # Correr con la solución pasa y marca solved
    {200, ok_run} = call_json(:post, "#{ex_path}/run", %{"files" => %{"lib/order_desk.ex" => sol_code}})
    assert ok_run["result"]["status"] == "passed"
    assert ok_run["progress"]["status"] == "solved"
    assert length(ok_run["attempts"]) == 4

    # Exportar, resetear e importar restaura todo
    {200, exported} = call_json(:get, "/api/progress/export")
    {200, _} = call_json(:post, "/api/progress/reset", %{"confirm" => true})
    {200, after_reset} = call_json(:get, "/api/modules")
    assert after_reset["solved"] == 0

    {200, _} = call_json(:post, "/api/progress/import", exported)
    {200, after_import} = call_json(:get, "/api/modules")
    assert after_import["solved"] == 1
  end
end
