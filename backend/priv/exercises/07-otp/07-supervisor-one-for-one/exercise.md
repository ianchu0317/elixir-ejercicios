---
title: "Supervisor :one_for_one: crash aislado, nuevo PID y pérdida de estado"
type: implement
order: 7
main_file: lib/wallet_supervisor.ex
readonly:
  - lib/wallet_worker.ex
---
## Enunciado

`WalletWorker` (provisto en `lib/wallet_worker.ex`, solo lectura) es un `GenServer` que arranca con saldo inicial `100`, permite `deposit(name, amount)` y si recibe `crash(name)` explota a propósito.

Implementá `WalletSupervisor.start_link({name_a, name_b})`:
- Inicia un `Supervisor` con estrategia `:one_for_one` que supervisa **dos instancias** de `WalletWorker`, registradas bajo `name_a` y `name_b` respectivamente (ambas con saldo inicial `100`).
- Recordá que cuando un supervisor tiene dos hijos del **mismo módulo**, cada child spec necesita un `:id` distinto (`Supervisor.child_spec({WalletWorker, name: name_a, initial: 100}, id: name_a)`), si no `Supervisor` rechaza el árbol por IDs duplicados.

## Pista 1

Usá `use Supervisor`, definí `start_link(pair)` llamando `Supervisor.start_link(__MODULE__, pair)` y en `init({name_a, name_b})` armá la lista `children` y llamá `Supervisor.init(children, strategy: :one_for_one)`.

## Pista 2

Cada hijo: `Supervisor.child_spec({WalletWorker, [name: name_a, initial: 100]}, id: name_a)` (y lo mismo para `name_b`).
