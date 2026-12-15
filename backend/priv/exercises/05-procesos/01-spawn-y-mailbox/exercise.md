---
title: "Buzón FIFO y receive selectivo"
type: predict
order: 1
main_file: prediccion.txt
readonly:
  - lib/selective_mailbox_demo.ex
---
## Enunciado

Inspirado en `SpawnDemo` y `MailboxDemo`. Leé `lib/selective_mailbox_demo.ex` y escribí en `prediccion.txt` las **3 líneas** que imprime `SelectiveMailboxDemo.run/0`.

Prestá mucha atención: se envían tres mensajes al buzón propio en orden, pero el primer `receive` busca únicamente `{:priority, msg}`. ¿Qué pasa con los mensajes `{:normal, ...}` que estaban antes en la cola?

## Pista 1

`receive` recorre el buzón desde el más antiguo buscando el primer mensaje que encaje con sus patrones. Los que no encajan **no se pierden**: quedan en el buzón en su orden original.

## Pista 2

Primero saca `{:priority, :urgent}` (quedan 2 mensajes en `:message_queue_len`), y el siguiente `receive` general saca el más viejo que había quedado (`{:normal, :first}`).
