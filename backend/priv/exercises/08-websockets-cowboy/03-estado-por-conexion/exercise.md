---
title: "Bindings de ruta en init/2 y estado por conexión"
type: complete
order: 3
main_file: lib/session_ws.ex
---
## Enunciado

Durante el handshake HTTP (`init(req, opts)`), `req` todavía está disponible para extraer parámetros de la URL antes de pasar a modo WebSocket.

Completá `SessionWs.Handler` (montado en `"/ws/users/:username"`):
1. En `init(req, _opts)`: leé el binding `:username` con `:cowboy_req.binding(:username, req)` e inicializá el estado `%{username: username, notes: []}` devolviendo `{:cowboy_websocket, req, state}`.
2. En `websocket_init(state)`: enviá inmediatamente un saludo inicial `"hello:#{state.username}"`.
3. En `websocket_handle/2`:
   - `{:text, "add:" <> note}` → guarda `note` al final de `state.notes` y responde `"saved:#{length(next_notes)}"`.
   - `{:text, "list"}` → responde `Enum.join(state.notes, ",")`.

## Pista 1

`username = :cowboy_req.binding(:username, req)` devuelve el segmento dinámico de la ruta como string (binario).

## Pista 2

En `websocket_init(state)` devolvé `{[{:text, "hello:#{state.username}"}], state}`.
