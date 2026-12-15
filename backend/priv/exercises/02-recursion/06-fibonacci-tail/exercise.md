---
title: "Fibonacci tail-recursive en tiempo lineal"
type: implement
order: 6
main_file: lib/fast_fib.ex
---
## Enunciado

La definición ingenua `fib(n - 1) + fib(n - 2)` se vuelve inutilizable cerca de `n = 45`.

Implementá `FastFib.fib/1` para `n >= 0` usando **tail recursion con dos acumuladores** (`fib(0) == 0`, `fib(1) == 1`, `fib(n) == fib(n - 1) + fib(n - 2)`). Los tests piden hasta `fib(70)`, así que una solución exponencial va a dar timeout.

## Pista 1

Llevá en una función privada los dos valores consecutivos actuales: `do_fib(steps_left, a, b)` arrancando en `do_fib(n, 0, 1)`.

## Pista 2

Cuando `steps_left == 0` devolvés `a`; cuando `steps_left > 0` avanzás un paso llamando `do_fib(steps_left - 1, b, a + b)`.
