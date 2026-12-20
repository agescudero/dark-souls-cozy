# Muerte tipo Souls

- **Tarea:** `muerte-souls`
- **Estado:** implementada
- **Creada:** 2026-12-20 · **Última revisión:** 2026-12-20

## Petición original

> Vamos a aplicar ya la mecánica souls de muerte. El mundo se reinicia (menos los enemigos que están justo en las zonas donde hay un memorial). Los jefes y secuaces de jefes no se reinician. Al morir, vuelves al memorial anterior, con 1 de esperanza (esto lo acabo de introducir, para que tenga al menos una opción de curación). La esperanza perdida estará esperándote en el lugar en el que caíste. Si mueres de nuevo, la esperanza se pierde para siempre.

Aclaraciones de Álvaro durante el refinado (2026-12-20):
- Solo se reaparece en memoriales; no se añaden más memoriales.
- Se reinicia todo menos las llamitas fijas.
- El jefe, si no lo has vencido, se reinicia desde su fase 1, como en cualquier Souls.
- El montón lleva **todo** lo que llevabas y al reaparecer te dan **1 siempre** (aunque duplique 1 por muerte).
- El montón es «una esperanza normal pero grande»; al recuperarlo, sonido de alivio y el mensaje «Has recuperado la esperanza».
- Antes de formar el primer memorial se reaparece «al inicio del campamento».

## Resumen

Morir deja de ser un simple «volver al último punto»: el mundo se reinicia en el sitio (sin recargar la escena), reapareces
en el último memorial con 1 de esperanza y lo que llevabas queda en un montón (una llamita grande) donde caíste. Recogerlo
lo devuelve; morir antes de recogerlo lo pierde para siempre. Sustituye a los checkpoints como puntos de reaparición.

## Experiencia de juego buscada

- Cada muerte cuesta de verdad (hay que volver y rehacer el tramo) pero deja una razón para volver: el montón brillando
  donde caíste. Tensión de «Dark Souls», tono cozy: sin burla, con una luz blanca que te espera.
- Al recogerlo: alivio (sonido suave y cálido, la llama grande se abre en la luz del caballero) y el mensaje
  «Has recuperado la esperanza».
- Un caballero sin esperanza al morir siempre vuelve con una curación (1).

## Alcance

- **Incluye:** reaparición solo en memoriales (con inicio del nivel como último recurso); reinicio del mundo en el sitio
  al morir y al descansar; montón de esperanza (crear, persistir, recoger, perder); 1 de esperanza al reaparecer; jefe
  no vencido se reinicia entero; las llamitas fijas del tutorial caen una sola vez; retirada de `Checkpoint` como
  mecánica de reaparición; mensaje y sonido de recuperación; pruebas y fichas.
- **No incluye:** nuevos memoriales ni cambios de nivel; recargar la escena; guardar partida a disco; un contador de
  muertes; cambiar cuánto cura una llamita o el sorteo de esperanza; el estandarte, tiendas ni nada de `pulido-tutorial`.

## Diseño

### 1. Reaparecer

- Se reaparece en el **último memorial formado o descansado** (no por «orden»): `EstadoJuego` guarda `memorial_activo`
  (escena, id, transform del puesto). Es el «punto de reaparición» que ya fija `Memorial` al formarse/descansar.
- **Sin memorial aún:** al inicio del nivel. Tutorial: el punto de partida del campamento (donde el caballero queda en pie
  tras despertar; **sin repetir** la secuencia de despertar ni la de recoger armas: si había armas recogidas, siguen
  recogidas). Demo: el marcador del grupo `reaparicion` más cercano, como hoy.
- Los `Checkpoint` (CP1–CP5, `Checkpoint.orden`) **dejan de ser puntos de reaparición**. Se quitan del tutorial y la clase
  y su orden (`EstadoJuego.checkpoint*`, `guardar_checkpoint`, `checkpoint_en`) se eliminan si nada más los usa (el
  implementador comprueba con `grep` y limpia fichas y pruebas). Caída al vacío (rescate al último suelo firme) y
  `dano_caida` no cambian.
