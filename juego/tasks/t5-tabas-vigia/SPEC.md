# Las tabas y el vigía del cuerno (primeros encuentros del Descenso)

- **Tarea:** `t5-tabas-vigia`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22

## Petición original

> Los dos primeros encuentros del descenso: los que juegan a las tabas y el vigía del cuerno. Lee
> docs/niveles/tutorial_05_prompt.md, beats ④ y ⑤, §5.2, §5.3 y §7. Fichas: sigilo, enemigos, combate_ataque,
> vista_arcana.
>
> Alcance:
> - Sigilo encendido en t5_corrillo y en el vigía. Dos espadachines jugando a las tabas (con sustitutos hasta que esté
>   clips-esqueleto-descenso), con «distraido» (§5.2): si no, oyen trotar al caballero por la cornisa.
> - Comprueba que el ataque en caída entra como furtivo (2 × 2) aunque aterrizar haga ruido.
> - El cuerno, su poste y la antorcha. Si al vigía le hieren y no muere, sigue corriendo.
> - Los enemigos a más de 40 m, sin proceso ni animación (§5.9): lo usan las tareas siguientes.
> - suelta_esperanza = true en los seis.
> - Vigia y Cuerno, reutilizables: corre a 2,6 m/s, toca en 0,8 s y alza a sus dormidos. Si muere antes, siguen
>   dormidos.
> - Dormidos delatables: con la túnica, sus huesos se ven en turquesa a 12 m o menos. Los dormidos de otros tramos no
>   cambian. Actualiza la ficha vista_arcana.
> - Reinicio de los dos encuentros con ReinicioMundo.
>
> Hecha cuando: salto de la cornisa y mato a uno del golpe; alcanzo al vigía corriendo y no pasa nada; si llego tarde,
> los tres se alzan y me rodean; con la túnica los veo antes. Guiones t5_cornisa y t5_vigia (las dos ramas).

## Resumen

El tramo 5 recibe sus primeros seis esqueletos: dos distraídos jugando a las tabas, a los que se cae encima desde la
cornisa, y un vigía que corre a tocar un cuerno para alzar a tres dormidos. Trae piezas reutilizables (`distraido`,
`Vigia`, `Cuerno`, dormidos delatables, reposo de enemigos lejanos) y una regla nueva: el ataque en caída sorprende.

## Experiencia de juego buscada

- **Las tabas:** una sonrisa antes del primer susto. Se les ve jugar desde arriba; la altura es un arma.
- **El vigía:** «¡que no llegue!». Premia mirar y ser rápido; llegar tarde se paga con una pelea rodeado, no con una
  muerte segura (se puede retroceder al corrillo: no salen de su zona).
- **La túnica:** quien se la pone ve la trampa antes de caer en ella.

## Alcance

- **Incluye:** los dos encuentros de ④ y ⑤, `distraido`, la sorpresa del ataque en caída, `Vigia`, `Cuerno` (con
  poste), la antorcha, los dormidos delatables, el reposo a más de 40 m, el reinicio, dos guiones y sus unitarias.
- **No incluye:** clips nuevos (`clips-esqueleto-descenso`), grabaciones de sonido, haces de luna y demás atmósfera
  (`t5-atmosfera`), el título y el memorial (`t5-titulo-caido`), troncos, ejército y el resto de beats, barreras o
  cierres en la barranquera, textos nuevos.

## Diseño

Coordenadas **locales del tramo 5** (mundo = local + (184, 0, −295)).

### Enemigos

Los seis son `esqueleto_sin_escudo.tscn` (columna «Espada» de §3), vida 3, `suelta_esperanza = true`.

| Nombre | Posición (x, z) | Sigilo | Zona | Notas |
|---|---|---|---|---|
| Taba 1 | (40,6, 154) | sí, `distraido` | `t5_corrillo` | mira a Taba 2 |
| Taba 2 | (42, 152,8) | sí, `distraido` | `t5_corrillo` | mira a Taba 1 |
| Vigía | (48,2, 143) | sí | `t5_barranquera` | mira al corrillo |
| Dormido 1 | (47,4, 139,4) | no | `t5_barranquera` | `delatable` |
| Dormido 2 | (44,4, 136,4) | no | `t5_barranquera` | `delatable` |
| Dormido 3 | (46,3, 133,2) | no | `t5_barranquera` | `delatable` |

### Distraído

