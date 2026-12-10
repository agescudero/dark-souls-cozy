# El esqueleto con escudo hace parry al pasar al ataque

- **Tarea:** `mejora-esqueletos`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-10 · **Última revisión:** 2026-12-10

## Petición original

> MEJORA_ESQULETOS
> Mejorar el comportamiento de los esqueletos con escudo y capacidad de hacer parry si el personaje ataca mientras se
> protegen yE inician el ataque.
> Ahora mismo, si el personaje hostiga mientras se defienden, cuando van a atacar se vuelven vulnerables y caen.
> La idea es que, cuando vayan a pasar al ataque, hagan un parry muy veloz que, si el personaje los está atacando, se
> aturda un segundo y quede vulnerable, tiempo suficiente para que el esqueleto ataque.
> La idea es forzar a no atacarlos de frente machacando atacar, sino tratar de hacerles un parry o sortearlos y
> atacarlos por la espalda.

(El nombre `MEJORA_ESQULETOS` se normalizó a `mejora-esqueletos`.)

## Resumen

Mientras el esqueleto **con escudo** prepara su tajo (desde que empieza el ataque hasta su fotograma de impacto), un
golpe cuerpo a cuerpo del caballero que le llegue **de frente** no le hiere: lo desvía con un parry rápido, el caballero
queda **aturdido 1 s** (sin control, con estrellitas) y el esqueleto termina su tajo sobre él. Por la espalda y por los
flancos fuera del escudo se le sigue hiriendo. Así machacar el botón de frente deja de funcionar y hay que parar,
hacer parry, esquivar o rodearle.

## Experiencia de juego buscada

- **Hoy:** le das al escudo, rebotas, el esqueleto contraataca y, como al empezar el ataque deja de cubrirse, tu
  siguiente espadazo le corta el tajo (`HERIDO`) y vuelve a empezar el ciclo. Machacar gana siempre.
- **Después:** el esqueleto es una pared de frente. Al rebotar en su escudo, el jugador sabe que viene el contraataque.
  Al empezar el ataque, el canto del escudo brilla y suena un «tin»: **no le pegues ahora**. Si se pega igualmente,
  se oye un choque seco, la espada sale desviada, el caballero se tambalea con estrellas y recibe el tajo. Duele pero
  se entiende: es culpa del jugador, no del juego.
- Respuestas correctas: alzar el escudo (bloqueo, defensa perfecta o parry propio), rodar (por ejemplo, a su
  espalda), atacarle por detrás o castigarle en su recuperación (los 0,5 s tras su impacto), o una estocada en carrera.
- Tono «castiga sin frustrar»: hay aviso visual y sonoro, la ventana es fija y aprendible, y el castigo es un solo
  tajo normal (1 rombo).

## Alcance

- **Incluye:**
  - ventana de parry durante la preparación del tajo de todos los esqueletos con escudo (`Esqueleto` con
    `con_escudo = true`): los tres de las ruinas de la demo (`Esqueleto`, `Esqueleto2`, `Esqueleto3`) y el
    esqueleto B del tutorial (ruinas, ⑭), también cuando ataca sin haber parado antes un golpe (paciencia agotada,
    brecha, etc.), no solo en el contraataque;
  - aviso al abrir la ventana: brillo en el canto del escudo y sonido «tin»;
  - el parry del esqueleto: gesto rápido, chispas, sonido, parada de impacto;
  - nuevo estado **aturdido del caballero** (1 s, sin control, estrellas sobre la cabeza);
  - el tajo de castigo del esqueleto tras su parry;
  - pruebas (guion nuevo, ajustes en los existentes) y documentación (`docs/esqueleto.md`, `docs/caballero.md`,
    `CLAUDE.md`).
- **No incluye:**
  - esqueletos sin escudo (`con_escudo = false`), arquero y esqueleto mago: no cambian;
  - animaciones nuevas en Blender (se reutilizan `bloquear`, `atacar_2_tajo_izq_der` y `recibir_dano`);
  - parry del esqueleto mientras está en guardia (`ACECHO`): ahí sigue bloqueando como hoy; la ventana solo se abre
    al pasar al ataque;
  - cambiar el parry, la defensa perfecta, el ataque en caída o la estocada del caballero;
  - que otros enemigos (o futuros jefes) aturdan al caballero: el estado queda disponible, pero solo lo usa este
    parry.

## Diseño

### Ventana de parry del esqueleto

