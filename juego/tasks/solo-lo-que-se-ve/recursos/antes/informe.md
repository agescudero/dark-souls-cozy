# Medición base de rendimiento

- Fecha: 2026-12-26 19:44:14 · commit `559152a-dirty`
- CPU: AMD Ryzen 7 7800X3D 8-Core Processor · GPU: NVIDIA GeForce RTX 4060 (NVIDIA 32.0.16.1088) · Godot 4.7.2-stable (official)
- Plan de energía: Alto rendimiento
- 1920×1080 sin bordes, sin vsync. Tiempos en ms, mediana de 1 pasadas.

## Resumen

| punto | ms medios | p99 | limita | ahorro sin personajes | ¿son los personajes? | ¿se repite? |
|---|---|---|---|---|---|---|
| campamento | 6.17 | 10.19 | ? | ? | ? | sí |
| aldea | 4.59 | 6.76 | ? | ? | ? | sí |
| camara_llama | 8.91 | 14.44 | ? | ? | ? | sí |
| ejercito | 5.80 | 11.04 | ? | ? | ? | sí |
| poblado_rume | 5.01 | 7.54 | ? | ? | ? | sí |
| panoramica | 3.73 | 7.50 | ? | ? | ? | sí |

## campamento

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 6.17 | 10.19 | 1.00 | 5.43 | 1.59 | 1.33 | 3.60 | 647 | 5009321 |
| **base, mediana** | 6.17 | 10.19 | 1.00 | 5.43 | 1.59 | 1.33 | 3.60 | 647 | 5009321 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (-8 % ms) | 5.68 | 6.76 | 0.57 | 5.15 | 0.46 | 0.15 | 0.43 | 646 | 5009306 |

## aldea

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 4.59 | 6.76 | 0.83 | 3.91 | 1.99 | 0.41 | 1.50 | 662 | 465833 |
| **base, mediana** | 4.59 | 6.76 | 0.83 | 3.91 | 1.99 | 0.41 | 1.50 | 662 | 465833 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (-6 % ms) | 4.33 | 6.26 | 0.83 | 3.74 | 1.98 | 0.38 | 1.46 | 662 | 465833 |

## camara_llama

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 8.91 | 14.44 | 1.10 | 8.11 | 1.75 | 2.34 | 4.37 | 761 | 7552903 |
| **base, mediana** | 8.91 | 14.44 | 1.10 | 8.11 | 1.75 | 2.34 | 4.37 | 761 | 7552903 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (-12 % ms) | 7.87 | 11.08 | 0.87 | 7.30 | 1.00 | 1.07 | 2.27 | 623 | 4496371 |

## ejercito

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 5.80 | 11.04 | 0.82 | 4.29 | 1.72 | 1.73 | 4.97 | 285 | 4083856 |
| **base, mediana** | 5.80 | 11.04 | 0.82 | 4.29 | 1.72 | 1.73 | 4.97 | 285 | 4083856 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (-20 % ms) | 4.65 | 9.22 | 0.46 | 4.08 | 0.85 | 0.94 | 3.38 | 242 | 3449831 |

## poblado_rume

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 5.01 | 7.54 | 0.61 | 4.52 | 1.29 | 0.51 | 1.71 | 251 | 190473 |
| **base, mediana** | 5.01 | 7.54 | 0.61 | 4.52 | 1.29 | 0.51 | 1.71 | 251 | 190473 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (+4 % ms) | 5.20 | 7.85 | 0.61 | 4.63 | 1.31 | 0.53 | 1.69 | 251 | 190473 |

## panoramica

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 3.73 | 7.50 | 0.36 | 2.84 | 1.20 | 0.75 | 3.36 | 69 | 220799 |
| **base, mediana** | 3.73 | 7.50 | 0.36 | 2.84 | 1.20 | 0.75 | 3.36 | 69 | 220799 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (-1 % ms) | 3.71 | 6.41 | 0.30 | 3.04 | 0.69 | 0.49 | 2.19 | 69 | 220949 |

