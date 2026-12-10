# Progreso — sigilo

## Pasos
- [x] 1. Clases puras y pruebas unitarias — archivos: `scripts/combate/percepcion.gd`,
  `scripts/personajes/conducta_vistazos.gd` — pruebas: `pruebas/unitarias/prueba_percepcion.gd` (rota a propósito:
  cono invertido, ruido 0 como radio 0, aviso en la vuelta → 7 fallos; restaurado, verde).
- [x] 2. Ruido del caballero — `Jugador.ruido_radio()`, pulso de aterrizaje (`T_AIRE_RUIDOSO`, `T_RUIDO_ATERRIZAJE`);
  la bola del caballero lleva `atacante` (parámetro `lanzador` de `BolaFuego.lanzar`; la devuelta pasa a ser suya).
- [x] 3. Desprevenido y alerta — componente nuevo `scripts/personajes/vigilancia.gd`; `enemigo.gd` (grupo «Sigilo» de
  exportaciones, señales `alertado` y `golpe_furtivo`, `alertar_en`, `ruido_en`, rearme y `reiniciar`),
  `esqueleto.gd` (no persigue desprevenido; calma en su puesto), `arquero.gd` y `esqueleto_mago.gd` (`a_tiro` exige
  alerta; `calma_fijo`); tutorial con `sigilo = false` (`tutorial_combate.gd`, `secuencia_ruinas.gd`).
- [x] 4. Golpe furtivo — en `Enemigo.recibir_golpe` (×2 sin tocar el `Golpe`); `_sentir_golpe_furtivo`; sonidos
  `esqueleto_alerta`, `esqueleto_vigia`, `golpe_furtivo` en `Sonidos` y `audio/LEEME.md`; ruido de la explosión.
- [x] 5. Conducta `VISTAZOS` — en `Vigilancia._conducta` con `ConductaVistazos`.
- [x] 6. La cripta — `nivel.gd` (zona `cripta`, pasillo lateral, muros, 3 columnas; `muro_pasillo_1_izq` partido en
  `_a` y `_b`), `decorado.gd` (dos islotes movidos al oeste), `demo.tscn` (`Cripta/Quieto`, `Cripta/Vigia`,
  `Reaparicion/Cripta`). Fotos en `arte/previews/sigilo/`.
- [x] 7. Guion `sigilo` (38 comprobaciones). Roto a propósito: sin ×2 (4 fallos), sin alerta de grupo (5), sin línea de
  visión (1), sin orientación inicial (8), sin filtro de zona (1); restaurado, verde.
- [x] 8. Docs (`CLAUDE.md`, `juego/README.md`, `docs/esqueleto.md`, `docs/arquitectura.md`, `pruebas/LEEME.md`,
  `audio/LEEME.md`) y `pruebas.bat` entero en verde (33 guiones; dos avisos ⚠ del cierre brusco conocido en `aldea` y
  `foso`, repetidos y bien).

## Decisiones técnicas tomadas al implementar
- `ConductaVistazos` tiene 5 fases (BASE, AVISO, IDA, ALTERNA, VUELTA); los giros duran lo que tarda en girar a
  `giro_vistazo` (180° a 6 rad/s ≈ 0,52 s). Cada fase dura ≥ 0,01 s.
- El sigilo va en un componente `Vigilancia` (RefCounted, como `Fijador`) y no dentro de `Enemigo`: es un tema aparte
  (el SPEC lo dejaba como plan B; `Enemigo` queda en 482 líneas).
- `alcance_vista` < 0 en la escena = el de su clase (`_alcance_vista_defecto()`: el esqueleto, su `vista`; el arquero y
  el mago, 12 m).
- Explosión de la bola: el ruido se emite **después** de repartir los golpes, para que el de un desprevenido aún sea
  furtivo. Solo alerta a los enemigos de la zona del punto de la explosión.
- Rearme: si vuelve desprevenido, los ojos se quedan al 25 % (no se encienden y se apagan).
- Guiones existentes: `equipo`, `arena`, `bloqueo_fuego` y `caida` colocan enemigos a mano y no prueban la detección;
  llaman a `_quitar_sigilo()` (nuevo en el piloto: `Vigilancia.desactivar()` a todos). `equipo` aparta además a los de
  la cripta (están a menos de 9 m de su sitio, tras el muro, y el fijado los cogía). Ninguna comprobación se ha
  debilitado.

## Problemas abiertos
- **`main` ha avanzado** mientras se hacía la tarea: se ha fusionado `mejora-esqueletos` (los de escudo hacen parry a
  los espadazos de frente; componente `Aturdimiento`; guion `contraparry`). Toca `esqueleto.gd`, así que el merge de
  `/game-commit` puede chocar ahí y hay que repetir la batería entera.
- Observación (fuera del alcance): el fijado no mira la línea de visión. Desde la zona A de las ruinas se puede fijar a
  los esqueletos de la cripta a través del muro (alcance 9 m). Fijar no los alerta, pero se ve raro.
- Desde el murete oeste de las ruinas se puede saltar a la cripta sin pasar por el pasillo (hay 0,4 m de agua entre
  muros). Saltar hace ruido al aterrizar, así que no rompe el sigilo; se deja así.

## Ajuste tras la primera prueba de Álvaro
- Golpe furtivo con más peso: `Efectos.halo_critico` (tween en tiempo real, se abre durante la parada), retroceso
  `Enemigo.EMPUJE_FURTIVO` = un personaje (0,5 m) en 0,22 s, sacudida 0,2, sonido +3 dB con capa metálica.
  Guion `sigilo` 40/40; romperlo (sin halo, sin retroceso) da 1 fallo cada uno. Foto: `arte/previews/sigilo/07_golpe_furtivo.png`.

## Última sesión
2026-12-10 — terminada. Falta que Álvaro valide CA14 (la cripta jugando) y CA15 (sensación del golpe furtivo).
