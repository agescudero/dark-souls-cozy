# Antes y después: mapas de sombra de 4096 a 2048 (E1); el filtro, como estaba

Medido el 2026-12-26, exportado, 1920×1080, variantes `antes` y `base` alternadas en 5 rondas sobre cada punto
(`conjunto/informe.md`). Cada celda: antes → después.

## RTX 4060

| punto | ms | p99 | GPU | órdenes de dibujo | triángulos |
|---|---|---|---|---|---|
| aldea | 4,21 → 4,15 | 5,91 → 5,87 | 3,73 → 3,68 | 662 → 660 | 466k → 466k |
| cámara de la llama | 8,27 → 8,18 | 13,28 → 12,93 | 7,73 → 7,64 | 770 → 773 | 7,57M → 7,57M |
| ejército | 5,37 → 5,27 | 9,29 → 9,24 | 4,30 → 4,21 | 279 → 279 | 3,92M → 3,92M |
| poblado Rume | 4,95 → 4,93 | 7,13 → 7,07 | 4,50 → 4,47 | 251 → 251 | 190k → 190k |
| panorámica | 3,61 → 3,55 | 6,69 → 6,59 | 2,92 → 2,84 | 67 → 67 | 214k → 214k |

## Gráfica integrada

| punto | ms | p99 | GPU | órdenes de dibujo | triángulos |
|---|---|---|---|---|---|
| aldea | 85,90 → 85,66 | 88,79 → 86,96 | 84,43 → 84,28 | 660 → 664 | 466k → 466k |
| cámara de la llama | 166,58 → 162,96 | 169,12 → 168,40 | 164,84 → 161,57 | 764 → 759 | 7,56M → 7,55M |
| ejército | 79,31 → 76,14 | 84,42 → 82,29 | 77,91 → 74,87 | 279 → 279 | 3,92M → 3,92M |
| poblado Rume | 109,88 → 109,77 | 112,24 → 113,72 | 108,27 → 108,09 | 251 → 251 | 190k → 190k |
| panorámica | 54,80 → 53,67 | 59,10 → 58,17 | 53,48 → 52,30 | 67 → 67 | 214k → 214k |

El p99 del poblado en la integrada (+1,5 ms) es ruido: la media y la GPU bajan.

## Descartado por el grano

- **E2** (filtro un escalón menos): ahorraba más (`catalogo.md`), pero granula el borde (`hojas/grano.png`).
- **2048 con filtro un escalón más** (`e1_medio`): borde liso (`hojas/grano_medio.png`), pero cuesta más que antes de
  tocar nada (`medio/informe.md`).
