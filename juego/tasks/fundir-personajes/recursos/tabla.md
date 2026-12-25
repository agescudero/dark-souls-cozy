# Antes y después de fundir los personajes (CA7 y CA8)

1920×1080 sin vsync, mediana de 3 pasadas (`antes/informe.md`, `despues/informe.md`). «Antes» es el commit `8e4a235`.
El «después» se midió con un editor de Godot abierto en segundo plano.

| punto | órdenes de dibujo | ms medios | p99 | triángulos dibujados |
|---|---|---|---|---|
| aldea | 1483 → 662 (−55 %) | 6,08 → 4,73 | 7,72 → 6,50 | 379 mil → 466 mil |
| camara_llama | 3374 → 771 (−77 %) | 11,48 → 8,51 | 14,73 → 13,79 | 7,34 M → 7,57 M |
| ejercito | 1979 → 286 (−86 %) | 11,66 → 5,92 | 15,11 → 11,08 | 3,93 M → 4,10 M |

Suben los triángulos dibujados: una malla fundida no tiene niveles de detalle ni se descarta pieza a pieza.

| arranque (hasta el primer fotograma, mediana de 5) | antes | después |
|---|---|---|
| demo | 3795 ms | 3734 ms |
| tutorial | 11580 ms | 11497 ms |
