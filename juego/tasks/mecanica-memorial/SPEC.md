# Memorial: la «hoguera» del juego, hecha con un caballero caído

- **Tarea:** `mecanica-memorial`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-10 · **Última revisión:** 2026-12-10

## Petición original

> Vamos a introducir la mecánica equivalente a la hoguera en dark souls.
> Usaremos el cadaver de un caballero para esto. En el caso del tutorial, será el caballero que muere al final, durante
> el ejemplo de parry.
> El caballero muerto no debería poderse atravesar caminando (esto aplica también a los caballeros que hay en el
> campamento).
> Una vez se ha derrotado al esqueleto, el personaje puede interactuar con el cuerpo del caballero.
> Realiza una animación solemne ante el caballero muerto.
> Se arrodilla y empieza a hurgar.
> Fundido a negro de un par de segundos.
> Cuando vuelve, hay una lápida hecha con el escudo y la espada, sobre un montón de piedras a modo de pequeño túmulo.
> Servirá como punto de revivir, en caso de muerte.
> Al pulsar A junto al memorial (aparece el icono del botón como guía) soltará un mensaje de "Un recuerdo a los caídos.".
> Leerlo reestablecerá toda la vida y reiniciará todos los enemigos, salvo los jefes. No aplica en el tutorial.
> Lo mismo ocurre si se muere (mecánica souls like), se reinician los enemigos a partir de este punto (el que surge en
> medio del camino y los dos del tutorial de parry no aplican, solo los que vengan en adelante).
> Si intentas continuar sin formar el memorial (donde ahora pone Continuará), el personaje se para, se da la vuelta, la
> cámara se centra en el caballero muerto, vuelve al personaje y aparece un mensaje: "Presenta tus respetos a los caídos"

## Resumen

El **memorial** es el punto de descanso del juego, como la hoguera de *Dark Souls*. Nace del cadáver de un caballero:
el protagonista le presenta sus respetos, se arrodilla, hurga, hay un fundido a negro y al volver hay un **túmulo** de
piedras con la espada y el escudo del caído como lápida, una cinta del color de su capa y un candil. Formarlo o
descansar en él (Y / E) llena la vida, lo convierte en el punto de reaparición y, fuera del tutorial, **reinicia a los
enemigos** (salvo jefes). Morir hace lo mismo. Se estrena en el tutorial (el aliado azul de las ruinas, obligatorio
para salir) y se pone otro en la zona de inicio de la demo, donde los esqueletos **dejan de rearmarse solos**. Además,
todos los cadáveres de caballero pasan a ser sólidos.

## Experiencia de juego buscada

- **Solemnidad y calma.** Tras la pelea con B, el jugador vuelve al aliado que vio morir y le da sepultura. El ritual
  es lento a propósito: es el respiro del nivel. Nada de prisa ni de ruido: pasos que se detienen, cabeza gacha, el
  roce de las piedras en la oscuridad y un acorde suave al volver la imagen.
- **Un lugar seguro que se ve de lejos.** De noche y en isométrica, el túmulo se reconoce por la lucecita cálida del
  candil y por la cinta de color atada a la espada (azul noche en el del aliado).
- **El ciclo souls.** En la demo, descansar o morir devuelve a todos los enemigos a su puesto: el mundo se reinicia y
  se nota (fundido a negro breve al descansar). Castiga sin frustrar: reapareces junto al memorial con la vida llena y
  la esperanza intacta.
- **El tutorial lo enseña sin texto de controles**: el aviso flotante «{Y} Presentar respetos» sale junto al cuerpo en
  cuanto B cae; si el jugador intenta irse sin hacerlo, el juego le hace mirar al caído y se lo pide.

## Alcance

- **Incluye:**
  - cadáveres de caballero sólidos (los 7 del campamento, el de ②, el sentado de ④, el aliado tendido y el de la demo),
    para el caballero y para los enemigos;
  - componente `Memorial` (formar, descansar, punto de reaparición) reutilizable en cualquier nivel;
  - modelo del túmulo (Blender, por código) con espada, escudo, cinta y candil;
  - 4 clips nuevos del caballero: `respetos`, `arrodillarse`, `hurgar`, `incorporarse` (con armas guardadas);
  - reinicio de enemigos al descansar y al morir (demo), con marca de jefe y marca de «no reiniciable»;
  - los esqueletos de la demo dejan de rearmarse solos a los 3,5 s;
  - tutorial: memorial sobre el aliado; la salida queda cerrada hasta formarlo (escena de «Presenta tus respetos a los
    caídos»);
  - demo: un caballero caído en la zona de inicio que se convierte en memorial;
  - textos, sonidos provisionales, pruebas y documentación.
- **No incluye:**
  - que el memorial dé, reponga o cambie la **esperanza** (decidido: no la toca);
  - reiniciar **aldeanos** ni objetos rompibles (los aldeanos muertos siguen muertos; las vasijas rotas, rotas);
  - viajar entre memoriales, subir de nivel, menús en el memorial: solo cura, reinicia y guarda el punto;
  - convertir en memorial a los demás cuerpos del campamento (solo los marcados: el aliado y el de la demo);
  - jefes: no hay ninguno; solo se deja la marca `jefe` preparada;
  - guardar partida en disco (todo vive en `EstadoJuego`, como los checkpoints).

