---
title: "Ciclo de vida de :cowboy_websocket y aislamiento entre conexiones"
type: predict
order: 1
main_file: prediccion.txt
readonly:
  - lib/ws_lifecycle_demo.ex
---
## Enunciado

Leé `lib/ws_lifecycle_demo.ex` y escribí en `prediccion.txt` las **4 líneas** que imprime `WsLifecycleDemo.run/0`.

Observá que se abren **dos clientes WebSocket distintos** (`c1` y `c2`) contra el mismo servidor: `c1` envía `"inc"` dos veces y `c2` envía `"inc"` una vez. ¿Comparten el contador `hits` o cada conexión tiene su propio proceso y estado?

## Pista 1

Cada conexión WebSocket en Cowboy corre en su propio proceso con su propio `state` inicializado en `0`, y al entrar a `websocket_init/1` envía `"ready:0"`.

## Pista 2

`c1` recibe `"ready:0"`, luego `"hits:1"`, luego `"hits:2"`. `c2` tiene su propio estado independiente: tras descartar su `"ready:0"`, su primer `"inc"` devuelve `"hits:1"`. Además `pid1 != pid2` es `true` (pero fijate qué 4 `IO.inspect` imprime `run/0`).
