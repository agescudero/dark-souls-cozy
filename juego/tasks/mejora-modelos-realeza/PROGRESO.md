# Progreso — mejora-modelos-realeza

## Pasos
- [x] 1. Medir v1 y repartir triángulos (rey 6.960 · rey oscuro 6.636 · reina 6.748) — `DETALLE` 4 da ~10.000; el resto, accesorios.
- [x] 2. Entrega 1 — reyes y reinas: `arte/personajes/realeza/realeza_v2.py` (rey 15.584 · rey oscuro 14.716 · reinas 15.308);
  clips por `animaciones_v3.py` (ahora elige v2; `ARTE_V1=1` fuerza la v1); holguras iguales a la v1 (±0,1 cm);
  `.glb` v2 en `juego/arte/realeza/` (v1 borrados del juego; siguen en `arte/exportados/`); escenas, `maderas.gd`,
  `presupuesto_triangulos.gd` (fuera de `PENDIENTES`), pruebas unitarias renombradas. `pruebas.bat unitarias` en verde.
  **Pendiente: visto bueno de Álvaro a las hojas `arte/previews/realeza/v2/`.**
- [x] 3. Entrega 1 aprobada por Álvaro. Entrega 2 — capitán: `capitan_v2.py` (15.690; el caballero v3 daba 18.776, así que se baja `DETALLE_CUERPO` a 2,0 en vez de subir); holguras = las del caballero; `.glb` v2 en el juego, escena y presupuesto; unitarias en verde. Pendiente: visto bueno de Álvaro a `arte/previews/capitan/v2/`.
- [x] 4. Entrega 2 aprobada. Entrega 3 — sacerdote (15.572) y curandero (15.086): `sacerdote_v2.py`, `curandero_v2.py`, `DETALLE` 4 y accesorios; holguras = v1 (±0,2 cm); `.glb` v2, escenas, `maderas.gd`, presupuesto; unitarias en verde. Pendiente: visto bueno de Álvaro a `arte/previews/{sacerdote,curandero}/v2/`.
- [x] 5. Fichas y `arte.md` (realeza, capitán, sacerdote, curandero).
- [ ] 6. `pruebas.bat cambios`.

## Conocimiento
- Fichas leídas: `arte_reglas.md`, `arte.md`, `docs/realeza.md`.
- Fichas actualizadas: `arte.md` (realeza_v2, `ARTE_V1`), `docs/realeza.md` (v2, triángulos).

## Decisiones técnicas tomadas al implementar
- `animaciones_v3.py`: la versión de la realeza se elige con `_v` (2 salvo `ARTE_V1`); para sacerdote y curandero habrá
  que ampliar la condición `_carpeta not in ("realeza",)`.
- Previews de la v2 en `arte/previews/realeza/v2/` para no pisar las de la v1.
- Las gemas de la cintura de la reina, empotradas a r = 14,6 cm (a 15 cm rozaban la mano al correr).

## Problemas abiertos
- Ninguno.

## Última sesión
2026-12-19 — entrega 1 terminada y verde en unitarias; a la espera del visto bueno de Álvaro antes del capitán.

## Decisiones añadidas (sesión 2)
- Pelo de rey y reina: mechones en punta (`kit.tiras_pelo(mechones=True)`) + textura `hebras.png` (`Maderas.PELOS`).
  Rey oscuro: barba como la del sabio y boca en ceño (`kit.rostro(ceno=True)`); reina oscura: ojos que brillan;
  corona de la reina sabia: oro platino metálico sin emisión (a petición de Álvaro).
- Capitán: el cuerpo del caballero v3 daba 18.776; `capitan_v2.py` lo construye con `DETALLE_CUERPO` 2,0 → 15.690.
- Pendiente de decidir con Álvaro: ¿hebras también para la barba y el pelo del curandero (hoy tiras lisas)?
