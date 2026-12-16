# Progreso — t2-atmosfera

## Pasos
- [x] 1. Línea base (2026-12-16, con ventana, 1920×1061, dos tiradas) — `tutorial_rendimiento` imprime ahora el arranque.
  - Arranque (ms desde que abre el motor hasta que empieza el guion): **5305 / 4982**.
  - fps medios: campamento 160/152 · ruinas 167/160 · costura 174/170 · plaza 179/176 · escalinata 180/180 · foso 180/180
    (tope del monitor: 180).
- [x] 2. Extraer `Atmosfera` de `AtmosferaTutorial` — nuevo: `atmosfera.gd`; tocados: `atmosfera_tutorial.gd`,
  `poblado_rume.gd` (`Atmosfera.quad`). `tutorial_atmosfera` en verde sin tocar sus comprobaciones.
- [x] 3. Atrio completo + captura. Parada hecha: enseñado a Álvaro con 4 capturas y 4 dudas (haz tímido, caballero oscuro
  bajo el arco, árbol que se confunde con el bosque, losas del kit descartadas). Su respuesta (2026-12-16): **«Lo doy por
  bueno, puedes seguir»**. Sin cambios al look: se aplica tal cual al resto.
  - Archivos: nuevos `atmosfera_ruinas.gd`, `vegetacion_ruinas.gd`, `mapa_ruinas_atmosfera.gd`, guion `t2_atmosfera` (de momento
    fotos del atrio y 1 comprobación); tocados `decorado_ruinas.gd`, `desvios_ruinas.gd` (solo E1), `mapa_ruinas.gd`,
    `tramo_ruinas.gd`, `suelo_tutorial.gdshader` (uniform `mas_musgo`, 0 en el tramo 1), `cobertura.txt`.
  - Capturas: `arte/previews/tutorial_02/atmosfera/atrio/`.
  - En verde: unitarias, `t2_atmosfera`, `t2_recorrido`, `t2_limites`, `t2_exploracion`, `tutorial_atmosfera`, `tutorial_decorado`.
  - Sin medir aún: fps con los cambios.
- [x] 4. Resto del decorado, E2–E5, `t2_exploracion` adaptado (validado quitando el «Observar» de E2).
- [x] 5. Resto de la luz: haces, `LuzParpadeo`, niebla por altura.
- [x] 6. Partículas y nieblas locales. En el foso hizo falta el plan B: plano negro `TapaFoso`.
- [x] 7. Resto de la vegetación.
- [x] 8. Fogonazo, `LuzConjuro`, transiciones. En (102,6, 13, 15) con 9 m solo cambiaba el 1,2 % de la pantalla desde ⑭:
  movido a (98, 13, 14) con 13 m → 23 % desde ⑭, 20 % desde ⑮.
- [x] 9. Emisores + `docs/niveles/tutorial_02_audio.md`.
- [x] 10. `t2_atmosfera` completo (con ventana añade: fogonazo visible en ⑭/⑮ y luminancia del foso) y rendimiento ampliado.
  - Código final, con ventana, 1920×1061, fps medios: campamento 144 · ruinas 144 · costura 155 · plaza 170 · escalinata 128 ·
    foso 157 · atrio 152 · hornacina 168 · D2 167 · patio 173 · pasaje 154 · galería 143 · terraza 142 · antesala 142 ·
    combate de los magos 177.
  - Arranque: **5331 ms** (línea base 5305 / 4982).
  - Validado rompiendo el código: sombra en una antorcha, `LuzConjuro` viva al morir, fogonazo tras la cinemática,
    `Environment` compartido, stream en un emisor mudo, sin silencio final, `TapaFoso` gris (luminancia 0,62).
- [x] 11. Fotos por beat y hoja: `arte/previews/tutorial_02/atmosfera/` (`hoja_beats.png`); tramo 1 contra `main`:
  `comparacion_tramo1.png`.
- [x] 12. Conocimiento actualizado.
- [x] 13. Verificación final: `pruebas.bat cambios`.

## Conocimiento
- Fichas leídas: acabado_visual, sonido, escenario_tramos, escenario_niveles (Tutorial), escenario_objetos, pruebas.
- Fichas actualizadas: acabado_visual, sonido, índice de mecánicas; estructura: escenario_niveles, escenario_tramos,
  escenario_objetos, personajes, nucleo, pruebas. También `juego/pruebas/LEEME.md`.

## Decisiones técnicas tomadas al implementar
- Los datos nuevos van en `MapaRuinasAtmosfera`.
- Haces, luciérnagas y luces cálidas del tramo 2, en grupos propios `*_ruinas` (`tutorial_atmosfera` cuenta los del tramo 1;
  `LuzParpadeo.grupo` es exportado).
- Losas `losa_a/b/c` descartadas (parecen manchas). El musgo de juntas va con `mas_musgo = 0.6`.
- Muros del foso: conservan el choque del greybox y se visten con piezas del kit estiradas.
- Muro de contención: material `drazgo_verde_osc` (el claro parecía camuflaje).
- Peldaños del kit inclinados sobre la rampa, sin choque. Relieve sin choque, para no estrechar el pasaje.
- Los braseros de la sala del foso no se ven hasta `cinematica_foso_vista`.
- `EsqueletoMago.conjurando()` no usa `esta_vivo()`: es falso en `Estado.GUION` y la cinemática se quedaría sin luz.
- `Sonidos.crear_emisor()` nuevo, sin bucle, para las explosiones del fogonazo.

## Problemas abiertos
- CA14: falta que Álvaro lo juegue.

## Última sesión
2026-12-16 — implementación completa. Siguiente: validación de Álvaro y `/game-commit t2-atmosfera`.

## Revisión de Álvaro (2026-12-16, después de jugarlo)
- Tres cambios pedidos: escaleras que parezcan escaleras, luciérnagas en el camino principal (y la columna sin árboles
  delante) y muro de contención en ruinas. Hechos; antes/después en `arte/previews/tutorial_02/atmosfera/revision_antes_despues.png`.
- Los «troncos partidos» del muro eran raíces con alturas fijas sobre una coronación inclinada: quitadas.
