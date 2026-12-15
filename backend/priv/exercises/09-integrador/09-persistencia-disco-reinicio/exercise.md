---
title: "Persistencia mínima en disco tras crash y reinicio"
type: implement
order: 9
main_file: lib/durable_ledger.ex
---
## Enunciado

Si un `GenServer` supervisado crashea y su estado solo vivía en RAM, `init/1` arranca desde cero y se pierden las ventas confirmadas.

Implementá `DurableLedger` (`GenServer`):
- `start_link(opts)`: recibe `[name: atom_name, path: file_path, default: initial_map]`.
- En `init({path, default_map})`:
  - si `path` existe en disco, lee su binario y restaura el map con `:erlang.binary_to_term/1`;
  - si `path` no existe todavía, arranca con `default_map`.
- `record_sale(server, order_id, amount)`:
  - guarda `order_id => amount` en el map de ventas, **persiste inmediatamente** el map actualizado en `path` de forma atómica (`path <> ".tmp"` → `File.write!` → `File.rename!`) y responde `:ok`.
- `all_sales(server)`: devuelve el map completo `%{order_id => amount}`.

Los tests levantan `DurableLedger` bajo un `Supervisor`, registran ventas, **matan el proceso con `Process.exit(pid, :kill)`** y verifican que la nueva instancia levantada por el `Supervisor` conserve todas las ventas previas.

## Pista 1

En `start_link(opts)` tomá `name = Keyword.fetch!(opts, :name)`, `path = Keyword.fetch!(opts, :path)`, `default = Keyword.get(opts, :default, %{})` y pasá `{path, default}` a `GenServer.start_link(__MODULE__, {path, default}, name: name)`.

## Pista 2

Para persistir atómicamente:
```elixir
defp persist!(path, map) do
  tmp = path <> ".tmp"
  File.mkdir_p!(Path.dirname(path))
  File.write!(tmp, :erlang.term_to_binary(map))
  File.rename!(tmp, path)
end
```
