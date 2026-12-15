## ¿Por qué `1 + sum(t)` NO es tail-recursive?
Porque después de que `sum(t)` retorna todavía queda pendiente ejecutar `1 + resultado`. Para que sea tail-recursive, la llamada recursiva tiene que ser la última operación y su valor de retorno debe devolverse directamente.

## ¿Por qué al acumular una lista en tail recursion queda dada vuelta?
Porque agregar adelante con `[h | acc]` procesa primero el primer elemento (que queda al fondo del acumulador) y último el último elemento (que queda en la cabeza). Por eso al terminar se invierte el acumulador una sola vez.

## ¿Por qué `fib(n)` ingenuo tarda segundos en `n = 42` y con acumuladores es instantáneo?
Porque `fib(n - 1) + fib(n - 2)` recalcula los mismos subproblemas una cantidad exponencial de veces ($O(2^n)$), mientras que llevar el par `{actual, siguiente}` avanza en $n$ pasos lineales ($O(n)$) y espacio $O(1)$.
