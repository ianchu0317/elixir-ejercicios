---
title: "Push servidor -> cliente con websocket_info"
type: implement
order: 5
main_file: lib/push_alert_ws.ex
---
## Enunciado

La ventaja real de WebSockets sobre HTTP aparece cuando **otro proceso del backend** empuja mensajes al cliente sin que el cliente haya preguntado nada.

Implementá `PushAlertWs`:
- `start(ref, port, notify_pid)`: monta `PushAlertWs.Handler` en `"/ws"` pasándole `notify_pid` como estado inicial.
- Cuando un cliente completa el handshake y entra a `websocket_init(notify_pid)`:
  - le avisa a `notify_pid` enviándole `{:ws_connected, self()}` (el PID real del proceso WebSocket).
- Cuando cualquier proceso de Elixir ejecuta `PushAlertWs.push(ws_pid, alert_text)`:
  - envía un mensaje Erlang a `ws_pid` que `websocket_info/2` convierte en un frame JSON `{"type" => "alert", "payload" => alert_text}`.
- Cuando se llama `PushAlertWs.kick(ws_pid)`:
  - envía un mensaje a `ws_pid` para que `websocket_info/2` envíe un último frame JSON `{"type" => "bye"}` y cierre la conexión devolviendo `{[{:text, json}, :close], state}`.

## Pista 1

En `websocket_init(notify_pid)` hacé `send(notify_pid, {:ws_connected, self()})` y devolvé `{:ok, notify_pid}`.

## Pista 2

`push(ws_pid, text)` simplemente hace `send(ws_pid, {:push_alert, text})`, y `kick(ws_pid)` hace `send(ws_pid, :kick)`. En `websocket_info/2` atendés ambos mensajes.
