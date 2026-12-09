# Progreso — mago-v2

## Pasos
- [x] 1. Separar la v1 — archivos: `animaciones_v3.py` (rama `mago_enemigo`: raíz `MagoEnemigo`, 20 clips),
  `hechicero_v1.py` (`solo_mago()`, `baston()` sacado a función sin cambiar el resultado, `-- enemigo` para las
  vistas), `comprobar_choques.py` (sin espada ni arco: solo holguras del hechicero) — salida:
  `arte/exportados/mago_enemigo/mago_enemigo_v1_animado.glb` (20 clips; mallas: solo `mago_*`, `baston_*` y
  `capa_tela` en granate), vistas en `arte/previews/mago_enemigo/`.
  - Holguras de los 11 clips de túnica iguales a la tabla de `docs/hechicero.md` (±0,2 cm; `sombrero–suelo` en
    `caer_bocabajo` 1,3 frente a 0,1: la tabla es anterior al suavizado). Todas ≥ 0.
- [x] 2. Kit de tela: ya lo hizo `sacerdote-curandero-oscuro` (`kit.faldon`, `kit.manga`, `kit.capa_larga`...).
- [~] 3. Modelo v2 — `arte/personajes/caballero/hechicero_v2.py`; vistas `arte/previews/hechicero/v2_*.png` y
  `comparativa_v1_v2.png`. 5.340 triángulos con la túnica (piezas `mago_*` y bastón). **Esperando el visto bueno de
  Álvaro antes de animar** (lo pide el plan).
- [ ] 4. Animación v2.
- [ ] 5. Juego.
- [ ] 6. Cierre.

## Decisiones técnicas tomadas al implementar
- `mago_enemigo`: las mallas del caballero se borran justo antes de exportar, no al construir. Los clips apoyan el
  cuerpo en el suelo con ellas (`min_z`); borrándolas antes, `rodar` y `caer_bocabajo` metían el sombrero bajo el
  suelo.
- Caída del cinturón: 11 cm (el SPEC decía ≈ 25 cm, pero de la cintura al bajo el faldón solo mide 18 cm).
- Faldón con abertura: es una banda que da la vuelta y empieza y acaba en el frente; por encima de la rodilla sus
  bordes coinciden, y por debajo se separan hasta 24° a cada lado. Cadenas en (k + 0,5)·360/16. Por debajo de la
  rodilla, cada borde sigue solo a la cadena de su lado (si no, la abertura se cerraría); por encima, a las dos.
- Mangas con `kit.manga` (renombradas `mago_manga_R/L` para que el juego las reconozca por el prefijo). Sin ribete en
  el puño: tendría que ir con la piel de la manga y no compensa los triángulos.
- La capa es propia (`mago_capa`, `rig_mago_capa`, huesos `mcapa<k>_<i>`), no `kit.capa_larga`: esa crea el
  pivote `capa` y el `rig_capa`, que ya son del caballero.

## Problemas abiertos
- Ninguno.

## Última sesión
2026-12-08 — modelo v2 hecho; falta que Álvaro lo vea. Después: paso 4 (muelles y colisiones nuevos en
`animaciones_v3.py`, holguras en `comprobar_choques.py`).

## Revisión de Álvaro del modelo (2026-12-08)
Le gusta, pero: la capa atraviesa las mangas y el bastón choca con el sombrero. Arreglado al empezar el paso 4:
- Capa: perfil de radios por alturas (`CAPA_PERFIL`), envuelve menos (`CAPA_ABRE` 128 → 80: los bordes quedaban
  donde caen las manos), 9 cadenas en vez de 7, huesos 4,5 cm por dentro de la tela (`CAPA_HUESOS_DENTRO`: al doblarse
  contra el suelo, la tela que queda por fuera del hueso sube en vez de hundirse), colisión con brazos, piernas, cabeza,
  perfil y suelo (`colision_capa_mago`), y ajuste final de largos (`Cadena(..., iteraciones, cierre)`).
- Bastón: en reposo más abierto (`BAST_REPOSO` del módulo del hechicero, -0,62 hacia fuera); también en las vistas.
- Cuello alto más alto y holgado; abertura del faldón desde t = 0,4; márgenes de pierna/pie y suelo del faldón.
- Holguras nuevas en `comprobar_choques.py`: capa–brazos/mangas, bastón–ala (deformada), brazos–cara/sombrero (deformado).
  Tela contra suelo: cuenta lo que baja más que el cuerpo rígido (los pies del caballero se hunden hasta 6 cm en correr).

## Paso 4 (en curso)
Holguras de los 11 clips ≥ 0 salvo un caso: en `correr` f1 y `rodar` f4 los clips del caballero suben la punta de la bota
hasta la cintura (en el marco del torso) y asoma 3–4 cm por el faldón (y 0,5 cm por la caída del cinturón). Pendiente
de decidir con Álvaro. Hojas: `arte/previews/hechicero/v2_correr_rodar.png`, `v2_caminar_saltar.png`, `v2_lanzar_caer.png`.
- Excepción de las botas aceptada por Álvaro (2026-12-08). Holguras validadas rompiendo el modelo (faldón–suelo −3,6;
  tela–piernas −2,0). Paso 4 hecho.

## Paso 5 (hecho)
- `.glb` copiado a `juego/arte/caballero/` y reimportado.
- `AparienciaJugador`: la capa del caballero (`capa*`) pasa a la categoría coraza; fuera `GRANATE`, `_mat_capa` y el tinte.
- Guion `equipo`: `_comprobar_ropa()` (capa de cada vestimenta, nada de la coraza con la túnica, cara sin luz) en tres
  momentos. Falló con el .glb viejo; validado rompiendo `AparienciaJugador` (capa siempre visible) y el importador
  (regla `_vacio`).
- Capturas en el juego (guion temporal, borrado): `arte/previews/hechicero/v2_juego_{normal,cerca,cerca_espalda,tras_muro}.png`.
- `pruebas.bat`: TODO BIEN, 0 fallos (dos vueltas). Una primera vuelta, justo tras borrar el guion temporal, falló con un
  error en `tutorial_inicio.gd` (código del tutorial, no tocado aquí); no se repitió.

## Paso 6 (hecho)
`docs/hechicero.md` (v2), `docs/mago_enemigo.md` (nuevo, la ficha de la v1), paleta en `docs/biblia_arte.md`, `CLAUDE.md`,
`juego/pruebas/LEEME.md`. SPEC en `implementada`. Falta que Álvaro valide CA2 (la tela, en las hojas y jugando).
