# Combates del patio y emboscada de la plaza (tramo 2 del tutorial)

- **Tarea:** `t2-emboscada`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-15 · **Última revisión:** 2026-12-15

## Petición original

> Los combates sencillos del tramo 2 del tutorial y la emboscada de la plaza. Lee docs/niveles/tutorial_02_prompt.md,
> beats ③, ⑤ y ⑥, §5.4 (táctica de flanqueo), §5.8 (muerte en este tramo) y §7 (valores), y la ficha de enemigos.
>
> - ③ Patio de las raíces: P1 con escudo de pie en (37, 45,5); P2 sin escudo dormido en (30,5, 50,5), que se alza al
>   entrar en la zona.
> - ⑥ Plaza: F1 con escudo en (34, 16); F2 y F3 sin escudo dormidos en (27, 25,5) y (41, 25,5). Trigger en la línea
>   z = 27, de x = 28 a x = 40: F1 avanza rodeando la estatua y, 0,6 s después, F2 y F3 se alzan y buscan los flancos.
>   Cámara a ×1,15 durante el combate. F1 suelta una llamita fija.
> - Táctica FLANQUEAR exportable en Esqueleto (2,2 m del jugador, ±90° del eje jugador–F1) y cadencia de grupo de
>   0,9 s, manteniendo «solo ataca uno a la vez» (decidido: no se deja atacar a dos a la vez).
> - Reglas de muerte de §5.8 en t2_patio y t2_plaza: los que esperaban un trigger vuelven de pie a su puesto y se
>   activan al entrar en la zona.
>
> Hecha cuando: en la plaza me rodean de verdad (golpes que me llegan por los lados) y gano retrocediendo o quitándome
> primero a los que no tienen escudo; al morir reaparezco en CP3 y la plaza no se rompe. Guiones t2_patio,
> t2_emboscada y t2_muerte_plaza.

**Añadido en el refinado (Álvaro):** un cuarto esqueleto sin escudo, **F4**, sale siempre a la espalda del jugador para
cerrarle la retirada (ver Diseño). Al salir de la zona, los enemigos **no recuperan vida**.

## Resumen

Se ponen los dos primeros combates del santuario. En el patio (③), un esqueleto con escudo y otro sin escudo que se
alza al entrar. En la plaza (⑥), una emboscada de cuatro: F1 con escudo de frente, F2 y F3 que se alzan y toman los
flancos (táctica nueva `FLANQUEAR` en `Esqueleto`), y F4 que se alza a la espalda del caballero. Se añaden la cadencia de
grupo, el zoom ×1,15, la llamita de F1 y las reglas de muerte de las dos zonas.

## Experiencia de juego buscada

- **Patio:** repaso tranquilo de bloquear y contraatacar, con un segundo enemigo que castiga olvidarse de la espalda.
- **Plaza:** «me rodean de verdad». Mientras el escudo de F1 te entretiene de frente, te llegan golpes por los lados
  y, sin avisar, un esqueleto se alza detrás e impide huir hacia CP3. Indefensión, pero legible: nadie ataca a la vez
  (uno cada ≥ 0,9 s, y siempre con el aviso de siempre: ojos que brillan y tajo lento) y los que se alzan avisan con
  polvo y ruido de huesos. Se gana yendo a por los que no tienen escudo primero, o reposicionándose para tenerlos
  delante. La cámara se abre un 15 % para ver los flancos.
- Sin textos en pantalla.

## Alcance

- **Incluye:** ③ y ⑥ (F1–F4), el nodo `TramoRuinasCombates`, `FLANQUEAR` y la cadencia de grupo en `Esqueleto`, el
  zoom, la llamita de F1, las reglas de muerte en `t2_patio` y `t2_plaza`, los montones de huesos de los que
  duermen, los guiones `t2_patio`, `t2_emboscada`, `t2_muerte_plaza` y una unitaria de la geometría.
- **No incluye:** arqueros y su director, K y el foso; atmósfera (la antorcha de (34, 13,8) es de `t2-atmosfera`);
  estatua E2 y las vasijas (`t2-desvios-estatuas`); sonidos nuevos (se usan `huesos` y `aviso_ataque`, que ya existen);
  la escalinata 1 y CP3, que ya están (⑤ se limita a comprobar que reaparecer en CP3 funciona).

## Diseño

