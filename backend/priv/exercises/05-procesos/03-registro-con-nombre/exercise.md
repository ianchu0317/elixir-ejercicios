---
title: "Registro de procesos por nombre (Process.register)"
type: complete
order: 3
main_file: lib/registered_echo.ex
---
## Enunciado

Basado en `RegisteredEcho`. A veces no querés pasar el `pid` por todos lados y preferís registrar un proceso único bajo un átomo local.

Completá `RegisteredEcho`:
- `start(name \\ :echo_server)`: si ya hay un proceso vivo registrado bajo `name` (`Process.whereis(name)` no es `nil`), devuelve `{:error, :already_started}`. Si no, crea el proceso, lo registra bajo `name` con `Process.register/2` y devuelve `{:ok, pid}`.
- `echo(name \\ :echo_server, msg)`: si `Process.whereis(name)` es `nil`, devuelve `{:error, :not_running}`. Si está corriendo, envía `{:echo, msg, self()}` a `name` y espera `{:reply, text}` (hasta `500` ms) devolviendo `{:ok, text}`.
- El servidor responde a `{:echo, msg, caller}` enviando `{:reply, msg}` y soporta `:stop` para terminar (al morir, la BEAM libera automáticamente el nombre registrado).

## Pista 1

Verificá `case Process.whereis(name) do nil -> ...; _pid -> {:error, :already_started} end` antes de registrar.

## Pista 2

Una vez registrado, `send(name, {:echo, msg, self()})` funciona pasando directamente el átomo `name` como destino.