## Diseño

### 1. Cadáveres sólidos

- `CuerpoCaido` crea su propia colisión: un `StaticBody3D` en `Capas.ESCENARIO` con una caja que cubre la silueta.
  - **Tendido:** 0,55 × 0,35 × 1,15 m (ancho × alto × largo), centrada en el cuerpo tal como se ve (el modelo cae
    hacia delante: medir en el fotograma 39 de `caer_bocabajo` y centrar sobre lo que se ve).
  - **Sentado (④):** 0,6 × 0,7 × 0,9 m, desde la espalda (árbol) hasta los pies.
- En `NivelTutorial`, las cajas de *greybox* de los cuerpos (`MapaTutorial.OBJETOS`, tipo `cuerpo` y `cuerpo_armas`)
  siguen sin colisión: la colisión es la de `CuerpoCaido` (una sola fuente).
- El **aliado** (`Aliado`, hoy `collision_layer = 0`) activa al quedar tendido (`muerto` y fotograma ≥ 39, o
  `_ya_vista()`) una caja igual, en `Capas.ESCENARIO`, centrada en el cuerpo tendido.
- Se puede saltar encima (0,35 m de alto): se acepta. No se puede atravesar andando, rodando ni corriendo.
- El `Interactuable` de ② (recoger armas) tiene que seguir alcanzándose con el cuerpo sólido al lado (radio 1,75 m).

### 2. El memorial (componente `Memorial`, `scripts/escenario/memorial.gd`)

Un `Node3D` que se coloca **sobre un cadáver** (el nodo del cuerpo es su hijo o se le pasa por referencia). Tiene dos
estados: **cuerpo** (sin formar) y **túmulo** (formado). Lleva un `Interactuable` hijo.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Texto del aviso | `memorial_respetos` = «{interactuar} Presentar respetos» (igual sin formar y formado) | sí | `datos/textos.csv` |
| Radio de interacción | `Medidas.radio(3)` = 1,75 m (el de `Interactuable`) | sí | `Interactuable.radio` |
| Puesto de rodillas | 0,9 m delante del centro del cuerpo / túmulo, mirándolo, del lado por el que llega el jugador (el más cercano de dos puestos: delante y detrás) | sí | `Memorial.dist_puesto` |
| Respetos (de pie) | clip `respetos`, 36 fotogramas (1,5 s) | sí | clip |
| Arrodillarse | clip `arrodillarse`, 24 f (1,0 s) | sí | clip |
| Hurgar (bucle) | clip `hurgar` (24 f por ciclo), 1,5 s | sí | `Memorial.t_hurgar` |
| Fundido a negro al formar | 0,6 s de bajada, **2,0 s en negro**, 0,6 s de subida | sí | `Memorial.t_negro_formar` |
| Fundido al descansar | 0,4 s + 1,0 s en negro + 0,4 s | sí | `Memorial.t_negro_descansar` |
| Incorporarse | clip `incorporarse`, 18 f (0,75 s) | sí | clip |
| Punto de reaparición | el puesto delantero, mirando en dirección contraria al túmulo | sí | `Memorial.punto_reaparicion()` |
| Orden de checkpoint | 100 (por encima de CP1 = 1 y CP2 = 2: nunca lo sustituye un checkpoint anterior) | no | `Memorial.ORDEN` |
| Estilo del panel | `memorial`: fondo piedra gris muy oscura, borde plata apagada, texto hueso | sí | `Mensajes.ESTILOS` |

**Cuándo se puede usar:** el `Interactuable` está activo solo si **no queda ningún enemigo vivo de su zona** (la zona
del memorial según `Personaje.zona_en` / el nivel). En el tutorial eso es «B derrotado» (A muere en la cinemática);
la regla vale igual en la demo (la zona de inicio no tiene enemigos). Los enemigos con `jefe` cuentan igual.

**Formar (primera vez):**
1. Y / E con el aviso visible. El caballero pasa a guion (`tomar_control`), invulnerable, con el menú bloqueado
   (`Interfaz.menu_bloqueado`) y sin fijado.
2. Si tiene las armas en la mano, las guarda (`Funda`, clip `guardar`) mientras anda: el ritual se hace siempre con
   las armas a la espalda (con cualquier equipo: espada y escudo, bastón, o nada).
3. Anda solo al puesto (`GuionJugador.caminar_a`) y se orienta al cuerpo.
4. `respetos` (1,5 s): se detiene, baja la cabeza, se lleva la mano derecha al pecho y aguanta.
5. `arrodillarse` (1,0 s) y `hurgar` en bucle (1,5 s).
6. Fundido a negro (0,6 s). **En negro (2,0 s):** suena `memorial_piedras`; el cadáver desaparece (se borra con su
   colisión: queda enterrado bajo el túmulo) y aparece el túmulo en su sitio, con la misma orientación; se marca el
   memorial como formado en `EstadoJuego`; se guarda el checkpoint; se cura; se reinician los enemigos (salvo en el
   tutorial, ver abajo).