- Consecuencia que Álvaro acepta: morir en cualquier punto del santuario o del tramo del jefe sin pasar por el memorial de K
  devuelve al memorial del aliado; con el de K formado, a K.

### 2. Reinicio del mundo, en el sitio

La escena **no se recarga** (el arranque tarda ~5,5 s: prohibido por la norma de mundo continuo). Un servicio común
`ReinicioMundo` (clase pura de reglas + un recorrido por el árbol) se ejecuta con la pantalla en negro, al morir
(`Jugador.reaparecio(true)`) **y al descansar en un memorial** (misma función, mismas reglas).

Cada pieza que tenga estado de encuentro se apunta al grupo `reiniciables` y atiende `reiniciar_mundo()` (el contrato
reemplaza a los `_al_reaparecer` sueltos de `Nivel`, `NivelTutorial`, `SecuenciaRuinas`, `TramoRuinas*`).

| Se reinicia | Cómo |
|---|---|
| Enemigos (no jefe, no secuaz, no en zona de memorial formado) | Vuelven a su puesto con la vida llena, vivos o muertos; los que empiezan dormidos o enterrados vuelven a dormir (`restablecer()`/`dormir()`); los desprevenidos, desprevenidos |
| Encuentros del tutorial | Triggers y temporizadores a cero: patio (P2 dormido), plaza (F1–F4), presagio de la flecha del poste (la flecha clavada sigue), umbral y galería de arqueros (A1–A3, G1–G3, la línea de la galería), sala del foso solo si K no ha sido enterrado (ver abajo) |
| Vasijas y cajas rotas | Vuelven enteras con su oro (`Destructible` pasa a ocultarse y desactivar la colisión al romperse en vez de `queue_free`, y `restaurar()` la devuelve; los trozos siguen borrándose solos) |
| Proyectiles | Se borran (`proyectiles`) |
| Llamitas soltadas por enemigos y no recogidas | Se borran (evita acumular al morir) |

| No se reinicia | Por qué |
|---|---|
| Enemigos de la zona de un **memorial formado** | Álvaro; esa zona se limpió para poder usarlo |
| Jefes y secuaces (`jefe`, o `reinicio_memorial = false` de los lacayos) | Álvaro. **Excepción:** un jefe no vencido con el combate en curso se reinicia **entero desde su fase 1** (ya lo hace `CombateMagoNegro._reiniciar_todo()`: sala, nueve esqueletos y jefe); vencido, nunca |
| Llamitas fijas del tutorial (`LlamitaClaro`, `LlamitaF1`, `LlamitaE2`, `LlamitaA2`, `LlamitaRuinas`…) y la llamita del cierre del foso | Álvaro. Cada una se suelta **una sola vez por partida**: `EstadoJuego.llamitas_fijas` guarda su id; si el enemigo revive y muere, no la suelta otra vez |
| Oro del caballero, memoriales formados, esperanza actual | Estado de la partida |
| Cinemáticas y avisos ya vistos (`cinematica_*_vista`, `presagio_t2_visto`, `rodar_visto`…), `mago_negro_vencido`, sombrero inspeccionado, puertas ya abiertas por un memorial (salida de la sala del foso) | No se repiten |

Regla pura (`ReglasReinicio.se_reinicia(jefe, reinicio_memorial, zona, zonas_con_memorial)`, con pruebas unitarias):
reinicia quien no es jefe, no está marcado `reinicio_memorial = false` **o** (excepción del tutorial) cuyo encuentro no se
ha resuelto, y cuya zona no tiene un memorial formado. Hoy los esqueletos del tutorial llevan `reinicio_memorial = false`
(el memorial del tutorial «no reinicia a nadie»): **esa bandera se elimina** y la reemplaza la regla de zona; los
lacayos del jefe y el jefe mantienen su exclusión.
- Si B está vivo (no se ha formado el memorial del aliado) y mueres, B se reinicia con su secuencia: la cinemática de
  la parada no se repite (flag existente), B espera en su puesto (`b_esperando`).
