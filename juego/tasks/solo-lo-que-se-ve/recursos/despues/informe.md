# Medición base de rendimiento

- Fecha: 2026-12-26 20:46:00 · commit `559152a-dirty`
- CPU: AMD Ryzen 7 7800X3D 8-Core Processor · GPU: NVIDIA GeForce RTX 4060 (NVIDIA 32.0.16.1088) · Godot 4.7.2-stable (official)
- Plan de energía: Alto rendimiento
- 1920×1080 sin bordes, sin vsync. Tiempos en ms, mediana de 1 pasadas.

## Resumen

| punto | ms medios | p99 | limita | ahorro sin personajes | ¿son los personajes? | ¿se repite? |
|---|---|---|---|---|---|---|
| campamento | 5.65 | 6.66 | ? | ? | ? | sí |
| aldea | 4.69 | 7.45 | ? | ? | ? | sí |
| camara_llama | 8.00 | 10.28 | ? | ? | ? | sí |
| ejercito | 4.99 | 9.59 | ? | ? | ? | sí |
| poblado_rume | 5.48 | 7.93 | ? | ? | ? | sí |
| panoramica | 3.62 | 6.49 | ? | ? | ? | sí |

## campamento

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 5.65 | 6.66 | 0.64 | 5.00 | 0.42 | 0.15 | 0.44 | 799 | 2207651 |
| **base, mediana** | 5.65 | 6.66 | 0.64 | 5.00 | 0.42 | 0.15 | 0.44 | 799 | 2207651 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (+0 % ms) | 5.65 | 6.60 | 0.64 | 5.02 | 0.41 | 0.14 | 0.42 | 799 | 2207606 |

## aldea

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 4.69 | 7.45 | 0.71 | 4.04 | 1.19 | 0.48 | 1.71 | 660 | 459686 |
| **base, mediana** | 4.69 | 7.45 | 0.71 | 4.04 | 1.19 | 0.48 | 1.71 | 660 | 459686 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (+3 % ms) | 4.80 | 7.87 | 0.71 | 4.08 | 1.22 | 0.51 | 1.78 | 660 | 459899 |

## camara_llama

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 8.00 | 10.28 | 0.94 | 7.45 | 0.81 | 0.76 | 1.57 | 867 | 2037807 |
| **base, mediana** | 8.00 | 10.28 | 0.94 | 7.45 | 0.81 | 0.76 | 1.57 | 867 | 2037807 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (+1 % ms) | 8.05 | 10.78 | 0.95 | 7.50 | 0.83 | 0.75 | 1.55 | 860 | 2024598 |

## ejercito

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 4.99 | 9.59 | 0.50 | 4.30 | 0.65 | 1.09 | 3.63 | 357 | 2265617 |
| **base, mediana** | 4.99 | 9.59 | 0.50 | 4.30 | 0.65 | 1.09 | 3.63 | 357 | 2265617 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (+1 % ms) | 5.05 | 9.61 | 0.50 | 4.29 | 0.66 | 1.08 | 3.55 | 356 | 2238851 |

## poblado_rume

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 5.48 | 7.93 | 0.48 | 4.83 | 0.50 | 0.43 | 1.30 | 251 | 190473 |
| **base, mediana** | 5.48 | 7.93 | 0.48 | 4.83 | 0.50 | 0.43 | 1.30 | 251 | 190473 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (+6 % ms) | 5.80 | 8.51 | 0.49 | 4.90 | 0.53 | 0.48 | 1.37 | 251 | 190473 |

## panoramica

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 3.62 | 6.49 | 0.28 | 2.99 | 0.64 | 0.46 | 2.09 | 70 | 194311 |
| **base, mediana** | 3.62 | 6.49 | 0.28 | 2.99 | 0.64 | 0.46 | 2.09 | 70 | 194311 |
| diferencia entre pasadas | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % | 0.0 % |
| sin_lejanos (-1 % ms) | 3.57 | 6.38 | 0.28 | 2.94 | 0.63 | 0.44 | 2.05 | 70 | 194318 |

