---
title: "Inmutabilidad: las actualizaciones no mutan el original"
type: find_bug
order: 5
main_file: lib/account_updater.ex
---
## Enunciado

`AccountUpdater.close_month/2` debería acreditar `interest` al `:balance`, incrementar `:months` en `1` y marcar `:audited` en `true`. Alguien acostumbrado a lenguajes imperativos lo escribió como si `Map.put/3` mutara `account`, y los cambios se pierden.

Corregilo para que devuelva el map con las tres actualizaciones aplicadas.

## Pista 1

En Elixir todas las estructuras son inmutables: llamar a `Map.put(account, :audited, true)` construye y devuelve un map nuevo; si no guardás ni encadenás ese resultado, se descarta.

## Pista 2

Religá `account = Map.put(account, ...)` en cada paso, o actualizá todo junto con `%{account | balance: ..., months: ...}` + `Map.put(..., :audited, true)`.
