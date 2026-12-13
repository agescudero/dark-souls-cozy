# Progreso — diseno-rumes

## Pasos
- [x] 1. Anciano quieto — **aprobado por Álvaro** (CA1) — archivos: `arte/personajes/rume/rume_v1.py`, vistas `arte/previews/rume/anciano_*.png` y `comparativa.png`
- [x] 2. Mujer y artesano quietos — **aprobados por Álvaro** (CA2) — vistas `los_tres_*.png` (`-- trio`), `mujer_*.png`, `artesano_*.png`
- [x] 3. Rama en `animaciones_v3.py`, muelles y `reposo`
- [x] 4. `caminar`, `correr`, `saludar`, `hablar`, `magia`
- [x] 5. Holguras y hojas — **clips aprobados por Álvaro** (CA11) — `holguras.txt` (esta carpeta), `arte/previews/rume/clips_*.png`, `arte/exportados/rume_*/`
- [x] 6. Importar en el juego, maderas y telas
- [x] 7. `gestos`, `Figurante`, escenas, nodo `Rumes`, pruebas
- [x] 8. Actualizar el conocimiento
- [x] 9. Verificación final

## Conocimiento
- Fichas leídas: arte_reglas, arte, personajes, herramientas, pruebas, npc; docs mago_negro, sacerdote, realeza, biblia.

## Decisiones técnicas tomadas al implementar
- Medido: anciano 8.894 triángulos (límite 9.000), 1,34 m, cabeza 35 %; mujer 7.978 (límite 8.000), 1,34 m, 36 %;
  artesano 7.692, 1,24 m, 43 % contando el moño. No queda margen: para añadir hay que quitar.
- Para entrar en el límite se borran caras que no se ven (`_borrar_tapado`, `_sin_reverso`, `_placa`). El faldón conserva
  todos sus vértices porque `comprobar_choques.py` mide con ellos.
- Ajustes frente a los valores iniciales del SPEC: radio de la cara 0,223 (era 0,20), manos ×1,12 y nariz ×1,2.
- El borde del sombrero de las setas también brilla: desde la cámara del juego las láminas no se ven.
- La llama grande va en la falda, por detrás: más arriba la tapaba la melena.
- La mujer lleva un esqueleto más, `rig_trenzas`: necesita sus muelles en el paso 3.
- Clips en `clips_rume.py` (nuevo). `animaciones_v3.py` carga `clips_<carpeta>.py` para el mago negro y los Rumes.
- El cayado se anima por la contera (`CONTERA`): la vara se orienta de la contera al puño y se desliza dentro de él
  (caminar 7 cm, con la contera en el aire; magia 6 cm).
- `colision_barba` (nueva en `animaciones_v3.py`): barba y trenzas con grosor, y se apartan del brazo.
- Barba del artesano, 4 cm más adelante (se hundía 3 cm en el pecho). Las setas del hombro cuelgan del torso.
- `saludar`: la mano queda junto a la barba, no sobre el pecho: con un brazo sin codo atravesaría la barba.
- CA8 comprobado: holguras de rey, sacerdote, hechicero_oscuro y mago_negro idénticas antes y después.
- No se mide manga-tronco (la manga nace dentro del cuerpo); sí puños, manos y cayado.
- `Animador.zancadas` y `Deambulante.zancadas` (nuevas, 1 y 2 m por defecto): el paso del Rume mide 0,5 m y patinaba.
- `rume_musgo_osc` aclarado a `#3D4B2D`: en el juego salía negro.
- Pruebas validadas rompiéndolas: sin `magia`, final de `saludar` movido, `gestos` vacío, `reposo` sin bucle.

## Problemas abiertos
- `tutorial_combate1` falló una vez en la primera batería completa («en cuanto está de pie… sale Atacar») y pasó en las cuatro
  siguientes (tres sueltas, una completa). Mira un aviso un fotograma después del cambio: parece sensible a la carga.
- La batería tarda ≈ 290 s en este equipo, no los ≈ 60 s documentados; no se ha investigado.
- `juego/datos/textos.es.translation` sale cambiado en git y no es de esta tarea: averiguar por qué antes del commit.

## Última sesión
2026-12-13 — en el paso 6 (copiar a `juego/arte/rume/`, maderas y telas, importar, captura).
