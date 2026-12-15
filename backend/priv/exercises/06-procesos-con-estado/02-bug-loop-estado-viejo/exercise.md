---
title: "El bug de loop(state) vs loop(new_state)"
type: find_bug
order: 2
main_file: lib/locker_server.ex
---
## Enunciado

`LockerServer` administra casilleros numerados libres (`MapSet` de IDs disponibles). Cuando alguien llama `take(server, locker_id)`, si estaba libre responde `:ok`; si ya fue tomado, debe responder `{:error, :already_taken}`.

En un test de una sola llamada parecía andar, pero cuando un segundo usuario pide el **mismo** casillero también recibe `:ok` (¡y al liberar casilleros pasa algo parecido!). Encontrá los bugs en `loop/1` y corregilos.

## Pista 1

Mirá con qué argumento se vuelve a invocar `loop(...)` al final de cada rama de `receive`.

## Pista 2

En `:take` se calculaba `next = MapSet.delete(free, id)` pero se llamaba `loop(free)`, descartando el cambio; y en `:release` faltaba pasar `MapSet.put(free, id)` al siguiente `loop`.
