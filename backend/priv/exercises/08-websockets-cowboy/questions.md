## ¿Por qué hay que registrarse en `Registry` dentro de `websocket_init/1` y NO necesariamente en `init/2`?
En Cowboy `websocket_init/1` garantiza que ya estás ejecutando dentro del proceso definitivo de la conexión WebSocket (que es el que `Registry` va a monitorear y al que le llegarán los mensajes en `websocket_info/2`).

## ¿Cómo empuja un `GenServer` una notificación a un cliente WebSocket conectado?
El `GenServer` nunca escribe bytes al socket directamente: le hace `send(ws_pid, {:evento, datos})` (por ejemplo vía `Registry.dispatch/3`), y el proceso de Cowboy ejecuta `websocket_info({:evento, datos}, state)` y devuelve `{[{:text, json}], state}`.

## ¿Qué pasa si usás `Jason.decode!(raw)` sin manejo de error en `websocket_handle/2`?
Si un cliente envía texto que no es JSON válido, se lanza `Jason.DecodeError`, el proceso de esa conexión WebSocket crashea y Cowboy cierra abruptamente el socket en vez de devolver un mensaje de error controlado.
