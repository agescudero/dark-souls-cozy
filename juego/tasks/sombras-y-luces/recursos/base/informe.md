# Medición base de rendimiento

- Fecha: 2026-12-26 00:09:15 · commit `37c1a02-dirty`
- CPU: AMD Ryzen 7 7800X3D 8-Core Processor · GPU: NVIDIA GeForce RTX 4060 (NVIDIA 32.0.16.1088) · Godot 4.7.2-stable (official)
- Plan de energía: Alto rendimiento
- 1920×1080 sin bordes, sin vsync. Tiempos en ms, mediana de 3 pasadas.

## Resumen

| punto | ms medios | p99 | limita | ahorro sin personajes | ¿son los personajes? | ¿se repite? |
|---|---|---|---|---|---|---|
| aldea | 4.30 | 5.89 | ? | ? | ? | sí |
| camara_llama | 8.42 | 13.14 | ? | ? | ? | sí |
| ejercito | 5.61 | 10.66 | ? | ? | ? | sí |
| poblado_rume | 5.07 | 6.97 | ? | ? | ? | sí |
| panoramica | 3.62 | 6.89 | ? | ? | ? | sí |

## aldea

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 4.20 | 5.79 | 0.73 | 3.73 | 1.77 | 0.34 | 1.33 | 662 | 465825 |
| base, pasada 2 | 4.32 | 6.10 | 0.73 | 3.79 | 1.80 | 0.35 | 1.35 | 662 | 465821 |
| base, pasada 3 | 4.30 | 5.89 | 0.74 | 3.79 | 1.79 | 0.34 | 1.31 | 662 | 465823 |
| **base, mediana** | 4.30 | 5.89 | 0.73 | 3.79 | 1.79 | 0.34 | 1.33 | 662 | 465823 |
| diferencia entre pasadas | 2.6 % | 5.2 % | 0.9 % | 1.7 % | 1.3 % | 3.8 % | 2.6 % | 0.0 % | 0.0 % |
| sin_sombras (-6 % ms) | 4.04 | 5.69 | 0.60 | 3.53 | 1.81 | 0.32 | 1.31 | 246 | 171396 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 85.93 | 89.18 | 0.85 | 84.51 | 2.08 | 6.41 | 1.24 | 662 | 465873 |
| sin_sombras (-3 % ms) | 83.68 | 88.00 | 0.73 | 82.26 | 2.19 | 6.33 | 1.26 | 246 | 171395 |

## camara_llama

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 8.17 | 12.61 | 1.00 | 7.67 | 1.51 | 1.89 | 3.86 | 762 | 7555278 |
| base, pasada 2 | 8.42 | 13.32 | 1.00 | 7.87 | 1.54 | 1.92 | 3.81 | 766 | 7569716 |
| base, pasada 3 | 8.44 | 13.14 | 1.00 | 7.88 | 1.53 | 1.92 | 3.80 | 771 | 7568940 |
| **base, mediana** | 8.42 | 13.14 | 1.00 | 7.87 | 1.53 | 1.92 | 3.81 | 766 | 7568940 |
| diferencia entre pasadas | 3.2 % | 5.4 % | 0.1 % | 2.7 % | 1.8 % | 1.7 % | 1.5 % | 1.1 % | 0.2 % |
| sin_sombras (-11 % ms) | 7.47 | 12.15 | 0.79 | 6.90 | 1.61 | 1.73 | 3.86 | 296 | 1638347 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 167.60 | 328.11 | 1.23 | 165.68 | 2.25 | 32.17 | 4.02 | 759 | 7552398 |
| sin_sombras (-8 % ms) | 154.43 | 300.55 | 0.84 | 152.45 | 1.95 | 31.95 | 3.99 | 295 | 1638644 |

## ejercito

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 5.49 | 10.18 | 0.73 | 4.34 | 1.54 | 1.47 | 4.45 | 286 | 4096080 |
| base, pasada 2 | 5.65 | 10.71 | 0.74 | 4.43 | 1.57 | 1.51 | 4.45 | 287 | 4146593 |
| base, pasada 3 | 5.61 | 10.66 | 0.74 | 4.43 | 1.56 | 1.50 | 4.44 | 286 | 4086278 |
| **base, mediana** | 5.61 | 10.66 | 0.74 | 4.43 | 1.56 | 1.50 | 4.45 | 286 | 4096080 |
| diferencia entre pasadas | 3.0 % | 5.0 % | 0.2 % | 2.2 % | 1.6 % | 2.9 % | 0.3 % | 0.6 % | 1.5 % |
| sin_sombras (-13 % ms) | 4.87 | 9.68 | 0.66 | 3.56 | 1.65 | 1.31 | 4.50 | 115 | 891171 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 80.36 | 87.72 | 0.89 | 78.96 | 1.91 | 21.62 | 4.51 | 291 | 4282397 |
| sin_sombras (-13 % ms) | 69.59 | 75.91 | 0.70 | 68.24 | 1.86 | 18.67 | 4.47 | 115 | 891169 |

## poblado_rume

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 4.91 | 6.97 | 0.53 | 4.46 | 1.14 | 0.44 | 1.49 | 251 | 190473 |
| base, pasada 2 | 5.07 | 6.94 | 0.53 | 4.58 | 1.14 | 0.45 | 1.46 | 251 | 190473 |
| base, pasada 3 | 5.08 | 7.08 | 0.53 | 4.57 | 1.14 | 0.45 | 1.48 | 251 | 190473 |
| **base, mediana** | 5.07 | 6.97 | 0.53 | 4.57 | 1.14 | 0.45 | 1.48 | 251 | 190473 |
| diferencia entre pasadas | 3.3 % | 1.9 % | 0.1 % | 2.6 % | 0.3 % | 2.6 % | 1.9 % | 0.0 % | 0.0 % |
| sin_sombras (-5 % ms) | 4.82 | 6.98 | 0.49 | 4.31 | 1.16 | 0.43 | 1.49 | 155 | 107359 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 110.05 | 113.40 | 0.69 | 108.44 | 1.37 | 9.10 | 1.38 | 251 | 190473 |
| sin_sombras (-1 % ms) | 108.42 | 113.72 | 0.62 | 106.74 | 1.35 | 9.03 | 1.39 | 155 | 107359 |

## panoramica

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 3.55 | 6.57 | 0.31 | 2.85 | 1.09 | 0.63 | 2.98 | 69 | 220863 |
| base, pasada 2 | 3.65 | 6.89 | 0.31 | 2.90 | 1.11 | 0.65 | 2.99 | 69 | 220872 |
| base, pasada 3 | 3.62 | 7.02 | 0.31 | 2.90 | 1.11 | 0.65 | 3.00 | 69 | 220816 |
| **base, mediana** | 3.62 | 6.89 | 0.31 | 2.90 | 1.11 | 0.65 | 2.99 | 69 | 220863 |
| diferencia entre pasadas | 2.8 % | 6.5 % | 2.2 % | 1.7 % | 1.6 % | 3.3 % | 0.8 % | 0.0 % | 0.0 % |
| sin_sombras (-4 % ms) | 3.48 | 6.57 | 0.27 | 2.71 | 1.14 | 0.62 | 2.98 | 38 | 116277 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 53.34 | 59.97 | 0.36 | 51.91 | 1.26 | 10.22 | 3.19 | 69 | 221056 |
| sin_sombras (-4 % ms) | 50.96 | 57.59 | 0.31 | 49.53 | 1.34 | 9.78 | 3.20 | 38 | 116307 |

