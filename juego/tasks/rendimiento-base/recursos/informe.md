# Medición base de rendimiento

- Fecha: 2026-12-25 00:51:44 · commit `12ac906-dirty`
- CPU: AMD Ryzen 7 7800X3D 8-Core Processor · GPU: NVIDIA GeForce RTX 4060 (NVIDIA 32.0.16.1088) · Godot 4.7.2-stable (official)
- Plan de energía: Alto rendimiento
- 1920×1080 sin bordes, sin vsync. Tiempos en ms, mediana de 3 pasadas.

## Conclusión (escrita a mano sobre la tanda; relanzar `rendimiento.bat` la borra)

- **Ms medios:** se repiten en los cinco puntos, editor y exportado (diferencia máxima 8,1 %).
- **p99:** no se repite en la cámara de la llama (exportado 28 %) ni en el ejército desde el editor (31 %; el exportado,
  8 %). Posible causa, sin demostrar: la pelea va en tiempo real y cada pasada sucede distinta.
- **Los personajes:** causa clara solo en el ejército (58 %). La aldea (34 %; 29 % en la primera tanda) y la cámara
  (29 %) están en el borde del umbral del 30 %. En poblado y panorámica no lo son (12 %).
- **Cámara de la llama:** sin personajes quedan 7,7 ms, con 7,2 de GPU: es el escenario (6,6 millones de triángulos).
- **Gráfica integrada:** entre 52 y 163 ms en los cinco puntos, casi todo GPU. En un equipo así lo primero que limita
  no son los personajes.
- **«Fallos» de la cámara (al final):** la comprobación exigía los nueve esqueletos en pie al acabar los 30 s y alguno
  cae (visto en dos pasadas aparte: fase 1, sin daño al caballero). Ya corregida; la tanda no se ha repetido por esto.

## Resumen

| punto | ms medios | p99 | limita | ahorro sin personajes | ¿son los personajes? | ¿se repite? |
|---|---|---|---|---|---|---|
| aldea | 5.44 | 7.20 | CPU | 34 % | sí | sí |
| camara_llama | 10.84 | 18.49 | CPU | 29 % | **no** | no: exportado: p99 (28 %), editor: p99 (23 %), editor: física/fotograma (12 %) |
| ejercito | 10.35 | 15.11 | CPU | 58 % | sí | no: editor: p99 (31 %), editor: física/fotograma (11 %) |
| poblado_rume | 5.23 | 7.68 | mixto | 12 % | **no** | sí |
| panoramica | 3.78 | 7.39 | GPU | 12 % | **no** | sí |

## aldea

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 5.44 | 7.20 | 1.72 | 3.63 | 2.27 | 0.60 | 1.85 | 1483 | 378723 |
| base, pasada 2 | 5.41 | 7.03 | 1.74 | 3.57 | 2.25 | 0.59 | 1.82 | 1483 | 378724 |
| base, pasada 3 | 5.48 | 7.21 | 1.74 | 3.57 | 2.29 | 0.61 | 1.85 | 1483 | 378732 |
| **base, mediana** | 5.44 | 7.20 | 1.74 | 3.57 | 2.27 | 0.60 | 1.85 | 1483 | 378724 |
| diferencia entre pasadas | 1.2 % | 2.5 % | 0.6 % | 1.7 % | 1.5 % | 2.8 % | 1.6 % | 0.0 % | 0.0 % |
| sin_personajes (-34 % ms) | 3.58 | 4.12 | 0.40 | 3.14 | 0.12 | 0.01 | 0.02 | 487 | 49274 |
| ocultos (-33 % ms) | 3.65 | 5.23 | 0.54 | 3.11 | 1.87 | 0.28 | 1.26 | 487 | 49274 |
| sin_animar (-26 % ms) | 4.04 | 6.10 | 1.03 | 3.58 | 0.25 | 0.46 | 1.91 | 1483 | 378693 |
| sin_sombras (-1 % ms) | 5.38 | 7.52 | 1.57 | 3.31 | 2.38 | 0.62 | 1.91 | 717 | 154454 |
| media_resolucion (-0 % ms) | 5.43 | 7.08 | 1.71 | 1.75 | 2.28 | 0.60 | 1.85 | 1483 | 378699 |

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 6.25 | 7.95 | 1.91 | 3.62 | 2.61 | 0.81 | 2.16 | 1483 | 378713 |
| base, pasada 2 | 6.32 | 8.42 | 1.94 | 3.63 | 2.62 | 0.83 | 2.18 | 1483 | 378683 |
| base, pasada 3 | 6.13 | 7.82 | 1.89 | 3.57 | 2.55 | 0.78 | 2.12 | 1483 | 378716 |
| **base, mediana** | 6.25 | 7.95 | 1.91 | 3.62 | 2.61 | 0.81 | 2.16 | 1483 | 378713 |
| diferencia entre pasadas | 3.1 % | 7.6 % | 2.7 % | 1.8 % | 2.9 % | 6.0 % | 2.9 % | 0.0 % | 0.0 % |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 81.07 | 84.96 | 2.08 | 79.74 | 2.61 | 7.54 | 1.55 | 1483 | 378679 |