- Está abierta mientras `estado == ATAQUE` **y** el fotograma del clip es menor que el de impacto (`ATAQUE[2]` = 9).
  Con `ritmo_aviso` 0,5 son ≈ 0,58 s (fotogramas 0–5 a ritmo 0,5 y 5–9 a ritmo 1). Tras el impacto queda abierto
  como hoy (`en_recuperacion()`, y 0,5 s de `t_recuperacion`).
- Durante la ventana, un golpe que cumpla **todo** esto provoca el parry del esqueleto:
  - `golpe.cuerpo_a_cuerpo` y `golpe.atacante` es el `Jugador`;
  - viene de frente: `cubre(golpe.origen, angulo_escudo)` (75° a cada lado, como su guardia);
  - no es `imbloqueable` (el ataque en caída le entra) ni `rompe_guardia` (ver estocada, abajo).
- **Estocada en carrera** (`rompe_guardia`) dentro de la ventana: le rompe la guardia como hoy (`_romper_guardia`,
  aturdido 1 s, sin daño). Decisión de Álvaro: es la herramienta contra el escudo y exige carrerilla.
- Golpes que no son cuerpo a cuerpo (bola de fuego del bastón): de frente, el escudo los para como en guardia
  (`BLOQUEADO`, y quema `dano_bloqueado` si lo hay), sin parry ni aturdimiento del caballero, y **sin cortarle el
  ataque**: sigue con su tajo. Por la espalda le hieren como hoy.
- Fuera de la ventana todo sigue igual.

### El parry del esqueleto

Al producirse:

1. `recibir_golpe` devuelve `Golpe.PARRY` (sin daño al esqueleto) y llama a `golpe.atacante.aturdir(...)` (el
   caballero, ver abajo), igual que el caballero llama hoy a `Enemigo.aturdir` en su defensa perfecta.
2. Efectos: chispas entre los dos (`Efectos.chispas`), sonido nuevo `parry_esqueleto` (choque metálico seco, más agudo
   y corto que `bloqueo_espada`), `Efectos.parada` 0,12 s y `Efectos.sacudir` 0,08.
3. El esqueleto encara al caballero y hace el **gesto de parry**: clip `bloquear` a ritmo 2 durante
   `t_gesto_parry` = 0,25 s, sin desplazarse.
4. Después **reinicia su tajo** desde el fotograma 0 a ritmo 1 (sin el aviso lento: ya está comprometido). El impacto
  llega 9 / 24 ≈ 0,375 s después, a ≈ 0,63 s del parry, dentro del aturdimiento de 1 s. Durante esos fotogramas
   previos al impacto sigue en ventana de parry (un golpe de otro origen, p. ej. por la espalda, sí le hiere).
5. El tajo golpea como siempre (`_golpear`): el caballero aturdido no tiene guardia, así que recibe 1 de daño
   (`HERIDO`, que termina el aturdimiento).
6. Durante el gesto y la preparación del tajo de castigo la ventana sigue abierta para golpes de frente (el
   caballero aturdido no puede atacar, así que en la práctica no pasa). Decisión de Claude: no hace falta contar
   parrys por ataque.
7. El esqueleto conserva el turno de ataque (`_turno`) durante todo el proceso; al acabar el tajo, `t_recuperacion`
   como siempre.

### Aviso de la ventana

- Al empezar el ataque (`_empezar_ataque`) y al reiniciar el tajo de castigo: **destello en el escudo** (un brillo
  frío y breve en el canto/borde del escudo, ≈ 0,2 s, visible con la cámara isométrica en los tres niveles de zoom) y
  sonido nuevo `aviso_parry` («tin»: campanilla metálica breve y aguda, volumen bajo, que no tape `aviso_ataque`).
- Los ojos se siguen encendiendo como hoy (`brillo_aviso`).
- Cómo se hace el destello lo decide quien implemente (p. ej. material de emisión sobre la malla del escudo con un
  tween, o un `Efectos.*` nuevo con una partícula/sprite en el canto). Debe ir a `Efectos` o `Recursos` si se repite.

### El caballero aturdido

- Nuevo estado `ATURDIDO` en `Jugador.Estado`, que entra por un método público `aturdir(origen: Vector3, segundos:
  float)`.