- Descansar en un memorial reinicia el mundo igual que morir (hoy en el tutorial no reinicia nada: cambia).

### 3. Esperanza al morir

Orden exacto en `Jugador._morir()` y `_reaparecer(true)`:
1. Al empezar a morir: `EstadoJuego.perder_esperanza(posicion)`:
   - Si había un montón sin recoger, **se pierde para siempre** (se borra el nodo y el registro).
   - Si se llevaba esperanza > 0, se crea un montón nuevo con **todo lo llevado** en la posición de la muerte
     (`punto_seguro` si la posición no es suelo firme; reutiliza `AparicionEsperanza` para buscar el punto pisable más
     cercano a ≥ 0,3 m del borde). Con 0 no hay montón.
   - La esperanza actual pasa a 0.
2. Al reaparecer (en negro): la esperanza vale **1** (`EstadoJuego.dar_esperanza_inicial()`, siempre, incluso si llevaba 0).
- El contador del seguro del sorteo (`muertes_sin_esperanza`) **no** se toca.
- Reiniciar la partida (R / menú) borra el montón y todo lo demás, como hoy.

### 4. El montón

- Es un `LlamaEsperanza` con `valor = N`, `escala_base = ESCALA_GRANDE`, luz grande (`ALCANCE_GRANDE`, `ENERGIA_GRANDE`).
  Mismas reglas que cualquier llamita: imán (2,5 m) y recogida (0,6 m); sin espera de aparición (`t_antes_iman` 0,8 s).
- Persiste en `EstadoJuego.monton` (`escena`, `posicion`, `valor`); lo crea el nivel al arrancar si el registro es de su escena
  y `Jugador.reaparecio` lo recoloca si falta (mundo continuo: es una sola escena). Al cambiar de escena (menú →
  partida, «Continuará…» → demo), el montón se descarta.
- Recogerlo: suma `valor` (`sumar_esperanza`), borra el registro, suena `esperanza_recuperada` (alivio: un acorde
  cálido, descendente, suave y distinto del tintineo; sin tocar los demás sonidos) y sale el mensaje centrado
  «Has recuperado la esperanza» (`Interfaz.mostrar_mensaje_narrativo`, texto `esperanza_recuperada` en `textos.csv`).
- Si el montón está dentro de un tramo que se reinicia (p. ej. sobre el pilar de un mago), no se mueve.
- Si su posición cae a un foso durante el reinicio: el montón se recoloca con `AparicionEsperanza` al reaparecer.

### 5. Interfaz

- «Has caído» y el fundido no cambian. El contador muestra 0 durante la muerte y 1 al aparecer. Mensaje de
  recuperación (arriba). Sin icono extra en el mapa.

### Casos límite

- **Muerte con la esperanza en pausa, el menú de equipo abierto o curándose:** `_morir()` ya corta el gesto; la pausa no
  avanza; sin cambios.
- **Dos muertes seguidas sin moverte** (volver a morir nada más reaparecer): el montón de la primera sigue donde
  estaba; en la segunda se pierde y, con 1 de esperanza, se crea uno nuevo de valor 1 en la nueva posición.
- **Morir con el montón a la vista y con la esperanza a 0 (el 1 gastado):** el viejo se pierde; no hay montón nuevo.
- **Armas guardadas:** como hoy, `funda.aparecer()` las repone al reaparecer.
- **Mando y teclado:** igual; el mensaje no tiene marcas de botón.
- **Tutorial / demo:** ambos. Demo: el memorial único de la zona de inicio; el marcador `reaparicion` como último recurso.
- **Muerte del jefe del mago (derrota):** no hay montón de la derrota; el caballero no puede ser herido hasta el
  fotograma 84 (regla existente).
- **Caída al vacío** (rescate, no muerte): no cuenta como muerte; nada cambia salvo el daño de caída del santuario;
  si ese daño mata, es una muerte normal.
- **Farmeo conocido y aceptado:** morir con esperanza deja un montón de N y da 1, así que cada muerte con montón
  recuperado duplica 1 (Álvaro lo aprueba tal cual; se vigilará jugando).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Reaparecer | Solo memoriales; antes del primero, inicio del nivel | CP1/CP2 de arranque: Álvaro prefiere el inicio | Álvaro |
