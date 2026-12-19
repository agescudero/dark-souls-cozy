# Fases 2, 3 y 4 del mago negro, y la cámara de duelo (tutorial 03, ⑥–⑧)

- **Tarea:** `t3-fases-vuelo`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-19 · **Última revisión:** 2026-12-19

## Petición original

> Las fases 2, 3 y 4 del mago negro. Lee `docs/niveles/tutorial_03_prompt.md`, beats ⑥, ⑦ y ⑧, §5.4, §5.7 y §7; mira
> `docs/niveles/tutorial_03_fases.png` y `docs/niveles/tutorial_03_vistas.png`. Fichas: proyectiles, camara_y_fijado, enemigos.
> Parte de `CombateMagoNegro` y de lo que dejó `mago-negro-jefe`.
>
> Alcance:
> - Cambios de fase de 2,5 s, con el jefe invulnerable y sin fuego. En el primero, los que sigan en pie se desmoronan y él se
>   eleva a 2,2 m; en el segundo, los braseros pasan a violeta; en el tercero, los nueve se alzan en el corro.
> - Fase 2: P1 → P2 → P3 → P4 en orden, una bola por esquina. Fase 3: al azar sin repetir, con diagonales, y ráfagas de tres.
>   Fase 4: como la 3, con los nueve y sus resurrecciones; arqueros y magos tiran solo entre ráfaga y ráfaga.
> - Se salta la esquina que tenga al caballero a menos de 4 m. Aviso de destino: el brasero al que va llamea 0,5 s antes.
> - Cámara de duelo (§5.7), desde la fase 1 hasta la derrota: ×1,3 y foco 40 / 40 / 20. No la sumes al peso del fijado.
> - Recordatorio de devolver de la sala del foso (`RecordatorioDevolucion`) en las fases 2, 3 y 4.
> - Al agotar la vida, el clip de derrota y los esqueletos desmoronados; lo demás llega en `t3-derrota-sombrero`.
>
> Hecha cuando: en las fases 2 y 3 siempre sé dónde está y me da tiempo a encararle; la bola devuelta le llega; en la fase 4
> puedo con todo si no me quedo quieto; y el jefe no sale de cuadro en ninguna esquina. Guiones `t3_fase2`, `t3_fase3`,
> `t3_fase4` (uno devuelve las bolas de verdad, con su tiempo) y `t3_camara_duelo` (caballero y jefe en pantalla en los cruces
> de sala y esquina). Apunta en `PROGRESO.md` cuánto dura cada fase jugada por el piloto, para ajustar la vida.

## Resumen

La pelea del tramo 3 deja de acabar a 30 de vida. Se añaden los tres cambios de fase (2,5 s cada uno) y las fases de vuelo:
en la 2, el mago vuela de brasero en brasero a 2,2 m soltando una bola por esquina; en la 3, al azar y en ráfagas de tres; en
la 4, igual pero con los nueve esqueletos otra vez en pie. La cámara pasa a un encuadre de duelo (caballero + jefe + centro)
desde la fase 1, y a 0 de vida el jefe hace su clip de derrota y los esqueletos se desmoronan. Casi toda la lógica de vuelo ya
existe en `MuestraMagoNegro`: se **porta** al combate real y se reparte en componentes.

## Experiencia de juego buscada

- **Fase 2, «¿dónde está?»:** el jefe nunca desaparece: un aro naranja bajo él y el brasero de destino que llamea 0,5 s
  antes. Da tiempo a encararle y a levantar el escudo; la bola devuelta le persigue y le llega aunque eche a volar.
- **Fase 3, «de una en una»:** tres bolas con 0,65 s entre una y otra; se pueden devolver las tres seguidas.
- **Fase 4, «todo a la vez»:** acoso de cinco esqueletos de espada, resurrecciones y ráfagas; los arqueros y magos tiran
  **solo en los huecos** entre ráfaga y ráfaga, así que nunca hay fuego de dos lados. Se puede con todo si no se está quieto.
- **Cámara de duelo:** se ven siempre el caballero y el jefe, sin acercarse más; los cambios de fase se notan (temblor,
  braseros violeta, los nueve alzándose).