Coordenadas **locales** del tramo (mundo = local + (74, 0, −55,5)); el nodo cuelga de `Tramo2` y usa locales.

### Nodo `TramoRuinasCombates` (nuevo; lo crea `TramoRuinas._ready()`)
Modelo: `TutorialCombate` (tramo 1). Crea los enemigos con las escenas existentes (`esqueleto.tscn`,
`esqueleto_sin_escudo.tscn`), vigila los triggers y los zooms, y reacciona a la muerte del caballero. `sigilo = false`,
`rearmarse = false`, `reinicio_memorial = false` en todos. Las zonas salen de `zona_en()` de su puesto
(`t2_patio`, `t2_plaza`); **todo puesto tiene que caer dentro de su zona** (la comprobación va en la unitaria).

### ③ Patio de las raíces
| Quién | Puesto | Estado inicial |
|---|---|---|
| P1, con escudo | (37, 45,5), mirando a la entrada (24, 46,5) | de pie |
| P2, sin escudo | (30,5, 50,5) | `dormir()` sobre un montón de huesos |

- P2 se alza (`alzarse()`, 1,5 s) **la primera vez** que el caballero está en la zona `t2_patio`. Un solo uso.
- Sin zoom, sin llamitas, sin textos. P1 reacciona a la vista como cualquier esqueleto (zona, `vista`, `correa`).

### ⑥ Plaza: la emboscada
| Quién | Puesto | Estado inicial |
|---|---|---|
| F1, con escudo | (34, 16), mirando al sur | de pie, **inmóvil** (bajo guion) hasta el trigger |
| F2, sin escudo | (27, 25,5) | `dormir()` en la hornacina oeste |
| F3, sin escudo | (41, 25,5) | `dormir()` en la hornacina este |
| F4, sin escudo | oculto hasta salir; sale en (28,8, 28,0) o (39,2, 28,0) (junto a un pilar sur) | `dormir()` |

**Trigger** de un solo uso en la línea z = 27, de x = 28 a x = 40 (el caballero cruza yendo al norte):
1. **t = 0:** F1 sale de su guion y echa a andar a velocidad de persecución, rodeando la estatua por
   (34, 16) → (30,2, 20,2) → (32,5, 26); al llegar, `desguionizar()` y pelea con su IA normal. Empieza el zoom.
2. **t = 0,6 s:** F2 y F3 se alzan (1,5 s). Ya de pie, `FLANQUEAR` los lleva a los flancos y de ahí acechan como siempre.
3. **t = 5 s de tiempo en la plaza** (ver «F4»): F4 se alza a la espalda del caballero.

**Táctica `FLANQUEAR`** (F2 y F3; en `Esqueleto`, exportada):
- Exports nuevos: `tactica` (enum `NINGUNA`, `FLANQUEAR`), `frontal: Esqueleto` (la referencia a F1), `lado`
  (+1 / −1: F2 = −1 oeste, F3 = +1 este), `dist_flanqueo` (2,2 m), `angulo_flanqueo` (90°), `radio_llegada` (0,4 m).
- Antes del acecho calcula el **punto de flanco**: a `dist_flanqueo` del caballero y rotado `lado · angulo_flanqueo` desde
  el eje caballero → F1 (la función pura vive en `TacticaFlanqueo`, ver abajo). Lo **recalcula cada fotograma**, así
  que se mueve con el caballero y con F1. Va hacia él a `vel_persecucion`, **sin cubrirse el paso**: si el caballero
  retrocede en línea recta, los flanqueadores (más lentos) se quedan atrás y acaban delante de él.
- «Llegado» = a ≤ `radio_llegada` del punto: entonces acecha como siempre (el acecho ya corrige la distancia hasta
  `dist_acecho` 1,4 m y rodea). Si se aleja de nuevo más de 1,0 m del punto, vuelve a buscarlo.
- `_puede_atacar` admite iniciar el tajo hasta `dist_flanqueo + 0,2` m cuando la táctica está activa: el tajo ya se
  acerca mientras prepara (ver `_atacando`), y a 2,2 m de partida no llegaría a empezar con el 1,9 m actual.
- **Sin frontal** (F1 muerto, nulo o fuera de la zona) o sin objetivo, `FLANQUEAR` no hace nada: acecha normal.
- Sin gracia tras llegar al flanco (decidido): atacan en cuanto haya brecha (paciencia 1,8–3,2 s, caballero en
  recuperación o contraataque pendiente).