| Más memoriales | No | — | Álvaro |
| Qué se reinicia | Todo salvo llamitas fijas | Solo enemigos: Álvaro quiere el mundo entero | Álvaro |
| Segunda muerte | El montón viejo se pierde; el nuevo lleva lo llevado | Todo se pierde | Álvaro |
| Contenido del montón | Todo lo llevado, y se reaparece siempre con 1 | Restar la 1: evita el duplicado, pero no es lo que pidió | Álvaro |
| Jefe | Reinicio completo desde la fase 1 si no está vencido | Conservar la vida del jefe | Álvaro |
| Montón | Llamita grande normal, con sonido de alivio y mensaje | Objeto distinto | Álvaro |
| Reinicio en el sitio | Recorrido de grupos con `reiniciar_mundo()` | Recargar la escena: ~5,5 s de arranque, rompe la norma de mundo continuo | Claude |
| Descansar | Misma función de reinicio que morir | Que descansar no reinicie en el tutorial (hoy): Souls reinicia al descansar | Claude |
| Llamitas del tutorial | Una vez por partida (`llamitas_fijas`) | Que vuelvan a soltarse: contradice «menos las llamitas fijas» | Claude |
| Checkpoints | Se eliminan como reaparición | Dejarlos: dos reglas de reaparición en conflicto | Claude |

## Impacto en lo existente

- Cambia la ficha `vida_muerte_reaparicion` (reaparecer, esperanza, reinicio), `memorial` (descansar reinicia el mundo
  también en el tutorial; la zona del memorial no se reinicia), `curacion_y_esperanza` («la esperanza se conserva al
  morir» deja de ser verdad), `tutorial` (muerte de cada zona), `enemigos` (reinicio), `jefe_mago_negro` (muerte).
- Se reescriben guiones que asumen «los muertos siguen muertos» y checkpoints: `tutorial_muerte`, `tutorial_reinicio`,
  `reinicio`, `memorial`, `tutorial_memorial`, `t2_muerte_plaza`, `t2_galeria`/`t2_salvas` (si miran la muerte), los de la
  sala del foso (muerte → CP5) y `t3_*` (muerte contra el jefe); unitarias `prueba_estado_juego`, `prueba_memorial`.
- `pulido-tutorial` toca `tramo_ruinas_combates.gd` y `secuencia_ruinas.gd` (cerco de la plaza, aviso del parry): las dos
  tareas se solapan. **Se implementa antes `pulido-tutorial`** y esta se rebasa sobre `main` con ella dentro.