- Durante `segundos` (1,0 s por defecto, `T_ATURDIDO_PARRY` en `Esqueleto`, ajustable):
  - sin control: ni moverse, ni atacar, ni rodar, ni saltar, ni defender, ni curarse; los botones pulsados se
    descartan (no se guardan en el búfer para salir disparados al acabar);
  - la guardia baja (`guardia_alta = false`) y se cancela cualquier ventana de parry propia (`_t_parry = 0`);
  - el ataque, la estocada o lo que estuviera haciendo se corta (no llega a herir a nadie);
  - pequeño retroceso de 0,3 m en 0,3 s alejándose del esqueleto;
  - clip `recibir_dano`, congelado a los 0,25 s en la pose de tambaleo (como `Enemigo.aturdir`);
  - **estrellas** sobre la cabeza, las mismas `✦` doradas que los enemigos (conviene sacar la construcción de
    `Enemigo._crear_estrellas` a un sitio común para no duplicarla);
  - sonido `aturdido` al entrar (pajaritos/zumbido breve; provisional sintetizado).
- `en_recuperacion()` devuelve `true` mientras está aturdido (otro esqueleto, si tuviera el turno, también podría
  aprovechar; hoy solo ataca uno a la vez).
- Si recibe un golpe aturdido: se resuelve como un golpe normal sin guardia (`HERIDO`), lo que termina el
  aturdimiento (fuera estrellas).
- Al acabar los segundos sin golpe: vuelve a `LIBRE` y suelta el clip.
- La fijación de enemigo (`Fijador`) se mantiene.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Ventana de parry | desde el inicio del ataque hasta el fotograma de impacto (`ATAQUE[2]` = 9) | sí | `Esqueleto` |
| Ángulo que cubre el parry | 75° a cada lado (`angulo_escudo`) | sí | `Esqueleto.angulo_escudo` (el mismo que la guardia) |
| Aturdimiento del caballero | 1,0 s | sí | `Esqueleto.T_ATURDIDO_PARRY` (o `@export`) |
| Gesto de parry | `bloquear` a ritmo 2 durante 0,25 s | sí | `Esqueleto` |
| Tajo de castigo | clip de ataque desde el fotograma 0 a ritmo 1 (impacto ≈ 0,375 s después) | sí | `Esqueleto` |
| Daño del castigo | 1 (el tajo normal) | sí | `Esqueleto._golpear` (sin cambios) |
| Retroceso del caballero | 0,3 m en 0,3 s | sí | `Jugador.aturdir` |
| Congelar pose | a los 0,25 s | sí | `Jugador.aturdir` |
| Activar el parry | `@export var parry_al_atacar := true` (solo tiene efecto con `con_escudo`) | sí | `Esqueleto` |

### Casos límite

- **Por la espalda o el flanco** (fuera de 75°) durante la ventana: le hiere como hoy (`HERIDO`, corta el ataque).
- **Ataque en caída** (imbloqueable): le hiere.
- **Estocada en carrera**: le rompe la guardia (ver arriba).
- **Parry o defensa perfecta del caballero** contra su tajo: como hoy (con la guardia alzada atacar no ataca, así que
  no hay choque entre los dos parrys).
- **Varios esqueletos**: solo el que tiene el turno ataca, así que solo él tiene ventana. Los demás, en guardia,
  siguen bloqueando. El arquero puede disparar al caballero aturdido (es legítimo).
- **El esqueleto muere o es aturdido** (p. ej. por una bola de fuego devuelta) a mitad del gesto o del tajo de
  castigo: el caballero sigue aturdido el tiempo que quede, y nada más.
- **El caballero muere aturdido** (p. ej. una flecha): muere como siempre; al reaparecer (`reaparecio`) no queda
  rastro del aturdimiento (sin estrellas, estado `LIBRE`).
- **Reiniciar** (R o el menú de pausa) y **reaparecer en un checkpoint**: limpia el aturdimiento y las estrellas;
  `Esqueleto.reiniciar()` olvida el parry a medias.
- **Pausa** durante el aturdimiento: se congela con el juego (las esperas con `await esperar(s)` ya respetan la
  pausa); al quitar la pausa sigue el tiempo que quedaba.
- **Guion del tutorial** (`GUION`, cinemática de las ruinas): el esqueleto en `GUION` no está en `ATAQUE`, así que no
  hay ventana; `guion_atacar` no cambia. El caballero en `GUION` no puede ser aturdido (`aturdir` no hace nada si
  está en `GUION` o `MUERTO`).
