# Medición base de rendimiento

- Fecha: 2026-12-26 03:45:26 · commit `37c1a02-dirty`
- CPU: AMD Ryzen 7 7800X3D 8-Core Processor · GPU: NVIDIA GeForce RTX 4060 (NVIDIA 32.0.16.1088) · Godot 4.7.2-stable (official)
- Plan de energía: Alto rendimiento
- 1920×1080 sin bordes, sin vsync. Tiempos en ms, mediana de 3 pasadas.

## Resumen

| punto | ms medios | p99 | limita | ahorro sin personajes | ¿son los personajes? | ¿se repite? |
|---|---|---|---|---|---|---|
| aldea | 4.19 | 5.81 | ? | ? | ? | no: exportado: proceso (16 %) |
| camara_llama | 8.07 | 13.03 | ? | ? | ? | no: exportado: física/fotograma (12 %), exportado: física/tic (10 %) |
| ejercito | 5.33 | 9.28 | ? | ? | ? | no: exportado: triángulos (14 %) |
| poblado_rume | 4.92 | 6.99 | ? | ? | ? | sí |
| panoramica | 3.57 | 6.78 | ? | ? | ? | sí |

## aldea

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 4.19 | 5.81 | 0.73 | 3.71 | 1.73 | 0.34 | 1.34 | 664 | 466450 |
| base, pasada 2 | 4.15 | 5.98 | 0.72 | 3.69 | 1.66 | 0.33 | 1.33 | 660 | 465554 |
| base, pasada 3 | 4.19 | 5.72 | 0.72 | 3.68 | 1.94 | 0.34 | 1.32 | 660 | 465554 |
| base, pasada 4 | 4.20 | 5.87 | 0.73 | 3.73 | 1.74 | 0.33 | 1.32 | 664 | 466450 |
| base, pasada 5 | 4.23 | 5.78 | 0.73 | 3.73 | 1.89 | 0.33 | 1.28 | 664 | 466450 |
| **base, mediana** | 4.19 | 5.81 | 0.73 | 3.71 | 1.74 | 0.33 | 1.32 | 664 | 466450 |
| diferencia entre pasadas | 1.7 % | 4.5 % | 1.5 % | 1.4 % | 16.0 % | 2.6 % | 4.2 % | 0.6 % | 0.2 % |
| antes (+0 % ms) | 4.20 | 5.90 | 0.73 | 3.72 | 1.80 | 0.32 | 1.29 | 660 | 465658 |
| e1_medio (+3 % ms) | 4.33 | 5.96 | 0.72 | 3.84 | 1.76 | 0.35 | 1.34 | 662 | 465940 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 84.73 | 86.68 | 0.85 | 83.28 | 2.06 | 6.30 | 1.25 | 660 | 465554 |
| antes (+1 % ms) | 85.48 | 87.35 | 0.82 | 84.17 | 1.92 | 6.34 | 1.24 | 664 | 466450 |
| e1_medio (+4 % ms) | 88.47 | 90.95 | 0.82 | 87.03 | 1.90 | 6.61 | 1.25 | 664 | 466431 |

## camara_llama

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 8.07 | 13.05 | 0.98 | 7.57 | 1.50 | 1.86 | 3.84 | 762 | 7566495 |
| base, pasada 2 | 8.04 | 12.41 | 0.98 | 7.55 | 1.48 | 1.75 | 3.64 | 754 | 7522850 |
| base, pasada 3 | 8.07 | 12.87 | 0.96 | 7.56 | 1.52 | 1.88 | 3.89 | 745 | 7524822 |
| base, pasada 4 | 8.14 | 13.16 | 0.99 | 7.59 | 1.56 | 1.97 | 4.03 | 758 | 7561511 |
| base, pasada 5 | 8.08 | 13.03 | 0.98 | 7.57 | 1.50 | 1.85 | 3.83 | 754 | 7535872 |
| **base, mediana** | 8.07 | 13.03 | 0.98 | 7.57 | 1.50 | 1.86 | 3.84 | 754 | 7535872 |
| diferencia entre pasadas | 1.3 % | 5.7 % | 2.6 % | 0.6 % | 5.2 % | 11.5 % | 10.3 % | 2.3 % | 0.6 % |
| antes (+1 % ms) | 8.17 | 12.61 | 0.99 | 7.67 | 1.49 | 1.85 | 3.79 | 753 | 7530636 |
| e1_medio (+4 % ms) | 8.38 | 13.13 | 0.99 | 7.87 | 1.51 | 1.97 | 3.92 | 765 | 7565820 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 163.19 | 165.43 | 1.03 | 161.36 | 1.71 | 30.03 | 3.75 | 758 | 7555404 |
| antes (+3 % ms) | 167.59 | 173.25 | 1.11 | 165.51 | 1.80 | 30.83 | 3.85 | 764 | 7561790 |
| e1_medio (+2 % ms) | 166.91 | 169.65 | 1.11 | 165.26 | 1.74 | 30.03 | 3.75 | 756 | 7557814 |

