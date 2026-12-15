---
title: "@enforce_keys y constructor con validación"
type: complete
order: 2
main_file: lib/coupon.ex
---
## Enunciado

Completá el struct `Coupon`:
1. Exigí `:code` y `:percent` con `@enforce_keys` y dejá `:used` con valor por defecto `false`.
2. Completá `Coupon.new(code, percent)`:
   - si `code` es string no vacío y `percent` es entero en `1..50`, devuelve `{:ok, %Coupon{code: code, percent: percent}}`;
   - en cualquier otro caso devuelve `{:error, :invalid_coupon}`.
3. Completá `Coupon.redeem(%Coupon{} = coupon)`:
   - si `used` es `false`, devuelve `{:ok, %Coupon{... | used: true}}`;
   - si ya estaba usado, devuelve `{:error, :already_used}`.

## Pista 1

`@enforce_keys [:code, :percent]` debe declararse justo **antes** de `defstruct [:code, :percent, used: false]`.

## Pista 2

En `new/2` podés usar un guard: `when is_binary(code) and code != "" and is_integer(percent) and percent >= 1 and percent <= 50`.