**Cadencia de grupo** (exports nuevos de `Esqueleto`): `grupo_ataque: StringName` (vacío = sin grupo) y
`cadencia_grupo` (0,9 s). `_puede_atacar` exige además que ningún compañero **vivo** del mismo grupo haya empezado un
ataque hace menos de `cadencia_grupo` s (se calcula con el `_t_desde_ataque` de los compañeros; **no se añade ningún
`static var`**: `_turno` ya existe y sigue garantizando «solo ataca uno a la vez»). F1–F4 comparten el grupo
`&"t2_plaza"`. Patio: sin grupo.

**F4: el que te cierra la retirada** (decidido por Álvaro):
- Sale **siempre**, no solo si retrocedes. Sin escudo, y sin `FLANQUEAR` (acecha normal).
- Se cuentan **5 s de tiempo en la plaza** desde el trigger: el contador solo avanza con el caballero vivo y dentro de
  `t2_plaza`; si muere o sale, se detiene y sigue al volver (así «sale siempre» aunque mueras antes de los 5 s).
- Al cumplirse, F4 se coloca (`cambiar_puesto()` + `global_position`, estando dormido y oculto) en el puesto de
  **flanco sur más lejano al caballero** en ese instante: (28,8, 28,0) o (39,2, 28,0) y se alza con `alzarse()`
  (polvo y ruido de huesos, 1,5 s). Ese puesto pasa a ser **su puesto de siempre**: se une a los demás como si hubiera
  estado desde el principio (zona `t2_plaza`, vuelve ahí al reiniciarse).
- **Por qué esos puntos y no el pilar:** los pilares sur, (27,2, 29,6) y (40,8, 29,6), están a 9,5 m del centro de la
  plaza, **fuera** del claro de 8 m: un enemigo allí no tendría zona (`zona == ""`) y no se reiniciaría con la muerte.
  Los puntos de F4 están a 1,4 m hacia dentro, a 7,2 m del centro. Se fijan en `MapaRuinas` y los verifica la unitaria.
- Montón de huesos visible en los dos puntos (como el de F2/F3), para que el jugador lo vea al pasar.

**Llamita:** al morir F1 suelta una llamita fija (valor 1) donde cae, como el esqueleto del claro
(`TutorialCombate.soltar_llamita`; extraer lo común si hace falta, sin duplicar). F2–F4 y P1–P2 no la sueltan.

**Cámara:** `CamaraIso.ajustar_zoom(1,15, 0,6)` desde el trigger mientras el combate esté activo; vuelve a 1,0 al
terminar. Activo = trigger disparado **y** queda alguien vivo o pendiente de salir (F1–F3 vivos, o F4 sin salir o
vivo) **y** el caballero está en `t2_plaza`. Sale de la plaza o muere → 1,0; entra otra vez con el combate sin acabar →
1,15.

### Reglas de muerte (§5.8, en `t2_patio` y `t2_plaza`)
Al reaparecer (`Jugador.reaparecio`, pantalla aún en negro), además de lo que ya hace `NivelTutorial._al_reaparecer`:
- **Muertos siguen muertos** (también F1: su llamita, si no se cogió, sigue donde cayó). Esperanza y oro se conservan.
- **Vivos** de la zona de la muerte: vuelven de pie a su puesto con la vida llena (`Enemigo.reiniciar()`, ya existe).
- **Los que no se habían alzado** (P2 sin entrar, F2–F4 sin salir) siguen dormidos y se alzarán cuando toque.
- **Los que se estaban alzando** acaban de alzarse y quedan de pie en su puesto.
- **F1 en pleno recorrido guionizado:** el recorrido se cancela, sale de su guion y vuelve a su puesto (de pie).
- El trigger de la plaza **no se repite**. Tras reaparecer en CP3 (33,5, 32,5, fuera de la zona), F1–F4 vivos están en
  sus puestos y se activan solos al entrar en la plaza (`vista` 10 m, ver tabla); F4, si no había salido, sale a los 5 s
  de tiempo en la plaza. Si F4 ya había salido, está en su puesto sur y se activa como los demás.
- El zoom vuelve a 1,0 al morir.

### Salir de la zona (decidido por Álvaro)
Nadie sigue al caballero fuera de su zona (regla de siempre): vuelven a su puesto, **sin recuperar vida**
(`recupera_vida = false`, a diferencia del claro). F4 incluido: ya está en su puesto de la plaza.

