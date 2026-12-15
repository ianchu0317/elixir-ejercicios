---
title: "Timers en GenServer con Process.send_after y handle_info"
type: complete
order: 3
main_file: lib/otp_code_store.ex
---
## Enunciado

Los mensajes enviados con `send/2` o `Process.send_after/3` a un `GenServer` llegan a su callback `handle_info/2`.

Completá `OtpCodeStore` (almacén de códigos temporales de login):
- `put(srv, user, code, ttl_ms)`: guarda `code` para `user` y programa un mensaje `{:expire, user, token_ref}` con `Process.send_after(self(), ..., ttl_ms)`.
- `verify(srv, user, code)`:
  - si el usuario tiene ese `code` vigente, lo borra (es de un solo uso) y devuelve `:ok`;
  - si no existe, expiró o no coincide, devuelve `{:error, :invalid}`.
- En `handle_info({:expire, user, token_ref}, state)`: borrá la entrada **solo si** el `token_ref` guardado para `user` sigue siendo ese mismo (si el usuario generó un código nuevo antes de que venza el viejo, el timer viejo no debe borrar al código nuevo).

## Pista 1

Guardá en el map `state` entradas `user => {code, token_ref}` donde `token_ref = make_ref()` se crea dentro de `handle_call({:put, ...}, ...)`.

## Pista 2

En `handle_info({:expire, user, ref}, state)`:
```elixir
case Map.get(state, user) do
  {_code, ^ref} -> {:noreply, Map.delete(state, user)}
  _ -> {:noreply, state}
end
```
