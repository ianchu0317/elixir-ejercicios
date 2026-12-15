defmodule JobDispatcherTest do
  use ExUnit.Case

  test "corre trabajos lentos en paralelo sin bloquear stats/1" do
    srv = JobDispatcher.start()

    started = System.monotonic_time(:millisecond)

    for id <- 1..5 do
      assert JobDispatcher.submit_async(srv, id, fn ->
               Process.sleep(140)
               id * 10
             end) == :accepted
    end

    # stats/1 debe contestar de inmediato aunque haya 5 jobs durmiendo 140 ms
    st = JobDispatcher.stats(srv)
    elapsed_stats = System.monotonic_time(:millisecond) - started
    assert elapsed_stats < 70
    assert st.in_flight == 5

    for id <- 1..5 do
      expected = id * 10
      assert_receive {:job_ok, ^id, ^expected}, 500
    end

    total_elapsed = System.monotonic_time(:millisecond) - started
    # Si se hubieran ejecutado en serie tardarían >= 700 ms; en paralelo tardan ~150 ms
    assert total_elapsed < 450
    assert JobDispatcher.stats(srv) == %{in_flight: 0, completed: 5, failed: 0}
  end

  test "si un worker crashea notifica {:job_error, id, reason} y el coordinador sigue sano" do
    srv = JobDispatcher.start()

    assert JobDispatcher.submit_async(srv, :bad, fn -> raise "fallo pago" end) == :accepted
    assert JobDispatcher.submit_async(srv, :good, fn -> :paid end) == :accepted

    assert_receive {:job_error, :bad, {%RuntimeError{message: "fallo pago"}, _}}, 300
    assert_receive {:job_ok, :good, :paid}, 300

    assert JobDispatcher.stats(srv) == %{in_flight: 0, completed: 1, failed: 1}
  end
end
