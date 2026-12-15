## ¿Por qué cancelar o validar el estado al recibir un mensaje de `Process.send_after/3`?
Porque el usuario pudo haber confirmado o cancelado su reserva *un instante antes* de que el timer dispare el mensaje `{:expire, id}` al buzón. En `handle_info/2` siempre hay que verificar que la reserva siga en estado `:pending` antes de devolver su stock.

## ¿Por qué escribir primero en `archivo.tmp` y luego hacer `File.rename!/2` al persistir?
Porque `File.write!/2` directo sobre el archivo definitivo puede quedar truncado a la mitad si el proceso o el sistema mueren durante la escritura; `rename` sobre el mismo filesystem reemplaza el archivo completo de forma atómica.

## ¿Qué problema resuelve la idempotencia al confirmar una reserva?
En redes reales un cliente o pasarela puede reintentar la misma confirmación tras un microcorte. Si `confirm(srv, res_id)` es idempotente, el segundo intento observa que esa reserva ya pasó a `:confirmed` y devuelve el mismo comprobante sin descontar ni facturar dos veces.