7. Sube la imagen (0,6 s) con el caballero aún de rodillas ante el túmulo y suena `memorial_acorde`.
8. `incorporarse` (0,75 s).
9. Panel con «Un recuerdo a los caídos.» (`memorial_recuerdo`, estilo `memorial`), que pausa y se cierra con A /
   Espacio / Intro (`confirmar`, pie `ui_cerrar`). Al cerrarlo, vuelve el control.

**Descansar (ya formado):** Y / E → (guarda armas y anda al puesto) → `arrodillarse` → fundido 0,4 s → **en negro
1,0 s** (cura, checkpoint, reinicio de enemigos, `memorial_descanso`) → sube 0,4 s → `incorporarse` → panel «Un
recuerdo a los caídos.» → control. Sin `respetos` ni `hurgar`.

**Curar** = `vida = vida_max()` y `vida_cambiada.emit()` (lo mismo que hace `_reaparecer(true)`). **No toca la
esperanza.**

### 3. Reinicio de enemigos

- Nuevo en `Enemigo`:
  - `@export var jefe := false` — nunca se reinicia (ni al descansar ni al morir).
  - `@export var reinicio_memorial := true` — `false` en los del tutorial (el esqueleto del claro y A y B de las
    ruinas: los pone `TutorialCombate` / `SecuenciaRuinas`, igual que hoy ponen `rearmarse = false`).
  - `revivir()`: si está muerto (incluido a mitad del desmoronamiento o ya bajo tierra), vuelve a la vida en su casa:
    modelo visible y a su altura, `collision_layer = Capas.ENEMIGOS`, física activa, `vida_maxima`, marcador,
    estado de reposo. Si está vivo, hace lo de `reiniciar()`. Hay que **anular la corrutina de `_morir()`** que esté en
    curso (contador de generación: la espera que vuelva tras un `revivir()` no debe hundirlo ni ocultarlo).
- `rearmarse` pasa a **`false` por defecto**: ningún esqueleto de la demo vuelve solo a los 3,5 s. Los muertos se
  quedan bajo tierra hasta descansar o morir. (`rearmarse = true` sigue existiendo por si una escena lo quiere.)
- **Quién se reinicia** (función pura, ver §6): todos los nodos del grupo `enemigos` de la escena con
  `reinicio_memorial` y sin `jefe`. Al reiniciar se borran los **proyectiles en vuelo** (flechas, bolas de fuego) para
  que nada te dé al volver la imagen.
- **Cuándo:**
  - al formar y al descansar en un memorial, **salvo en el tutorial** (allí solo cura y guarda el punto);
  - **al morir en la demo**, siempre, haya memorial formado o no (si no, los muertos se quedarían muertos para
    siempre ahora que no se rearman), durante el negro de `_reaparecer` (señal `Jugador.reaparecio(true)`);
  - al morir en el tutorial: como hoy (`NivelTutorial`: los vivos de la zona donde se cayó vuelven a su puesto). No
    cambia.
- **Aldeanos:** no son enemigos; no se reinician.
- Cuando se fusione la rama `tarea/sigilo` (estado «desprevenido»), `revivir()` / `reiniciar()` deberán devolverlos
  también a desprevenido. Esta tarea no depende de ella (ver «Riesgos»).

### 4. Reaparición

- Formar o descansar guarda el checkpoint con `EstadoJuego.guardar_checkpoint(memorial.punto_reaparicion(), 100,
  escena)`: `Jugador._reaparecer(true)` ya reaparece en el checkpoint de su escena. En la demo no hay `Checkpoint`;
  sin memorial formado, sigue el comportamiento de hoy (marcador `reaparicion` más cercano a `punto_seguro`).
- Caer al vacío (`_reaparecer(false)`) no cambia: usa `punto_seguro` / marcadores, no el memorial.

### 5. Tutorial (ruinas)

- El memorial se monta sobre el **aliado** (`SecuenciaRuinas.aliado`), en su posición de tendido; el túmulo se coloca
  en el centro del cuerpo tal como se ve, orientado como el cuerpo. Cinta **azul noche** (`Aliado.AZUL_NOCHE`).
- El aviso no sale hasta que B muere (regla de zona en calma). Al formarlo: cura y checkpoint; **no** reinicia nada.
- Si el memorial ya está formado y el nivel se vuelve a cargar sin «Reiniciar» (mismo caso que
  `cinematica_ruinas_vista`), el aliado no se crea tendido: está el túmulo.
