# Progreso — mejora-realeza

## Pasos
- [x] 1. Rostro al kit (`kit.en_cabeza`, `placa_cabeza`, `pincelada`, `rostro`) + estándar en `docs/biblia_arte.md` («Rostros»)
  — archivos: arte/kit/kit.py, realeza_v1.py, docs/biblia_arte.md — comprobación: vista `cara` del rey y la reina idénticas
  píxel a píxel a las de antes (diferencia máx. 1/255).
- [x] 2. Faldón v1.2: pliegues (rey 12, reina 14; 3 puntos por pliegue), 16 cadenas × 3 huesos; `cadenas()` cuenta las
  cadenas del rig — archivos: realeza_v1.py, animaciones_v3.py.
- [x] 3. Medida tela–piernas en `comprobar_choques.py` (con la pieza, la altura y el ángulo del peor punto); defecto de la
  carrera corregido — validada rompiendo (zancada 1,0 sin cápsulas: −7,5 cm).
- [x] 4. Mangas con muelles (`_manga`, `rig_manga_R/L`, 6 × 2) en rey y reina + `colision_manga` + medida mangas–manos —
  validada rompiendo (manga de la reina estrechada: −0,3 cm).
- [x] 5. Capa del rey: 5 × 3, rigidez ×0,7, ondas verticales de 0,8 cm.
- [x] 6. Exportadas las cuatro variantes (copia de las anteriores en `arte/exportados/<v>/anterior/`), holguras ≥ 0,
  copiadas a `juego/arte/realeza/` e importadas. Hechicero comprobado (CA7).
- [x] 7. Tronos de madera: `arte/escenario/trono/trono_v1.py` (rey 1.592 y reina 1.664 triángulos), `.glb` en `juego/arte/trono/` con el acabado, escenas `trono_rey.tscn` y `trono_reina.tscn` (StaticBody3D, cajas de asiento y respaldo), nodo `Tronos` en `demo.tscn`, bloques de piedra quitados de `nivel.gd`.
- [x] 8. Guion `trono` ampliado (19 comprobaciones; validado quitando la colisión del asiento y la reina: 3 fallos), `modelos_con_acabado` validado quitando el import_script a un trono, documentación (realeza.md, biblia, CLAUDE.md, README, LEEME), `pruebas.bat` en verde.

## Decisiones técnicas tomadas al implementar
- **Alturas de los tronos**: asiento a 0,36 / 0,34 m (el SPEC proponía 0,45 / 0,42, ajustable): los personajes son cabezones de piernas cortas y a 0,45 el asiento les llegaba al pecho.
- **Zancada de la realeza al 45 %** (`ZANCADA_REALEZA` en `animaciones_v3.clave()`): con la del caballero, al correr la
  pierna giraba 45° y el torso se inclinaba 14°, y la punta del zapato subía hasta la cintura atravesando la falda. Con
  ropa larga se dan pasos cortos. Es la causa de fondo del defecto de la carrera.
- **Cono interior del faldón** (realeza): la tela no se hunde por dentro de su forma de reposo (al 92 %). Al correr, el
  torso inclinado hacía caer la tela de delante hacia el cuerpo y se arrugaba bajo el cinturón.
- **Primer hueso del faldón más firme**: rigidez `[0, 0.35, 0.07, 0.04]` en vez de `[0, 0.12, 0.06, 0.035]` (el SPEC lo
  daba como ajustable): la parte que sujeta el cinturón no se abre; lo blando es el bajo.
- **Cápsula del pie** aparte de la de la pierna, con medidas de cada personaje (`medidas()["pie"]`).
- **Manga del rey más corta** (7,5 cm): acaba encima del puño del guantelete; larga, el guantelete la atravesaba.
- **Triángulos**: para caber en 7.000 se bajó la resolución de hombreras, gemas y aro de la corona, filo de la hombrera
  y las mangas del rey (12 puntos). Rey 6.960, rey corrompido 6.636, reina y reina corrompida 6.748.
- La exportación de Blender no es idéntica byte a byte; para CA7 se compararon animaciones (20 clips, canal a canal,
  dif. ≤ 1e-5), mallas y holguras: iguales.

## Problemas abiertos
- (ninguno)

## Última sesión
2026-12-08 — terminada; falta que Álvaro valide (CA13).