## Alcance

- **Incluye:** cambios de fase 1→2, 2→3 y 3→4 en la sala; ciclos de las fases 2, 3 y 4; salto de esquina a < 4 m; aviso del
  brasero; braseros violeta; cámara de duelo (`CamaraIso`); recordatorio de devolver; derrota (clip + esqueletos); reinicio
  completo al morir el caballero en cualquier fase; guiones y unitaria nuevos.
- **No incluye (va en `t3-derrota-sombrero`):** cámara lenta 0,3×, llamitas del farolillo, sombrero inspeccionable, equipo
  obtenido, sellos que se apagan, barra que se va, braseros que vuelven a naranja, bloqueo suave de la salida, indicadores de
  `EstadoJuego`. **Consecuencia temporal:** tras la derrota la sala se queda cerrada (los sellos siguen ardiendo); la salida es
  «Reiniciar», como ya ocurre en el tope de 30 de hoy.
- **No incluye:** arte nuevo, sonido nuevo, atmósfera (`t3-atmosfera`). El violeta y el llamear se hacen sobre las luces y los
  braseros del greybox.

## Diseño

### Cambios de fase (2,5 s; jefe invulnerable; sin fuego)

Los dispara `MagoNegro.fase_cambiada(fase)` (a 30, 20 y 10; el daño sobrante se pierde; hoy `_al_cambiar_fase` ya lo oye).
Común: cancelar lo que haga el jefe, `invulnerable = true`, el director de disparos parado y bloqueado, sin bolas nuevas,
las cuentas de resurrección paradas (`detener_cuentas`), vuelo al centro (0,8 s), `conjurar_grande()`; a los 2,5 s en total,
`invulnerable = false`, `fases.terminar_cambio()` y empieza el ciclo de la fase nueva.

| Cambio | Qué más pasa |
|---|---|
| 1→2 (a 30) | Al soltar el conjuro (1,5 s), los esqueletos en pie se desmoronan (`desmoronar_todos`, sin esperanza; ya existe) y el jefe sube a 2,2 m. Hoy esto ocurre al empezar el cambio y sin subir: pasa a ocurrir **al soltar el conjuro**. |
| 2→3 (a 20) | La cámara tiembla (`Efectos.sacudir`) y los cuatro braseros pasan a violeta en 0,8 s. |
| 3→4 (a 10) | Los nueve se alzan **en el corro del ritual** (los sitios de `MapaCamara.LACAYOS[i][2]`, con `alzarse_de_huesos`, 1,5 s) y van a sus puestos; L4 y L5 ya no escoltan: acosan. |

Un golpe al jefe durante el cambio rebota con chispas (ya existe); el caballero puede seguir moviéndose y recibir daño de los
esqueletos en pie (en 3→4 los nueve se están alzando: no atacan hasta estar en pie).

### Fase 2 (30–21)

- Esquinas **P1…P4 = los cuatro braseros** (`MapaCamara.BRASEROS`: (14,12), (26,12), (26,24), (14,24)), a 2,2 m sobre el suelo
  de la sala. Orden P1 → P2 → P3 → P4 → P1. La **primera** es la más alejada del caballero al empezar la fase; las siguientes,
  en orden.
- Ciclo (3,6 s, todo `@export`): vuelo 1,7 s → apunta 0,5 s → bola (6 m/s) a donde esté el caballero al salir → quieto 1,4 s.
  Una bola por esquina.
- **Salto de esquina:** si el caballero está a < 4 m (en planta) de la esquina que toca, pasa a la siguiente (hasta 4 intentos;
  si todas estuvieran a < 4 m, la más lejana: imposible en una sala de 12 m de lado, pero no debe colgarse).
- **Aviso de destino:** al empezar el vuelo, el brasero de destino llamea (sube su luz) cuando faltan 0,5 s para llegar.
- Solo le hieren sus bolas devueltas (2 cada una; ya lo hace `FasesJefe`). La espada no le alcanza a 2,2 m.
- El aro naranja bajo el jefe y su fijado a 20 m ya existen (`mago-negro-jefe`).

