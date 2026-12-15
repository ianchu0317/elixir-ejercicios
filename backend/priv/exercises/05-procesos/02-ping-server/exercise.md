---
title: "PingServer: loop recursivo y corte limpio"
type: complete
order: 2
main_file: lib/ping_server.ex
---
## Enunciado

Basado en `PingServer` de las demos de cátedra. Completá `PingServer`:

- `start/0`: lanza con `spawn/1` un proceso ejecutando `loop(0)` (cantidad de pings atendidos) y devuelve su `pid`.
- El proceso debe atender en su `loop(hits)`:
  - `{:ping, caller, seq}` → incrementa `hits` en 1, responde `{:pong, seq, hits}` a `caller` y sigue en el loop con el nuevo contador.
  - `{:stop, caller}` → envía `:stopped` a `caller` y **termina** (no vuelve a llamar a `loop/1`).

## Pista 1

Si después de `send(caller, {:pong, seq, next_hits})` no llamás a `loop(next_hits)`, el proceso muere apenas atiende el primer ping.

## Pista 2

En la rama `{:stop, caller}` simplemente hacé `send(caller, :stopped)` y dejá que `receive` retorne sin recursión: el proceso sale con motivo `:normal`.
