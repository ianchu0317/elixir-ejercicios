---
title: "Respuestas tardías en el buzón: correlación con make_ref"
type: find_bug
order: 6
main_file: lib/rpc_client.ex
---
## Enunciado

`RpcClient.query(server, key, timeout_ms)` envía una consulta a un servidor y espera `{:reply, value}`.

¿Qué sale mal? Si la primera llamada vence por timeout (`50 ms`) pero el servidor responde `80 ms` después, esa respuesta vieja queda depositada en el buzón del cliente. Cuando el cliente hace una **segunda** consulta por otra clave, ¡su `receive` consume la respuesta vieja de la primera!

Modificá tanto el cliente como el loop del servidor en `RpcClient` para correlacionar cada pedido con `ref = make_ref()` y `^ref`, de modo que ninguna respuesta tardía contamine llamadas posteriores.

## Pista 1

Generá `ref = make_ref()` en `query/3`, incluila en el mensaje `{:get, key, self(), ref}` y hacé que el servidor responda `{:reply, ref, value}`.

## Pista 2

En el `receive` del cliente usá el operador pin `{:reply, ^ref, value} -> {:ok, value}`: así los mensajes con refs vencidas jamás encajan con la llamada nueva.
