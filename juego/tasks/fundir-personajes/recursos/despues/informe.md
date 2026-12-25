# Medición base de rendimiento

- Fecha: 2026-12-25 22:09:56 · commit `8e4a235-dirty`
- CPU: AMD Ryzen 7 7800X3D 8-Core Processor · GPU: NVIDIA GeForce RTX 4060 (NVIDIA 32.0.16.1088) · Godot 4.7.2-stable (official)
- Plan de energía: Alto rendimiento
- 1920×1080 sin bordes, sin vsync. Tiempos en ms, mediana de 3 pasadas.

## Resumen

| punto | ms medios | p99 | limita | ahorro sin personajes | ¿son los personajes? | ¿se repite? |
|---|---|---|---|---|---|---|
| aldea | 4.73 | 6.50 | ? | ? | ? | sí |
| camara_llama | 8.51 | 13.79 | ? | ? | ? | sí |
| ejercito | 5.92 | 11.08 | ? | ? | ? | sí |

## aldea

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 4.73 | 6.50 | 0.84 | 4.10 | 1.97 | 0.41 | 1.46 | 662 | 465825 |
| base, pasada 2 | 4.74 | 6.56 | 0.84 | 4.10 | 1.98 | 0.42 | 1.49 | 662 | 465822 |
| base, pasada 3 | 4.31 | 5.98 | 0.84 | 3.75 | 1.96 | 0.38 | 1.45 | 662 | 465825 |
| **base, mediana** | 4.73 | 6.50 | 0.84 | 4.10 | 1.97 | 0.41 | 1.46 | 662 | 465825 |
| diferencia entre pasadas | 9.3 % | 8.9 % | 0.7 % | 8.5 % | 0.6 % | 11.7 % | 2.4 % | 0.0 % | 0.0 % |

## camara_llama

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 8.82 | 13.98 | 1.08 | 8.26 | 1.70 | 2.24 | 4.23 | 760 | 7554871 |
| base, pasada 2 | 8.51 | 13.79 | 1.09 | 7.97 | 1.69 | 2.17 | 4.25 | 771 | 7568962 |
| base, pasada 3 | 8.42 | 13.62 | 1.10 | 7.85 | 1.71 | 2.16 | 4.28 | 772 | 7575858 |
| **base, mediana** | 8.51 | 13.79 | 1.09 | 7.97 | 1.70 | 2.17 | 4.25 | 771 | 7568962 |
| diferencia entre pasadas | 4.7 % | 2.6 % | 1.2 % | 5.2 % | 1.3 % | 3.5 % | 1.2 % | 1.6 % | 0.3 % |

## ejercito

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 5.92 | 11.05 | 0.83 | 4.42 | 1.73 | 1.79 | 5.04 | 289 | 4219292 |
| base, pasada 2 | 6.15 | 11.59 | 0.84 | 4.71 | 1.76 | 1.87 | 5.08 | 286 | 4087423 |
| base, pasada 3 | 5.88 | 11.08 | 0.82 | 4.39 | 1.74 | 1.79 | 5.07 | 286 | 4098265 |
| **base, mediana** | 5.92 | 11.08 | 0.83 | 4.42 | 1.74 | 1.79 | 5.07 | 286 | 4098265 |
| diferencia entre pasadas | 4.5 % | 4.9 % | 2.5 % | 7.2 % | 2.1 % | 4.7 % | 0.8 % | 1.2 % | 3.2 % |