### Fase 3 (20–11)

- Esquina al azar, **sin repetir la anterior**, con diagonales. Vuelo 1,1 s por un lado, 1,5 s en diagonal. Con el salto de
  esquina de siempre (< 4 m al caballero: se elige otra al azar, distinta de la anterior).
- En la esquina: apunta 0,5 s, **ráfaga de tres** a 7 m/s con 0,65 s entre bolas (`lanzar_rafaga(3)`; cada una apunta a donde
  esté el caballero al salir) y quieto 1,0 s. Ciclo ≈ 4 s. Daño devuelto: la 1.ª de la ráfaga, 2; las otras, 1 (ya en `FasesJefe`).
- Braseros violeta desde el cambio 2→3 (se conservan en la 4).

### Fase 4 (10–1)

- Mismo ciclo que la 3 pero vuelos de 1,3 s (lado) / 1,7 s (diagonal) y **2,0 s quieto** tras la ráfaga.
- Vuelven los nueve con sus papeles y resurrecciones (cuentas de `LacayosMago`; herir al jefe las pone a 0, como en la fase 1);
  la esperanza se sortea otra vez. L1–L5 acosan (vista 20 m); L6–L9 tiran por turnos desde su puesto **solo en el hueco**.
- **Regla del hueco (decisión de Claude):** el director de disparos está `bloqueado` desde que el jefe empieza a volar hacia
  la esquina hasta que su última bola se ha resuelto (impacto, parada, devolución o explosión) y se lanza `pausar()`; se
  libera en cuanto la ráfaga termina y se resuelve, y dura el «quieto» de 2,0 s. Antes de **cada ráfaga** el jefe espera
  (máx. 3 s, `espera_fuego_max`) a que no haya tirador preparando el tiro ni proyectil en el aire (`_fuego_libre()`, igual que
  en la fase 1): así nunca coinciden dos fuegos. L1–L5 siguen pegando todo el tiempo.
- No hay aviso «ve a por él» en las fases 2–4 (a 2,2 m no se le puede ir a golpear). El recordatorio de devolver ocupa su sitio.

### Cámara de duelo (§5.7)

- Nueva API en `CamaraIso`: `duelo(jefe: Node3D, centro: Vector3)` y `terminar_duelo()`. Mientras está activa:
  foco = 0,4·caballero + 0,4·jefe + 0,2·centro (en planta; el centro es `MapaCamara.CENTRO_SALA` = (20, 18) en mundo), y el
  **peso del fijado no se aplica** (no se suman). `ajustar_zoom(1.3, 0.8)` al empezar y `ajustar_zoom(1.0, 0.8)` al terminar;
  `forzar_lejos` ya está puesto en `_empezar_fase1`. Pesos y factor, `@export` de `CamaraIso` (`peso_duelo_caballero`,
  `peso_duelo_jefe`, `peso_duelo_centro`, `factor_duelo`).
- Empieza en `_empezar_fase1` (cuando acaba la cinemática o la entrada corta), acaba en la derrota y al reiniciar la sala.
- El «adelanto» de la cámara (velocidad del caballero) se conserva en la parte del caballero.
- Un guion que haga `enfocar()` sigue mezclándose por encima (la cinemática del ritual no cambia).
- **Medida real, no la maqueta:** `t3_camara_duelo` proyecta con la cámara de verdad (`unproject_position`, cabeza del jefe a
  2,2 m + ~1 m, y el 10 % inferior reservado a la barra) y exige que caballero y jefe salgan **ambos** en pantalla en los
  cruces de sala y esquina (jugador en 25 puntos de una rejilla, jefe en las 4 esquinas y en el centro, 100 % requerido en
  las 4 esquinas con el caballero en cualquier punto pisable; el 98 % de la maqueta era orientativo).
- Si falla alguna esquina, se ajustan primero los pesos (p. ej. 0,35/0,45/0,20) y solo después el factor; se anota en `PROGRESO.md`.

### Recordatorio de devolver (fases 2–4)

