# Progreso — animacion-despertar

## Pasos
- [x] 1. Los 4 clips (`despertar` 96 f, `levantarse_dificil` 96 f, `cojear` 36 f en bucle, `lamentar` 72 f) en `animaciones_v3.py`, medidos y `.glb` regenerado y copiado a `juego/arte/caballero/` — archivos: `arte/personajes/caballero/animaciones_v3.py`, `comprobar_choques.py`, `arte/kit/hoja_png.py` (nuevo) — pruebas: `comprobar_choques.py` (manos–cabeza ≥ 0)
- [x] 2. **PUNTO DE CONTROL: Álvaro valida los clips** (hojas en `recursos/`). Sin su visto bueno no se sigue.
- [x] 3. `EstadoJuego.despertar_visto` + unitaria
- [x] 4. `TutorialInicio`: la cinemática por fases
- [x] 5. Sonido
- [x] 6. Adaptar `tutorial_inicio` y pruebas
- [x] 7. Capturas/GIF en el juego
- [x] 8. Actualizar el conocimiento
- [x] 9. Verificación final (`pruebas.bat cambios`)

## Conocimiento
- Fichas leídas: `mecanicas/tutorial.md`, `mecanicas/camara_y_fijado.md`, `estructura/escenario_niveles.md`, `estructura/arte.md`, `estructura/arte_reglas.md`.
- Fichas actualizadas o creadas: `mecanicas/tutorial.md`, `mecanicas/INDICE.md`, `estructura/escenario_niveles.md`, `estructura/pruebas.md`, `estructura/nucleo.md`, `estructura/arte.md`, `estructura/arte_reglas.md`, `audio/LEEME.md`

## Decisiones técnicas tomadas al implementar
- **La mano no llega al hombro:** con la cabeza ≈ 50 % de la altura, la mano izquierda a la parte alta del hombro derecho se metía 10 cm en el cráneo/gola. `HOMBRO = br(-0.75, -0.5, -0.5)` la deja agarrando el pecho/hombro derecho por delante (holgura ≥ 0,2 cm) y la cabeza va solo algo gacha (`CAB = 3`). Más arriba o con más cabeceo, se mete en la gola.
- `cojear` usa `suelo: True` en todas sus claves (el balanceo lateral de 7° hundía el escarpe 3–6 cm). La cojera se lee por el balanceo (roll del tronco y de la raíz) y el paso corto de la izquierda; el hundimiento vertical se dejó mínimo.
- La cámara del juego (SE) ve al caballero **por detrás y a su derecha** al andar hacia el norte: la mano izquierda cruzada queda tapada por la capa y la hombrera; se lee mejor desde el frente o el perfil. Se le dice a Álvaro.
- Armas aparcadas (`HOJA_APARCADA`, `ESCUDO_APARCADO`) en los 4 clips; los renders las ocultan (`_sin_armas`). `comprobar_choques.py` mide estos clips con `medir_memorial` (manos–cabeza, manos–suelo, cuerpo–suelo), no con escudo–yelmo (el escudo, oculto en el juego, sí se cruza).
- Herramientas de iteración añadidas (variables de entorno en `animaciones_v3.py`, solo para renders): `SOLO=<clips>` (sin exportar; ≈ 6 s), `PASO`, `ELEV`, `RES`, `ESCALA`, `AZIMUT`; `arte/kit/hoja_png.py` hace la hoja de contactos con el Python de Blender.
- Medidas (cm): despertar manos–cabeza 5,0 / cuerpo–suelo +0,9; levantarse_dificil 0,3 / −0,0 (puntera); cojear 0,2 / +0,3; lamentar 0,6 / +0,2.

## Problemas abiertos
- CA7 (a ojo, jugando) pendiente de Álvaro. `esperanza_enemigos` y `tutorial_combate1` fallaron una vez con 4 guiones a la vez y pasan solos y en la tanda siguiente (intermitencia por carga).
- `animaciones_v3.py` y `comprobar_choques.py` aún no mencionan los clips nuevos en `ia/conocimiento/estructura/arte.md` (se hace en el paso 8).

## Última sesión
2026-12-21 — todo implementado; batería en verde. Falta `/game-commit`.
