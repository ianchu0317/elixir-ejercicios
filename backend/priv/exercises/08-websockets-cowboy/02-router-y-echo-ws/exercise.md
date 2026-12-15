---
title: "Router de Cowboy, start_clear y handler WebSocket básico"
type: complete
order: 2
main_file: lib/ping_ws_server.ex
---
## Enunciado

Completá `PingWsServer` y su `PingWsServer.Handler`:

1. `start(listener_ref, port)`:
   - Asegura `:cowboy` iniciado (`Application.ensure_all_started(:cowboy)`).
   - Compila la tabla de rutas con `:cowboy_router.compile/1` montando `"/ws"` hacia `PingWsServer.Handler` (para cualquier host `:_`).
   - Levanta el listener HTTP/WS en `port` con `:cowboy.start_clear(listener_ref, [{:port, port}], %{env: %{dispatch: dispatch}})`.
2. En `PingWsServer.Handler` (`@behaviour :cowboy_websocket`):
   - `init(req, opts)` hace upgrade devolviendo `{:cowboy_websocket, req, opts}`.
   - `websocket_handle({:text, "ping"}, state)` responde con el frame de texto `"pong"`.
   - `websocket_handle({:text, "echo:" <> rest}, state)` responde con `String.upcase(rest)`.
   - Cualquier otro frame de texto se ignora sin cerrar la conexión (`{:ok, state}`).

## Pista 1

`dispatch = :cowboy_router.compile([{:_, [{"/ws", PingWsServer.Handler, %{}}]}])`.

## Pista 2

En Cowboy 2 podés responder un frame de texto devolviendo `{[{:text, "pong"}], state}` (o `{:reply, {:text, "pong"}, state}`).
