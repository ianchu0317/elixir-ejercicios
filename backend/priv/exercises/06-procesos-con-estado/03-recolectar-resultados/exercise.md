---
title: "Lanzar N clientes concurrentes y recolectar resultados"
type: complete
order: 3
main_file: lib/crowd_simulator.ex
---
## Enunciado

Siguiendo el patrón `collect_results` del apunte de Biblioteca: completá `CrowdSimulator.simulate(n_clients, action_fun)`.

- Debe lanzar `n_clients` procesos con `spawn/1`.
- Cada proceso hijo ejecuta `res = action_fun.(i)` (para `i` en `1..n_clients`, donde `res` será `:ok` o `{:error, reason}`) y le envía `{:client_done, tag, res}` al proceso coordinador (`parent = self()`).
- Luego `collect_results/3` espera exactamente las `n_clients` respuestas y devuelve `%{ok: cantidad_ok, errors: cantidad_error}`.

## Pista 1

Creá un `tag = make_ref()` único por llamada a `simulate/2` para que `collect_results` reciba solo mensajes `{:client_done, ^tag, res}` de esa simulación.

## Pista 2

Hacé `collect_results(0, tag, acc)` como caso base que devuelve `acc`, y para `remaining > 0` hacé `receive` sumando `1` a `acc.ok` cuando `res == :ok` o a `acc.errors` cuando `res` es `{:error, _}`.
