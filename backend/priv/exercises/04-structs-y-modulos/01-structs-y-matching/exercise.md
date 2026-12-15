---
title: "defstruct, defaults y matching por tipo"
type: predict
order: 1
main_file: prediccion.txt
readonly:
  - lib/struct_demo.ex
---
## Enunciado

Leé `lib/struct_demo.ex` y escribí en `prediccion.txt` las **3 líneas** que imprime `StructDemo.run/0`.

Prestá atención al valor por defecto de `:role` y a la diferencia entre hacer match con `%Member{}` frente a un map común `%{name: "Beto"}`.

## Pista 1

`%Member{name: "Ana"}` completa `:role` con su default `:guest`, y luego `%{m | role: :vip}` crea una copia con `:vip`.

## Pista 2

`badge/1` exige `%Member{}` en su primera cláusula; un map plano `%{name: "Beto", role: :vip}` no es un `%Member{}` y cae en la segunda cláusula.
