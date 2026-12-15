---
title: "Monitorear un worker efímero (Task casero con Process.monitor)"
type: complete
order: 4
main_file: lib/safe_runner.ex
---
## Enunciado

Combina `MonitorNormalDemo`, `MonitorCrashDemo` y `TaskLikeDemo` de las demos de cátedra.

Completá `SafeRunner.run_isolated(fun, timeout_ms \\ 1000)`:
1. Lanza un worker nuevo que ejecuta `fun.()` y envía `{:result, ref, valor}` al proceso padre.
2. Monitorea al worker de forma **atómica** (tip: `spawn_monitor/1` crea el proceso y su monitor en un solo paso, evitando carreras si el worker termina rapidísimo).
3. Espera el resultado o la caída del worker:
   - Si recibe `{:result, ^ref, value}`, limpia/consume el `:DOWN` del monitor (`Process.demonitor(mref, [:flush])`) y devuelve `{:ok, value}`.
   - Si el worker crashea o hace `exit/1` antes de producir resultado, recibe `{:DOWN, ^mref, :process, ^pid, reason}` y devuelve `{:crashed, reason}` **sin que muera el proceso padre**.
   - Si pasan `timeout_ms`, mata al worker con `Process.exit(pid, :kill)`, limpia el monitor con `Process.demonitor(mref, [:flush])` y devuelve `{:error, :timeout}`.

## Pista 1

`{pid, mref} = spawn_monitor(fn -> send(parent, {:result, req_ref, fun.()}) end)` evita la ventana entre `spawn` y `Process.monitor`.

## Pista 2

En el `receive` del padre manejá dos cláusulas (`{:result, ^req_ref, val}` y `{:DOWN, ^mref, :process, ^pid, reason}`) más `after timeout_ms -> ...`.
