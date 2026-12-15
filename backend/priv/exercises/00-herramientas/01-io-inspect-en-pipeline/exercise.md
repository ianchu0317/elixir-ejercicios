---
title: "IO.inspect con label dentro de un pipeline"
type: predict
order: 1
main_file: prediccion.txt
readonly:
  - lib/pipeline_debug.ex
---
## Enunciado

Leé `lib/pipeline_debug.ex` y escribí en `prediccion.txt` las **3 líneas** que imprime `PipelineDebug.run/0`.

Recordá que `IO.inspect(x, label: "texto")` imprime `texto: <x>` y devuelve `x` sin alterarlo.

## Pista 1

`[1, 2, 3, 4]` filtrado por pares deja `[2, 4]`; eso es lo que imprime el primer `IO.inspect` con su etiqueta `"pares"`.

## Pista 2

El segundo `IO.inspect` tiene `label: "dobles"` sobre `[4, 8]`, y la tercera línea es `Enum.sum([4, 8])` sin etiqueta.