- **Salida cerrada** (trigger ⑮, `FIN_Z` / `FIN_X`), si el memorial no está formado:
  1. El caballero pasa a guion (invulnerable, menú bloqueado, sin fijado) y se para en seco (`anim.soltar`).
  2. Se da la vuelta hacia el cuerpo del aliado en 0,4 s.
  3. La cámara se desplaza al cuerpo (`CamaraIso.enfocar`, 1,0 s), aguanta 1,2 s y vuelve al caballero
     (`volver_al_jugador`, 0,8 s).
  4. Aviso «Presenta tus respetos a los caídos» (`memorial_aviso`, `Interfaz.mostrar_aviso`, 3 s).
  5. El caballero anda solo 1,5 m hacia el sur (fuera del trigger) y vuelve el control.
  6. Se repite cada vez que vuelva a cruzar. Si B sigue vivo, los enemigos de la zona se congelan durante la escena
     (`process_mode = PROCESS_MODE_DISABLED` y se restaura después) para que nadie le pegue con la cámara fuera.
- Con el memorial formado, la salida funciona como hoy («Continuará…» y la demo).
- Consecuencia buscada: ya no se puede salir sin vencer a B.

### 6. Estado y lógica pura

- `EstadoJuego` añade `memoriales: Dictionary` (claves `"<escena>#<id>"` → `true`): `formar_memorial(escena, id)`,
  `memorial_formado(escena, id) -> bool`. `reiniciar_partida()` los borra. Al morir no se pierden.
- Clase pura `ReglasMemorial` (`scripts/escenario/reglas_memorial.gd`, sin motor, con pruebas):
  - `puede_usarse(vivos_en_zona: int) -> bool`;
  - `reiniciables(enemigos: Array) -> Array` (sobre datos simples: vivo, jefe, reinicio_memorial);
  - `reinicia_al_descansar(es_tutorial: bool) -> bool` y `reinicia_al_morir(es_tutorial: bool) -> bool`;
  - `puesto(centro: Vector3, frente: Vector3, desde: Vector3, dist: float) -> Transform3D` (el puesto más cercano al
    jugador, mirando al centro) y `punto_reaparicion(...)`.
- «Es tutorial» lo dice el nivel (grupo `nivel`/`mapa`: un método `es_tutorial()` o una propiedad del memorial
  `reinicia_enemigos` que el nivel pone a `false`); decisión de implementación, sin cadenas de ruta mágicas.

### 7. Demo

- Un `CuerpoCaido` tendido (sin armas rotas) en la zona de inicio, junto a la salida hacia las ruinas, con su espada y
  su escudo **enteros** tirados al lado (como el juego de armas de ②, sin brillo). Posición inicial (−2,2, 0, 11,2),
  giro 35° (ajustable: que no tape el pasillo de 1,8 m de la salida ni el pasillo a la sala del trono).
- Encima, su `Memorial`. Cinta del color apagado de su capa (`CuerpoCaido.apagado` del material de la capa).
- Reinicia enemigos al formar y al descansar; al morir en la demo se reinician siempre (§3).

### Casos límite

- **Pausa durante el ritual o la escena de la salida:** todo va con `await` sobre temporizadores de nodo / tweens que
  se congelan con la pausa (como `SecuenciaRuinas._esperar`). El menú de equipo está bloqueado; la pausa sí funciona.
- **Reiniciar (R / pausa) a mitad del ritual:** recarga la escena; el memorial solo cuenta como formado si el ritual
  llegó al cambio en negro (paso 6). `reiniciar_partida()` lo borra igualmente.
- **Morir a mitad:** imposible (zona sin enemigos vivos e invulnerable durante el guion). Si aun así llegase un golpe
  (proyectil de otra zona), no hace daño: invulnerable.
- **Interactuar en el aire, rodando, atacando, curándose o aturdido:** no se puede (la `Interaccion` ya exige control y
  suelo; el resto, el estado del jugador). Y con algo delante interactúa y no cura (regla actual).
- **El aviso de ② y el del memorial a la vez:** imposible por distancia; si dos memoriales estuvieran cerca, elige el
  más cercano (`Interactuable.elegir`).
- **Fijado activo al interactuar:** se suelta.
- **Equipo:** coraza o túnica, espada, bastón o nada, con o sin escudo: guarda lo que lleve. Sin armas, se salta la
  funda. Los 4 clips se comprueban con las dos vestimentas.