`Enemigo.distraido` (export, falso): estando desprevenido **ve a 1,5 m** (mismo cono) y **oye a la mitad de
distancia** (trote y aterrizaje 2,1 m; carrera 3,1 m; también la explosión). Un golpe o un compañero alertado lo saca.
Al calmarse vuelve a estar distraído. Desde el borde de la cornisa hasta Taba 1 hay ~2,6 m: trotando no oyen;
**esprintando pegado al borde sí** (a propósito).

### El ataque en caída sorprende (regla nueva, en todo el juego)

Hoy no es furtivo si se aterriza cerca: `Jugador._tras_mover()` pone `_t_ruido_aterrizaje` al tocar suelo y el golpe
llega en `CAIDA_IMPACTO` (12), unos 3 fotogramas después; además la vista puede cazarle en el aire.

Regla: desde que empieza `Estado.CAIDA` hasta que se resuelve la onda (`_onda_hecha`), el caballero **no se ve ni se
oye** para la detección de los desprevenidos. En el fotograma de la onda, el ruido de aterrizaje cuenta a partir de ahí
(falle o acierte). Si le interrumpen en el aire (sale de `CAIDA`), se le vuelve a detectar. Un salto sin atacar no
cambia. No cambia a los ya alertados.

### Las tabas (sustituto)

Componente `PartidaTabas` con sus dos jugadores. Cada 3–5 s, alternando: uno lanza (cabeceo o gesto corto, tres o
cuatro huesecillos que saltan entre los dos y quedan en el suelo), el otro responde girando la cabeza o el cuerpo, con
emisor `tabas` (sin grabación: no se descarga nada). Se para en cuanto uno de los dos se alerta o muere; vuelve cuando
los dos están vivos y desprevenidos. Los huesecillos son mallas pequeñas por código (compartidas por `Recursos`), sin
colisión. Está escrito para que `clips-esqueleto-descenso` solo cambie el gesto por `jugar_tabas`.

### Vigía y cuerno

`Vigia` (componente de un `Esqueleto`): `cuerno`, `ruta`, `velocidad`, `t_respingo`, `t_tocar`.

1. Se dispara con el **trigger** z = 147, x de 45,4 a 49,6 (segmento que cruza el caballero), o al alertarse por
   cualquier otra vía (vista, oído, golpe).
2. «!», respingo de 0,3 s, y **corre al cuerno** por (48,2, 143) → (45, 136) → (45,7, 131,6) a 2,6 m/s (~4,7 s). No
   pelea ni se cubre mientras tanto.
3. Al llegar, **toca** durante 0,8 s (sustituto: `conjurar` si el modelo lo trae; si no, el clip disponible que mejor se
   lea, sin golpe).
4. `Cuerno.sonar()`: emite `cuerno_tocado`, sonido `cuerno_vigia` (emisor) y alza **a la vez** a su lista `alza`
   (1,5 s). Desde ahí el vigía pelea como un espadachín normal, con su puesto junto al cuerno.

**Si le hieren y no muere:** tropieza (el `HERIDO` y el empuje de siempre), y al recuperarse **sigue corriendo** desde
donde esté hacia el siguiente punto. Un golpe mientras toca corta el toque: al recuperarse empieza los 0,8 s de nuevo.
Aturdido (parry/bola) o rota la guardia: igual, sigue después. Si muere antes de sonar, los dormidos siguen dormidos.

- **Furtivo antes del trigger:** una bola desde la cornisa o el corrillo le quita 2 × 2 y lo mata sin alarma. Se deja
  así (premia mirar).
- **Los alzados «rodean»:** su `vista` debe llegar hasta el cuerno (12 m; con los 7 m de siempre el del extremo sur no
  acudiría). Sigue atacando solo uno a la vez.
- Ninguno sale de `t5_barranquera` (regla de zonas): retroceder al corrillo o seguir al campo es la salida.

`Cuerno` (escena o nodo reutilizable): poste, cuerno colgado y `alza: Array[Enemigo]`. Suena una vez hasta que se
reinicie. El poste tiene una colisión pequeña de caja (no estorba la ruta: está 0,6 m más allá del final).

### Antorcha y cuerno (lo que se ve)

Poste y cuerno en (45,7, 131), antorcha en (47,4, 130,4): mallas por código (greybox con forma reconocible: un cuerno
curvo de hueso, no una caja), llama y `OmniLight3D` cálida sin sombra. Nada en blanco puro.

### Dormidos delatables

