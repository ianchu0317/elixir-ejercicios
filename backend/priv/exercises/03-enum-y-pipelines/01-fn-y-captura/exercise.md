---
title: "Funciones anónimas multi-cláusula y captura &"
type: predict
order: 1
main_file: prediccion.txt
readonly:
  - lib/anon_demo.ex
---
## Enunciado

Leé `lib/anon_demo.ex` y escribí en `prediccion.txt` las **3 líneas** que imprime `AnonDemo.run/0`.

Fijate que una `fn` puede tener múltiples cláusulas con pattern matching igual que `def`, y que `&String.upcase/1` captura una función existente.

## Pista 1

`tagger` transforma `{:ok, 10}` en `20`, `{:ok, 3}` en `6` y `{:error, :boom}` en `0`.

## Pista 2

`calc.(5, 3)` evalúa `5 * 10 + 3`. La última línea es una lista de strings en mayúsculas.