- **Zona poblada:** si el memorial estuviera en una zona poblada, las armas ya están guardadas; nada cambia.
- **Morir en la demo antes de formar el memorial:** reaparece como hoy y los enemigos se reinician.
- **Enemigo a mitad de su muerte al reiniciar:** `revivir()` anula la corrutina (§3).
- **Mando y teclado:** Y / E abren, A / Espacio / Intro cierran el panel; los iconos los pone `IconosEntrada`.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Botón | Y / E abre (como todo lo interactuable); el texto sale en un panel que pausa y se cierra con A | A para interactuar: A es saltar y rompería la regla común; aviso sin pausa: se pierde el «leerlo» | Álvaro |
| Alcance en la demo | Memorial en la demo y fin del rearme automático | Solo tutorial: el reinicio no se vería en ningún sitio; túmulo ya formado: se pierde el ritual | Álvaro |
| Descansar en uno ya formado | Rodilla, negro breve (cura y reinicio sin verse) y panel | Solo texto: los enemigos reaparecerían a la vista | Álvaro |
| Señales de lugar seguro | Candil cálido con parpadeo, cinta del color de la capa del caído y sonidos al formar | Solo piedras: no se lee de noche en isométrica | Álvaro |
| Tutorial | Cura y guarda el punto, no reinicia | Solo texto: no enseña lo que hace el memorial | Álvaro |
| Esperanza | El memorial no la toca | Reponer hasta un mínimo (abarata curarse); llamita al hurgar | Álvaro |
| Lugar en la demo | Zona de inicio, junto a la salida a las ruinas | Entrada de las ruinas; antes de la arena | Álvaro |
| Arrodillarse sin rodillas | Las dos piernas plegadas hacia atrás bajo el cuerpo y el cuerpo hundido (como `CuerpoCaido` sentado), tapadas por capa y cabeza | Rodilla en tierra de un lado: con la pierna rígida se lee como sentarse; añadir rodillas al muñeco: tarea enorme que toca los 29 clips | Claude (se valida con render) |
| Armas durante el ritual | Siempre guardadas a la espalda (`Funda`) | Con armas en mano: la espada (casi tan larga como él) atraviesa el suelo al arrodillarse y choca con el gesto de la mano al pecho | Claude |
| Qué pasa con el cadáver | Desaparece: queda enterrado bajo el túmulo | Dejarlo al lado: un túmulo es una tumba | Claude |
| Usar con enemigos cerca | Solo con la zona del memorial sin enemigos vivos | Libre: descansar en mitad de una pelea rompe el ritmo; en el tutorial esta regla es «B derrotado» | Claude |
| Reinicio al morir en la demo | Siempre, haya memorial o no | Solo con memorial: sin rearme, los muertos no volverían nunca | Claude |
| Reaparición | Checkpoint de orden 100 en `EstadoJuego` (reutiliza `Jugador._reaparecer`) | Un sistema nuevo de puntos: duplicaría lo que ya hay | Claude |
| Salida con B vivo | Misma escena, con los enemigos de la zona congelados | Dejarle actuar: pegaría con la cámara fuera | Claude |

## Impacto en lo existente

- `scripts/escenario/cuerpo_caido.gd`: colisión propia; dejar de decir «sin colisión».
- `scripts/personajes/aliado.gd`: colisión al quedar tendido.
- `scripts/personajes/enemigo.gd`: `jefe`, `reinicio_memorial`, `revivir()`, `rearmarse = false` por defecto, corrutina
  de muerte anulable.
- `scripts/escenario/secuencia_ruinas.gd`: memorial sobre el aliado, `reinicio_memorial = false` en A y B, salida
  cerrada sin memorial, caso «ya formado» al recargar.
- `scripts/escenario/tutorial_combate.gd`: `reinicio_memorial = false` en el esqueleto del claro.
- `scripts/nucleo/estado_juego.gd`: memoriales formados.
- `scripts/escenario/nivel.gd` (demo): reinicio de enemigos al morir; el nivel dice si es tutorial.
- `escenas/demo.tscn`: cuerpo caído y memorial en la zona de inicio.
- `scripts/interfaz/mensajes.gd`: estilo `memorial`.
- `datos/textos.csv`: `memorial_respetos`, `memorial_recuerdo`, `memorial_aviso`.
- `scripts/nucleo/sonidos.gd`: eventos nuevos.
- Pruebas que suponen el rearme automático (revisar y adaptar): guiones `contraparry`, `equipo`, `funda`, `memoria`,
  `zoom`; `pruebas/LEEME.md`. `tutorial_combate1`, `tutorial_muerte` y `prueba_mapa_tutorial` lo mencionan pero ya
  usan `rearmarse = false`: comprobar que siguen valiendo.
- Docs: `CLAUDE.md` (estado; «29 animaciones» → 33 y la lista; arte del memorial; comandos de Blender),
  `docs/caballero.md` (4 clips), `docs/niveles/tutorial_01.md` (beat ⑭–⑮ y cuerpos sólidos), `juego/README.md`
  (memorial y fin del rearme), `docs/biblia_arte.md` si el túmulo fija algo de estilo.
- **Contradicción resuelta:** la petición dice «pulsar A»; en el juego A es saltar e interactuar es Y. Se usa Y para
  abrir y A para cerrar el panel (Álvaro).

## Arte y sonido

### Túmulo (`arte/escenario/memorial/memorial_v1.py` → `arte/exportados/memorial/memorial_v1.glb` → `juego/arte/memorial/`)

- **Montón de piedras:** 14–18 piedras low-poly suavizadas (`kit.py`), base ≈ 1,1 × 0,8 m, alto ≈ 0,45 m, más alto en
  el centro-detrás. Gris frío apagado (paleta de `docs/biblia_arte.md`), alguna con musgo. Origen en el suelo, en el
  centro de la base; frente = −Y en Blender.