`Enemigo.delatable` (export, falso). Componente `MarcaDelatora` (o nombre equivalente): mientras está `DORMIDO`, con la
**túnica** puesta y el caballero a ≤ 12 m en planta, se dibuja **la silueta del esqueleto tumbado** (pose final de
`caer_bocabajo`) sobre su puesto, **a través del suelo** (sin prueba de profundidad), en turquesa `#5FE3D0` con el
lenguaje del sombreador arcano y un pulso cada 2 s. Aparece y desaparece con un fundido como el de `ConjuntoArcano`
(0,6 s). Al empezar a alzarse se apaga. Sin colisión, sin zumbido, no se le puede golpear ni fijar. Los dormidos de
otros tramos (`delatable = false`) no cambian.

### Lejanos en reposo

Componente del `TramoDescenso` (reutilizable por las tareas siguientes) al que se le dan los enemigos: a **más de 40 m**
del caballero, sin proceso de física ni animación; se reactivan por debajo de 38 m (histéresis). No toca a los de otros
tramos, ni a muertos ya hundidos (no reactivar su física), ni a un vigía corriendo.

### Reinicio

- **Tabas:** `reinicio_memorial = true`; los revive `ReinicioMundo` y la partida se reanuda sola.
- **Vigía y dormidos:** `reinicio_memorial = false` (si no, `revivir()` dejaría de pie y despiertos a los alzados). Un
  nodo `EncuentroCuerno` en el grupo `reiniciables`: `reiniciar_mundo()` devuelve al vigía a su puesto (vivo,
  desprevenido, sin correr), el cuerno sin sonar y los tres `volver_a_dormir()`.
- Huesecillos, marcas y «!» no dejan nada suelto.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Distraído: vista / oído | 1,5 m / × 0,5 | sí | `Percepcion` |
| Tabas: intervalo | 3–5 s | sí | `PartidaTabas` |
| Vigía: velocidad / respingo / tocar | 2,6 m/s / 0,3 s / 0,8 s | sí | `Vigia` (export) |
| Vista de los alzados | 12 m | sí | instancia |
| Alzarse | 1,5 s | ya existe | `Enemigo.t_alzarse` |
| Delatar: distancia / pulso / fundido | 12 m / 2 s / 0,6 s | sí | `MarcaDelatora` |
| Lejanos: dormir / despertar | > 40 m / < 38 m | sí | componente del tramo |

### Casos límite

- **Saltar sin atacar** junto a las tabas: oyen el aterrizaje (≤ 2,1 m) y se alertan.
- **Sin espada** (bastón): no hay ataque en caída; la bola es furtiva y la explosión alerta.
- **El golpe de caída acierta a uno:** muere; el otro se alerta 0,3 s después (regla de siempre).
- **Caer encima de la cabeza** de un esqueleto (cápsula sobre cápsula): el ataque debe acertar igualmente y nadie se
  queda subido; comprobarlo en el primer paso.
- **El caballero muere** con el vigía corriendo, tocando o con los tres alzándose: todo vuelve a su estado inicial, sin
  cuerno fantasma tras el `await`.
- **El caballero se va** mientras corre: el vigía llega y toca igualmente; los alzados quedan en su puesto.
- **Volver a la barranquera** con el cuerno ya sonado: los vivos pelean normal; el vigía no vuelve a correr.
- **Trigger** cruzado con el vigía muerto: nada.
- **Alzado encima del caballero** (está justo sobre un puesto): no se queda empotrado.
- **Pausa y menú de equipo:** todo se congela; ponerse la túnica hace aparecer las marcas al cerrar.
- **Fijar:** dormidos y marcas no se fijan.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Sorpresa del ataque en caída | En todo el juego | Solo a distraídos: la regla sería invisible para el jugador | Álvaro |
| Vigía herido | Tropieza y sigue; tres tajos lo matan | Ni se inmuta (casi obliga a bola o caída); se para a pelear (contradice el diseño) | Álvaro |
| Silueta de los dormidos | Tumbada en su sitio | De pie enterrada: se ve desplazada | Álvaro |
| Tabas sin clips | De pie con huesecillos | Solo mirándose: no se entiende | Álvaro |
| Tipo de esqueleto | Sin escudo los seis | Con escudo: la tabla de §3 los pone en «Espada» | Claude |
| Bola furtiva contra el vigía | Permitida | Inmunidad antes del trigger | Claude, avisado |
| Reinicio del vigía y dormidos | Por su encuentro | `ReinicioMundo` directo: reviviría alzados | Claude |
| Trigger además de sigilo | Los dos | Solo vista: desde el corrillo no le «ve» (otra zona) | Claude |

## Impacto en lo existente

