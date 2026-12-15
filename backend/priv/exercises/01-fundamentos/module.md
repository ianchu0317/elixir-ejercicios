---
title: "Fundamentos"
summary: "Tipos básicos, pattern matching, guards, inmutabilidad y control de flujo."
readings:
  - title: "Apunte: Fundamentos y recursión"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/HkVm6IOjWl"
---
## Tipos que vas a usar todo el tiempo

| Tipo | Ejemplo | Para qué |
|---|---|---|
| Tupla | `{:ok, 42}` | Tamaño fijo, agrupar resultados (`{:ok, valor}` / `{:error, motivo}`) |
| Lista | `[1, 2, 3]` = `[1 | [2, 3]]` | Secuencias; se recorren con `[cabeza | cola]` |
| Map | `%{name: "Ana", age: 30}` | Clave → valor; acceso con `map.name` o `map[:name]` |
| Keyword list | `[timeout: 5000, retries: 3]` | Opciones; es una lista de tuplas `{átomo, valor}` |

## `=` no es asignación: es *match*

`{:ok, total} = {:ok, 100}` **verifica** que la forma coincida y liga `total` a `100`.
Si la forma no coincide, se lanza `MatchError`.

- **Rebinding**: `x = 1; x = 2` es válido (se liga de nuevo el nombre, el valor `1` no cambia).
- **Pin `^`**: `^x = 2` *compara* con el valor actual de `x` en vez de religar.
- **`_`** ignora una parte: `{_, segundo} = {1, 2}`.
- Se puede anidar: `%{user: %{name: name}} = data`.

## Matching en la cabeza de las funciones y guards

```elixir
def area({:square, side}), do: side * side
def area({:circle, r}) when r > 0, do: 3.14 * r * r
```

Se prueba cada cláusula **en orden**; la primera que encaja (patrón + guard) se ejecuta.
Si ninguna encaja: `FunctionClauseError`.

## Inmutabilidad

Ninguna función modifica sus argumentos: `Map.put(user, :age, 31)` **devuelve un map nuevo**;
`user` sigue igual.

## Control de flujo

- `case valor do patrón -> ... end`: elegir por forma.
- `cond do condición -> ... end`: elegir por condiciones booleanas (primera verdadera).
- `if condición, do: a, else: b`: para un único booleano.