### Tabla de valores (todos exportados en `TramoRuinasCombates` o en `Esqueleto`, ajustables)
| Parámetro | Valor inicial | Dónde |
|---|---|---|
| P1, P2, F1–F4: vida | 3 | `Enemigo.vida_maxima` |
| `vista` / `correa` de los 6 (anclada al centro de su zona: patio (33, 46), plaza (34, 23)) | 10 m / 14 m (antes 7 / 10) | `Esqueleto.vista`, `correa`, `ancla_correa` |
| `recupera_vida` | false | `Esqueleto.recupera_vida` |
| F2 y F3 se alzan | 0,6 s tras el trigger; alzarse 1,5 s | `TramoRuinasCombates.retardo_flancos`, `Enemigo.t_alzarse` |
| Flanqueo: distancia / ángulo / llegada | 2,2 m / 90° / 0,4 m | `Esqueleto.dist_flanqueo`, `angulo_flanqueo`, `radio_llegada` |
| Cadencia de grupo | 0,9 s | `Esqueleto.cadencia_grupo` |
| F4: tiempo en la plaza hasta salir | 5,0 s | `TramoRuinasCombates.retardo_f4` |
| Zoom de la emboscada / duración | ×1,15 / 0,6 s | `TramoRuinasCombates.zoom_emboscada`, `t_zoom` |
| Velocidad de F1 en su recorrido | `vel_persecucion` (2,3 m/s) | reutiliza `Esqueleto` |
| Llamita de F1 | valor 1 | reutiliza `LlamaEsperanza` |

El resto de la IA (acecho 1,4 m, paciencia, alcance 1,9 m, cadencia propia 1 s, aviso, parry) se queda como está.

### Casos límite
- **Caballero con armas guardadas / pasivo:** igual que con cualquier esqueleto; no se cambia.
- **Mata a F1 antes de que lleguen F2/F3:** `FLANQUEAR` sin frontal = acecho normal. Siguen vivos y atacan uno a uno.
- **Mata a F2 y F3 y no ha salido F4:** el zoom sigue y F4 sale a su hora.
- **Pausa o menú abierto:** el contador de 5 s y los retardos usan `await esperar()` / el delta de `_physics_process`,
  que ya respetan la pausa.
- **Entra en el patio, P2 se alza y el caballero sale (hacia ② o ④):** P2 está de pie; vuelve a su puesto con la vida
  llena si había recibido daño (reinicia solo en la muerte; la correa lo trae de vuelta). Sin cambios en la regla.
- **Desvíos ④ (hornacina) y ⑦ (cornisa):** están fuera de `t2_patio`/`t2_plaza` o por encima del suelo del combate; no
  se sigue al caballero allí. ④ queda dentro de la correa de P1/P2 solo si el caballero va hacia el patio.
- **Mando y teclado:** sin cambios; el zoom y los avisos son los de siempre.
- **Demo:** no usa estos enemigos; `FLANQUEAR` y el grupo son opcionales y vienen apagados, así que no cambia nada.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Solo ataca uno a la vez | Se mantiene `_turno`; los flancos dan ángulos, no golpes simultáneos | Dejar atacar a dos: demasiado duro para el tutorial | Álvaro (doc de nivel §11) |
| Cadencia de grupo | 0,9 s entre ataques de miembros distintos | Estático nuevo para recordar el último ataque: choca con la regla de `static var` | Claude (calculada con `_t_desde_ataque` de los compañeros) |
| F4, esqueleto sorpresa | Un cuarto esqueleto **sin escudo** que sale siempre a la espalda | Solo si retrocedes: se ve venir; con escudo: demasiado abusivo | Álvaro |
| Cómo aparece F4 | Se alza de un montón de huesos (1,5 s, polvo y ruido) | Salir andando de detrás del pilar: exige un estado de espera oculto y puede verse antes | Álvaro |
| Cuándo y dónde sale F4 | 5 s de tiempo en la plaza tras el trigger, por el flanco sur más lejano al caballero | Al caer el primero; lado fijo | Álvaro |
| Puestos de F4 | (28,8, 28,0) y (39,2, 28,0) | Pegado al pilar (fuera de la zona: sin zona ni reinicio) | Claude |
| Retirada | Sin recuperar vida | Recuperarla como el claro | Álvaro |
| Gracia tras llegar al flanco | Ninguna | 1,0 s de gracia | Álvaro |
| Punto de flanco | Se recalcula cada fotograma y no cubre el paso | Fijarlo al llegar: los flanqueadores quedan clavados; retroceder no tendría efecto | Claude |
| Valores de zona | `vista` 10 m, `correa` 14 m, ancla al centro de la zona | 7 / 10: P1 y F1 no reparan en ti hasta estar encima | Claude |
| Pruebas ya existentes | `t2_recorrido` y `t2_limites` apagan estos combates con `TramoRuinasCombates.apagar()` | Dejar los enemigos: el recorrido ya no acabaría | Claude |
| Comprobación de zonas | Unitaria sobre `MapaRuinas`: los 11 puestos caen en su zona | Probarlo a ojo | Claude |

