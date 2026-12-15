---
title: "WebSocket Cowboy: comandos JSON y broadcast de stock en vivo"
type: implement
order: 10
main_file: lib/event_socket_hub.ex
---
## Enunciado

Última pieza: conectar un protocolo WebSocket JSON `{"type", "payload"}` con notificaciones *push* a todos los clientes mirando un evento.

Implementá `EventSocketHub`:
- `start_link(opts)`: recibe `[port: port, listener: ref, registry: reg_name]`.
  1. Asegura `:cowboy` iniciado.
  2. Inicia un `Registry` (`keys: :duplicate`, `name: reg_name`).
  3. Levanta Cowboy en `port` sirviendo `"/ws"` con `EventSocketHub.Handler`.
- Protocolo del cliente hacia el servidor en `websocket_handle({:text, raw}, state)`:
  - `{"type" => "subscribe", "payload" => %{"event_id" => event_id}}`:
    registra este proceso WebSocket en `reg_name` bajo la clave `event_id` y responde JSON `{"type" => "subscribed", "payload" => %{"event_id" => event_id}}`.
  - `{"type" => "ping", "payload" => payload}`:
    responde JSON `{"type" => "pong", "payload" => payload}`.
  - JSON inválido → responde `{"type" => "error", "payload" => %{"reason" => "bad_json"}}` sin cerrar el socket.
- `broadcast_stock(reg_name, event_id, available)`:
  - usa `Registry.dispatch/3` sobre `event_id` para enviar `{:stock_changed, event_id, available}` a cada proceso WebSocket suscripto.
  - En `websocket_info/2`, cada handler empuja al cliente el frame JSON:
    `{"type" => "stock_changed", "payload" => %{"event_id" => event_id, "available" => available}}`.

## Pista 1

Iniciá el `Registry` bajo un `Supervisor.start_link([{Registry, keys: :duplicate, name: reg_name}], strategy: :one_for_one)` y pasale `reg_name` como `opts` iniciales a `EventSocketHub.Handler`.

## Pista 2

En `websocket_handle`, parseá con `Jason.decode(raw)`. Al suscribir hacé `Registry.register(state.reg, event_id, nil)` y devolvé `{[{:text, Jason.encode!(%{type: "subscribed", payload: %{event_id: event_id}})}], state}`.
