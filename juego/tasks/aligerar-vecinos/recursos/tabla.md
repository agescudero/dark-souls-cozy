# Antes y después (2026-12-24, RTX 4060, 1920×1080)

Con el editor de Godot abierto (no es «PC libre»). Mediana de 3 pasadas de 4 s por punto, con los 21 vecinos.

| sitio | zoom | media ms antes → después | p99 ms antes → después | órdenes de dibujo antes → después |
|---|---|---|---|---|
| oeste | cerca | 7.99 → 5.24 | 9.82 → 6.96 | 1691 → 793 |
| oeste | normal | 8.21 → 5.39 | 10.17 → 7.09 | 2108 → 874 |
| oeste | lejos | 8.43 → 5.66 | 10.22 → 7.56 | 2360 → 964 |
| centro | cerca | 8.68 → 5.65 | 10.37 → 7.30 | 3136 → 1076 |
| centro | normal | 9.14 → 6.03 | 11.13 → 7.77 | 3888 → 1463 |
| centro | lejos | 9.23 → 6.12 | 11.13 → 7.64 | 4111 → 1536 |
| este | cerca | 8.49 → 5.63 | 10.17 → 7.26 | 2950 → 1054 |
| este | normal | 9.01 → 5.67 | 10.76 → 7.33 | 3583 → 1209 |
| este | lejos | 9.28 → 5.89 | 11.20 → 7.63 | 4521 → 1627 |

Órdenes de dibujo con los vecinos quietos, centro y zoom normal: 3753 → ≤ 1550 (1468 en las fotos).
Arranque (`--demo`, mediana de 5): 3,97 s → 3,88 s.
Detalle y desglose: `mediciones_antes.txt` y `mediciones_despues.txt`. Fotos «antes | unido | diferencias»: `fotos/`.
