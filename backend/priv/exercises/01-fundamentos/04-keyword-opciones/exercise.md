---
title: "Keyword lists para opciones por defecto"
type: complete
order: 3
main_file: lib/request_options.ex
---
## Enunciado

En Elixir las opciones opcionales suelen pasarse como keyword list (`[timeout: 3000, retries: 2]`). Completá `RequestOptions`:

- `timeout_ms/1`: devuelve el valor de `:timeout` en `opts`, o `5000` si no vino.
- `with_defaults/1`: combina los defaults `[timeout: 5000, retries: 3, ssl: true]` con `opts`, dando prioridad a lo que pase el usuario.

## Pista 1

Revisá las funciones del módulo `Keyword`: una lee una clave con valor por defecto y otra fusiona dos keyword lists dejando que la segunda pise a la primera.

## Pista 2

Usá `Keyword.get(opts, :timeout, 5000)` y `Keyword.merge(@defaults, opts)`.
