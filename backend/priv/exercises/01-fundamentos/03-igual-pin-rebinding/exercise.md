---
title: "Operador =, rebinding, _ y pin ^"
type: predict
order: 2
main_file: prediccion.txt
readonly:
  - lib/match_pin_demo.ex
---
## Enunciado

Leé `lib/match_pin_demo.ex` y escribí en `prediccion.txt` las **4 líneas** que imprime `MatchPinDemo.run/0`.

Recordá: religar `x` no cambia estructuras armadas antes con el valor viejo de `x`, y `^tag` exige que la primera posición coincida con el valor actual de `tag`.

## Pista 1

`snapshot` guarda `{10, 10}` en el momento en que `x` valía `10`. Cuando después hacés `x = 99`, `snapshot` sigue intacto.

## Pista 2

En `{^tag, _, rest_val} = {:paid, "ignorado", 450}`, `tag` vale `:paid`, el segundo elemento se descarta con `_` y `rest_val` queda ligado a `450`.
