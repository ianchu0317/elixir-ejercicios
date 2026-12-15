## ¿Cuándo conviene `GenServer.call` y cuándo `GenServer.cast`?
Por defecto preferí `call`: te confirma que el servidor recibió y procesó el pedido y aplica *backpressure* si el servidor está saturado. Usá `cast` solo cuando realmente no necesitás respuesta ni garantía de entrega/orden respecto de otros procesos.

## Si un `GenServer` supervisado crashea, ¿conserva el estado que tenía en memoria?
No: el `Supervisor` levanta un proceso **nuevo** (con otro PID) ejecutando otra vez `init/1` con sus argumentos iniciales, salvo que el estado se recupere de disco, ETS o de otro proceso.

## ¿Por qué no conviene usar `Process.register(pid, :"evento_#{id}")` para entidades dinámicas?
Porque los átomos en la BEAM **no tienen garbage collection** (el límite por defecto ronda 1 millón y al agotarse cae toda la VM). `Registry` indexa por strings o tuplas arbitrarias en ETS y limpia la entrada apenas muere el proceso.