## ejercito

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 5.29 | 9.28 | 0.72 | 4.22 | 1.55 | 1.34 | 4.21 | 279 | 3916772 |
| base, pasada 2 | 5.43 | 9.68 | 0.74 | 4.29 | 1.58 | 1.42 | 4.37 | 294 | 4470239 |
| base, pasada 3 | 5.35 | 9.35 | 0.73 | 4.25 | 1.55 | 1.37 | 4.26 | 283 | 4054455 |
| base, pasada 4 | 5.27 | 9.24 | 0.71 | 4.23 | 1.52 | 1.31 | 4.15 | 279 | 3916660 |
| base, pasada 5 | 5.33 | 9.26 | 0.72 | 4.22 | 1.57 | 1.35 | 4.24 | 279 | 3916815 |
| **base, mediana** | 5.33 | 9.28 | 0.72 | 4.23 | 1.55 | 1.35 | 4.24 | 279 | 3916815 |
| diferencia entre pasadas | 3.0 % | 4.8 % | 3.6 % | 1.6 % | 3.5 % | 8.3 % | 5.3 % | 5.4 % | 14.1 % |
| antes (+2 % ms) | 5.42 | 9.47 | 0.72 | 4.33 | 1.55 | 1.38 | 4.26 | 279 | 3916828 |
| e1_medio (+4 % ms) | 5.51 | 9.68 | 0.72 | 4.49 | 1.54 | 1.40 | 4.24 | 279 | 3916772 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 76.32 | 82.24 | 0.81 | 74.99 | 1.65 | 19.56 | 4.26 | 279 | 3916828 |
| antes (+3 % ms) | 78.98 | 84.57 | 0.82 | 77.71 | 1.79 | 20.45 | 4.32 | 279 | 3916772 |
| e1_medio (+4 % ms) | 79.53 | 84.71 | 0.84 | 78.09 | 1.76 | 20.34 | 4.25 | 279 | 3916772 |

## poblado_rume

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 4.92 | 6.87 | 0.53 | 4.47 | 1.15 | 0.49 | 1.66 | 251 | 190473 |
| base, pasada 2 | 4.91 | 7.22 | 0.55 | 4.45 | 1.27 | 0.53 | 1.79 | 251 | 190473 |
| base, pasada 3 | 4.90 | 7.04 | 0.53 | 4.45 | 1.24 | 0.50 | 1.69 | 251 | 190473 |
| base, pasada 4 | 4.94 | 6.99 | 0.54 | 4.49 | 1.14 | 0.48 | 1.62 | 251 | 190473 |
| base, pasada 5 | 4.93 | 6.92 | 0.54 | 4.48 | 1.20 | 0.48 | 1.61 | 251 | 190473 |
| **base, mediana** | 4.92 | 6.99 | 0.54 | 4.47 | 1.20 | 0.49 | 1.66 | 251 | 190473 |
| diferencia entre pasadas | 0.9 % | 5.0 % | 3.3 % | 0.9 % | 10.6 % | 10.2 % | 10.7 % | 0.0 % | 0.0 % |
| antes (+1 % ms) | 4.96 | 6.95 | 0.52 | 4.50 | 1.15 | 0.48 | 1.60 | 251 | 190473 |
| e1_medio (+4 % ms) | 5.10 | 7.30 | 0.53 | 4.65 | 1.15 | 0.50 | 1.63 | 251 | 190473 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 109.40 | 111.80 | 0.64 | 107.85 | 1.20 | 9.46 | 1.43 | 251 | 190473 |
| antes (+0 % ms) | 109.92 | 112.63 | 0.65 | 108.33 | 1.20 | 9.60 | 1.46 | 251 | 190473 |
| e1_medio (+4 % ms) | 113.38 | 116.05 | 0.65 | 111.68 | 1.16 | 9.80 | 1.43 | 251 | 190473 |

## panoramica

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 3.56 | 6.78 | 0.30 | 2.84 | 1.12 | 0.65 | 3.04 | 67 | 213859 |
| base, pasada 2 | 3.57 | 6.65 | 0.30 | 2.85 | 1.11 | 0.65 | 3.02 | 67 | 213859 |
| base, pasada 3 | 3.57 | 6.73 | 0.30 | 2.84 | 1.13 | 0.65 | 3.04 | 67 | 213859 |
| base, pasada 4 | 3.58 | 7.00 | 0.30 | 2.84 | 1.11 | 0.66 | 3.06 | 67 | 213859 |
| base, pasada 5 | 3.56 | 6.78 | 0.30 | 2.84 | 1.12 | 0.64 | 3.01 | 67 | 213859 |
| **base, mediana** | 3.57 | 6.78 | 0.30 | 2.84 | 1.12 | 0.65 | 3.04 | 67 | 213859 |
| diferencia entre pasadas | 0.4 % | 5.3 % | 1.2 % | 0.1 % | 2.0 % | 2.1 % | 1.7 % | 0.0 % | 0.0 % |
| antes (+1 % ms) | 3.62 | 6.83 | 0.30 | 2.92 | 1.11 | 0.66 | 3.03 | 67 | 213859 |
| e1_medio (+2 % ms) | 3.63 | 6.75 | 0.30 | 2.92 | 1.12 | 0.66 | 3.04 | 67 | 213859 |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 53.77 | 57.49 | 0.35 | 52.29 | 1.20 | 10.36 | 3.20 | 67 | 213859 |
| antes (+2 % ms) | 54.98 | 59.37 | 0.34 | 53.66 | 1.21 | 10.46 | 3.17 | 67 | 213859 |
| e1_medio (+2 % ms) | 54.91 | 59.59 | 0.36 | 53.49 | 1.24 | 10.53 | 3.19 | 67 | 213859 |

## Fallos

- aldea: las pasadas difieren de más en exportado: proceso (16 %)
- camara_llama: las pasadas difieren de más en exportado: física/fotograma (12 %), exportado: física/tic (10 %)
- ejercito: las pasadas difieren de más en exportado: triángulos (14 %)