## Impacto en lo existente

- **`Esqueleto._puede_atacar`** gana dos condiciones opcionales (alcance de flanqueo y cadencia de grupo). Con los
  valores por defecto (`tactica = NINGUNA`, `grupo_ataque = &""`) el comportamiento es el de hoy; las pruebas
  `estrategia`, `acoso`, `lateral`, `contraparry` y `arena` deben seguir en verde.
- **`t2_recorrido` y `t2_limites`** cruzan patio y plaza: se les añade `apagar()` (ver Decisiones). Los nuevos guiones
  juegan con los enemigos puestos.
- **`NivelTutorial._al_reaparecer`** solo reinicia con `enemigo.zona == _zona_muerte`; los enemigos de aquí tienen zona
  (los puntos de F4 están dentro de la plaza). Los casos de F1 guionizado y los que se alzaban los trata
  `TramoRuinasCombates`.
- **`docs/niveles/tutorial_02_prompt.md`** y su JSON: la tarea cambia el diseño (F4, retirada sin recuperar vida). Se
  actualizan en la implementación: §4 ⑥, §5.4, §5.8, §7 y la tabla de zonas de enemigos (ver abajo).
- **«No añadas mecánicas que no estén aquí sin preguntarme» (§10):** F4 está aprobado por Álvaro en esta conversación.
- `TutorialCombate.soltar_llamita` es reutilizable; no duplicarlo (mover a un lugar común, p. ej. `LlamaEsperanza.soltar()`).

### Archivos que se tocarán

| Archivo | Qué cambia (función o sección, si se sabe) |
|---|---|
| `juego/scripts/escenario/tramo_ruinas_combates.gd` (nuevo) | Nodo `TramoRuinasCombates`: enemigos de ③ y ⑥, triggers, recorrido de F1, F4, zoom, muerte, `apagar()` |
| `juego/scripts/personajes/tactica_flanqueo.gd` (nuevo) | `TacticaFlanqueo` (RefCounted, pura): `punto_de_flanco()`, `grupo_permite()` |
| `juego/scripts/personajes/esqueleto.gd` | Exports de táctica y grupo; `_moverse()` (rama de acecho y llegada); `_puede_atacar()` |
| `juego/scripts/escenario/tramo_ruinas.gd` | `_ready()`: crea `TramoRuinasCombates` |
| `juego/scripts/escenario/mapa_ruinas.gd` | Constantes de los puestos de ③ y ⑥ (patio, plaza, puestos de F4, recorrido de F1, trigger) |
| `juego/scripts/escenario/tutorial_combate.gd` o `llama_esperanza.gd` | Sacar `soltar_llamita` a un sitio común |
| `juego/scripts/escenario/decorado_ruinas.gd` | Montones de huesos de P2, F2, F3 y F4 (reutiliza `DecoradoTutorial.huesos()`) |
| `juego/pruebas/unitarias/prueba_tactica_flanqueo.gd` (nueva) | Punto de flanco y cadencia de grupo |
| `juego/pruebas/unitarias/prueba_mapa_ruinas.gd` | Los puestos están en sus zonas |
| `juego/pruebas/guiones/t2_patio.gd`, `t2_emboscada.gd`, `t2_muerte_plaza.gd` (nuevos) | Los tres guiones |
| `juego/pruebas/guiones/t2_recorrido.gd`, `t2_limites.gd` | `apagar()` los combates |
| `docs/niveles/tutorial_02_prompt.md` y `tutorial_02_nivel.json` | Cambios de diseño (F4, retirada) |

## Conocimiento

