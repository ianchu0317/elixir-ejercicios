defmodule ReportServerTest do
  use ExUnit.Case

  test "responde ping sin demora mientras genera reportes lentos en paralelo" do
    {:ok, srv} = ReportServer.start_link()

    t0 = System.monotonic_time(:millisecond)

    tasks =
      for i <- 1..3 do
        Task.async(fn ->
          ReportServer.generate(srv, fn ->
            Process.sleep(150)
            "report-#{i}"
          end)
        end)
      end

    Process.sleep(20)
    t_ping = System.monotonic_time(:millisecond)
    assert ReportServer.ping(srv) == :pong
    assert System.monotonic_time(:millisecond) - t_ping < 60

    results = Task.await_many(tasks, 1_000)
    assert results == [{:ok, "report-1"}, {:ok, "report-2"}, {:ok, "report-3"}]
    assert System.monotonic_time(:millisecond) - t0 < 350
    assert ReportServer.generated_count(srv) == 3
  end
end
