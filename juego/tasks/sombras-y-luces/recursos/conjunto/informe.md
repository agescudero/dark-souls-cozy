# Medición base de rendimiento

- Fecha: 2026-12-26 03:28:30 · commit `37c1a02-dirty`
- CPU: AMD Ryzen 7 7800X3D 8-Core Processor · GPU: NVIDIA GeForce RTX 4060 (NVIDIA 32.0.16.1088) · Godot 4.7.2-stable (official)
- Plan de energía: Alto rendimiento
- 1920×1080 sin bordes, sin vsync. Tiempos en ms, mediana de 3 pasadas.

## Resumen

| punto | ms medios | p99 | limita | ahorro sin personajes | ¿son los personajes? | ¿se repite? |
|---|---|---|---|---|---|---|
| aldea | 4.15 | 5.87 | ? | ? | ? | sí |
| camara_llama | 8.18 | 12.93 | ? | ? | ? | sí |
| ejercito | 5.27 | 9.24 | ? | ? | ? | sí |
| poblado_rume | 4.93 | 7.07 | ? | ? | ? | sí |
| panoramica | 3.55 | 6.59 | ? | ? | ? | sí |

## aldea

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 4.20 | 5.87 | 0.72 | 3.70 | 1.80 | 0.33 | 1.33 | 664 | 466450 |
| base, pasada 2 | 4.18 | 5.81 | 0.72 | 3.70 | 1.75 | 0.34 | 1.36 | 664 | 466450 |
| base, pasada 3 | 4.15 | 5.87 | 0.72 | 3.68 | 1.67 | 0.32 | 1.30 | 660 | 465554 |
| base, pasada 4 | 4.15 | 5.67 | 0.72 | 3.67 | 1.76 | 0.31 | 1.24 | 660 | 465554 |
| base, pasada 5 | 4.15 | 5.92 | 0.72 | 3.68 | 1.67 | 0.32 | 1.28 | 660 | 465554 |
| **base, mediana** | 4.15 | 5.87 | 0.72 | 3.68 | 1.75 | 0.32 | 1.30 | 660 | 465554 |
| diferencia entre pasadas | 1.1 % | 4.3 % | 1.0 % | 1.0 % | 7.6 % | 9.2 % | 9.2 % | 0.6 % | 0.2 % |
| antes (+2 % ms) | 4.21 | 5.91 | 0.72 | 3.73 | 1.74 | 0.33 | 1.32 | 662 | 465949 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 85.66 | 86.96 | 0.81 | 84.28 | 1.87 | 6.33 | 1.23 | 664 | 466431 |
| antes (+0 % ms) | 85.90 | 88.79 | 0.85 | 84.43 | 2.06 | 6.67 | 1.29 | 660 | 465554 |

## camara_llama

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 8.17 | 12.88 | 1.00 | 7.65 | 1.52 | 1.90 | 3.89 | 777 | 7583840 |
| base, pasada 2 | 8.23 | 12.93 | 0.99 | 7.62 | 1.49 | 1.96 | 3.97 | 773 | 7573462 |
| base, pasada 3 | 8.18 | 12.93 | 1.00 | 7.63 | 1.56 | 1.97 | 4.01 | 769 | 7544370 |
| base, pasada 4 | 8.17 | 13.74 | 0.99 | 7.64 | 1.53 | 1.94 | 3.95 | 773 | 7573225 |
| base, pasada 5 | 8.20 | 12.98 | 1.00 | 7.66 | 1.53 | 1.95 | 3.94 | 771 | 7574087 |
| **base, mediana** | 8.18 | 12.93 | 1.00 | 7.64 | 1.53 | 1.95 | 3.95 | 773 | 7573462 |
| diferencia entre pasadas | 0.8 % | 6.6 % | 0.9 % | 0.5 % | 4.6 % | 3.6 % | 3.2 % | 1.0 % | 0.5 % |
| antes (+1 % ms) | 8.27 | 13.28 | 1.00 | 7.73 | 1.52 | 2.02 | 4.04 | 770 | 7570003 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 162.96 | 168.40 | 1.07 | 161.57 | 1.78 | 29.94 | 3.74 | 759 | 7554500 |
| antes (+2 % ms) | 166.58 | 169.12 | 1.15 | 164.84 | 1.86 | 30.65 | 3.83 | 764 | 7557457 |

