---
title: "Traza paso a paso: recursión directa vs acumulador"
type: predict
order: 1
main_file: prediccion.txt
readonly:
  - lib/recursion_trace.ex
---
## Enunciado

Leé `lib/recursion_trace.ex` y escribí en `prediccion.txt` las **4 líneas** que imprime `RecursionTrace.run/0`.

Prestá atención a cuándo se ejecuta `IO.inspect` en `countdown_after/1` (después de volver de la llamada recursiva) frente a `acc_steps/2` (mientras avanza el acumulador).

## Pista 1

`countdown_after(3)` llama primero a `countdown_after(2)`, que llama a `countdown_after(1)`, que llega a `0`. Recién al volver de la recursión imprime cada `n`.

## Pista 2

Las primeras 3 líneas son los números `1`, `2` y `3` al desapilarse; la cuarta línea es el resultado final de `acc_steps([2, 3, 4], 1)` (`((1 * 2) * 3) * 4`).
