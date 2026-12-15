---
title: "Agent para estado simple y atómico"
type: complete
order: 4
main_file: lib/sequence_agent.ex
---
## Enunciado

Cuando un proceso solo necesita guardar y actualizar una estructura de datos sin lógica de timers ni protocolos especiales, `Agent` ahorra el boilerplate de `GenServer`.

Completá `SequenceAgent` (talonario de números correlativos):
- `start_link(start_at \\ 1)`: inicia un `Agent` cuyo estado inicial es `start_at`.
- `current(agent)`: lee el próximo número sin consumirlo (`Agent.get/2`).
- `next(agent)`: devuelve el número actual **y** deja el estado incrementado en `1` en una sola operación atómica (`Agent.get_and_update/2`).
- `skip(agent, n)`: adelanta el estado sumando `n` (`Agent.update/2`).

## Pista 1

`Agent.get_and_update(agent, fn state -> {valor_a_devolver, nuevo_state} end)` ejecuta la función dentro del proceso del `Agent`, garantizando que dos clientes concurrentes nunca reciban el mismo número.

## Pista 2

En `next/1`: `Agent.get_and_update(agent, fn n -> {n, n + 1} end)`. En `skip/2`: `Agent.update(agent, &(&1 + n))`.
