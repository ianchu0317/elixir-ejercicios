---
title: "Probar mensajes en ExUnit con assert_receive"
type: complete
order: 3
show_tests: true
main_file: lib/notifier.ex
---
## Enunciado

En los módulos de concurrencia, OTP y WebSockets los tests verifican mensajes usando `assert_receive` y `refute_receive`. Mirá la pestaña 🔒 `test/notifier_test.exs` para ver exactamente qué mensajes espera la suite.

Completá `Notifier.notify_if_high(target_pid, sensor_id, value)`:
- Si `value >= 80`, envía a `target_pid` el mensaje `{:alert, sensor_id, value}` y devuelve `:sent`.
- Si `value < 80`, **no envía ningún mensaje** y devuelve `:ignored`.

## Pista 1

En Elixir se envía un mensaje a un PID con `send(target_pid, mensaje)`.

## Pista 2

Cuando `value >= 80` ejecutá `send(target_pid, {:alert, sensor_id, value})` y devolvé `:sent`; en caso contrario devolvé `:ignored`.