## camara_llama

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 10.84 | 18.49 | 3.71 | 7.38 | 2.80 | 3.22 | 4.96 | 3370 | 7324771 |
| base, pasada 2 | 10.57 | 14.33 | 3.65 | 7.44 | 2.73 | 3.08 | 4.86 | 3411 | 7328636 |
| base, pasada 3 | 11.14 | 19.53 | 3.80 | 7.47 | 2.86 | 3.38 | 5.06 | 3358 | 7338195 |
| **base, mediana** | 10.84 | 18.49 | 3.71 | 7.44 | 2.80 | 3.22 | 4.96 | 3370 | 7328636 |
| diferencia entre pasadas | 5.3 % | 28.2 % | 4.2 % | 1.2 % | 4.8 % | 9.2 % | 3.9 % | 1.6 % | 0.2 % |
| sin_personajes (-29 % ms) | 7.73 | 9.16 | 0.69 | 7.22 | 0.52 | 0.28 | 0.61 | 556 | 6587036 |
| ocultos (-28 % ms) | 7.78 | 12.43 | 0.78 | 7.19 | 2.03 | 1.90 | 4.06 | 581 | 6953887 |
| sin_animar (-24 % ms) | 8.26 | 14.62 | 2.22 | 7.44 | 0.60 | 2.49 | 5.02 | 3351 | 7338334 |
| sin_sombras (-13 % ms) | 9.40 | 16.46 | 2.80 | 6.45 | 2.88 | 2.78 | 4.93 | 1182 | 1572028 |
| media_resolucion (-4 % ms) | 10.46 | 14.43 | 3.62 | 4.08 | 2.72 | 3.08 | 4.90 | 3341 | 7340301 |

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 12.44 | 16.90 | 3.93 | 7.47 | 3.23 | 4.21 | 5.64 | 3398 | 7330697 |
| base, pasada 2 | 12.74 | 20.48 | 4.02 | 7.49 | 3.29 | 4.36 | 5.71 | 3430 | 7332384 |
| base, pasada 3 | 11.73 | 16.53 | 3.74 | 7.27 | 3.09 | 3.86 | 5.49 | 3385 | 7328270 |
| **base, mediana** | 12.44 | 16.90 | 3.93 | 7.47 | 3.23 | 4.21 | 5.64 | 3398 | 7330697 |
| diferencia entre pasadas | 8.1 % | 23.4 % | 7.2 % | 3.0 % | 6.3 % | 11.8 % | 3.8 % | 1.3 % | 0.1 % |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 163.40 | 312.21 | 5.34 | 160.71 | 3.74 | 37.20 | 4.65 | 3425 | 7331264 |

