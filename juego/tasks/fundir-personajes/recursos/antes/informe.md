# Medición base de rendimiento

- Fecha: 2026-12-25 12:44:01 · commit `8e4a235`
- CPU: AMD Ryzen 7 7800X3D 8-Core Processor · GPU: NVIDIA GeForce RTX 4060 (NVIDIA 32.0.16.1088) · Godot 4.7.2-stable (official)
- Plan de energía: Alto rendimiento
- 1920×1080 sin bordes, sin vsync. Tiempos en ms, mediana de 3 pasadas.

## Resumen

| punto | ms medios | p99 | limita | ahorro sin personajes | ¿son los personajes? | ¿se repite? |
|---|---|---|---|---|---|---|
| aldea | 6.08 | 7.72 | ? | ? | ? | sí |
| camara_llama | 11.48 | 14.73 | ? | ? | ? | sí |
| ejercito | 11.66 | 15.11 | ? | ? | ? | no: editor: p99 (30 %) |

## aldea

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 6.08 | 7.75 | 1.87 | 3.56 | 2.54 | 0.77 | 2.11 | 1483 | 378696 |
| base, pasada 2 | 6.09 | 7.71 | 1.87 | 3.56 | 2.54 | 0.77 | 2.12 | 1483 | 378704 |
| base, pasada 3 | 6.06 | 7.72 | 1.87 | 3.56 | 2.53 | 0.76 | 2.10 | 1483 | 378712 |
| **base, mediana** | 6.08 | 7.72 | 1.87 | 3.56 | 2.54 | 0.77 | 2.11 | 1483 | 378704 |
| diferencia entre pasadas | 0.5 % | 0.5 % | 0.3 % | 0.1 % | 0.5 % | 1.6 % | 1.1 % | 0.0 % | 0.0 % |

## camara_llama

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 11.62 | 14.73 | 3.70 | 7.28 | 3.09 | 3.79 | 5.44 | 3383 | 7341824 |
| base, pasada 2 | 11.45 | 14.57 | 3.66 | 7.26 | 3.05 | 3.69 | 5.38 | 3374 | 7327157 |
| base, pasada 3 | 11.48 | 14.73 | 3.67 | 7.28 | 3.05 | 3.72 | 5.41 | 3366 | 7339049 |
| **base, mediana** | 11.48 | 14.73 | 3.67 | 7.28 | 3.05 | 3.72 | 5.41 | 3374 | 7339049 |
| diferencia entre pasadas | 1.4 % | 1.1 % | 1.0 % | 0.3 % | 1.2 % | 2.6 % | 1.2 % | 0.5 % | 0.2 % |

## ejercito

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 11.53 | 14.83 | 3.32 | 4.26 | 3.12 | 4.31 | 6.23 | 1981 | 3878500 |
| base, pasada 2 | 11.77 | 19.33 | 3.38 | 4.30 | 3.18 | 4.44 | 6.29 | 1971 | 3965316 |
| base, pasada 3 | 11.66 | 15.11 | 3.36 | 4.30 | 3.14 | 4.38 | 6.26 | 1979 | 3931932 |
| **base, mediana** | 11.66 | 15.11 | 3.36 | 4.30 | 3.14 | 4.38 | 6.26 | 1979 | 3931932 |
| diferencia entre pasadas | 2.1 % | 29.8 % | 1.7 % | 1.0 % | 1.8 % | 3.0 % | 0.9 % | 0.5 % | 2.2 % |

## Fallos

- ejercito: las pasadas difieren de más en editor: p99 (30 %)