`CombateMagoNegro` lleva un `RecordatorioDevolucion` (clase existente; 4 paradas o 3 impactos sin devolver ninguna). Cada bola
del jefe emite `resuelta` (la conectan igual que en `TramoRuinasMagos._al_lanzar`); si `toca()`, aviso `t2_devolver_recordatorio`
4 s, y las cuentas se reinician. Solo activo de la fase 2 a la 4 (en la 1 no: ahí la lección es ir a por él). Texto: el mismo de
la sala del foso (`t2_devolver_recordatorio`), no hay texto nuevo. Si ya hay un aviso en pantalla, no se pisa (espera a que salga).

### Derrota (solo lo mínimo)

`mago.derrotado` (vida 0) → estado `DERROTA`: `mago.derrotar(punto)` con el punto de caída de §⑨ (2 m hacia el centro desde la
esquina más cercana al jefe: (15,4, 13,4), (24,6, 13,4), (24,6, 22,6) o (15,4, 22,6)); `lacayos.desmoronar_todos()` (sin
esperanza); se cancela el ciclo de vuelo; se borran los proyectiles que haya; `terminar_duelo()`; el director, parado; el caballero
queda sin poder ser herido (decisión de Claude: si no, una bola en el aire podría matarle durante el clip y reiniciaría la sala
con el jefe ya vencido). El estado `DERROTA` ignora `_al_morir_caballero`. Todo lo demás, en `t3-derrota-sombrero`.

### Muerte del caballero en cualquier fase (§5.9)

`_reiniciar_todo()` ya deja el corro. Hay que añadir: cancelar el ciclo de vuelo (token), braseros a naranja y sin llamear,
fin de la cámara de duelo, recordatorio a cero, `mago.reiniciar_jefe()` (ya baja al suelo y quita `invulnerable`), cuentas y
director a cero (ya en `al_corro()`), `fases` a 40. Probar morir en la fase 2, 3 y 4.

### Valores (todos `@export`, agrupados «Fase 2», «Fase 3», «Fase 4» en `FasesVueloMago`)

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Cambio de fase | 2,5 s (centro en 0,8 s; conjuro; resto quieto) | sí | `FasesVueloMago.t_cambio_fase` |
| Altura de vuelo | 2,2 m | sí | `MagoNegro.altura_vuelo` |
| Fase 2: vuelo / apunta / quieto | 1,7 / 0,5 / 1,4 s | sí | `FasesVueloMago` |
| Fase 3: vuelo lado / diagonal / apunta / entre bolas / quieto | 1,1 / 1,5 / 0,5 / 0,65 / 1,0 s | sí | idem; `MagoNegro.separacion_rafaga` |
| Fase 4: vuelo lado / diagonal / quieto | 1,3 / 1,7 / 2,0 s | sí | idem |
| Velocidad de la bola: fases 1–2 / 3–4 | 6 / 7 m/s | sí | `MagoNegro.vel_bola` (se fija al empezar cada fase) |
| Salto de esquina | 4 m | sí | `FasesVueloMago.salto_esquina` |
| Aviso del brasero | llamea 0,5 s antes de llegar | sí | `BraserosCamara.anticipo` |
| Cámara: factor / pesos | ×1,3 / 0,4, 0,4, 0,2 | sí | `CamaraIso` |
| Recordatorio | 4 paradas o 3 impactos; 4 s | sí | `RecordatorioDevolucion`, `t_recordatorio` |

### Casos límite

- **El caballero muere a mitad de un vuelo, de una ráfaga o de un cambio de fase:** todo se cancela con el token del ciclo;
  nada del ciclo viejo puede actuar después del reinicio (`await` + token, como en la muestra).
- **Pausa / menú de equipo abiertos:** los vuelos y esperas usan `physics_frame` y `esperar()` (respetan la pausa); sin
  `create_timer`.
- **Fase 4, un lacayo muere durante el cambio 3→4 o mientras se alza:** `cancelar_alzarse` ya existe.
- **Un golpe de más durante el cambio de fase:** no entra (`fases.en_cambio()`); el daño sobrante se pierde, como ya está.
- **Una bola devuelta en el aire cuando cambia la fase:** si le alcanza, rebota (invulnerable); las bolas del jefe se borran al
  empezar el cambio (`_borrar_bolas`).
