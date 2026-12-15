---
title: "Operador |> y orden de transformaciones"
type: find_bug
order: 4
main_file: lib/slug_builder.ex
---
## Enunciado

`SlugBuilder.normalize_tags/1` recibe un string como `"  Elixir, OTP , , beam, elixir  "` y debe devolver los tags limpios, en minúsculas, sin vacíos, sin duplicados y unidos por `"/"`: `"elixir/otp/beam"`.

El pipeline actual tiene **dos errores clásicos**:
1. Filtra `""` *antes* de hacer `String.trim/1`, así que `" "` pasa el filtro y recién después queda vacío.
2. Usa `|> Enum.join("/")` bien, pero antes intenta cortar con `String.split(",", raw)` pasando `raw` al revés para el pipe.

Corregilo para que el pipeline funcione en todos los casos.

## Pista 1

Recordá que `a |> f(b)` equivale a `f(a, b)`: el valor que viene por el pipe entra siempre como **primer** argumento.

## Pista 2

El orden correcto es: `String.split(",")` → `Enum.map(&String.trim/1)` → `Enum.map(&String.downcase/1)` → `Enum.reject(&(&1 == ""))` → `Enum.uniq()` → `Enum.join("/")`.
