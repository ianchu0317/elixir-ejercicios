---
title: "Evitar el cuello de botella: delegar trabajo pesado a workers"
type: implement
order: 8
main_file: lib/job_dispatcher.ex
---
## Enunciado

Basado en `BottleneckDemo`, `DelegationDemo` y `RegisterAndMonitorManyDemo` de las demos de cátedra.

Si un servidor ejecuta tareas lentas (como cobrar un pago externo) **dentro de su propio `loop`**, ningún otro cliente puede consultar siquiera las estadísticas hasta que termine la tarea lenta.

Implementá `JobDispatcher`:
- `start/0`: inicia el proceso coordinador con estado `%{in_flight: 0, completed: 0, failed: 0}` y devuelve su `pid`.
- `submit_async(server, job_id, fun)` (donde `fun` es `fn -> resultado end`): envía el trabajo al coordinador con `caller = self()` y retorna `:accepted` **sin esperar a que termine `fun`**.
  - El coordinador incrementa `in_flight`, lanza un **worker monitoreado** (`spawn_monitor`) que ejecuta `fun.()` y, al terminar con éxito, avisa al coordinador para que este envíe `{:job_ok, job_id, result}` al `caller`, decremente `in_flight` e incremente `completed`.
  - Si `fun.()` lanza excepción o hace `exit` anormal, el coordinador detecta el `{:DOWN, mref, :process, _pid, reason}` correspondiente, envía `{:job_error, job_id, reason}` al `caller`, decrementa `in_flight` e incrementa `failed`.
- `stats(server)`: consulta sincrónica rápida (con `make_ref`) que devuelve el map `%{in_flight: n, completed: c, failed: f}`. Debe responder de inmediato aunque haya varios jobs lentos ejecutándose al mismo tiempo.

## Pista 1

Guardá en el estado del coordinador un map `jobs: %{mref => %{job_id: job_id, caller: caller}}`. `in_flight` es simplemente `map_size(state.jobs)`.

## Pista 2

Cuando el worker termina bien y manda `{:worker_ok, worker_pid, value}` (o `{:worker_ok, job_id, value}`), tené cuidado de no contar el job dos veces cuando enseguida llegue su `:DOWN` con razón `:normal`: podés hacer `Map.pop(state.jobs, mref)` en el `:DOWN` (si la razón es `:normal`, ya fue contado; o incluso mejor: que el worker mande `{:worker_ok, self(), value}`, guardes el resultado o entregues ahí y saques el job del map para que el `:DOWN` posterior vea `nil` y no haga nada).

## Pista 3

Truco limpio sin carrera entre `{:worker_ok, ...}` y `{:DOWN, ...}`: el worker puede terminar haciendo `exit({:job_result, fun.()})` — ¡así hay **un único evento** `:DOWN` por worker! Si `reason` es `{:job_result, val}`, fue éxito; cualquier otra `reason` fue fallo real.