- **Espada:** la del caballero v3 (reutilizar su función de modelado, no copiar), **clavada vertical** entre las
  piedras del centro-detrás, hoja hundida ≈ 40 % (cruz a ≈ 0,6 m del suelo).
- **Escudo:** el del caballero v3, apoyado contra las piedras delante de la espada, inclinado ≈ 15° hacia atrás.
- **Cinta:** jirón de tela atado bajo la cruz, colgando ≈ 0,25 m, malla aparte (`memorial_cinta`) para teñirla en Godot
  por *override* (azul noche en el aliado; la capa apagada en la demo). Vaivén suave por sombreador de viento en Godot
  (sin huesos).
- **Candil:** pequeño, de hierro y cristal, apoyado en las piedras; en Godot, `OmniLight3D` cálida (≈ 2700 K, alcance
  ≈ 4 m, energía moderada) con `LuzParpadeo`. **Nada de blanco puro** (es solo de la esperanza).
- Presupuesto ≤ 1.500 triángulos. Hoja de vistas (frente, ¾, lateral, cenital isométrica) en
  `arte/previews/memorial/` y una captura en el juego, de noche, a distancia normal de cámara: **se enseña a Álvaro
  antes de seguir**.
- No es personaje: no lleva `importar_personaje.gd`. Materiales de escenario (piedra con `escenario.gdshader` o
  equivalente de la tarea `mejora-tutorial`).

### Clips nuevos del caballero (`animaciones_v3.py`; solo el protagonista; 29 → 33 clips)

Todos con **armas guardadas** (base de brazos de `*_libre`, copias `funda_*` visibles), capa con muelles horneada, a
24 fps y en el sitio.

| Clip | Fotogramas | Bucle | Descripción |
|---|---|---|---|
| `respetos` | 36 | no | De pie: el peso se asienta (1–6), la cabeza baja despacio (6–14), la mano derecha sube al pecho, a la altura de la coraza y **nunca por encima del hombro** (10–16), aguanta (16–30) y se suelta un poco (30–36) sin volver al reposo del todo. |
| `arrodillarse` | 24 | no | De la pose final de `respetos` (o del reposo libre) a de rodillas: el cuerpo baja ≈ 0,18–0,22 m, las dos piernas se pliegan hacia atrás bajo el cuerpo, torso un poco adelante, cabeza gacha, manos sobre los muslos. Termina en la pose base de `hurgar`. |
| `hurgar` | 24 | sí | De rodillas: las manos se alternan hacia delante y abajo, a ≈ 0,3–0,45 m por delante, rozando el suelo sin atravesarlo; leve balanceo del torso; cabeza gacha. |
| `incorporarse` | 18 | no | De rodillas a `reposo_libre`. |

Holguras con `comprobar_choques.py`, con coraza y con túnica, en todos los fotogramas de los 4 clips; todas ≥ 0 salvo
los cruces que ya existían (medir lo que **añaden**):
- manos–yelmo / manos–rostro (mano al pecho, `hurgar`);
- manos–suelo y piernas–suelo (de rodillas: ninguna pieza más de 1 cm bajo el suelo; las piernas plegadas pueden
  apoyar a ras);
- **copias de funda (espada, escudo, bastón)–suelo y –capa** al arrodillarse: la punta de la espada a la espalda es lo
  más arriesgado;
- capa y faldón de la túnica–suelo y –piernas.

Hojas de fotogramas en `arte/previews/caballero/` (`respetos_hoja.png`, `arrodillarse_hoja.png`, …) y un GIF del ritual
completo en el juego. **Se enseñan a Álvaro antes de darlos por buenos.** Copiar el `.glb` a `juego/arte/caballero/` y
`--import`.

### Sonidos (provisionales sintetizados, autoload `Sonidos`; carpetas en `juego/audio/<evento>/`)

| Evento | Cuándo | Carácter |
|---|---|---|
| `memorial_piedras` | en el negro al formar | piedras que se apilan, 4–6 golpes secos y roces, ≈ 1,8 s |
| `memorial_acorde` | al volver la imagen tras formar | acorde suave, grave y cálido, ≈ 2 s |
| `memorial_descanso` | en el negro al descansar | versión corta del acorde, ≈ 1 s |
| `memorial_candil` | bucle junto al túmulo (`reproducir_bucle`, 3D, alcance ≈ 5 m) | chisporroteo muy suave de llama |

Anotarlos en `docs/niveles/tutorial_01_audio.md` (lo que falta grabar).

## Plan de implementación

1. **Cadáveres sólidos.** Colisión en `CuerpoCaido` y en `Aliado` tendido. Guion `cuerpos_solidos`. El juego funciona
   igual, con cuerpos que no se atraviesan.
2. **Infraestructura de reinicio.** `Enemigo.jefe`, `reinicio_memorial`, `revivir()` con corrutina anulable,
   `rearmarse = false` por defecto; `reinicio_memorial = false` en los del tutorial; reinicio al morir en la demo.
   Adaptar los guiones que contaban con el rearme. `pruebas.bat` en verde.