- **Salto de esquina con el caballero encima de un brasero:** nunca se vuela a una esquina a < 4 m; si el que toca está a < 4 m se
  salta; la bola tarda siempre más de 0,5 s en llegar.
- **El jefe no puede ser fijado mientras es invulnerable/cambio:** se le puede fijar siempre (ya es así), también en vuelo.
- **Mando y teclado:** sin cambios; la cámara de duelo no toca el zoom manual (sigue forzado a «lejos»).
- **Esquinas y cuadro:** el jefe a 2,2 m sube en pantalla ≈ 1,7 m: las esquinas del norte son las críticas (lo mide `t3_camara_duelo`).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Esquinas P1–P4 | Los cuatro braseros del tramo (±6 m del centro) | Las ±5,5 m de la muestra: no coinciden con los braseros que llamean | Claude |
| Dónde vive la lógica de las fases | `FasesVueloMago` (Node hijo de `CombateMagoNegro`) + `PlanEsquinas` (clase pura con unitaria) + `BraserosCamara` | Todo en `CombateMagoNegro`: ya tiene 391 líneas y pasaría de 600 | Claude |
| Portar la muestra | Se copian las reglas (orden, azar, salto) a `PlanEsquinas` y la muestra pasa a usarla (sin duplicar) | Duplicar `_siguiente_esquina` en dos sitios | Claude |
| Fuego en la fase 4 | Regla del hueco (arriba) | Dejar tirar a L6–L9 mientras el jefe vuela: dos fuegos a la vez, contra §5.4 | Claude (según §5.4) |
| Aviso «ve a por él» | Solo en la fase 1 | En la 4: a 2,2 m no se le puede ir a golpear | Claude |
| Cámara de duelo | API propia en `CamaraIso`; sustituye al peso del fijado | Sumarla al peso del fijado (lo prohíbe la petición) | Álvaro |
| Derrota | Mínimo + caballero invulnerable | Dejar al caballero vulnerable durante el clip: un reinicio con el jefe vencido | Claude |
| Medir la vida | El piloto cronometra cada fase y se apunta en `PROGRESO.md`; no se toca la vida aquí | Ajustar la vida a ojo | Álvaro |

## Impacto en lo existente

- `CombateMagoNegro`: el estado `TOPE` desaparece (era provisional); `_al_cambiar_fase` pasa a delegar. Los guiones
  `t3_fase1` y `t3_muerte_jefe` comprueban el tope a 30 («nueve desmoronados, jefe invulnerable en el centro, encerrado»):
  hay que **reescribir esas comprobaciones** (a 30 ahora empieza la fase 2 a los 2,5 s). Se rompen a propósito como parte de
  la tarea; no se borran, se adaptan.
- `t3_limites` simula a mano el «encuadre de combate»; se deja, pero que use la API real si cabe sin esfuerzo.
- `MuestraMagoNegro` sigue funcionando igual (sus guiones `muestra_mago_*` deben seguir en verde): solo se le cambia la elección de
  esquina por `PlanEsquinas`.
- Cámara: la fase 1 cambia de encuadre (×1,3 y foco de duelo). Esto es lo pedido, pero lo notará Álvaro jugando.
- Sin contradicción con mundo continuo (no hay cargas), memoria (todo `queue_free`; recursos con `Recursos.obtener`), ni con
  `Capas`/`Medidas`.