- **Leer para implementar:** `mecanicas/enemigos.md`, `mecanicas/tutorial.md`, `mecanicas/vida_muerte_reaparicion.md`,
  `mecanicas/camara_y_fijado.md` (zoom); `estructura/personajes.md`, `estructura/escenario_tramos.md`,
  `estructura/escenario_niveles.md` (`TutorialCombate`), `estructura/pruebas.md`. Código: `Esqueleto._moverse` y
  `_puede_atacar` (`esqueleto.gd` 147–225), `Enemigo` «Dormido, alzarse y guion» (`enemigo.gd` 286–380),
  `TutorialCombate` (modelo), `NivelTutorial._al_reaparecer`.
- **Actualizar o crear al terminar:** `mecanicas/enemigos.md` (flanqueo, cadencia de grupo, valores), `mecanicas/tutorial.md`
  (combates del santuario), `estructura/personajes.md` (`TacticaFlanqueo`, exports de `Esqueleto`),
  `estructura/escenario_tramos.md` (`TramoRuinasCombates`, constantes de `MapaRuinas`), `estructura/pruebas.md` (tres
  guiones y la unitaria), `estructura/escenario_niveles.md` si `soltar_llamita` se mueve. Archivos nuevos: añadirlos a su
  ficha (lo exige `prueba_conocimiento`).
- **Corregido durante el refinado:** nada (las fichas coincidían con el código).

## Arte y sonido

- Arte: montones de huesos (ya existe `DecoradoTutorial.huesos()`) en los puestos dormidos. Nada nuevo en Blender.
- Sonido: `huesos` al alzarse y `aviso_ataque` al preparar el tajo (ya existen). Nada nuevo.

## Plan de implementación

1. **Táctica pura y su prueba.** `TacticaFlanqueo` (`punto_de_flanco`, `grupo_permite`) + `prueba_tactica_flanqueo`.
   Romperla a propósito (lado invertido, 0,9 → 0) y ver que falla.
2. **`Esqueleto`: exports, flanqueo y grupo**, apagados por defecto. Comprobar que `estrategia`, `acoso`, `lateral`,
   `contraparry` y `arena` siguen en verde.
3. **Datos en `MapaRuinas`** (puestos, recorrido de F1, trigger, puntos de F4) + prueba de zonas.
4. **③ Patio:** `TramoRuinasCombates` con P1, P2 y su guion `t2_patio`.
5. **⑥ Plaza:** F1 con su recorrido, F2 y F3 con `FLANQUEAR`, F4, zoom, llamita y `t2_emboscada`.
6. **Muerte:** reaparición, F1 guionizado, alzándose y F4 pendiente + `t2_muerte_plaza`.
7. **`apagar()`** en `t2_recorrido` y `t2_limites`; pasada de `pruebas.bat` entera.
8. **Fotos** desde la cámara de juego: patio al entrar, plaza con los flanqueadores en su sitio y con F4 recién alzado
   (`arte/previews/t2_emboscada/`).
9. Actualizar el conocimiento y `docs/niveles/tutorial_02_prompt.md` (+ JSON).

## Criterios de aceptación

