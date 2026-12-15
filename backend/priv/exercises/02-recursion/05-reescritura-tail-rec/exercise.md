---
title: "Reescritura tail-recursive: reverse y count_even"
type: complete
order: 5
main_file: lib/tail_rewrites.ex
---
## Enunciado

Reescribí `reverse/1` y `count_even/1` en estilo **tail-recursive** completando sus funciones privadas `do_reverse/2` y `do_count_even/2` (sin usar `Enum`).

Probalo mentalmente: deben soportar listas de 100.000 elementos sin crecer en pila.

## Pista 1

En `do_reverse([h | t], acc)`, empujar `h` adelante de `acc` (`[h | acc]`) es justamente lo que invierte la lista en una sola pasada.

## Pista 2

Para saber si un entero es par en un guard podés escribir `when rem(h, 2) == 0` y pasar `acc + 1` en la llamada de cola.
