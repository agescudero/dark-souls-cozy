# Progreso — capitan

## Pasos
- [x] 1. Modelo `capitan_v1.py` y vistas previas — archivos: `arte/personajes/capitan/capitan_v1.py`,
  `arte/personajes/caballero/caballero_v3.py` (penacho a función) — vistas en `arte/previews/capitan/`.
- [x] 2. Rama `capitan` en `animaciones_v3.py` y `.glb` con los 20 clips — `lanzar` y `ataque_caida` también se
  exportan para el capitán.
- [x] 3. Holguras en `comprobar_choques.py` (línea `[capitán]`), validadas rompiendo (cordón dentro de la hombrera:
  −6,6 cm). Quedan negativos: ver «Problemas abiertos».
- [x] 4. Juego: `juego/arte/capitan/capitan_v1_animado.glb` (+ `.import` con `importar_personaje.gd`),
  `juego/escenas/capitan.tscn`, nodo `Guardia/Capitan` en `demo.tscn`.
- [x] 5. Pruebas: `juego/pruebas/guiones/trono.gd` ampliado (validado rompiéndolo dos veces); `pruebas.bat` en verde.
- [x] 6. Documentación (`docs/capitan.md`, `CLAUDE.md`, `juego/README.md`, `docs/biblia_arte.md`,
  `juego/pruebas/LEEME.md`) y capturas (`arte/previews/capitan/juego/`).

## Decisiones técnicas tomadas al implementar
- El penacho del caballero pasa a una función `caballero_v3.penacho(cabeza, mat, mat_mechon, grosor, largo, mechones,
  lados_mechon)`. Con los valores por defecto el caballero sale idéntico: huella antes y después = 4.904 triángulos y
  el mismo hash de todos los vértices en el mundo (`8a3a6aa1…`), 68 objetos.
- Raíz del capitán: `Capitan` (no `Caballero`). Materiales nuevos con prefijo `capitan_`: el juego tiñe `granate`.
- Laurel: hojas 5,6 × 2,2 cm, 11 por lado (con las primeras, de 4 cm y 8 por lado, parecía un alambre con ramitas).
- Charreteras: con la placa centrada en el hombro no se veían (las tapaba la cabeza) y, inclinadas 20°, su borde de
  dentro se metía en la cabeza. Ahora: 8 cm hacia fuera, 8° de inclinación, cubren la mitad de fuera del hombro.
- Banda en tres tramos y fina (1,1 cm), sin bisel: el pomo se apoya en el costado del pecho (diagnosticado: entra
  por detrás del frente del peto). El bisel costaba ~150 triángulos.
- Cordón en el broche izquierdo (desviación del SPEC): en el derecho lo atravesaba el pomo en saltar, lanzar y rodar.
- Medida de holguras «en exceso» sobre los cruces del caballero (desviación de CA5; ver `docs/capitan.md`).
- Foto del guion `trono`: `05_capitan.png`, con el caballero al lado para compararlos.

## Problemas abiertos
- **Roces con las armas que quedan** — ACEPTADOS por Álvaro (2026-12-08). En cm, en un fotograma:
  `atacar_3` −1,0 y `atacar_4` −0,3 (pomo–tramo derecho de la banda: el pomo se apoya justo donde nace la banda en el
  hombro); `rodar` −1,1 (raíz de un fleco de la charretera izquierda–borde del escudo: acortar los flecos no cambió
  nada); `caer_bocabajo` −0,3 (borla–escudo). Opciones: aceptarlos; quitar el tramo derecho de la banda (acabaría en
  el broche); quitar los flecos de fuera de la charretera izquierda.
- **Charreteras–cabeza** — ACEPTADO por Álvaro (2026-12-08). Hasta −4,9 cm sobre la hombrera al subir el brazo (`guardia`, `ataque_caida`,
  `atacar_5`, `caer_bocabajo`): quedan dentro del casco, sin asomar. Inherente a llevar algo encima de la hombrera.

## Última sesión
2026-12-08 — implementada. Álvaro acepta los roces (CA5); falta que valide CA6 y CA7 jugando.