- **Armas guardadas** (`Funda`): atacar saca las armas sin atacar, así que no hay golpe que parar.
- **Bastón**: no es cuerpo a cuerpo; no provoca parry (ver «Ventana»).
- **Sin escudo equipado** el caballero: no importa; el parry depende del arma del caballero, no de su escudo.
- **Mando y teclado**: no cambia ningún control.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Duración de la ventana | Toda la preparación, hasta el impacto (≈ 0,58 s) | Solo ≈ 0,25 s al principio: tras el rebote el siguiente espadazo llega a 1,0–1,3 s y la preparación cae a 0,54–0,96 s, así que machacar se seguiría colando. Decidir el parry al empezar el ataque según el estado del caballero: castiga intenciones, no golpes; menos legible | Álvaro |
| Qué esqueletos | Todos los de escudo: demo y B del tutorial | Solo la demo: B aparece justo tras ver al aliado hacer un parry, es buen sitio para aprenderlo | Álvaro |
| Aviso | Brillo del escudo + «tin», además de los ojos | Solo los ojos: el castigo parecería arbitrario | Álvaro |
| Estocada en carrera en la ventana | Rompe la guardia, como hoy | También parry: dejaría la estocada sin uso contra el escudo | Álvaro |
| Reacción del esqueleto | Reactiva: solo si el golpe le llega en la ventana | — | Álvaro (petición) |
| Arte | Reutilizar `bloquear` (acelerado), el tajo y `recibir_dano`; nada en Blender | Clip de parry propio: coste y riesgo de cruces (escudo–cráneo) sin ganancia clara a esta escala | Claude |
| Daño del castigo | 1 (tajo normal) | 2: con 3–4 rombos sería demasiado duro para un error de lectura | Claude |
| Aturdido del caballero sin escape (ni rodar) | Sí, 1 s | Escapar rodando: anularía el castigo, que es lo que se pide | Claude (de la petición) |
| Dónde vive el aturdido del caballero | Estado `ATURDIDO` en `Jugador` con la lógica en un componente pequeño (p. ej. `Aturdimiento`) | Todo dentro de `jugador.gd`: ya supera las 1.000 líneas (regla de > ~600 → componentes) | Claude |
| Resultado devuelto al caballero | `Golpe.PARRY` (sin rebote ni parada de acierto del caballero) | Un resultado nuevo: no hace falta, PARRY ya significa «te lo han devuelto» | Claude |
| Parry también en guardia (`ACECHO`) | No | Haría el escudo impenetrable de frente y sin aviso; hoy el rebote ya castiga | Claude |

## Impacto en lo existente

- `juego/scripts/personajes/esqueleto.gd`: ventana, parry, gesto, tajo de castigo, aviso; `recibir_golpe` mira la
  ventana; `reiniciar()` limpia el estado nuevo; `@export parry_al_atacar`.
- `juego/scripts/personajes/jugador.gd`: estado `ATURDIDO` y `aturdir()`; `_aplicar_golpe` trata `PARRY` como un
  golpe devuelto (sin rebote, sin parada de acierto); `en_recuperacion()`; `_resolver_golpe` (aturdido = sin
  guardia); limpieza al reaparecer y reiniciar.
- Componente nuevo `juego/scripts/personajes/aturdimiento.gd` (nombre a criterio) para no engordar `jugador.gd`.
- `juego/scripts/personajes/enemigo.gd`: si se saca `_crear_estrellas` a algo común (p. ej. `Efectos.estrellas()`).
- `juego/scripts/nucleo/sonidos.gd`: eventos `parry_esqueleto`, `aviso_parry`, `aturdido` (descripción para el paquete
  Sonniss + síntesis provisional), y `juego/audio/LEEME.md` si lista los eventos.
- `juego/scripts/nucleo/efectos.gd`: destello del escudo (si se hace como efecto común).
- Pruebas que hay que revisar:
  - `guiones/estrategia.gd`: golpea de frente en guardia (rebote, sigue igual), castiga tras su impacto (sigue igual).
    Comprobar que no golpea por casualidad dentro de la ventana; si lo hace, el guion debe esperar a la recuperación.
  - `guiones/acoso.gd`, `combate.gd`, `lateral.gd`, `carrera.gd`, `tutorial_ruinas.gd` (el piloto gana a B
    contraatacando en `en_recuperacion()`, debería seguir valiendo).
- Docs: `docs/esqueleto.md` (comportamiento del ataque), `docs/caballero.md` (estado aturdido), `CLAUDE.md` (estado
  actual), `juego/README.md` si describe la IA.
