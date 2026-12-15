---
title: "Links y trap_exit: supervisor mínimo que no se cae con su hijo"
type: find_bug
order: 5
main_file: lib/mini_keeper.ex
---
## Enunciado

`MiniKeeper` mantiene vivo un worker (`worker_fun.()`) usando `spawn_link/1`: si el worker muere con razón distinta de `:normal`, `MiniKeeper` debe enterarse, incrementar `restarts` y levantar un nuevo worker linkeado.

El código actual tiene **dos bugs graves**:
1. No activa `Process.flag(:trap_exit, true)` al arrancar `MiniKeeper`, por lo que cuando el hijo crashea la señal de salida mata también a `MiniKeeper`.
2. En el `receive` espera una tupla `{:DOWN, ...}` (que es el formato de `Process.monitor/1`), cuando un link con `trap_exit` entrega `{:EXIT, pid, reason}`.

Corregí ambos bugs.

## Pista 1

Dentro del proceso `MiniKeeper` (antes de `spawn_link(worker_fun)`), ejecutá `Process.flag(:trap_exit, true)`.

## Pista 2

Con `trap_exit: true`, la muerte del proceso linkeado `worker` llega al buzón como `{:EXIT, ^worker, reason}`. Si `reason == :normal`, no lo reinicies; para cualquier otra razón, lanzá `new_worker = spawn_link(worker_fun)` e incrementá `restarts + 1`.
