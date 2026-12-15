---
title: "Enum.reduce acumulando en un map"
type: complete
order: 5
main_file: lib/expense_summary.ex
---
## Enunciado

Completá `ExpenseSummary.totals_by_category/1` usando `Enum.reduce/3`: recibe una lista de gastos `%{category: atom, amount: integer}` y devuelve un map `%{categoria => suma_de_montos}`.

Ejemplo: `[%{category: :food, amount: 100}, %{category: :bus, amount: 50}, %{category: :food, amount: 250}]` → `%{food: 350, bus: 50}`.

## Pista 1

Arrancá `Enum.reduce(expenses, %{}, fn expense, acc -> ... end)` con un map vacío como acumulador inicial.

## Pista 2

`Map.update(acc, expense.category, expense.amount, fn prev -> prev + expense.amount end)` inserta el monto si la clave no estaba o lo suma si ya existía.