- Ninguna contradicción con otras specs abiertas (todas están `implementada`). La tarea `revisa-parry` calibró el
  enfriamiento del parry del caballero con la cadencia del esqueleto (1 s): no cambia la cadencia.

## Arte y sonido

- **Sin cambios en Blender.** Clips existentes del esqueleto: `bloquear` (gesto de parry, a ritmo 2), `atacar_2_tajo_izq_der`.
  Del caballero: `recibir_dano` congelado. No hay holguras nuevas que medir.
- **Destello del escudo**: brillo frío (blanco azulado) breve en el borde del escudo del esqueleto al abrirse la
  ventana. Debe leerse desde la cámara isométrica también con el esqueleto de espaldas a la luz.
- **Estrellas** del caballero: las de los enemigos (`✦` doradas girando).
- **Sonidos nuevos** (provisionales sintetizados en `Sonidos`, con su descripción para el paquete):
  - `aviso_parry`: «tin», campanilla metálica corta y aguda (shield glint, metal ting, short);
  - `parry_esqueleto`: choque metálico seco de desvío (parry, sword deflect, sharp metal clash);
  - `aturdido`: zumbido/pajaritos breves de aturdimiento (stun, dizzy, short ringing).

## Plan de implementación

1. **Caballero aturdido** (sin que nadie lo use aún): estado `ATURDIDO`, `aturdir(origen, segundos)`, componente,
   estrellas comunes, sonido `aturdido`, limpieza al reaparecer y reiniciar. Prueba unitaria o guion corto que lo
   aturde a mano y comprueba que no responde a los botones, que se le puede herir y que se recupera. Batería en verde.
2. **Ventana y parry del esqueleto**: `recibir_golpe` con la ventana, `Golpe.PARRY` devuelto, llamada a
   `Jugador.aturdir`, chispas, sonido `parry_esqueleto`, parada; `_aplicar_golpe` del caballero sin rebote ante
   `PARRY`. Guion nuevo `contraparry` (ver «Pruebas»).
3. **Gesto y tajo de castigo**: `bloquear` a ritmo 2, reinicio del tajo a ritmo 1, golpe al caballero aturdido.
4. **Aviso**: destello del escudo y `aviso_parry` al abrirse la ventana.
5. **Revisión de guiones existentes** (`estrategia`, `acoso`, `tutorial_ruinas`...) y batería completa en verde.
6. **Docs** (`docs/esqueleto.md`, `docs/caballero.md`, `CLAUDE.md`) y GIF/hoja de contactos del parry para Álvaro.

## Criterios de aceptación

- [x] **CA1** — Golpear de frente con el combo a un esqueleto con escudo mientras prepara su tajo (antes de su
  impacto) no le quita vida: hace parry, el caballero queda aturdido y el esqueleto le acierta su tajo (−1 rombo). ·
  *Cómo se comprueba:* guion `contraparry` (machaca atacar de frente tras el rebote; comprueba vida del esqueleto
  intacta, estado aturdido del caballero y su vida −1).
- [x] **CA2** — El aturdimiento dura 1,0 s (± 1 fotograma de física), con estrellas visibles, y en ese tiempo atacar,
  rodar, saltar, defender y moverse no hacen nada; al terminar sin golpe vuelve a `LIBRE` y no sale ninguna acción
  guardada en el búfer. · *Cómo se comprueba:* guion `contraparry` (o prueba del paso 1) con pulsaciones durante el
  aturdimiento.
- [x] **CA3** — Golpear por la espalda (fuera de 75°) durante su preparación le hiere y le corta el ataque, como hoy. ·
  *Cómo se comprueba:* guion `contraparry`.
- [x] **CA4** — Tras su impacto (recuperación) se le sigue hiriendo de frente. · *Cómo se comprueba:* guiones
  `estrategia` (castigo de frente) y `contraparry`.
- [x] **CA5** — La estocada en carrera dentro de la ventana le rompe la guardia (aturdido 1 s, sin daño) y no aturde
  al caballero. · *Cómo se comprueba:* guion `contraparry` (o `carrera` ampliado).
- [x] **CA6** — El ataque en caída dentro de la ventana le hiere (2 de daño). · *Cómo se comprueba:* guion `contraparry`.
- [x] **CA7** — El parry y la defensa perfecta del caballero contra su tajo funcionan como antes. · *Cómo se
  comprueba:* guiones existentes (`combate`, `estrategia`, `tutorial_ruinas`) en verde.
