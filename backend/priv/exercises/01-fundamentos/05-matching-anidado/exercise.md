---
title: "Pattern matching anidado en maps, tuplas y listas"
type: complete
order: 4
main_file: lib/event_extractor.ex
---
## Enunciado

Completá `EventExtractor` usando **pattern matching directo** (sin `if` ni `Enum`):

- `primary_speaker/1`: recibe `{:event, %{title: titulo, speakers: [primero | _]}}` y devuelve `{titulo, primero}`. El map puede traer claves extra.
- `matches_venue?/2`: recibe un evento `{:event, %{venue: lugar}}` y `expected_venue`, y devuelve `true` solo si `lugar` coincide con `expected_venue` (practicá el operador pin `^` en un patrón).

## Pista 1

Un patrón sobre map (`%{title: title, speakers: [first | _]}`) hace match parcial: ignora cualquier otra clave que tenga el map.

## Pista 2

En `matches_venue?/2` podés usar `match?({:event, %{venue: ^expected_venue}}, event)` o dos cláusulas donde la primera use `^` / el mismo nombre de variable.
