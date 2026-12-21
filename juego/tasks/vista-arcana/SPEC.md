# Vista arcana

- **Tarea:** `vista-arcana`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> La vista arcana: lo que solo existe con la túnica puesta. Es una mecánica para todo el juego y su primer uso es el puente y el oratorio de la cámara del mago. Lee docs/niveles/tutorial_04_prompt.md §1, §5.2 y los beats ④ y ⑤; mira docs/niveles/tutorial_04_camara.png. Los datos están en docs/niveles/tutorial_04_camara.json (coordenadas del tramo 3). Fichas: equipo, objetos_y_oro, curacion_y_esperanza, escenario_tramos.
>
> Alcance:
> - ConjuntoArcano (Node3D) con modo CON_TUNICA / SIN_TUNICA, activo, fundido de 0,6 s (sombreador de disolución turquesa #5FE3D0, alfa 0,45, fresnel), zumbido propio que suena con o sin túnica, señales revelado y revelado_por_primera_vez (EstadoJuego.vista_arcana_vista). Escucha Jugador.atuendo_cambiado. Nada de static var.
> - Sobre suelo arcano se va de mago a la fuerza: el cambio de atuendo se niega con un chisporroteo turquesa y el sonido arcano_niega. Lo que reaparece al quitarse la túnica no choca mientras haya alguien dentro.
> - En el tramo 3: el pretil de (28,5, 16,75) a (28,5, 19,25) en SIN_TUNICA; el puente de (28,5, 18) a (33,5, 18) y el oratorio en CON_TUNICA, flotando a +10, con su altar, la llamita (37, 18) y las nueve vasijas con oro. Activo desde mago_negro_vencido (el zumbido empieza en el fotograma 84 de la derrota; al recargar con el jefe vencido, ya activo). Deriva de cámara la primera vez (peso 0,35 hacia (31, 18), 2,5 s, sin quitar el control).
> - Sin árboles bajo el oratorio (tapa_lo_pisable y el esparcido).
> - Ficha nueva ia/conocimiento/mecanicas/vista_arcana.md (y su entrada en el índice), escrita para reutilizarla en otras zonas.
>
> Hecha cuando: tras vencer al mago oigo un zumbido junto al pretil este; con la túnica aparece el puente, cruzo, rompo las vasijas y cojo la llama; sin túnica no hay nada; encima del puente la cruceta no me deja cambiar; nunca me caigo ni me quedo empotrado. Guion vista_arcana (con fotos con y sin túnica). Enséñame un GIF de la revelación.

## Resumen

Una mecánica nueva y reutilizable: `ConjuntoArcano`, un contenedor cuyo contenido (mallas, colisiones, límites, vasijas, monedas, llamitas) existe solo con la túnica puesta, o solo sin ella en el modo inverso. Se aparece y se esfuma con un fundido turquesa de 0,6 s. Su primer uso es el puente, el oratorio y el pretil esfumable del este de la cámara de la llama (tramo 3), activados por la derrota del mago; el zumbido es la única pista de que existen. Sobre suelo arcano no se cambia de atuendo.

## Experiencia de juego buscada

- Tras vencer al mago, junto al pretil este suena un zumbido etéreo (coral aireado, nada que ver con el de los cristales). Mirando no hay nada: es una pista, no un adorno.
- Al ponerse la túnica por primera vez, el pretil se disuelve y el puente y el oratorio se materializan turquesa translúcido, del muro hacia fuera. La cámara se va un poco hacia el oratorio (sin quitar el control) para que se vea. La primera vez es un descubrimiento; las siguientes, algo evidente.
- Se cruza, se rompen nueve vasijas con oro y se coge una llamita de esperanza sobre un altar. Sin túnica no hay nada, ni las monedas sueltas ni la llamita.
- Encima del puente o del oratorio la cruceta «chisporrotea» y no cambia: así nadie se cae ni queda empotrado. Es la norma de la mecánica, no un texto de ayuda: se aprende solo al intentarlo.
- Lo turquesa es siempre la vista arcana; el blanco puro es solo la esperanza.

## Alcance

- **Incluye:**
  - `ConjuntoArcano` (Node3D, `class_name`, grupo `&"arcanos"`), con modos `CON_TUNICA` / `SIN_TUNICA`, `activo`, fundido, zumbido, señales y negación del cambio.
  - Sombreador de disolución `arte/shaders/arcano.gdshader` (turquesa #5FE3D0, alfa 0,45, fresnel, umbral de disolución con barrido desde un origen).
  - Primer uso en el tramo 3: pretil arcano, puente, oratorio (suelo, pretiles, arcos rotos, límites), altar, llamita y nueve vasijas con oro.
  - `Jugador`: `puede_cambiar_atuendo()` y el menú de equipo niegan sobre suelo arcano; `EstadoJuego.vista_arcana_vista`.
  - Sonidos sintetizados: `zumbido_arcano` (bucle), `arcano_aparece`, `arcano_desaparece`, `arcano_niega`.
  - Árboles y esparcido fuera de la huella arcana (y de su sombra en cámara).
  - Deriva de cámara de la primera revelación.
  - Ficha `mecanicas/vista_arcana.md`; guion `vista_arcana` (con fotos) y unitaria de la regla pura; GIF de la revelación.
- **No incluye:** más usos de la vista arcana (otras zonas), otros atuendos, el aviso de texto de la mecánica (no lo hay: la pista es el zumbido), música, arte nuevo de Blender (el puente y el oratorio se montan por código con cajas y materiales del kit), el aviso `t4_atuendo` (ya existe, `t3-cristal-pila`).

## Diseño

### `ConjuntoArcano` (contrato general)

- **Nodo y grupo:** `Node3D`, grupo `&"arcanos"`. Hijos suyos = su contenido. Todo lo que cuelga de él existe, se ve, choca y responde solo cuando `visible_ahora()` es verdadero.
- **Modo** (`@export enum Modo { CON_TUNICA, SIN_TUNICA }`): `CON_TUNICA` (por defecto) existe con la túnica; `SIN_TUNICA` existe sin ella (el pretil).
- **`activo`** (`@export var`, setter): si es falso no se ve, no choca, no suena. Con `activo = false` el contenido está en estado «inexistente» sin fundido. Al activarse se evalúa el atuendo actual (sin fundido la primera vez si el estado ya es el que toca; con fundido si cambia).
- **Fuente de verdad del atuendo:** `jugador.equipo.vestimenta == Equipo.TUNICA`, no el `id` de `atuendo_cambiado` (el menú de equipo puede montar una túnica sin pasar por la ruleta y no emite esa señal). Se actualiza al oír `Jugador.atuendo_cambiado` **y** `Jugador.equipo_cambiado` (que sí salta con el menú).
- **Estados internos:** `EXISTE`, `FUNDIENDO_ENTRA`, `FUNDIENDO_SALE`, `AUSENTE`. Un cambio a mitad de fundido invierte desde el punto actual (sin salto).
- **Fundido:** 0,6 s (`@export fundido`). El sombreador recibe `progreso` (0–1) y `origen`/`radio_barrido`: el umbral de disolución avanza desde `origen` (en el tramo 3, el pretil) hacia fuera, así el puente «sale del muro». Color #5FE3D0, alfa 0,45, fresnel. Una vez `EXISTE`, el material sigue siendo ese translúcido (es la identidad visual de lo arcano: «etéreo»), sin disolución.
- **Colisiones y límites:** al empezar a existir, sus `CollisionObject3D` y `CollisionShape3D` pasan a activos a mitad del fundido (progreso ≥ 0,5); al esfumarse se desactivan cuando el progreso baja de 0,5. **Salvo** `ocupado()` (ver «Nunca atrapar»).
- **Contenido con comportamiento** (vasijas, monedas, llamitas, interactuables): al desaparecer se ocultan y se desactivan (`process_mode = DISABLED` en el nodo del objeto, sin tocar su estado de juego); al reaparecer vuelven como estaban. Las monedas que se sueltan dentro quedan dentro (hijas de un nodo `Suelo` del conjunto, ver implementación). Una llamita recogida o una vasija rota siguen igual al reaparecer.
- **Zumbido:** un `AudioStreamPlayer3D` propio (`zumbido_arcano`, bucle, radio 9 m, `unit_size` suave) que suena mientras `activo`, con túnica o sin ella, y no depende del fundido. `@export var punto_zumbido: Vector3` (posición local).
- **Señales:** `revelado` (cada vez que empieza a existir, en cualquier modo: aparece lo que no estaba); `revelado_por_primera_vez` (una sola vez por partida: la primera vez que algún conjunto de modo `CON_TUNICA` pasa a existir, comprobando y fijando `EstadoJuego.vista_arcana_vista`). `revelado_por_primera_vez` se emite al comenzar el fundido, para que la deriva de cámara empiece a la vez.
- **`pisa(quien: Node3D) -> bool`:** ¿`quien` está sobre suelo de este conjunto? Contrato que ya llama `PistaCristal.pisa_arcano()`. Se mide en planta con la **huella** del conjunto: lista de polígonos 2D en coordenadas locales (`huella: Array[PackedVector2Array]`) más un margen de 0,3 m, y la altura de los pies a ≤ 1,5 m sobre el suelo del conjunto (así no cuenta quien pasa por debajo). Solo cuenta cuando el conjunto existe o se está fundiendo; si es `SIN_TUNICA` no se usa para negar (el pretil no es suelo).
- **Nada de `static var`.** Reglas puras (qué atuendo toca, progreso del fundido, punto en huella) en una clase `ReglasArcano` (RefCounted, funciones `static` sin estado) con unitarias.

### Negar el cambio sobre suelo arcano

- `Jugador.puede_cambiar_atuendo()` añade: `and not _sobre_suelo_arcano()`. `_sobre_suelo_arcano()` pregunta al grupo `&"arcanos"` (mismo patrón que `PistaCristal.pisa_arcano`, que se reutiliza).
- **La negación no es silenciosa** (a diferencia del resto de condiciones, que se ignoran sin más): si la pulsación llega estando en el suelo, libre y con control, pero sobre suelo arcano, se hace `Efectos` de chisporroteo turquesa en la punta del bastón (o, si no lo lleva a mano, en el pecho) y suena `arcano_niega`. Enfriamiento 0,4 s para que no repita con cada fotograma. Esto va en `CambioAtuendo.intentar()` (sitio único de la pulsación).
- **Menú de equipo (Start):** cualquier cambio de **vestimenta** (coraza ↔ túnica) sobre suelo arcano se niega igual (chisporroteo y `arcano_niega`, el menú no cambia nada y se queda abierto). Armas y escudo siguen permitiéndose mientras no cambien la vestimenta. Se aplica en `Interfaz` antes de llamar a `jugador.equipar()` (ver `interfaz.gd:422`), consultando una función única de `Jugador` (`puede_cambiar_vestimenta()`), para no duplicar la regla.
- **«Sin túnica sobre suelo arcano» no existe por diseño**, pero por si ocurre (guion, depuración, recarga, bug) está la red de seguridad.

### Nunca atrapar ni dejar caer (red de seguridad simétrica)

- **Lo que reaparece no choca con quien está dentro** (petición): un conjunto que vuelve a existir (el pretil) deja su colisión desactivada mientras `ocupado()` (algún `CharacterBody3D` del grupo de personajes con la caja de colisión solapando su huella ampliada 0,3 m) y la activa cuando sale nadie. Se comprueba por fotograma físico solo mientras está pendiente.
- **Lo que se esfuma tampoco se va mientras haya alguien dentro** (propuesta A, aceptada por defecto): si un conjunto va a desaparecer (puente, oratorio) y `pisa(jugador)` es verdadero, el fundido de salida y la desactivación de colisión **esperan** a que salga. Visualmente se queda como estaba (existe). Esto solo puede ocurrir por vías no previstas (menú que no llegara a negar, recarga, guion), no en el juego normal.
- **Límites propios del conjunto.** El terreno levanta una pared invisible de 3–4 m en el borde de lo pisable (`ConstructorTerreno._limites()`, capa `Capas.LIMITES`), y el puente nace justo en ese borde (x = 28,5): sin tocarla, nadie cruzaría. Decisión de Claude, a verificar en el guion:
  - el tramo declara un «paso arcano» en el borde este de la cámara (franja x 28,0–29,6 × z 16,5–19,5, locales) por el que `ConstructorTerreno` **no** levanta pared (un gancho nuevo de `Tramo`, por ejemplo `paso_limites(p)`, parecido a `hueco()` pero solo para las paredes: no quita malla de terreno ni colisión de suelo);
  - el conjunto del puente lleva sus propias paredes invisibles (`Capas.LIMITES`, 3 m) a ambos lados del camino y alrededor del borde del oratorio (también arcanas: solo existen con túnica);
  - en `SIN_TUNICA`, el pretil arcano (1 m, que también es el que el tramo ya tiene en MapaCamara) cierra el paso a quien anda; y una pared invisible de 3 m **no desactivable** en x = 29,0 (fuera del grosor del pretil: 28,1–28,9) tapa el hueco de las paredes del terreno para que no se pueda saltar el pretil y caerse. Está fuera del volumen del pretil, así que nadie queda dentro de ella.
  - Si `Tramo.hueco()` sirviese tal cual sin quitar suelo ni malla, es válido; lo decide quien implemente con una medición (ver criterio CA9).

### Primer uso en el tramo 3 (coordenadas locales del tramo 3, origen en (188, 0, −71))

| Qué | Dónde | Modo |
|---|---|---|
| Pretil arcano | de (28,5, 16,75) a (28,5, 19,25), 0,8 m de ancho, alto de pretil (el de `MapaCamara.ALTO_PRETIL`) | `SIN_TUNICA` |
| Puente | camino de 2,5 m de (28,5, 18) a (33,5, 18), suelo a +10 | `CON_TUNICA` |
| Oratorio | octógono (35, 14,5), (39, 14,5), (40,5, 16), (40,5, 20), (39, 21,5), (35, 21,5), (33,5, 20), (33,5, 16), suelo a +10 con glifos; pretiles de 0,6 m y arcos rotos de 2,5 m al norte y al oeste; límite invisible de 3 m en todo el borde | `CON_TUNICA` |
| Altar | en (37, 18), 0,7 m de alto | `CON_TUNICA` |
| Llamita | (37, 18) sobre el altar, fija, valor 1 | `CON_TUNICA` |
| Nueve vasijas con oro | (35,2, 15,3), (36,6, 15,2), (38,9, 15,4), (39,8, 16,9), (39,8, 19,1), (38,8, 20,7), (37,2, 20,8), (35,3, 20,7), (34,4, 20,3); 2–4 monedas cada una | `CON_TUNICA` |
| Luz turquesa del oratorio | luz de 6 m, baja, motas turquesa que suben y glifos (el brillo suave del §6) | `CON_TUNICA` |
| Zumbido | en (28,5, 18), radio 9 m | siempre mientras `activo` |

- **El puente y el oratorio flotan sobre la ladera** (la que «cae» de `CampoCamara`): el suelo del conjunto es su propio `StaticBody3D` (capa `Capas.ESCENARIO`) a +10, no parte del terreno. Debajo, la ladera sigue cayendo. La altura +10 = `y` local del tramo 3 sumado al suelo de la cámara; usar la que ya expone `MapaCamara`, no un número suelto.
- **Dos conjuntos en el tramo 3**: uno `SIN_TUNICA` (pretil) y uno `CON_TUNICA` (puente + oratorio + contenido + zumbido). El zumbido vive en el de `CON_TUNICA`. Los dos comparten `activo` (los enciende el tramo a la vez).
- **Activación:**
  - `activo = false` por defecto en `TramoCamara._ready()`.
  - `DerrotaMago._al_caer_el_sombrero()` (fotograma 84 de la derrota) lo activa: `tramo.arcano_activar()`; así el zumbido empieza ahí. `EstadoJuego.mago_negro_vencido` se pone antes (al empezar la derrota), así que **no** se usa esa bandera para activarlo en vivo.
  - En una recarga con `mago_negro_vencido` verdadero (y en el avance «tras el mago» del menú), `TramoCamara._ready()` lo deja `activo` desde el principio, sin fundido, y coherente con el atuendo puesto.
- **Deriva de cámara (primera vez):** `revelado_por_primera_vez` → `camara.enfocar(punto_mundo(31, 18), 0,8, 0,35)` (entra en 0,8 s), se mantiene 1,7 s y `camara.volver_al_jugador(1,0)`; el total de «peso 0,35 sobre (31, 18)» es de 2,5 s. **Sin quitar el control** (ni barras, ni `sin_control`). Si el caballero está en cinemática o en pausa, no se hace. Si muere o se recarga en medio, `volver_al_jugador` ya está programado al final; `_exit_tree` lo asegura.
- **Árboles y esparcido:**
  - `TramoCamara.admite_arbol()`/`estorba_arbol()`: ningún árbol dentro de la huella arcana (puente + oratorio) ampliada 2,0 m, ni ningún árbol cuya copa pase de +10 m bajo ella. Se filtra en `_se_queda()` (después del reparto: no cambia las variantes del resto del bosque).
  - `tapa_lo_pisable()` cuenta la huella arcana como pisable a +10 (como ya hace con lo pisable de los demás tramos): un árbol entre la cámara de juego y el puente se criba.
  - `admite_esparcido()`: nada bajo la huella arcana.
  - La huella sale de datos puros nuevos en `MapaCamara` (`ARCANO_PUENTE`, `ARCANO_ORATORIO`, `ARCANO_PRETIL`, `ARCANO_VASIJAS`, `ARCANO_LLAMITA`, `ARCANO_ALTO`) con su unitaria en `prueba_mapas_camara_sello`.

### Valores

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Fundido | 0,6 s | sí | `ConjuntoArcano.fundido` (`@export`) |
| Color y alfa | #5FE3D0, 0,45 | sí | `arcano.gdshader` (uniformes) |
| Deriva: peso / duración / punto | 0,35 / 2,5 s / (31, 18) | sí | `TramoCamara` (`@export`) |
| Zumbido: radio | 9 m | sí | `ConjuntoArcano.radio_zumbido` |
| Margen de la huella (`pisa`) | 0,3 m en planta; pies a ≤ 1,5 m sobre el suelo | sí | `ReglasArcano` |
| Enfriamiento de la negación | 0,4 s | sí | `Jugador` / `CambioAtuendo` |
| Oro por vasija | 2–4 monedas | sí | `MapaCamara.ARCANO_VASIJAS` |
| Luz del oratorio | 6 m, baja | sí | `ConjuntoArcano` del tramo |

### Casos límite

- **Se quita la túnica pisando el borde del pretil** (en x 28,1–28,9, aún sobre suelo normal): el cambio está permitido. El pretil reaparece con colisión desactivada hasta que salga; la pared de x = 29,0 le impide seguir hacia el vacío.
- **Se pone la túnica estando dentro del volumen del pretil**: el pretil se esfuma con normalidad (era lo que choca; ahora no).
- **Cambio a mitad de fundido:** invierte desde donde esté; sin salto ni doble sonido (`arcano_aparece`/`arcano_desaparece` solo al empezar un fundido nuevo).
- **Recarga o muerte con el conjunto en `EXISTE`:** el reinicio del mundo (reaparecer en el memorial de K) coloca al caballero fuera de lo arcano; el conjunto vuelve a evaluar según el atuendo. Las vasijas rotas siguen el patrón de `Destructible.reiniciar_mundo()` (vuelven enteras con su oro). **Decisión de Claude:** la llamita del oratorio sigue el mismo patrón que las demás llamitas fijas del tutorial (la de `DesviosRuinas`); si ese patrón no persiste lo recogido, esta tampoco, y se anota en la ficha.
- **Pausa / menú abierto / cinemática:** el fundido corre con el tiempo del juego (se congela con la pausa); no se cambia de atuendo en cinemática (regla existente), así que no se revela durante una.
- **Con el menú de equipo montando coraza sin espada, o túnica con espada (no permitido):** el atuendo se decide solo por la vestimenta (`TUNICA`).
- **La demo no tiene conjuntos:** el grupo está vacío y nada cambia. `Jugador` debe tolerar el grupo vacío.
- **Tutorial con «Reiniciar»:** `EstadoJuego.reiniciar_partida()` pone `vista_arcana_vista = false`.
- **Mando y teclado:** la negación se aplica a las dos entradas por igual (`CambioAtuendo.intentar()`), y el menú Start también.
- **Rendimiento:** el fundido toca solo los materiales del conjunto (compartidos desde `Recursos`); `pisa()` se pide por fotograma solo para `Jugador` y `PistaCristal` (una consulta de polígono, barata). ≥ 60 fps.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Fundido | 0,6 s para todo el juego, con barrido desde el pretil (el umbral avanza del muro hacia fuera) | 1,0 s del beat ④: contradice §5.2 y §7; 1,0 s solo la primera vez: un valor y un caso especial más | Álvaro (pregunta) |
| Menú de equipo (Start) sobre suelo arcano | Los cambios de vestimenta se niegan con el mismo chisporroteo y sonido; el menú se queda abierto | No dejar abrirlo (parece un fallo); permitirlo y sostener el suelo (rompe «sin túnica no hay nada») | Álvaro (pregunta) |
| Qué cuenta como «con túnica» | `equipo.vestimenta == TUNICA`, escuchando `atuendo_cambiado` y `equipo_cambiado` | Solo `atuendo_cambiado(id)`: el menú monta túnicas sin emitirla | Claude |
| Red de seguridad simétrica | Lo arcano tampoco se esfuma con alguien dentro, igual que lo que reaparece no choca con quien está dentro | Confiar solo en la negación: el «nunca me caigo» dependería de que ninguna vía la esquive | Claude (propuesta A) |
| Sitio de la negación | `CambioAtuendo.intentar()` y `Jugador.puede_cambiar_vestimenta()` (una función única) | Comprobar en la ruleta, en la interfaz y en `Jugador` por separado: duplicaría la regla | Claude |
| Detección de «suelo arcano» | `pisa(quien)` por huella en planta + altura de pies | `get_floor_collider()`: falla justo en el borde y en el aire junto al borde, y habría que recorrer el árbol de colisiones | Claude |
| Suelo del puente y oratorio | `StaticBody3D` propio del conjunto sobre la ladera, cajas y materiales del kit | Modificar `CampoCamara` para que sea pisable: el terreno taparía el efecto de «flotar» y la ladera dejaría de caer | Claude |
| Límites invisibles en el paso | Gancho nuevo del tramo que omite la pared del terreno en el paso + paredes propias del conjunto + tapón fijo en x = 29,0 | Dejar la pared del terreno: bloquea el puente; quitarla sin tapón: se salta el pretil y se cae | Claude |
| Sonidos | Sintetizados en `Sonidos` como los demás (`zumbido_arcano` es un bucle: se añade a `BUCLES`) | Descargar grabaciones: no se descarga nada sin preguntar | Claude |
| Guion | `vista_arcana` nuevo (necesita el tutorial con el jefe vencido, la túnica y el puente a la vez) | Ampliar `t4_cristal_pila`: lo haría largo y mezclaría dos mecánicas. Excepción a «la batería no crece», pedida por Álvaro | Álvaro / Claude |
| Texto de ayuda | Ninguno: la pista es el zumbido y el aprendizaje es intentar cambiar | Un mensaje («la túnica ve más»): el §1 lo quiere descubierto | Álvaro (documento del nivel) |

## Impacto en lo existente

- **Contradicción resuelta:** el beat ④ de `tutorial_04_prompt.md` dice «materializan en 1,0 s». Se corrige a 0,6 s en el documento (el §5.2 y el §7 ya decían 0,6 s).
- `Jugador.puede_cambiar_atuendo()` ya anuncia en su comentario que esta tarea lo amplía; `PistaCristal.pisa_arcano()` ya espera `pisa(quien)`. Se cumple el gancho, sin tocar la lógica de `PistaCristal`.
- `ConstructorTerreno._limites()` ahora tiene que respetar un paso (gancho nuevo en `Tramo`, por defecto sin efecto): ningún otro tramo cambia.
- La pista de cambio de atuendo de `CristalPila` (`pisa_arcano`) cuenta ahora de verdad: sobre el puente la cuenta de 30 s para (ya estaba previsto).
- La batería: un guion nuevo (`vista_arcana`) a cambio de una excepción justificada; el resto de las comprobaciones van a unitarias y a `prueba_mapas_camara_sello`.
- Dependencias con otras tareas: ninguna abierta toca esto (`t4-atmosfera` es posterior: la luz y las motas turquesa propias del oratorio se dejan mínimas aquí y las pule ella).

### Archivos que se tocarán

| Archivo | Qué cambia (función o sección, si se sabe) |
|---|---|
| `juego/scripts/escenario/conjunto_arcano.gd` (nuevo) | `ConjuntoArcano`: modos, `activo`, fundido, zumbido, señales, `pisa()`, `ocupado()`, límites |
| `juego/scripts/escenario/reglas_arcano.gd` (nuevo) | Reglas puras: atuendo → ¿existe?, progreso del fundido, punto en huella, ¿ocupado? |
| `juego/arte/shaders/arcano.gdshader` (nuevo) | Disolución turquesa con fresnel y barrido desde un origen |
| `juego/scripts/escenario/arcano_camara.gd` (nuevo) | Monta los dos conjuntos del tramo 3 (pretil, puente, oratorio, altar, llamita, vasijas, luz) a partir de `MapaCamara`; la deriva de cámara |
| `juego/scripts/escenario/mapa_camara.gd` | Datos `ARCANO_*`; `admite_arbol()` fuera de la huella |
| `juego/scripts/escenario/tramo_camara.gd` | Crear `ArcanoCamara` en `_ready()`; `arcano_activar()`; `admite_arbol/estorba_arbol/tapa_lo_pisable/admite_esparcido` con la huella; `paso_limites()` |
| `juego/scripts/escenario/tramo.gd` | Gancho `paso_limites(p) -> float` (por defecto fuera de todo) |
| `juego/scripts/escenario/constructor_terreno.gd` | `_limites()` respeta el paso |
| `juego/scripts/escenario/derrota_mago.gd` | `_al_caer_el_sombrero()` (fotograma 84): activa el conjunto |
| `juego/scripts/escenario/decorado_camara.gd` | El pretil de (28,5, 16,75)–(28,5, 19,25) deja de ser fijo (lo pone el conjunto `SIN_TUNICA`) |
| `juego/scripts/escenario/pista_cristal.gd` | Solo el comentario («hoy no existe ninguno»); sin cambio de lógica |
| `juego/scripts/personajes/jugador.gd` | `puede_cambiar_atuendo()`, `puede_cambiar_vestimenta()`, `_sobre_suelo_arcano()` |
| `juego/scripts/personajes/cambio_atuendo.gd` | `intentar()`: negación con chisporroteo y sonido (enfriamiento) |
| `juego/scripts/interfaz/interfaz.gd` | `abrir_equipo`/cambio de ranura (≈ línea 422): negar vestimenta sobre suelo arcano |
| `juego/scripts/nucleo/estado_juego.gd` | `vista_arcana_vista`; a cero en `reiniciar_partida()` |
| `juego/scripts/nucleo/sonidos.gd` | `zumbido_arcano`, `arcano_aparece`, `arcano_desaparece`, `arcano_niega` (descripción + síntesis); `BUCLES` |
| `juego/pruebas/unitarias/prueba_arcano.gd` (nueva, o ampliar `prueba_mapas_camara_sello`) | Reglas puras (ver «Pruebas») |
| `juego/pruebas/guiones/vista_arcana.gd` (nuevo) | Guion con fotos y GIF |
| `juego/pruebas/cobertura.txt` | Entradas de los archivos nuevos |
| `docs/niveles/tutorial_04_prompt.md` | Beat ④: 0,6 s; §5.2: detalle de los límites y del menú |

## Conocimiento

- **Leer para implementar:** `mecanicas/equipo.md`, `mecanicas/objetos_y_oro.md`, `mecanicas/curacion_y_esperanza.md`, `mecanicas/jefe_mago_negro.md` (derrota), `mecanicas/camara_y_fijado.md` (`enfocar`), `estructura/escenario_tramos.md` (tramo 3, `TramoCamara`, `DerrotaMago`, `PistaCristal`, `ConstructorTerreno`), `estructura/jugador.md`, `estructura/nucleo.md` (`Sonidos`, `EstadoJuego`), `estructura/pruebas.md`.
- **Actualizar o crear al terminar:**
  - **Nueva:** `mecanicas/vista_arcana.md` (reutilizable: cómo montar un conjunto en otra zona, modos, activación, huella, límites, negación, red de seguridad, trampas conocidas) y su fila en `mecanicas/INDICE.md` (palabras clave: arcano, vista arcana, túnica, puente etéreo, oratorio, zumbido, disolución, conjunto).
  - `mecanicas/equipo.md` («Historia»: la negación sobre suelo arcano y el menú); `mecanicas/objetos_y_oro.md` y `curacion_y_esperanza.md` (el oratorio: nueve vasijas y la llamita); `mecanicas/mundo_continuo.md` (el tramo 3 con su conjunto arcano).
  - `estructura/escenario_tramos.md` (archivos nuevos, `paso_limites`, `ArcanoCamara`, la corrección del comentario de `PistaCristal`), `estructura/nucleo.md` (`EstadoJuego.vista_arcana_vista`, sonidos), `estructura/jugador.md`, `estructura/pruebas.md` (guion y unitaria) y `estructura/INDICE.md` si hay palabras nuevas; `arte.md` si se añade el sombreador.
- **Corregido durante el refinado:** nada (las fichas coinciden con el código en lo que toca esta tarea). Se detectó una incoherencia del documento del nivel (beat ④: 1,0 s), que se corrige en la implementación.

## Arte y sonido

- **Arte:** sin Blender. Suelo y pretiles en cajas con material del kit teñido y glifos drazgos pintados (textura de ruido ya existente del kit o franjas en el sombreador); el sombreador `arcano.gdshader` es la identidad (turquesa translúcido, fresnel). Presupuesto de triángulos: no aplica (decorado en cajas). El altar, 0,7 m, es una caja baja con borde.
- **Sonido** (`tutorial_04_audio.md`, filas `zumbido_arcano`, `arcano_aparece`, `arcano_desaparece`, `arcano_niega`): `zumbido_arcano`, bucle, coral etéreo aireado y agudo con algo de viento (otro timbre que `cristal_zumbido`); `arcano_aparece`, soplo luminoso que sube; `arcano_desaparece`, el mismo al revés; `arcano_niega`, chisporroteo apagado y corto. Se sintetizan; si Álvaro quiere grabaciones, se piden aparte.
- **Referencia:** `docs/niveles/tutorial_04_camara.png` y `tutorial_04_camara.json` (no se copian: ya están en el repositorio).

## Plan de implementación

1. **Reglas puras y unitaria** (`ReglasArcano`: existe según vestimenta y modo, progreso del fundido y su inversión, punto en huella con margen y altura, `ocupado`). Primero la prueba.
2. **`EstadoJuego.vista_arcana_vista`** (y su reinicio) y los cuatro sonidos en `Sonidos` (`zumbido_arcano` en `BUCLES`).
3. **Sombreador `arcano.gdshader`** y **`ConjuntoArcano`** sin contenido: modos, `activo`, fundido, colisiones, señales, zumbido, `pisa()`, `ocupado()`. Probado con una escena de muestra mínima en el guion.
4. **Negación en `Jugador`/`CambioAtuendo`/`Interfaz`** (suelo arcano, menú, chisporroteo, enfriamiento).
5. **Datos `ARCANO_*` en `MapaCamara`** y su unitaria.
6. **`ArcanoCamara`**: pretil `SIN_TUNICA`, puente, oratorio, altar, llamita y nueve vasijas con oro, luz y motas; `TramoCamara` lo crea y expone `arcano_activar()`; `DecoradoCamara` quita el pretil fijo.
7. **Límites:** gancho `paso_limites` en `Tramo`/`ConstructorTerreno`, paredes propias y tapón de x = 29,0. Medir con el guion que se cruza y que no se salta el pretil.
8. **Activación y recarga:** `DerrotaMago` en el fotograma 84; arranque ya activo si `mago_negro_vencido`; avance «tras el mago».
9. **Árboles y esparcido:** `admite_arbol/estorba_arbol/tapa_lo_pisable/admite_esparcido`.
10. **Deriva de cámara** de la primera revelación.
11. **Guion `vista_arcana`** (con fotos y la secuencia para el GIF) y `cobertura.txt`; `pruebas.bat cambios` en verde; romper a propósito cada comprobación.
12. **GIF de la revelación** para Álvaro (captura por fotogramas del guion o grabación del juego).
13. **Actualizar el conocimiento** (fichas e índices de «Conocimiento») y el documento del nivel (beat ④).

## Criterios de aceptación

- [x] **CA1** — Tras vencer al mago, a partir del fotograma 84 de la derrota suena el zumbido arcano junto al pretil este, y no antes. · *Cómo se comprueba:* guion `vista_arcana` (estado del `AudioStreamPlayer3D` y `activo` antes/después del fotograma 84) y Álvaro jugando.
- [x] **CA2** — Con la túnica puesta aparecen el puente y el oratorio (existen, se ven y se pisan) y el pretil deja de chocar; sin túnica no hay nada de eso y el pretil choca. · *Cómo se comprueba:* guion `vista_arcana` (colisión y visibilidad en las dos situaciones, con fotos con y sin túnica) y Álvaro jugando.
- [x] **CA3** — El fundido dura 0,6 s, avanza desde el pretil y sigue sin saltos si se invierte a medias. · *Cómo se comprueba:* unitaria de `ReglasArcano` (progreso e inversión) y fotos del guion en 0, 0,3 y 0,6 s. · Evidencia: unitaria `prueba_arcano` (fundido, inversión) y fotos de `recursos/`
- [x] **CA4** — Se cruza el puente andando, se rompen las nueve vasijas (con 2–4 monedas cada una, que se recogen) y se coge la llamita (+1 esperanza). · *Cómo se comprueba:* guion `vista_arcana`.
- [x] **CA5** — Sobre el puente y el oratorio (y justo en su borde) la cruceta y el teclado no cambian de atuendo: chisporroteo turquesa y `arcano_niega`, una vez por 0,4 s. El menú de equipo tampoco cambia la vestimenta ahí, pero se puede abrir. En la cámara normal el cambio sigue funcionando. · *Cómo se comprueba:* guion `vista_arcana` (la pulsación en cuatro puntos de la huella y uno fuera; el menú) y unitaria de la regla.
- [x] **CA6** — Nunca se cae ni se queda empotrado: quitarse la túnica de pie en el borde del pretil no deja atrapado ni permite saltarlo (pared de x = 29,0), y un cambio «forzado» (por guion, sin la negación) con el caballero sobre el puente no lo hace caer: el puente espera a que salga. · *Cómo se comprueba:* guion `vista_arcana` (se fuerza `equipar` en esos tres casos y se mide la altura y la ausencia de solape con colisiones).
- [x] **CA7** — `revelado_por_primera_vez` sale una sola vez por partida (`EstadoJuego.vista_arcana_vista`) y la deriva de cámara de ese momento (peso 0,35 hacia (31, 18), 2,5 s) no quita el control; `revelado` sale cada vez. · *Cómo se comprueba:* guion `vista_arcana` (contadores de señales, `con_control()` durante la deriva, posición del encuadre).
- [x] **CA8** — Al recargar con el jefe vencido el conjunto ya está activo y coherente con el atuendo, y `Reiniciar` vuelve a poner `vista_arcana_vista` a falso. · *Cómo se comprueba:* guion `vista_arcana` y guion `t3_recarga` (existente, en verde).
- [x] **CA9** — Se llega del suelo de la cámara al puente y al oratorio sin que la pared del terreno lo impida, y desde fuera del oratorio no se puede saltar al vacío (pared de 3 m del conjunto). · *Cómo se comprueba:* guion `vista_arcana` (ruta andando de ida y vuelta; intento de salirse por los bordes) y `t3_limites`/`t4_limites` en verde.
- [x] **CA10** — Sin árboles bajo el oratorio ni delante del puente respecto a la cámara; el resto del bosque conserva sus variantes (la huella solo filtra). · *Cómo se comprueba:* unitaria de `MapaCamara`/`tapa_lo_pisable` (ningún árbol en la huella ampliada) y captura del guion.
- [ ] **CA11** — La vista arcana no baja de 60 fps en el tramo 3. · *Cómo se comprueba:* `pruebas.bat extra` (`tutorial_rendimiento`).
- [ ] **CA12** — Se ve bien: el puente y el oratorio tienen lectura turquesa translúcida sobre el bosque oscuro, nada turquesa se confunde con el cobalto drazgo ni con el blanco de la esperanza. · *Cómo se comprueba:* fotos con y sin túnica del guion, GIF de la revelación y Álvaro jugando.
- [x] **CA13** — La ficha `mecanicas/vista_arcana.md` existe, está en el índice y alguien puede montar un conjunto en otra zona leyéndola. · *Cómo se comprueba:* `prueba_salud` (archivos nuevos en fichas) y revisión de Álvaro.

## Pruebas

- **Unitaria** (`prueba_arcano.gd`, o dentro de `prueba_mapas_camara_sello`): `ReglasArcano` (tabla vestimenta × modo × activo, progreso del fundido, inversión a medias, punto en huella con margen y altura, ocupado/no ocupado) y datos `ARCANO_*` (huella dentro del dibujo, vasijas dentro del oratorio, sin vasijas pegadas entre sí). **Se rompe a propósito:** cambiar el sentido del modo `SIN_TUNICA`, quitar el margen de la huella y sumar 0,5 a la altura de los pies, y ver que cada caso falla.
- **Guion** `vista_arcana` (nuevo; excepción pedida por Álvaro): tutorial con jefe vencido (avance «tras el mago» y la derrota entera en una pasada corta), túnica y coraza, puente cruzado, vasijas y llamita, negación sobre el puente y en el menú, pretil, cambio forzado, recarga, fotos con y sin túnica y fotogramas para el GIF. **Se rompe a propósito:** no llamar a `activar()` en el fotograma 84; dejar la colisión del puente activa sin túnica; quitar el tapón de x = 29,0; quitar la red de seguridad; no filtrar árboles de la huella.
- **Existentes que deben seguir en verde:** `atuendo_rapido`, `t3_derrota`, `t3_recarga`, `t3_sombrero`, `t4_cristal_pila`, `t3_limites`, `t4_limites`, `t4_recorrido`, `tutorial_avance`, `t3_atmosfera` y, al fusionar, `pruebas.bat` completa; `prueba_salud` (fichas).

## Riesgos

- **Límites del terreno.** Es lo más delicado: una pared de 3–4 m levantada por el propio terreno justo donde nace el puente, y un pretil que se esfuma ahí mismo. Se cubre con el gancho `paso_limites` y el tapón de x = 29,0, y se mide en el guion. Si `Tramo.hueco()` bastara, se usa.
- **Sombreador en un fundido sobre vasijas y monedas** (materiales ya compartidos en `Recursos`): el fundido no debe duplicar materiales por vasija. Se usa un material de superposición (`material_overlay`) o un uniforme global del conjunto.
- **El orden de las señales del atuendo:** `atuendo_cambiado` salta a los 0,12 s del gesto, no al pulsar; el conjunto empieza a fundirse entonces. Es el comportamiento buscado (el destello ámbar y el turquesa se solapan), pero conviene verlo en el GIF.
- **Dos tareas posteriores tocan lo mismo** (`t4-atmosfera`: luz y motas). Las motas y la luz del oratorio de aquí son mínimas; `t4-atmosfera` las repasa.
- **Más vistas arcanas en el futuro** pueden querer otro color (un solo turquesa hoy): el color queda como uniforme del sombreador por si acaso.

## Preguntas abiertas

- (Ninguna.) Valores por defecto aceptados: red de seguridad simétrica (propuesta A) y sonidos sintetizados (B).

## Historial

- 2026-12-21 — creada. Álvaro decide: fundido de 0,6 s con barrido desde el pretil, y negar la vestimenta en el menú de equipo sobre suelo arcano.
- 2026-12-21 — aprobada por Álvaro.
- 2026-12-21 — implementación: `activo` falso deja lo `SIN_TUNICA` (el pretil) existiendo, porque es el muro de siempre; el suelo del puente nace en x = 28,0 (no 28,5) para que sea continuo con la cámara; el «paso» de los límites del terreno es un gancho nuevo (`Tramo.caja_paso()` y `paso_limites()`) y no `hueco()`; el tapón es una pared del borde de la cámara que se apaga con la colisión del puente; `AVANCES` «tras_mago», «sala_sello» y «mirador» activan la vista.
- 2026-12-21 — implementada. Guion `vista_arcana` 58/58, unitarias `prueba_arcano` y `datos_arcanos` en verde, 6 mutaciones (sin encender en el 84, tapón siempre, sin red de seguridad, sin negación, sin espera al reaparecer, árboles) y 1 de datos hacen fallar la prueba. `pruebas.bat cambios` (completa) en verde salvo `esperanza_enemigos`, intermitente (pasa 2/2 en solitario). Sin marcar: CA11 (fps: `pruebas.bat extra`) y CA12 (lo valida Álvaro jugando). Evidencia visual: `recursos/revelacion.gif` y fotos.
