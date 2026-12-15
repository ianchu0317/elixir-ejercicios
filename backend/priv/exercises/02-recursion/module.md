---
title: "Recursión"
summary: "Caso base, paso recursivo sobre listas y tail recursion con acumulador."
readings:
  - title: "Apunte: Fundamentos y recursión (HkVm6IOjWl)"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/HkVm6IOjWl"
---
- **Sin bucles imperativos:** en Elixir se itera definiendo un **caso base** (`[]`, `0`) y un **paso recursivo** que achica la entrada (`[h | t]`, `n - 1`).
- **Recursión común (de pila):** deja cuentas pendientes después de la llamada recursiva (`h + sum(t)` o `[f.(h) | map(t, f)]`); usa un frame de pila por elemento.
- **Tail recursion (recursión de cola):** la llamada recursiva es **la última operación** de la cláusula y lleva el resultado parcial en un **acumulador**; la BEAM reutiliza el frame actual (espacio constante).
- **Orden al acumular listas:** empujar con `[h | acc]` es $O(1)$ pero invierte el orden; al llegar a `[]` se corrige con `reverse(acc)`.

```elixir
# Recursión directa sobre [h | t]
def sum([]), do: 0
def sum([h | t]), do: h + sum(t)

# Tail recursion con función privada y acumulador
def length_tr(list), do: do_len(list, 0)
defp do_len([], acc), do: acc
defp do_len([_ | t], acc), do: do_len(t, acc + 1)

# Construir nueva lista
def map([], _f), do: []
def map([h | t], f), do: [f.(h) | map(t, f)]
```