## ejercito

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 5.32 | 9.18 | 0.71 | 4.24 | 1.54 | 1.36 | 4.25 | 286 | 4175795 |
| base, pasada 2 | 5.29 | 9.14 | 0.72 | 4.22 | 1.56 | 1.33 | 4.19 | 279 | 3916772 |
| base, pasada 3 | 5.25 | 9.32 | 0.72 | 4.18 | 1.54 | 1.31 | 4.18 | 279 | 3916772 |
| base, pasada 4 | 5.27 | 9.29 | 0.71 | 4.19 | 1.54 | 1.32 | 4.19 | 279 | 3916791 |
| base, pasada 5 | 5.27 | 9.24 | 0.72 | 4.21 | 1.53 | 1.31 | 4.16 | 279 | 3916828 |
| **base, mediana** | 5.27 | 9.24 | 0.72 | 4.21 | 1.54 | 1.32 | 4.19 | 279 | 3916791 |
| diferencia entre pasadas | 1.5 % | 1.9 % | 1.7 % | 1.6 % | 2.1 % | 3.2 % | 2.0 % | 2.5 % | 6.6 % |
| antes (+2 % ms) | 5.37 | 9.29 | 0.71 | 4.30 | 1.54 | 1.37 | 4.23 | 279 | 3916828 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 76.14 | 82.29 | 0.78 | 74.87 | 1.68 | 19.37 | 4.25 | 279 | 3916828 |
| antes (+4 % ms) | 79.31 | 84.42 | 0.80 | 77.91 | 1.70 | 19.96 | 4.21 | 279 | 3916828 |

## poblado_rume

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 4.93 | 7.07 | 0.52 | 4.47 | 1.10 | 0.45 | 1.53 | 251 | 190473 |
| base, pasada 2 | 4.92 | 7.02 | 0.52 | 4.46 | 1.15 | 0.45 | 1.54 | 251 | 190473 |
| base, pasada 3 | 4.93 | 7.04 | 0.53 | 4.48 | 1.20 | 0.48 | 1.63 | 251 | 190473 |
| base, pasada 4 | 4.93 | 7.11 | 0.53 | 4.47 | 1.18 | 0.47 | 1.59 | 251 | 190473 |
| base, pasada 5 | 4.93 | 7.11 | 0.51 | 4.49 | 1.16 | 0.47 | 1.60 | 251 | 190473 |
| **base, mediana** | 4.93 | 7.07 | 0.52 | 4.47 | 1.16 | 0.47 | 1.59 | 251 | 190473 |
| diferencia entre pasadas | 0.2 % | 1.2 % | 3.5 % | 0.5 % | 9.0 % | 6.1 % | 6.1 % | 0.0 % | 0.0 % |
| antes (+1 % ms) | 4.95 | 7.13 | 0.53 | 4.50 | 1.18 | 0.48 | 1.62 | 251 | 190473 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 109.77 | 113.72 | 0.64 | 108.09 | 1.22 | 9.49 | 1.44 | 251 | 190473 |
| antes (+0 % ms) | 109.88 | 112.24 | 0.67 | 108.27 | 1.23 | 9.55 | 1.45 | 251 | 190473 |

## panoramica

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 3.56 | 6.61 | 0.30 | 2.84 | 1.12 | 0.65 | 3.03 | 67 | 213859 |
| base, pasada 2 | 3.54 | 6.62 | 0.30 | 2.84 | 1.11 | 0.64 | 3.02 | 67 | 213859 |
| base, pasada 3 | 3.54 | 6.55 | 0.30 | 2.84 | 1.10 | 0.64 | 3.00 | 67 | 213859 |
| base, pasada 4 | 3.55 | 6.59 | 0.30 | 2.84 | 1.12 | 0.64 | 3.01 | 67 | 213859 |
| base, pasada 5 | 3.55 | 6.55 | 0.30 | 2.85 | 1.11 | 0.64 | 3.02 | 67 | 213859 |
| **base, mediana** | 3.55 | 6.59 | 0.30 | 2.84 | 1.11 | 0.64 | 3.02 | 67 | 213859 |
| diferencia entre pasadas | 0.4 % | 1.1 % | 0.6 % | 0.1 % | 1.8 % | 1.2 % | 0.9 % | 0.0 % | 0.0 % |
| antes (+2 % ms) | 3.61 | 6.69 | 0.30 | 2.92 | 1.11 | 0.65 | 3.03 | 67 | 213859 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 53.67 | 58.17 | 0.36 | 52.30 | 1.23 | 10.27 | 3.20 | 67 | 213859 |
| antes (+2 % ms) | 54.80 | 59.10 | 0.35 | 53.48 | 1.23 | 10.64 | 3.23 | 67 | 213859 |

