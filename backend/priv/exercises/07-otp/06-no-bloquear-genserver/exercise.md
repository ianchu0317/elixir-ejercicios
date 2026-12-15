---
title: "No bloquear el GenServer: Task + GenServer.reply"
type: find_bug
order: 6
main_file: lib/report_server.ex
---
## Enunciado

`ReportServer` tiene una consulta liviana `ping(srv)` y una operación pesada `generate(srv, slow_fun)` que también incrementa el contador `generated_count` del estado.

El problema: actualmente ejecuta `slow_fun.()` **adentro de `handle_call/3`**. Mientras corre un reporte de 200 ms, cualquier `ping(srv)` queda trabado en la cola y varios `generate` concurrentes se ejecutan en serie.

Corregilo delegando `slow_fun.()` a una `Task` (o proceso hijo) y devolviendo `{:noreply, state}` en `handle_call`, para contestarle al cliente con `GenServer.reply(from, {:ok, res})` recién cuando termine el trabajo (actualizando `generated_count` en el `GenServer`).

## Pista 1

En `handle_call({:generate, slow_fun}, from, count)` capturá `server = self()`, lanzá `Task.start(fn -> send(server, {:report_ready, from, slow_fun.()}) end)` y devolvé inmediatamente `{:noreply, count}`: así el `GenServer` queda libre para atender `:ping` u otros `:generate`.

## Pista 2

En `handle_info({:report_ready, from, result}, count)` llamá `GenServer.reply(from, {:ok, result})` y devolvé `{:noreply, count + 1}`.