- Rendimiento: `tutorial_rendimiento` debe seguir pasando (nueve esqueletos + jefe + bolas; sin luces nuevas).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/combate_mago_negro.gd` | Estados `FASE2..4`, `CAMBIO`, `DERROTA`; delega en `FasesVueloMago`; cámara de duelo; recordatorio; `_reiniciar_todo` ampliado; fuera `TOPE` |
| `juego/scripts/escenario/fases_vuelo_mago.gd` (nuevo) | `FasesVueloMago`: cambios de fase y ciclos 2–4 con token |
| `juego/scripts/personajes/plan_esquinas.gd` (nuevo) | `PlanEsquinas` (RefCounted): siguiente esquina (orden o azar sin repetir) con salto a < 4 m |
| `juego/scripts/escenario/braseros_camara.gd` (nuevo) | `BraserosCamara`: `pintar(violeta, s)` y `llamear(i, tras)` sobre `LuzBrasero1..4` y el `Fuego` de cada brasero del kit |
| `juego/scripts/escenario/camara_iso.gd` | `duelo()`, `terminar_duelo()`, pesos y factor exportados; en `_process` sustituye al peso del fijado |
| `juego/scripts/escenario/lacayos_mago.gd` | `alzar_en_corro()` (fase 4), `empezar(..., con_escoltas)`; escoltas desactivadas en la fase 4 |
| `juego/scripts/escenario/muestra_mago_negro.gd` | Usa `PlanEsquinas` |
| `juego/scripts/escenario/decorado_camara.gd` | Solo si hace falta nombrar/exponer la llama de cada brasero (`Fuego`) |
| `juego/pruebas/unitarias/prueba_plan_esquinas.gd` (nueva) | Orden, azar sin repetir, salto, tope de intentos |
| `juego/pruebas/guiones/t3_fase2.gd`, `t3_fase3.gd`, `t3_fase4.gd`, `t3_camara_duelo.gd` (nuevos) | Ver «Pruebas» |
| `juego/pruebas/guiones/t3_fase1.gd`, `t3_muerte_jefe.gd` | Adaptar el tope a 30 y la muerte en fases 2–4 |
| `juego/pruebas/cobertura.txt`, `juego/pruebas/piloto/piloto_camara.gd` | Mapa de cobertura; utilidades de la base (`_herir_hasta`, `_devolver_bola`) |

## Conocimiento

- **Leer para implementar:** `mecanicas/{jefe_mago_negro,proyectiles,camara_y_fijado,enemigos}.md`;
  `estructura/{escenario_tramos,personajes,combate,pruebas,escenario_niveles}.md`; `docs/niveles/tutorial_03_prompt.md` §⑥–⑧, §5.4,
  §5.7, §7; `juego/tasks/mago-negro-jefe/SPEC.md` y `t3-ritual-fase1/SPEC.md` solo si una ficha pide un porqué.
- **Actualizar o crear al terminar:** `mecanicas/jefe_mago_negro` (fases 2–4 en la sala, cámara de duelo, derrota mínima, historia),
  `mecanicas/camara_y_fijado` (cámara de duelo), `mecanicas/enemigos` (fase 4: hueco de tiro y los nueve se alzan en el corro),
  `mecanicas/proyectiles` (recordatorio del jefe), `estructura/escenario_tramos` (`FasesVueloMago`, `BraserosCamara`,
  `CombateMagoNegro` ampliado), `estructura/personajes` (`PlanEsquinas`), `estructura/escenario_niveles` (`CamaraIso.duelo`),
  `estructura/pruebas` (guiones y unitaria nuevos), `pruebas/cobertura.txt`.
- **Corregido durante el refinado:** `mecanicas/jefe_mago_negro.md`: la fase 2–4 que describía «Qué hace» era solo la de la muestra.

## Arte y sonido

No aplica (greybox). Sonidos existentes: conjuro, rayo y estallidos del jefe ya están en `MagoNegro`; el temblor del cambio 2→3
usa `Efectos.sacudir`. Sin descargas. Referencias: `docs/niveles/tutorial_03_fases.png`, `docs/niveles/tutorial_03_vistas.png`.

## Plan de implementación

1. `PlanEsquinas` + `prueba_plan_esquinas` (validada rompiendo el salto); la muestra lo usa y `muestra_mago_*` siguen en verde.
2. `BraserosCamara` (pintar y llamear) sobre el tramo; comprobación dentro de `t3_fase3`.
3. `CamaraIso.duelo()` / `terminar_duelo()` + `t3_camara_duelo` (con el encuadre real, ya en la fase 1). Ajustar pesos si falla.
4. `FasesVueloMago`: cambio de fase 1→2 (desmoronar al soltar el conjuro, subir a 2,2 m) y ciclo de la fase 2; adaptar `t3_fase1`;
   guion `t3_fase2` (orden, salto, aviso, bola devuelta le llega).
5. Cambio 2→3 y ciclo de la fase 3 (azar sin repetir, ráfaga, violeta, temblor); guion `t3_fase3`.
6. Cambio 3→4 (los nueve se alzan en el corro, L4–L5 acosan) y ciclo de la fase 4 con la regla del hueco; guion `t3_fase4`.
7. Recordatorio de devolver; comprobación en `t3_fase2`.
8. Derrota mínima y muerte del caballero en fases 2–4 (`t3_muerte_jefe` ampliado).
9. Un recorrido completo del piloto (40 → 0) que cronometra cada fase → `PROGRESO.md`. GIF de un ciclo de la fase 2 y de la 3.
10. `pruebas.bat cambios` en verde (y rendimiento); actualizar el conocimiento.

## Criterios de aceptación

- [x] **CA1** — A 30, 20 y 10 de vida: 2,5 s de cambio con jefe invulnerable y sin bolas nuevas · *guiones* `t3_fase2/3/4` (golpe rebotado, ninguna `bola_lanzada` en el intervalo).
- [x] **CA2** — 1→2: los esqueletos en pie se desmoronan sin soltar esperanza y el jefe queda a 2,2 m · `t3_fase2`.
- [x] **CA3** — 2→3: braseros violeta y sacudida; 3→4: los nueve se alzan en el corro (posiciones de `MapaCamara.LACAYOS`) y L4–L5 acosan · `t3_fase3`, `t3_fase4`.
- [x] **CA4** — Fase 2: P1→P2→P3→P4 en orden, primera la más alejada, una bola por esquina, ciclo ≈ 3,6 s ±0,3 · `t3_fase2`.
- [x] **CA5** — Fase 3: nunca repite esquina en 12 vuelos, aparecen diagonales, ráfaga de 3 con 0,65 s ±0,1 y 7 m/s · `t3_fase3`; unitaria del plan.
- [x] **CA6** — Salto: con el caballero a < 4 m de la esquina que toca, el jefe no se detiene allí · unitaria + `t3_fase2`.
- [x] **CA7** — El brasero de destino llamea 0,5 s ±0,1 antes de llegar el jefe · `t3_fase2` (lee la energía de su luz).
- [x] **CA8** — Fase 4: ninguna flecha ni bola de L6–L9 sale mientras el jefe vuela, apunta o tiene bolas en el aire, y nunca hay dos proyectiles a la vez · `t3_fase4`.
- [x] **CA9** — La bola devuelta le llega: se devuelve de verdad con parry (fase 2) y las tres de una ráfaga (fase 3), midiendo el tiempo entre bola y parry · `t3_fase2`, `t3_fase3` (un guion lo hace con el jugador real; ver «Pruebas»).
- [x] **CA10** — Cámara de duelo: caballero y jefe en pantalla (con margen del 10 % abajo) en la rejilla de posiciones, jefe en las 4 esquinas, y sin sumar el fijado · `t3_camara_duelo`.
- [x] **CA11** — Recordatorio tras 4 paradas o 3 impactos sin devolver, solo en fases 2–4; devolver lo reinicia · `t3_fase2`.
- [x] **CA12** — Vida 0: clip de derrota completo (84 fotogramas, cae en el punto previsto), los esqueletos desmoronados sin esperanza, sin duelo · `t3_fase4` (o `t3_muerte_jefe`).
- [x] **CA13** — Morir en fase 2, 3 y 4: reaparece fuera, la sala vuelve entera al corro (braseros naranja, jefe lleno de espaldas, sin barra, cámara normal) · `t3_muerte_jefe` ampliado.
- [x] **CA14** — Duración de cada fase jugada por el piloto, anotada en `PROGRESO.md` · `t3_fase4` o un guion de recorrido (cronometraje).
- [ ] **CA15** — «En las fases 2 y 3 siempre sé dónde está; en la 4 puedo con todo si no me quedo quieto» · *lo valida Álvaro jugando* (con GIF del piloto de apoyo).
- [x] **CA16** — `pruebas.bat cambios` en verde, sin `ERROR`, sin fugas; `muestra_mago_*` y `tutorial_rendimiento` siguen en verde.

## Pruebas

- **Unitaria** `prueba_plan_esquinas`: orden con primera = más lejana; azar sin repetir (200 tiradas, semilla fija); salto a < 4 m;
  todas cerca → la más lejana. Se valida cambiando 4 m por 0 y viendo que falla.
- **Guiones** (sobre `piloto_camara`, jugador invulnerable salvo donde se diga):
  - `t3_fase2`: lleva al jefe a 30 de vida (`_herir_hasta`), cambio de fase, desmoronados, orden de esquinas, salto con el caballero
    parado en una esquina, aviso del brasero, ciclo, recordatorio (el jugador real no para ni devuelve: 4 bolas) y **una bola devuelta
    de verdad** (parry en el momento) que debe llegar al jefe y quitar 2. Se valida quitando la persecución de la devuelta o
    moviendo el jefe antes del impacto.
  - `t3_fase3`: braseros violeta, sacudida, ráfagas de 3, sin repetir, diagonales, devolución de las tres seguidas (1.ª 2 de daño,
    las otras 1).
  - `t3_fase4`: los nueve en el corro y a sus puestos, escoltas acosando, hueco de tiro (CA8), resurrección con cuentas, derrota
    y cronometraje de fase.
  - `t3_camara_duelo`: cámara real con la rejilla de posiciones (CA10) y la comprobación de que no suma el fijado (fijar al jefe
    no mueve el foco).
  - Adaptados: `t3_fase1` (tope), `t3_muerte_jefe` (morir en fases 2–4).
- **Rompiendo a propósito:** quitar el salto de esquina; poner `peso_fijado` en la mezcla del duelo; permitir tirar al director
  durante el vuelo; no cancelar el token al morir; subir el peso del jefe a 0 en la cámara.

## Riesgos

- **Fuera de cuadro:** a 2,2 m el jefe sube en pantalla y las esquinas del norte, junto a los muros de 5 m, pueden dejarle fuera. Es
  lo primero que se mide (paso 3). Si no cabe con 0,4/0,4/0,2, hay que reajustar pesos o factor, y la maqueta de `vistas.png` deja
  de ser la referencia.
- **Fase 4 muy dura:** cinco de espada + ráfagas + resurrecciones. La duración medida y la dificultad se ajustan jugando; la vida
  total no se toca en esta tarea.
- **Bola contra el decorado:** la bola del jefe sale a ~3 m y baja al caballero; las columnas rotas (1,7 m) y la pila (0,8 m) podrían
  cortarla en alguna esquina (P3 → caballero detrás de la columna). `t3_fase2` lo comprueba con el parry real; si pasa, la bola
  vuela por encima de los 1,7 m hasta el último tramo (o se amplía el alcance de la comprobación).
- **Una bola que atraviesa una resurrección:** la devuelta atraviesa a los esqueletos hiriéndoles 2; en la fase 4 mata a quien se esté
  alzando (esperado).
- **Tamaño de `LacayosMago`:** 314 líneas + alzar en corro: si pasa de ~400, el alzado masivo va a un componente.

## Preguntas abiertas

- Ninguna que cambie lo construido. Valores por defecto aceptados si Álvaro no dice otra cosa: esquinas = braseros (±6 m),
  sin aviso «ve a por él» en las fases 2–4, caballero invulnerable durante el clip de derrota.

## Historial

- 2026-12-19 — creada (borrador).
- 2026-12-19 — aprobada por Álvaro.
- 2026-12-19 — implementada (CA1–CA14 y CA16 con su guion; CA15 es del juego a mano de Álvaro). Cámara de duelo ×1,35 y 0,35/0,45/0,2 en vez de ×1,3 y 0,4/0,4/0,2 (medido con la cámara real).