- [x] **CA1** — Punto de flanco: a 2,2 m del caballero, perpendicular al eje caballero–F1, uno a cada lado. · *Unitaria `prueba_tactica_flanqueo`*  ✓ prueba_tactica_flanqueo
- [x] **CA2** — Cadencia de grupo: ningún miembro empieza un ataque a menos de 0,9 s del anterior del mismo grupo; sin grupo, todo igual que hoy. · *Unitaria + guion `t2_emboscada` (instantes de `ataque_empezado`)*
- [x] **CA3** — Los puestos de ③ y ⑥ (incluidos los dos de F4) caen en `t2_patio` / `t2_plaza`. · *Unitaria `prueba_mapa_ruinas`*
- [x] **CA4** — P2 se alza al entrar por primera vez en el patio; P1 está de pie; los dos pelean; P1 hace parry y P2 deja la ventana. · *Guion `t2_patio`*
- [x] **CA5** — Cruzar z = 27 dispara la emboscada una sola vez: F1 recorre su ruta; F2 y F3 se alzan a los 0,6 s ± 0,1; los dos llegan a ≤ 0,5 m de su punto de flanco antes de acechar. · *Guion `t2_emboscada`*
- [x] **CA6** — En la plaza al menos un golpe llega **por el lado**: el atacante está a > 60° del frente del caballero al iniciar el tajo. · *Guion `t2_emboscada`*
- [x] **CA7** — Nunca hay dos en `Estado.ATAQUE` a la vez. · *Guion `t2_emboscada`*
- [x] **CA8** — F4 sale a los 5 s de tiempo en la plaza (no antes ni con el caballero fuera), por el puesto sur más lejano, y se une al grupo. · *Guion `t2_emboscada`*
- [x] **CA9** — La cámara va a ×1,15 al cruzar el trigger y vuelve a 1,0 al morir el último o al salir de la plaza. · *Guion `t2_emboscada`*
- [x] **CA10** — F1 suelta una llamita al morir, una; ningún otro la suelta. · *Guion `t2_emboscada`*
- [x] **CA11** — Al salir de la plaza, ninguno recupera vida y vuelven a su puesto. · *Guion `t2_emboscada`*
- [x] **CA12** — Muerte en la plaza: reaparece en CP3; vivos de pie y con vida llena en su puesto; muertos siguen muertos; trigger no repetido; F4 sale si no lo había hecho; F1 guionizado vuelve a su puesto; ningún `ERROR` y sin fugas. · *Guion `t2_muerte_plaza`*
- [x] **CA13** — `t2_recorrido` y `t2_limites` siguen en verde con los combates apagados; `pruebas.bat` entera en verde. · *`pruebas.bat`*
- [x] **CA14** — En la plaza «me rodean de verdad» y se gana retrocediendo o quitándose primero a los que no tienen escudo; F4 no resulta injusto. · *Lo valida Álvaro jugando*

## Pruebas

- **Unitarias:** `prueba_tactica_flanqueo` (nueva); `prueba_mapa_ruinas` (los puestos). Romper: invertir el lado de `punto_de_flanco`, poner la cadencia de grupo a 0 y mover un puesto de F4 fuera de la plaza; las tres deben fallar.
- **Guiones nuevos:** `t2_patio` (P1/P2), `t2_emboscada` (trigger, flancos, F4, zoom, llamita, un solo atacante), `t2_muerte_plaza` (morir con F1 en marcha y con F4 pendiente, y reaparecer en CP3). Romper: sin `desguionizar()` de F1, sin la espera de F4 y con `recupera_vida = true`.
- **Modificados:** `t2_recorrido`, `t2_limites` (`apagar()`).
- `pruebas/resultado.txt` es el informe; no se vuelca la consola.

## Riesgos

- **Equilibrio:** cuatro esqueletos con una cadencia de ~1 s pueden ser mucho para un tutorial. Todo está exportado; Álvaro valida jugando y se ajustan `cadencia_grupo`, `paciencia` y los tiempos.
- **Espacio de retirada:** el plano de la plaza tiene ~5 m de margen entre z = 26 y el borde sur de la zona (z = 31). F4 sale justo en ese borde; si resulta demasiado asfixiante, F4 puede salir de otros puntos o más tarde.
- **El flanqueo emergente:** el punto se recalcula siempre; con F1 empujado o al otro lado de la estatua, el eje puede girar y los flanqueadores cruzar delante del caballero. Se mira en las capturas; el remedio es congelar el punto cuando se esté a < 3 m.
- **`reiniciar()` ignora a los que están bajo guion:** F1 a medias de su ruta necesita el tratamiento propio de arriba.

## Preguntas abiertas

- Ninguna. (Valores por defecto aceptados: `vista` 10 m, `correa` 14 m, retardo de F4 de 5 s, puestos de F4.)

## Historial

- 2026-12-15 — creada.
- 2026-12-15 — aprobada por Álvaro.
- 2026-12-15 — implementada. Desviaciones: `vista` 14 m en el patio y 10 m en la plaza (con 10 m, P1 no veía la entrada, a 13 m); F1 deja su recorrido a 2,5 m del caballero (no llega a (32,5, 26) si ya está cerca); en `t2_emboscada` F1 muere con `morir_ya()` (su escudo no es lo que se prueba). CA14 lo valida Álvaro jugando.
- 2026-12-15 — añadido por petición de Álvaro, fuera del SPEC original: aviso «Cúrate con Y. Necesitas esperanza» la primera vez que quedan 2 rombos o menos (`Curacion.debe_avisar`, `EstadoJuego.curar_visto`, `Interfaz._avisar_curar`; ficha `curacion_y_esperanza`).
- 2026-12-15 — CA14 validado por Álvaro jugando.