## ejercito

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 10.58 | 15.11 | 3.32 | 4.12 | 2.88 | 3.58 | 5.64 | 1975 | 3948298 |
| base, pasada 2 | 10.12 | 14.02 | 3.19 | 4.16 | 2.78 | 3.38 | 5.57 | 1978 | 3890043 |
| base, pasada 3 | 10.35 | 15.23 | 3.28 | 4.12 | 2.81 | 3.48 | 5.60 | 1968 | 3851756 |
| **base, mediana** | 10.35 | 15.11 | 3.28 | 4.12 | 2.81 | 3.48 | 5.60 | 1975 | 3890043 |
| diferencia entre pasadas | 4.5 % | 8.0 % | 4.1 % | 1.0 % | 3.9 % | 5.6 % | 1.2 % | 0.5 % | 2.5 % |
| sin_personajes (-58 % ms) | 4.34 | 6.35 | 0.54 | 3.86 | 0.86 | 0.26 | 1.02 | 436 | 3001034 |
| ocultos (-48 % ms) | 5.38 | 11.15 | 0.63 | 3.76 | 2.07 | 1.50 | 4.68 | 436 | 3001035 |
| sin_animar (-40 % ms) | 6.18 | 14.69 | 2.02 | 4.11 | 0.55 | 2.12 | 5.72 | 1965 | 3881128 |
| sin_sombras (-8 % ms) | 9.54 | 16.89 | 2.56 | 3.43 | 3.00 | 3.29 | 5.74 | 629 | 835726 |
| media_resolucion (+1 % ms) | 10.42 | 14.65 | 3.30 | 3.34 | 2.84 | 3.50 | 5.60 | 1964 | 3850081 |

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 12.16 | 16.64 | 3.44 | 4.37 | 3.24 | 4.70 | 6.44 | 1949 | 3881034 |
| base, pasada 2 | 12.90 | 22.34 | 3.62 | 4.35 | 3.35 | 5.14 | 6.64 | 1973 | 3861299 |
| base, pasada 3 | 11.98 | 18.45 | 3.41 | 4.36 | 3.18 | 4.60 | 6.40 | 1956 | 3868985 |
| **base, mediana** | 12.16 | 18.45 | 3.44 | 4.36 | 3.24 | 4.70 | 6.44 | 1956 | 3868985 |
| diferencia entre pasadas | 7.6 % | 30.9 % | 6.2 % | 0.4 % | 5.4 % | 11.4 % | 3.7 % | 1.2 % | 0.5 % |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 75.07 | 83.56 | 3.85 | 73.75 | 3.20 | 23.22 | 5.15 | 2006 | 3921599 |

## poblado_rume

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 5.24 | 7.68 | 1.66 | 4.44 | 1.66 | 0.65 | 2.05 | 1541 | 147609 |
| base, pasada 2 | 5.15 | 7.26 | 1.64 | 4.38 | 1.65 | 0.61 | 1.98 | 1541 | 147609 |
| base, pasada 3 | 5.23 | 7.68 | 1.66 | 4.42 | 1.66 | 0.64 | 2.03 | 1541 | 147609 |
| **base, mediana** | 5.23 | 7.68 | 1.66 | 4.42 | 1.66 | 0.64 | 2.03 | 1541 | 147609 |
| diferencia entre pasadas | 1.8 % | 5.5 % | 0.9 % | 1.4 % | 0.7 % | 5.3 % | 3.5 % | 0.0 % | 0.0 % |
| sin_personajes (-12 % ms) | 4.61 | 5.26 | 0.32 | 4.15 | 0.12 | 0.01 | 0.03 | 193 | 86597 |
| ocultos (-11 % ms) | 4.63 | 6.98 | 0.40 | 4.17 | 1.38 | 0.42 | 1.54 | 193 | 86597 |
| sin_animar (-6 % ms) | 4.93 | 7.75 | 1.08 | 4.46 | 0.26 | 0.64 | 2.16 | 1541 | 147609 |
| sin_sombras (-5 % ms) | 4.99 | 7.28 | 1.49 | 4.15 | 1.74 | 0.62 | 2.07 | 798 | 96543 |
| media_resolucion (-11 % ms) | 4.68 | 6.60 | 1.62 | 1.95 | 1.63 | 0.56 | 1.99 | 1541 | 147609 |

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 5.41 | 7.42 | 1.77 | 4.35 | 1.88 | 0.74 | 2.29 | 1541 | 147609 |
| base, pasada 2 | 5.52 | 7.67 | 1.79 | 4.45 | 1.90 | 0.77 | 2.34 | 1541 | 147609 |
| base, pasada 3 | 5.33 | 7.34 | 1.77 | 4.32 | 1.85 | 0.72 | 2.25 | 1541 | 147609 |
| **base, mediana** | 5.41 | 7.42 | 1.77 | 4.35 | 1.88 | 0.74 | 2.29 | 1541 | 147609 |
| diferencia entre pasadas | 3.5 % | 4.4 % | 1.2 % | 3.1 % | 2.3 % | 7.1 % | 3.6 % | 0.0 % | 0.0 % |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 107.20 | 110.36 | 2.09 | 105.58 | 1.90 | 10.71 | 1.66 | 1541 | 147609 |