- Memoria: nada de `static var` mutable; el montón en `EstadoJuego` (autoload); los nodos del montón se borran con
  `queue_free`. El arranque no sube (no se recarga nada).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/nucleo/estado_juego.gd` | `memorial_activo`, `monton`, `llamitas_fijas`, `perder_esperanza()`, `dar_esperanza_inicial()`; quitar `checkpoint*`; `reiniciar_partida()` |
| `juego/scripts/personajes/jugador.gd` | `_morir()` (montón), `_reaparecer()` (destino por memorial, 1 de esperanza, llama a `ReinicioMundo`) |
| `juego/scripts/escenario/reinicio_mundo.gd` (nuevo) + `reglas_reinicio.gd` (nuevo, puro) | Recorrido de `reiniciables` y regla `se_reinicia` |
| `juego/scripts/escenario/monton_esperanza.gd` (nuevo) | Crea, persiste y recoge el montón |
| `juego/scripts/escenario/memorial.gd`, `reglas_memorial.gd` | Fija `memorial_activo`; descansar llama a `ReinicioMundo`; `reinicia_al_morir` se elimina; `reiniciar_enemigos()` se sustituye |
| `juego/scripts/escenario/nivel.gd`, `nivel_tutorial.gd` | Quitan `_al_reaparecer`; se apuntan a `reiniciables` |
| `juego/scripts/escenario/secuencia_ruinas.gd`, `tutorial_combate.gd`, `tutorial_inicio.gd`, `tramo_ruinas_combates.gd`, `tramo_ruinas_arqueros.gd`, `tramo_ruinas_magos.gd` | `reiniciar_mundo()` de cada encuentro; llamitas fijas una vez |
| `juego/scripts/escenario/combate_mago_negro.gd` | Conserva `_reiniciar_todo()`; entra por `reiniciar_mundo()` y se ignora si el jefe está vencido |
| `juego/scripts/escenario/destructible.gd` | Ocultar en vez de `queue_free`; `restaurar()` |
| `juego/scripts/escenario/checkpoint.gd` y sus usos | Eliminar |
| `juego/scripts/escenario/llama_esperanza.gd` | Constructor del montón (grande) y mensaje/sonido de recuperación |
| `juego/scripts/interfaz/interfaz.gd` | Mensaje de recuperación |
| `juego/audio/…` y `juego/utilidades/…` | Sonido `esperanza_recuperada` (por el generador de audio del proyecto) |
| `juego/datos/textos.csv` | `esperanza_recuperada` |
| `juego/pruebas/…` | Ver «Pruebas» |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/vida_muerte_reaparicion.md`, `memorial.md`,
  `curacion_y_esperanza.md`, `enemigos.md`, `tutorial.md`, `jefe_mago_negro.md`, `mundo_continuo.md`,
  `objetos_y_oro.md`, `sonido.md`; estructura: `nucleo.md`, `jugador.md`, `escenario_objetos.md`,
  `escenario_niveles.md`, `escenario_tramos.md`, `personajes.md`, `pruebas.md`, `herramientas.md` (audio).
- **Actualizar o crear al terminar:** las fichas de mecánica citadas (reaparecer, esperanza, reinicio, memorial, tutorial),
  `sonido.md` (sonido nuevo), `objetos_y_oro.md` (vasijas que vuelven), y las de estructura de cada archivo nuevo o
  eliminado (`prueba_conocimiento` lo exige); `docs/arquitectura.md` si añade un grupo/contrato (`reiniciables`).
- **Corregido durante el refinado:** nada (las fichas coincidían con el código).

## Arte y sonido

- Arte: ninguno (el montón es la llamita grande ya existente, `LlamaEsperanza.ESCALA_GRANDE`).
- Sonido nuevo `esperanza_recuperada`: alivio, cálido, descendente, ~1,2 s, sin tintineo agudo (se distingue de la recogida
  normal). Se genera con el mismo método que el resto del audio del proyecto.

## Plan de implementación

1. Reglas puras y estado: `ReglasReinicio`, `memorial_activo`, `monton`, `llamitas_fijas`; unitarias.
2. Montón de esperanza (crear, persistir, recoger, perder), mensaje y sonido; unitaria + guion.
3. `Jugador`: `_morir()`/`_reaparecer()` con memorial, 1 de esperanza y el montón; quitar los checkpoints.
4. `ReinicioMundo` y el grupo `reiniciables`; `Destructible` restaurable; demo (`Nivel`).
5. Tutorial: `reiniciar_mundo()` en cada encuentro, llamitas fijas una vez, descansar reinicia el mundo.
6. Jefe: entrada por `reiniciar_mundo()`; muerte con el jefe vencido y sin vencer.
7. Reescribir los guiones de muerte; pasar `pruebas.bat cambios` y, al fusionar, `pruebas.bat`.
8. Actualizar el conocimiento.

## Criterios de aceptación

- [x] **CA1** — Al morir se reaparece en el último memorial formado o descansado; sin ninguno, al inicio del nivel (sin
  repetir el despertar). · *Guion `muerte_souls` + `tutorial_muerte` rehechos*
- [x] **CA2** — Con N > 0 de esperanza al morir queda un montón grande de valor N en el sitio de la muerte y se
  reaparece con 1; con 0, no hay montón y se reaparece con 1. · *Unitaria `prueba_muerte_souls` + guion*
