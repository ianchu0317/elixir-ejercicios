---
title: "Anatomía de GenServer: proceso cliente vs callbacks y orden de buzón"
type: predict
order: 1
main_file: prediccion.txt
readonly:
  - lib/genserver_flow_demo.ex
---
## Enunciado

Leé `lib/genserver_flow_demo.ex` y escribí en `prediccion.txt` las **3 líneas** que imprime `GenServerFlowDemo.run/0`.

Fijate dónde se ejecuta `whoami_client/1` (¿en el proceso que llama o en el `GenServer`?) frente a `handle_call(:same_as_server?, {caller_pid, _tag}, state)`, y qué pasa en el buzón cuando el **mismo proceso** envía dos `cast` seguidos de un `call`.

## Pista 1

`whoami_client/1` es solo una función común llamada por `run/0`, así que su `self()` es el mismo PID del test (`client == self()` da `true`). En cambio, dentro de `handle_call`, `self()` es el PID del `GenServer` (distinto de `caller_pid`).

## Pista 2

La BEAM garantiza orden FIFO entre mensajes enviados de un proceso A a un proceso B: los dos `cast` entran al buzón del `GenServer` antes que el `call(:history)`, por lo que cuando `:history` se atiende ambos `cast` ya se aplicaron.
