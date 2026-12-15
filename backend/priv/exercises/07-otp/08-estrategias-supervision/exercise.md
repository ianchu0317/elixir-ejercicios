---
title: "Estrategias de supervisión: :rest_for_one vs :one_for_all"
type: predict
order: 8
main_file: prediccion.txt
readonly:
  - lib/strategy_demo.ex
---
## Enunciado

Leé `lib/strategy_demo.ex` y escribí en `prediccion.txt` las **2 líneas** que imprime `StrategyDemo.run/0`.

Tres hijos `[:first, :second, :third]` guardan un valor modificado (`99` en lugar del `0` inicial), y luego se mata a `:second`:
- En la primera corrida el supervisor usa `:rest_for_one`.
- En la segunda corrida usa `:one_for_all`.

¿Qué valores quedan en `{first, second, third}` tras el reinicio en cada estrategia?

## Pista 1

Con `:rest_for_one`, si cae `:second`, se reinician `:second` **y los declarados después de él** (`:third`), pero `:first` no se toca.

## Pista 2

Con `:one_for_all`, si cae cualquiera de los hijos, el supervisor mata y reinicia a **todos** al valor inicial `0`.
