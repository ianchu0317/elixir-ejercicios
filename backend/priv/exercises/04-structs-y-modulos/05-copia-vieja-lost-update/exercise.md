---
title: "Por qué hace falta un proceso: el snapshot viejo"
type: predict
order: 5
main_file: prediccion.txt
readonly:
  - lib/stale_snapshot_demo.ex
---
## Enunciado

Este ejercicio conecta los structs puros con el **Módulo 5 (Procesos)**. Leé `lib/stale_snapshot_demo.ex` y escribí en `prediccion.txt` las **3 líneas** que imprime `StaleSnapshotDemo.run/0`.

Observá cómo queda `stock: 1`, pero tanto Ana como Luis ejecutan `buy_one/1` partiendo del **mismo snapshot viejo** `initial_inventory`.

## Pista 1

`buy_one(initial_inventory)` no muta `initial_inventory`: cuando Luis llama `buy_one(initial_inventory)`, el map que recibe sigue teniendo `tickets: 1`.

## Pista 2

Ambos compradores reciben `:ok` con `tickets: 0` aunque había una sola entrada, y `initial_inventory.tickets` sigue valiendo `1`. Por eso en el próximo módulo el estado va a vivir dentro de un proceso.