## panoramica

### Exportado

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 3.81 | 7.53 | 0.29 | 2.87 | 1.53 | 0.79 | 3.46 | 69 | 218869 |
| base, pasada 2 | 3.78 | 7.29 | 0.28 | 2.87 | 1.52 | 0.76 | 3.37 | 69 | 218901 |
| base, pasada 3 | 3.78 | 7.39 | 0.28 | 2.86 | 1.51 | 0.77 | 3.39 | 69 | 218904 |
| **base, mediana** | 3.78 | 7.39 | 0.28 | 2.87 | 1.52 | 0.77 | 3.39 | 69 | 218901 |
| diferencia entre pasadas | 0.9 % | 3.3 % | 1.8 % | 0.2 % | 1.7 % | 3.6 % | 2.7 % | 0.0 % | 0.0 % |
| sin_personajes (-12 % ms) | 3.33 | 4.25 | 0.20 | 2.88 | 0.32 | 0.11 | 0.56 | 68 | 218312 |
| ocultos (+3 % ms) | 3.88 | 8.37 | 0.25 | 2.87 | 1.63 | 0.79 | 3.38 | 68 | 218403 |
| sin_animar (-6 % ms) | 3.54 | 7.84 | 0.22 | 2.87 | 0.42 | 0.74 | 3.46 | 69 | 218926 |
| sin_sombras (-3 % ms) | 3.66 | 7.73 | 0.24 | 2.68 | 1.61 | 0.74 | 3.37 | 38 | 115906 |
| media_resolucion (-33 % ms) | 2.54 | 5.89 | 0.29 | 1.35 | 1.48 | 0.50 | 3.31 | 69 | 218858 |

### Desde el editor

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| base, pasada 1 | 3.97 | 7.75 | 0.32 | 2.87 | 1.70 | 0.91 | 3.83 | 69 | 218921 |
| base, pasada 2 | 4.07 | 8.36 | 0.33 | 2.91 | 1.75 | 0.95 | 3.91 | 69 | 218899 |
| base, pasada 3 | 3.94 | 7.66 | 0.31 | 2.85 | 1.70 | 0.90 | 3.81 | 69 | 218877 |
| **base, mediana** | 3.97 | 7.75 | 0.32 | 2.87 | 1.70 | 0.91 | 3.83 | 69 | 218899 |
| diferencia entre pasadas | 3.2 % | 9.1 % | 4.1 % | 2.1 % | 2.9 % | 6.0 % | 2.7 % | 0.0 % | 0.0 % |

### Gráfica integrada (exportado)

| medida | ms medios | p99 | CPU render | GPU | proceso | física/fotograma | física/tic | draw calls | triángulos |
|---|---|---|---|---|---|---|---|---|---|
| **base, mediana** | 51.68 | 57.89 | 0.33 | 50.31 | 1.73 | 11.15 | 3.59 | 69 | 219007 |

## Fallos

- exportado · camara_llama · base · pasada 1: el punto no se montó como toca
- exportado · camara_llama · base · pasada 2: el punto no se montó como toca
- editor · camara_llama · base · pasada 2: el punto no se montó como toca
- exportado · camara_llama · base · pasada 3: el punto no se montó como toca
- camara_llama: las pasadas difieren de más en exportado: p99 (28 %), editor: p99 (23 %), editor: física/fotograma (12 %)
- ejercito: las pasadas difieren de más en editor: p99 (31 %), editor: física/fotograma (11 %)