3. **Estado y reglas puras.** `EstadoJuego.memoriales`, `ReglasMemorial` y sus pruebas unitarias.
4. **Arte del túmulo.** `memorial_v1.py`, `.glb`, hoja de vistas; enseñar a Álvaro.
5. **Clips.** Los 4 clips, holguras, hojas; enseñar a Álvaro. `.glb` copiado e importado.
6. **Componente `Memorial`** (formar y descansar, con un túmulo provisional si el arte no está aprobado), textos,
   estilo del panel y sonidos. Guion `memorial` en la demo (paso 7) o con un memorial de prueba.
7. **Demo:** cuerpo caído y memorial en la zona de inicio. Guion `memorial`.
8. **Tutorial:** memorial sobre el aliado, salida cerrada, caso de recarga. Guion `tutorial_memorial`; revisar
   `tutorial_ruinas`, `tutorial_recorrido` y `tutorial_muerte` (el recorrido completo ahora tiene que formar el
   memorial para salir).
9. **Documentación** y `pruebas.bat` en verde. Captura y GIF del ritual para Álvaro.

## Criterios de aceptación

- [x] **CA1** — Los cadáveres de caballero (7 del campamento, el de ②, el sentado de ④, el aliado tendido y el de la
  demo) no se atraviesan andando, corriendo ni rodando, ni por el caballero ni por los esqueletos. · *Cómo:* guion
  `cuerpos_solidos` (empuja al caballero contra varios cuerpos y mide que no pasa). ✔ guion `tutorial_cuerpos_solidos` (nombre con `tutorial_` para que juegue el tutorial); el de la demo, en `memorial`.
- [x] **CA2** — Las armas de ② se siguen recogiendo con su cuerpo sólido al lado. · *Cómo:* guion `tutorial_inicio`
  sin cambios en verde. ✔
- [x] **CA3** — En el tutorial, el aviso «{Y} Presentar respetos» no sale junto al aliado mientras B está vivo y sí en
  cuanto muere. · *Cómo:* guion `tutorial_memorial`. ✔
- [ ] **CA4** — Formar: el caballero guarda las armas, anda al puesto, hace `respetos`, `arrodillarse` y `hurgar`;
  fundido de 0,6 s, 2,0 s en negro y subida de 0,6 s; el cuerpo ya no está y el túmulo sí, en su sitio; `incorporarse`
  y panel «Un recuerdo a los caídos.» que se cierra con A / Espacio / Intro. · *Cómo:* guion `tutorial_memorial`
  (estados, tiempos ± 1 fotograma, nodos) + Álvaro jugando. ✔ lo medible en `tutorial_memorial` y `memorial`; capturas en `arte/previews/memorial/juego/`. **Falta Álvaro.**
- [x] **CA5** — Formar o descansar llena la vida y no cambia la esperanza. · *Cómo:* guiones `tutorial_memorial` y
  `memorial`. ✔
- [x] **CA6** — Tras formar el memorial del tutorial, morir hace reaparecer junto a él, mirando lejos del túmulo; el
  memorial sigue formado. · *Cómo:* guion `tutorial_memorial`. ✔
- [x] **CA7** — En el tutorial, formar o descansar no reinicia a ningún enemigo (el del claro, A y B siguen como
  estaban). · *Cómo:* guion `tutorial_memorial` + `ReglasMemorial` unitaria. ✔
- [x] **CA8** — Cruzar la salida sin memorial: se para, se gira hacia el aliado, la cámara va al cuerpo y vuelve,
  aviso «Presenta tus respetos a los caídos», retrocede 1,5 m y recupera el control; no se carga la demo. Con B vivo,
  nadie le golpea durante la escena. Con el memorial formado, «Continuará…» y la demo como hoy. · *Cómo:* guion
  `tutorial_memorial`. ✔ (y `tutorial_ruinas` forma el memorial antes de salir)
- [x] **CA9** — En la demo, un esqueleto muerto sigue muerto pasados 10 s (sin rearme). · *Cómo:* guion `memorial`. ✔
- [x] **CA10** — En la demo, descansar en el memorial devuelve a todos los enemigos (vivos y muertos, también a mitad
  de desmoronarse) a su puesto con la vida llena, salvo los marcados `jefe`; se borran los proyectiles en vuelo. ·
  *Cómo:* guion `memorial` (marca un esqueleto como jefe en la prueba). ✔
- [x] **CA11** — En la demo, morir reinicia a los enemigos igual (con y sin memorial formado) y, con memorial, se
  reaparece junto a él. · *Cómo:* guion `memorial`. ✔
- [x] **CA12** — Con un enemigo vivo en la zona del memorial, no sale el aviso. · *Cómo:* unitaria `prueba_memorial` +
  guion `memorial`. ✔
- [x] **CA13** — «Reiniciar» borra los memoriales formados; recargar el tutorial sin reiniciar, con el memorial
  formado, muestra el túmulo y no el aliado. · *Cómo:* unitaria de `EstadoJuego` + guion `tutorial_reinicio` ampliado. ✔ unitaria `prueba_memorial` (`prueba_estado_juego`); la recarga con el túmulo, en `tutorial_memorial` (no en `tutorial_reinicio`).
