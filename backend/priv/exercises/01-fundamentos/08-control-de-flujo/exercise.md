---
title: "Control de flujo: case, cond e if"
type: implement
order: 8
main_file: lib/flow_control.ex
---
## Enunciado

Implementá las tres funciones de `FlowControl`, eligiendo la construcción adecuada en cada una:

1. `parse_http/1` (usá `case`):
   - `{:ok, %{status: 200, body: body}}` → `{:ok, body}`
   - `{:ok, %{status: code}}` con `code >= 500` → `{:retry, code}`
   - `{:ok, %{status: code}}` (cualquier otro código) → `{:client_error, code}`
   - `{:error, reason}` → `{:down, reason}`
2. `battery_label/1` (usá `cond`): recibe porcentaje numérico `pct`:
   - `pct >= 80` → `:full`
   - `pct >= 20` → `:normal`
   - `pct > 0` → `:low`
   - en cualquier otro caso → `:empty`
3. `has_custom_note?/1` (usá `if`): recibe un map `order` y devuelve `true` si la clave `:note` está presente y **no es `nil`** (ojo: `""` o `0` cuentan como nota presente; solo `nil` o ausencia de clave dan `false`).

## Pista 1

En `case` podés combinar patrones con `when` (`{:ok, %{status: code}} when code >= 500 -> ...`). En `cond`, la última rama por defecto se escribe `true -> :empty`.

## Pista 2

En Elixir `if valor` solo toma la rama `else` cuando `valor` es `false` o `nil`. Ojo si `:note` pudiera valer `false`: más seguro aún es `if order[:note] != nil, do: true, else: false`.
