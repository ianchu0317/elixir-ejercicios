---
title: "Fundamentos"
summary: "Tipos básicos, pattern matching, guards, inmutabilidad y control de flujo."
readings:
  - title: "Apunte: Fundamentos y recursión (HkVm6IOjWl)"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/HkVm6IOjWl"
---
- **Tipos clave:** tuplas `{:ok, 42}` (tamaño fijo, resultados etiquetados), listas `[1, 2, 3]` = `[1 | [2, 3]]` (recorrido `[h | t]`), maps `%{name: "Ana"}` (`map.name` exige la clave; `map[:name]` devuelve `nil` si falta) y keyword lists `[timeout: 5000]` (opciones `{átomo, valor}`).
- **`=` es *pattern matching*, no asignación:** verifica forma y liga nombres; si no encaja lanza `MatchError`. El rebinding religa el nombre sin mutar el dato; `^x` compara contra el valor actual de `x`; `_` ignora posiciones.
- **Inmutabilidad:** toda transformación devuelve un valor nuevo (`Map.put(u, :age, 31)` no modifica `u`).
- **Cabezas de función y guards:** Elixir prueba las cláusulas de arriba hacia abajo y ejecuta la primera cuyo patrón y `when` encajan.
- **Control de flujo:** `case` elige por patrón, `cond` por la primera condición booleana verdadera e `if` evalúa un booleano (solo `false` y `nil` son falsos).

```elixir
# Match, pin y maps parciales
{:ok, %{user: user}} = {:ok, %{user: "Ana", role: :admin}}
^user = "Ana"

# Cláusulas + guards
def shipping(%{country: "AR", kg: kg}) when kg <= 2, do: {:ok, 800}
def shipping(%{}), do: {:error, :unavailable}

# case + inmutabilidad
updated = Map.put(%{items: [1, 2]}, :count, 2)
case updated.items do
  [first | _] -> {:non_empty, first}
  [] -> :empty
end
```