- **Sigilo de la demo:** la cripta gana la sorpresa del ataque en caída. Ningún otro cambio.
- **`t5-titulo-caido`** (aprobada, sin fusionar al escribir esto) toca `tramo_descenso.gd`, `cobertura.txt` y fichas:
  no hay dependencia, pero habrá que conciliar al fusionar la segunda.
- **Guiones que cruzan el tramo** (`t5_recorrido`, `t5_limites`): `TramoDescenso.apagar()` pasa a retirar también los
  encuentros; los que ya ponen su propio enemigo siguen igual.
- El piloto apaga `suelta_esperanza` en todos y los guiones deciden el sigilo: `t5_cornisa` y `t5_vigia` no lo quitan.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/combate/percepcion.gd` | Reglas puras de «distraído» |
| `juego/scripts/personajes/enemigo.gd`, `vigilancia.gd` | `distraido`, `delatable`; `_detectar()` ignora al que cae (`enemigo.gd` tiene ~580 l.: lo nuevo, en componentes) |
| `juego/scripts/personajes/esqueleto.gd` | Gancho para el modo vigía (correr, reanudar tras herido) |
| `juego/scripts/personajes/jugador.gd` | `_estado_caida()`, `ruido_radio()` y consulta de «indetectable» |
| `juego/scripts/personajes/vigia.gd`, `partida_tabas.gd`, `marca_delatora.gd` (nuevos) | Componentes |
| `juego/scripts/escenario/cuerno.gd`, `encuentros_descenso.gd`, `reposo_lejanos.gd` (nuevos; nombres orientativos) | Cuerno, montaje y reinicio, reposo |
| `juego/scripts/escenario/tramo_descenso.gd`, `mapa_descenso.gd` | Puestos, ruta, trigger (datos) y `apagar()` |
| `juego/arte/shaders/` (uno nuevo o variante de `arcano`) | Silueta a través del suelo |
| `juego/pruebas/unitarias/prueba_combate.gd`, `prueba_mapas_descenso.gd`; `guiones/t5_cornisa.gd`, `t5_vigia.gd` (nuevos); `cobertura.txt` | Pruebas |

## Conocimiento

- **Leer para implementar:** `mecanicas/sigilo.md`, `mecanicas/enemigos.md`, `mecanicas/combate_ataque.md`,
  `mecanicas/vista_arcana.md`, `estructura/personajes.md`, `estructura/escenario_tramos.md` (sección «El tramo 5»),
  `estructura/pruebas.md`.
- **Actualizar al terminar:** `sigilo` (distraído, sorpresa de la caída, vigía; quitar «El tutorial no usa el sigilo»),
  `enemigos` (vigía, cuerno, delatables, reposo lejano), `combate_ataque` (la caída sorprende), `vista_arcana` (dormidos
  delatables), `estructura/personajes`, `estructura/escenario_tramos`, `estructura/pruebas`, palabras clave «cuerno»,
  «tabas», «delatable» en los índices. Anotar en `docs/niveles/tutorial_05_prompt.md` §5.2 y §5.3 lo decidido.
- **Corregido durante el refinado:** nada.

## Arte y sonido

Sin modelos `.glb` ni clips. Mallas por código: poste, cuerno, antorcha, huesecillos. Emisores sin grabación: `tabas`,
`cuerno_vigia` (se reutiliza `huesos` y `esqueleto_alerta` donde ya suenan).

## Plan de implementación

1. **Medir el arranque** (mediana de 3).
2. La sorpresa del ataque en caída y `distraido`, con sus unitarias.
3. Las dos tabas en el corrillo y `t5_cornisa`. Comprobar que el salto desde x = 38 **alcanza**: si no, acercar los
   puestos hacia la cornisa (hasta 0,5 m) y anotarlo. Comprobar el caso de caer sobre la cabeza.
4. `PartidaTabas`. **Enseñar GIF.**
5. `Vigia`, `Cuerno`, antorcha, los tres dormidos, `EncuentroCuerno` y `t5_vigia`.
6. `delatable` y su silueta. **Enseñar capturas con y sin túnica.**
7. Reposo de lejanos; `apagar()` y guiones antiguos; `cobertura.txt`.
8. Medir el arranque (si sube más de 1 s, preguntar).
9. Actualizar el conocimiento y el documento del nivel.

## Criterios de aceptación

- [ ] **CA1** — Saltando desde la cornisa y atacando en el aire muere uno de las tabas de un golpe (4 de daño). ·
  `t5_cornisa`; Álvaro jugando.
  · *Evidencia:* `t5_cornisa` en verde (12 tiempos de salto y pulsación); falta que Álvaro lo juegue.
- [x] **CA2** — Trotando por la cornisa no se enteran; con sigilo normal (sin `distraido`) sí; saltando sin atacar a su
  lado, sí. · `t5_cornisa`, unitaria.
  · *Evidencia:* `t5_cornisa`, `prueba_combate · distraido`.
- [x] **CA3** — Se les ve jugar: huesecillos y gestos cada 3–5 s, que paran al alertarse. · `t5_cornisa`; GIF.
  · *Evidencia:* `t5_cornisa`; hoja de 12 fotogramas en lugar de GIF: `arte/previews/tutorial_05/encuentros/tabas_hoja.png`.
- [x] **CA4** — Alcanzando al vigía y dándole tres tajos, muere sin sonar el cuerno y los tres siguen dormidos. Con un
  solo golpe, tropieza y sigue. · `t5_vigia` (rama 1).
  · *Evidencia:* `t5_vigia`.
- [x] **CA5** — Llegando tarde, suena el cuerno, los tres se alzan a la vez y los tres acuden. · `t5_vigia` (rama 2).
  · *Evidencia:* `t5_vigia`.
- [ ] **CA6** — Corriendo con coraza y escudo se le alcanza antes de que toque; trotando, no. · `t5_vigia`; Álvaro.
  · *Evidencia:* `t5_vigia` en verde; falta que Álvaro lo juegue.
- [x] **CA7** — Con túnica a ≤ 12 m se ven las siluetas; sin túnica o más lejos, no; se apagan al alzarse; un dormido no
  delatable no la tiene. · `t5_vigia`; capturas.
  · *Evidencia:* `t5_vigia` y capturas `t5_vigia/01–03`.
- [x] **CA8** — Morir o descansar repone los dos encuentros, también a mitad de la carrera o del alzado. ·
  `t5_cornisa`, `t5_vigia`.
  · *Evidencia:* `t5_cornisa`, `t5_vigia`.
- [x] **CA9** — A más de 40 m los seis no procesan ni animan, y vuelven al acercarse. · `t5_vigia`.
  · *Evidencia:* `t5_vigia`.
- [x] **CA10** — Los seis sortean esperanza al morir. · `t5_cornisa`, `t5_vigia`.
  · *Evidencia:* `t5_cornisa`, `t5_vigia`.
- [x] **CA11** — Arranque medido antes y después. · Cifras en `PROGRESO.md`.
  · *Evidencia:* 6787 ms antes; los encuentros añaden ≤ 0,47 s (PROGRESO).
- [ ] **CA12** — `pruebas.bat cambios` en verde.
  · *Evidencia:* dos pasadas completas con fallos sueltos que no se repiten (PROGRESO); la repite `/game-commit`.

## Pruebas

- Unitarias: `prueba_combate` (distraído), `prueba_mapas_descenso` (puestos y ruta en lo pisable y en su zona; ruta de
  12,1 m; trigger que cubre la boca de la barranquera).
- Guiones nuevos `t5_cornisa` (CA1–CA3, CA8, CA10) y `t5_vigia` (dos ramas, CA4–CA10). Guiones aparte porque ningún
  guion existente tiene esos enemigos ni el sigilo en este tramo; cortos (batería ≤ 10 min). Los usan las capturas con
  `--capturas`.
- Se rompe a propósito: quitar la sorpresa de la caída; `distraido` sin efecto; vigía que no reanuda tras el golpe;
  `vista` de los alzados a 7 m; vigía con `reinicio_memorial = true`; marca sin mirar la túnica.

## Riesgos

- El salto desde la cornisa puede no llegar a las tabas (~2,6 m): se ajustan los puestos.
- La silueta a través del suelo también atraviesa rocas; con un modelo articulado y sin profundidad puede verse
  emborronada (usar color plano aditivo).
- El vigía corre por la barranquera (3 m de ancho): el caballero puede taponarlo o empujarlo; que no se atasque.
- La carrera «justa» de §⑤ depende de la pendiente real: ajustar respingo o velocidad y anotarlo.

## Preguntas abiertas

- (ninguna)

## Historial

- 2026-12-22 — creada y aprobada por Álvaro.
- 2026-12-22 — al implementar: las tabas pasan a (40,6, 154) y (42, 152,8) (en los puestos del dibujo los pilares paraban
  el salto, y uno tapaba la partida) y el trigger a z = 147 (en z = 149 se podía entrar en la barranquera por el oeste sin
  cruzarlo).
- 2026-12-22 — implementada; pendientes de Álvaro CA1 y CA6, y una batería completa limpia (CA12).