- [x] **CA3** — Recoger el montón suma su valor, suena `esperanza_recuperada` y sale «Has recuperado la esperanza». ·
  *Guion + Álvaro jugando*
- [x] **CA4** — Morir con un montón sin recoger lo pierde para siempre y crea uno nuevo con lo que se llevaba. · *Guion*
- [x] **CA5** — Los enemigos fuera de zona de memorial vuelven a su puesto con la vida llena (los dormidos, a dormir); los
  de la zona de un memorial formado, los jefes vencidos y los lacayos de un jefe vencido siguen como estaban. · *Unitaria
  `prueba_reglas_reinicio` + guiones*
- [x] **CA6** — Las vasijas y cajas rotas vuelven con su oro; las llamitas fijas ya recogidas no vuelven ni se vuelven a
  soltar. · *Guion*
- [x] **CA7** — Morir contra el mago negro sin vencerlo reinicia la sala y al jefe desde la fase 1; vencido, no vuelve. ·
  *Guion `t3_*` rehecho*
- [x] **CA8** — Descansar en un memorial reinicia el mundo con las mismas reglas que morir. · *Guion `memorial`*
- [x] **CA9** — Ningún `Checkpoint` queda en el juego ni en las pruebas; `prueba_conocimiento` en verde. · *Batería*
- [x] **CA10** — El arranque no sube más de 1 s ni hay fugas de memoria. · *`pruebas.bat` completa*
- [ ] **CA11** — Álvaro valida jugando la muerte en el campamento, el santuario y el jefe. · *Álvaro jugando*

## Pruebas

- Unitarias nuevas: `prueba_reglas_reinicio` (quién se reinicia), `prueba_muerte_souls` (perder / crear / dar 1 /
  segunda muerte / 0 de esperanza); ampliar `prueba_estado_juego` y `prueba_memorial`.
- Guiones: `muerte_souls` (nuevo), y rehacer `tutorial_muerte`, `tutorial_reinicio`, `reinicio`, `memorial`,
  `tutorial_memorial`, `t2_muerte_plaza` y los de la sala del foso y el jefe.
- Cada una se valida rompiendo el código a propósito: dejar la esperanza al morir, no borrar el montón viejo, reiniciar
  la zona del memorial, dejar volver una llamita fija. Todas deben fallar.

## Riesgos

- **Es la tarea más ancha del proyecto:** toca todos los encuentros del tutorial. Cada `reiniciar_mundo()` debe devolver
  triggers, temporizadores y estados al inicio sin repetir cinemáticas ni avisos. Si en la implementación cuesta más de
  lo previsto, se trocea (`muerte-souls-1-estado`, `-2-reinicio-del-tutorial`).
- Perder el punto de reaparición del tutorial puede volverlo exigente (solo dos memoriales): vigilarlo jugando.
- Duplicado de 1 de esperanza por muerte (aceptado), más el oro de las vasijas que vuelven: vigilar la economía.
- Los guiones del piloto fuerzan estados; los de muerte dependen de que el reinicio sea determinista.

## Preguntas abiertas

- (Ninguna que bloquee.) Valores por defecto aceptados: descansar reinicia el mundo igual que morir (también en el
  tutorial); las llamitas que suelta un enemigo y no se recogen desaparecen con el reinicio; el montón vive en la misma escena.

## Historial

- 2026-12-20 — creada; ronda 1 (reparto, solo memoriales, reinicio del mundo, segunda muerte) y ronda 2 (jefe, sin
  memorial, cuentas de la esperanza, aspecto del montón).
- 2026-12-20 — aprobada por Álvaro sin cambios.
- 2026-12-20 — nota: `pulido-tutorial` ya muestra «Siempre queda un rayo de esperanza» al revivir en un memorial (`esperanza_rayo`, `EstadoJuego.checkpoint_es_memorial`); hay que mantenerlo al migrar a memoriales.
- 2026-12-20 — implementada: CA1–CA10 verificados (`pruebas.bat cambios` en verde tras 8 guiones corregidos al nuevo modelo); CA11 queda para que Álvaro lo juegue.