- [x] **CA14** — Los 4 clips existen en el `.glb` del caballero y sus holguras son ≥ 0 (o no empeoran los cruces que
  ya había), con coraza y con túnica, incluidas las fundas contra el suelo. · *Cómo:* `comprobar_choques.py`. ✔ manos–cabeza ≥ 0,7 cm, cuerpo–suelo 0,2–0,8 cm, fundas positivas con coraza y túnica.
- [ ] **CA15** — El ritual se ve solemne y el arrodillarse se lee bien sin rodillas. · *Cómo:* hojas de fotogramas y
  GIF; lo valida Álvaro. Hojas `arte/previews/caballero/memorial_hoja.png` y `memorial_lado_hoja.png`. **Falta Álvaro.**
- [ ] **CA16** — El túmulo (piedras, espada clavada, escudo, cinta, candil) se reconoce de noche a distancia normal de
  cámara; ≤ 1.500 triángulos. · *Cómo:* hoja de vistas, captura en juego y recuento; lo valida Álvaro. 1.472 triángulos; vistas en `arte/previews/memorial/`, captura `arte/previews/memorial/juego/07_tumulo.png`. **Falta Álvaro.**
- [ ] **CA17** — Funciona con mando y con teclado, y con cada equipo (coraza o túnica; espada, bastón o nada; con o
  sin escudo). · *Cómo:* guion `memorial` con túnica y bastón + Álvaro jugando. ✔ túnica y bastón en `memorial`. **Falta Álvaro** (teclado y otros equipos jugando).
- [x] **CA18** — `pruebas.bat` en verde, sin `ERROR` ni fugas. · *Cómo:* `pruebas.bat`. ✔ verde, 216 s (2026-12-10).

## Pruebas

- **Unitaria `prueba_memorial.gd`** (`ReglasMemorial`): zona en calma; quién se reinicia (vivo / muerto / jefe /
  `reinicio_memorial = false`); tutorial frente a demo; puesto más cercano y punto de reaparición. *Romper:* que
  `reiniciables` incluya a los jefes; que `puede_usarse` acepte 1 vivo.
- **Unitaria de `EstadoJuego`** (en la prueba existente o nueva): formar, consultar, `reiniciar_partida()` borra.
  *Romper:* no borrar en `reiniciar_partida()`.
- **Guion `cuerpos_solidos`.** *Romper:* quitar la colisión de `CuerpoCaido`.
- **Guion `memorial`** (demo). *Romper:* volver a `rearmarse = true`; no anular la corrutina de muerte (el revivido se
  hunde); no borrar proyectiles.
- **Guion `tutorial_memorial`.** *Romper:* activar el aviso con B vivo; no cerrar la salida; reiniciar enemigos en el
  tutorial.
- **Guiones revisados:** `contraparry`, `equipo`, `funda`, `memoria`, `zoom` (rearme), `tutorial_ruinas`,
  `tutorial_recorrido`, `tutorial_muerte`, `tutorial_reinicio`, `tutorial_inicio`.
- **Blender:** `comprobar_choques.py -- respetos arrodillarse hurgar incorporarse` y lo mismo con la túnica (`mago`).

## Riesgos

- **Arrodillarse sin rodillas** puede leerse raro: es la mayor incertidumbre visual. Mitigación: render temprano (paso
  5) y ajuste con Álvaro antes de montar el ritual. Si no convence, alternativa barata: reverencia profunda con una
  pierna atrás (sin bajar al suelo) y `hurgar` agachado.
- **Funda contra el suelo** al arrodillarse (la espada a la espalda apunta abajo): medir; si hace falta, el ritual
  puede ocultar las copias de funda solo durante el negro, pero no antes.
- **Quitar el rearme** cambia la demo para todos los guiones que matan esqueletos y esperan que vuelvan.
- **Corrutinas de muerte** en `Enemigo._morir()` con `await`: revivir a mitad sin anularlas deja enemigos invisibles o
  hundidos. Contador de generación obligatorio.
- **Rama `tarea/sigilo`** (implementada, sin fusionar en `main` el 2026-12-10) toca `Enemigo`: choques de fusión
  probables; al juntarse, `revivir()` / `reiniciar()` deben poner «desprevenido» y la cripta de la demo entra en el
  reinicio.
- **El recorrido del tutorial** se alarga ≈ 8 s con el ritual: `tutorial_recorrido` y `tutorial_rendimiento` pueden
  necesitar más tiempo.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-10 — creada (refinada con Álvaro en dos rondas de preguntas).
- 2026-12-10 — aprobada por Álvaro.
- 2026-12-10 — implementada (/game-implement). Faltan CA4, CA15, CA16 y CA17 jugando.
- 2026-12-10 — tras probarlo Álvaro: el túmulo mira hacia donde se presentaron respetos, pero siempre hacia la mitad de abajo de la pantalla (solo se invierte el eje vertical), y la cinta ondea (el vaivén que el SPEC preveía).
