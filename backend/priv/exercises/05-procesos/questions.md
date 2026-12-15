## ¿Por qué un proceso que mantiene estado con un loop recursivo evita condiciones de carrera sobre ese estado?
Porque cada proceso procesa los mensajes de su buzón **de a uno por vez** en orden. Mientras ejecuta una rama del `receive` y calcula el nuevo estado para llamar a `loop(nuevo_estado)`, ningún otro proceso puede leer ni modificar ese estado directamente.

## ¿Qué pasa si `receive` recibe mensajes que no coinciden con ningún patrón?
Quedan en el buzón (*mailbox*) del proceso y `receive` sigue esperando otros mensajes que sí coincidan. Si nunca se consumen, el buzón crece en memoria; por eso conviene contemplar mensajes inesperados o usar referencias únicas (`make_ref/0`).

## ¿Cuál es la diferencia entre `Process.monitor/1` y `Process.link/1`?
`monitor` es unidireccional y solo notifica: cuando el proceso monitoreado termina, quien monitorea recibe un mensaje `{:DOWN, ref, :process, pid, reason}` en su buzón. `link` es bidireccional y propaga salidas anormales: si uno falla, el otro también termina (a menos que atrape salidas con `:trap_exit`).