- [x] **CA8** — Los esqueletos sin escudo (arena, claro del tutorial) no hacen parry: golpearles en su preparación les
  hiere. · *Cómo se comprueba:* guion `contraparry` con un `esqueleto_sin_escudo` (o `arena`).
- [x] **CA9** — Al empezar cada ataque de un esqueleto con escudo suenan `aviso_parry` y se ve el destello del escudo;
  al hacer parry suena `parry_esqueleto`; al aturdirse el caballero, `aturdido`. · *Cómo se comprueba:* guion
  (registro de sonidos de `Sonidos`, si existe; si no, contador) y captura del destello.
- [x] **CA10** — Reiniciar, morir aturdido y reaparecer, y pausar durante el aturdimiento no dejan estrellas ni el
  estado colgado. · *Cómo se comprueba:* guion `contraparry` (o `reinicio` / `tutorial_muerte` ampliados).
- [x] **CA11** — `pruebas.bat` en verde, sin `ERROR` ni fugas. · *Cómo se comprueba:* batería.
- [ ] **CA12** — Se lee y se siente bien: el aviso se ve con la cámara isométrica, el castigo se entiende y rodear o
  hacer parry es la respuesta natural. · *Cómo se comprueba:* GIF del parry para Álvaro y Álvaro jugando (ruinas de la
  demo y B del tutorial).

## Pruebas

- **Guion nuevo `contraparry`** (demo, ruinas; aparta a los demás enemigos como `estrategia.gd`):
  1. golpe de frente en guardia → rebote; seguir machacando atacar de frente → parry del esqueleto, caballero
     aturdido, vida del esqueleto intacta, caballero −1 (CA1);
  2. pulsaciones durante el aturdimiento ignoradas; duración 1,0 s (CA2);
  3. rodar a su espalda y golpearle en plena preparación → le hiere (CA3);
  4. estocada en carrera en la ventana → guardia rota (CA5); ataque en caída en la ventana → herido (CA6);
  5. un esqueleto sin escudo en su preparación → herido (CA8);
  6. sonidos y reinicio/pausa durante el aturdimiento (CA9, CA10).
- **Validar rompiendo el código**: quitar la comprobación de ventana (el esqueleto vuelve a ser herido) → falla CA1;
  ignorar el ángulo (parry también por la espalda) → falla CA3; poner el aturdimiento a 0,3 s → falla CA2; quitar
  la excepción de `rompe_guardia` → falla CA5; aplicar la ventana a los sin escudo → falla CA8.
- Revisar y, si hace falta, ajustar sin cambiar su intención: `estrategia`, `acoso`, `combate`, `lateral`,
  `carrera`, `tutorial_ruinas`.

## Riesgos

- **Guiones existentes que golpean de frente por casualidad durante la preparación** ahora acabarían aturdidos: hay
  que ajustarlos para que esperen a la recuperación, sin perder lo que prueban.
- **Demasiado duro**: si en la práctica el contraataque tras el rebote llega tan rápido que no da tiempo a reaccionar,
  ajustar (más tiempo en `BLOQUEO` antes de contraatacar o aviso más largo), no quitar la mecánica. Lo valida Álvaro.
- **Legibilidad del destello** en el escudo con la paleta sombría: si no se ve, subir intensidad o usar un sprite.
- **`jugador.gd` grande**: meter el estado nuevo con cuidado de no duplicar la lógica de `HERIDO`.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-10 — aprobada por Álvaro.
- 2026-12-10 — creada (ronda 1: ventana hasta el impacto, todos los esqueletos con escudo, aviso con brillo y «tin»,
  la estocada en carrera sigue rompiendo la guardia).
- 2026-12-10 — implementada. Evidencias: guion `contraparry` (22 comprobaciones; CA1–CA6, CA8–CA10), `combate`,
  `estrategia` y `tutorial_ruinas` (CA7), `pruebas.bat` entero en verde (CA11). Capturas en
  `arte/previews/contraparry/` (brillo del escudo, aturdido, castigo). CA12 lo valida Álvaro jugando.
  Desviaciones menores (decisiones de Claude): estrellas del caballero a 1,0 m (a 1,2 m, en la vista isométrica parecían
  del esqueleto de detrás); CA3–CA6 y CA8 se comprueban entregando golpes construidos al esqueleto en su ventana (como
  `arena`), y CA1 machacando atacar de verdad; «reiniciar» recarga la escena, así que CA10 cubre pausa y muerte.
