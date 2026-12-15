---
title: "Protocolo JSON {\"type\", \"payload\"} sin tumbar la conexión"
type: find_bug
order: 4
main_file: lib/json_command_ws.ex
---
## Enunciado

`JsonCommandWs.Handler` habla mensajes JSON con sobre `{"type" => string, "payload" => map}`:
- `{"type" => "sum", "payload" => %{"a" => a, "b" => b}}` (con `a` y `b` números) → responde JSON `{"type" => "sum_result", "payload" => %{"value" => a + b}}`.
- Si el texto recibido **no es JSON válido** (o no es un objeto JSON), **no debe caerse la conexión**: debe responder `{"type" => "error", "payload" => %{"reason" => "invalid_json"}}` y seguir atendiendo futuros mensajes en el mismo socket.
- Si el JSON es válido pero el `"type"` o su `"payload"` no coinciden con ningún comando soportado, debe responder `{"type" => "error", "payload" => %{"reason" => "unknown_command"}}` y mantener viva la conexión.

El handler actual usa `Jason.decode!/1` y un `case` incompleto que crashea el proceso WebSocket ante el primer input inesperado. Corregilo.

## Pista 1

Reemplazá `Jason.decode!(raw)` por `case Jason.decode(raw) do {:ok, %{} = msg} -> ...; _ -> reply_json(%{type: "error", payload: %{reason: "invalid_json"}}, state) end`.

## Pista 2

Agregá una cláusula comodín al evaluar el comando para devolver `%{type: "error", payload: %{reason: "unknown_command"}}` cuando `"type"` no sea `"sum"` o cuando `a` y `b` no sean números (`is_number(a) and is_number(b)`).
