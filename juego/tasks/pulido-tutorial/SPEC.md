# Pulido del tutorial: tiendas, avisos, emboscada de la plaza y mago herido

- **Tarea:** `pulido-tutorial`
- **Estado:** implementada
- **Creada:** 2026-12-20 · **Última revisión:** 2026-12-20

## Petición original

> - Las tiendas de campaña del campamento inicial son demasiado simples, darles un poco de textura, quizá un entramado de tela como los que hemos usado en otros tejidos
> - En el primer esqueleto, nada más surgir, vamos a poner un mensaje de tutorial, que indique, Fija al enemigo con R3. El mensaje desaparecerá en cuanto esté fijado.
> - En el tutorial de parry, el mensaje de consejo aparecerá en cuanto la secuencia termine y desaparecerá cuando el esqueleto caiga. Ahora mismo la ventana de tiempo en la que está visible es impredecible y demasiado corta.
> - En la sala E2, donde está la estatua 6, los esqueletos se sitúan de forma un poco errática. Estaría mejor que aparezcan y te cierren las 3 salidas, mientras te van acorralando poco a poco hacia el centro.
> - Falta animación de mago al recibir daño mientras está flotando.
> - (sexto punto, la muerte tipo Souls: pasa a la tarea aparte `muerte-souls`)

(La imagen pegada es el mapa «Tutorial 02 — El santuario de Elanda». Solo se usa para la plaza: **7 · Plaza**, estatua **E2**, beat **6**, esqueletos F1–F4. No hace falta verla para implementar: todo lo que importa está descrito abajo.)

## Resumen

Cinco retoques pequeños: una lona con trama de tela para las tiendas del campamento; dos avisos de tutorial con una vida
predecible (fijar al primer esqueleto; el parry mientras dure B); la emboscada de la plaza del santuario, que pasa a
cerrar las tres salidas y a estrecharse hacia el centro; y que el mago negro reaccione al daño en pleno vuelo.

## Experiencia de juego buscada

- Las tiendas se leen como lona tejida, no como un color plano, sin llamar más la atención que el resto del campamento.
- Quien nunca ha fijado a un enemigo recibe la pista justo cuando el primer esqueleto se pone en pie, y desaparece en el
  instante en que lo fija.
- La lección del parry se queda en pantalla todo el combate contra B: se sabe cuándo sale y cuándo se va.
- La plaza se siente como una **trampa que se cierra**: los esqueletos se alzan a la vez en las bocas de las tres salidas
  (sur, este y oeste), F1 baja por el norte y todos avanzan despacio hacia ti. Hay que decidir a quién atacar primero y
  hacia dónde abrirse paso.
- El mago negro «encaja» cada golpe aunque flote: se ve que duele.

## Alcance

- **Incluye:** los cinco puntos de arriba.
- **No incluye:** la muerte tipo Souls (tarea `muerte-souls`); cambiar el diseño de los demás combates o avisos; tocar el
  modelo del mago negro (el clip `recibir_dano` ya existe); tiendas con otro modelado distinto del actual.

## Diseño

### 1. Textura de las tiendas

- Hoy `DecoradoTutorial.tienda()` y `tienda_en_pie()` usan `_mat(TELA)`, el sombreador `liso`: un color plano.
- Nuevo sombreador de escenario, `arte/shaders/lona.gdshader` (nombre ajustable), para las dos lonas:
  - **Trama de tafetán** (hilos que se cruzan) con la textura `arte/texturas/tejido.png` ya existente (la de
    `Maderas.TELAS`), por proyección **triplanar** en espacio de mundo local (las mallas no llevan UV, ver
    `escenario.gdshader`), de modo que se vea igual en las dos tiendas sin importar su orientación.
  - **Relieve** (normal) y variación de tono por ruido (`ruido.png`) con manchas y rozaduras más oscuras en la parte baja.
  - Debe seguir incluyendo `no_tapar.gdshaderinc` (lo que tapa al caballero se vuelve transparente) y ser doble cara.
  - Color base: `TELA` (`7d7464`) y `TELA_OSCURA` (`4e483e`) para la variación. **Nada blanco** (paleta de la biblia).
  - Trama «bastarda»: separación de hilo visible a la cámara del juego (equivalente a `TELAS_BASTAS`, 8–12 mm). Se valida
    a ojo en una captura a la distancia del juego, no solo de cerca.
- **Resto de telas del decorado (decidido por Álvaro: «mejora las telas»):** el único otro paño suelto del campamento es el
  del estandarte caído (`estandarte()`, `Pano`, color `ROJO`). Usa el mismo sombreador `lona` con su color (rojo apagado,
  trama algo más fina por ser un paño y no una lona). Se revisa con `grep` que no quede ningún otro `_mat(...)` de tela
  en `decorado_tutorial.gd`; los cuerpos caídos llevan modelos de personaje, que ya tienen tejido (`Maderas.TELAS`).
  El sombreador recibe `color`, `color_oscuro` y `escala_trama` como parámetros.
- Material compartido con `Recursos.obtener()`; nada de `static var` mutable.

### 2. Aviso «Fija al enemigo con R3» (primer esqueleto, claro del beat ⑧⑨)

- Texto nuevo `tut_fijar` en `datos/textos.csv`: «Fija al enemigo con {fijar}.»
- Marca nueva `{fijar}` en `IconosEntrada.TABLAS`: Xbox y PlayStation, **R3** (pulsar el stick derecho); teclado, **Q**
  (la acción `fijar` de `Controles` ya está en Q, rueda del ratón y R3). Si no hay icono SVG, se escribe el texto
  «R3» / «Q» (la tabla admite nombre de icono o texto). Se añade una prueba a la unitaria de iconos si existe.
- **Cuándo sale:** en cuanto el esqueleto termina de alzarse (`TutorialCombate._al_alzarse_esqueleto()`, es decir
  `_alzado`), con el caballero dentro del combate (`combate_activo`). **Cuándo se va:** en cuanto el caballero lo tiene
  fijado (`Jugador.fijado` no es null) o si el combate se corta (esqueleto muerto o caballero fuera de la correa).
- **Orden con «Atacar»:** solo hay un hueco de aviso (`Interfaz.mostrar_aviso`). Van **en secuencia**: primero `tut_fijar`;
  al fijar, sale `tut_atacar` (hasta el primer ataque, como hoy). Si ataca sin haber fijado, `tut_fijar` se retira y
  sigue su curso `tut_atacar`; no vuelve. Se muestra **una vez por partida** (`EstadoJuego.fijar_visto`, a `false` en
  `reiniciar_partida()`); si ya había fijado antes en el combate, no sale.
- **Tras morir** en el claro y volver a entrar: vuelve a salir mientras no haya fijado nunca (misma regla que
  `tut_atacar`, que usa `ha_atacado`/`aviso_atacar_visible`).
- Ambos avisos usan `AVISO_SIN_FIN` (3600 s) y `ocultar_aviso()`.

### 3. Aviso del parry: ventana predecible

- Causa del fallo (`SecuenciaRuinas._vigilar_aviso_parry()`): el aviso solo **aparece** cuando B está en `Estado.ATAQUE`
  en ese fotograma (con el primer tajo) y se retira por cualquier causa de `posible` (p. ej. el caballero herido o
  muerto un instante); el momento y la duración dependen del humor de B.
- Regla nueva: el aviso `tut_parry` **sale en cuanto termina la secuencia** (`en_cinematica` pasa a `false`, el caballero
  recupera el control: `_jugador.con_control()` y B ya no `b_esperando`) y **se va solo cuando cae B** (muere), o cuando
  el caballero logra un parry (`EstadoJuego.parry_visto`, como hoy, no vuelve), o si el caballero muere.
- Si el caballero muere y vuelve a la zona de B, el aviso vuelve a salir en cuanto recupere el control y B esté
  activo (no «con el siguiente tajo»).
- No se retira al ser golpeado, aturdido, rodar ni atacar: mientras B viva y no haya habido parry, se queda.
- Texto sin cambios (`tut_parry`).

### 4. La plaza: la trampa que se cierra (beat ⑥, estatua E2)

Geometría (coordenadas locales del tramo 2; centro de la plaza `MapaRuinas.PLAZA` = (34, 23), radio 8):
- Salidas: **sur** (escalinata, por donde entra el caballero, hacia (33,5, 32,5)), **este** (`PASO_ARQUERO`, arranca en
  (40, 17,5)) y **oeste** (`CORNISA`, arranca en (26,5, 20,5)). Las mide el implementador con `MapaRuinas`; deben quedar en
  `MapaRuinas` como datos (`PLAZA_SALIDAS`, tres puntos a ~7 m del centro).
- F1 (con escudo) sigue saliendo del norte (34, 16) y rodeando la estatua (ruta actual `PLAZA_RUTA_F1`).

Comportamiento nuevo:
- Al cruzar el trigger (línea z = 27, igual que hoy), **F2, F3 y F4 se alzan a la vez** (un solo retardo, `retardo_flancos`
  0,6 s, ajustable) cada uno en la boca de una salida: F2 oeste, F3 este, F4 sur (a la espalda del caballero, que ha
  entrado por el sur). Cada uno con su montón de huesos (hoy `_dormido()` / `HuesosF4b`). Desaparece `retardo_f4` (5 s) y
  la elección «el pilar sur más lejano».
- Al terminar de alzarse **avanzan despacio hacia el caballero** (no a una distancia de flanqueo): táctica nueva
  `Esqueleto.Tactica.ACORRALAR`: caminan en línea recta al centro de la plaza a `vel_acorralar` = **0,8 m/s** (la del
  acecho), dejan de avanzar si están a ≤ `dist_acecho` del caballero y pasan al acecho normal, con la cadencia de grupo de
  siempre (`grupo_ataque`, 0,9 s, solo uno ataca a la vez). Una vez en acecho, la conducta es la habitual.
- El cerco se estrecha hasta un radio mínimo `radio_cerco` = **3 m** del centro: nadie entra más adentro de ahí por su
  cuenta (si el caballero está en el centro, el hueco entre ellos es de ~2 m; hay que romper el cerco).
- Zoom ×1,15, `correa` y `vista_plaza` (10 m) siguen igual que hoy.
- Cuando muere alguno, el resto **no** se reajusta (queda el hueco por el que escapar o contra el que atacar).
- Si el caballero sale de la plaza por una salida con hueco, los esqueletos no lo siguen por el pasillo (regla
  existente: «nadie sigue al caballero por un pasillo»; vuelven a su puesto).
- F2 y F3 dejan de usar `FLANQUEAR` y `frontal = f1`; F4 deja de usar `_sacar_f4`. `FLANQUEAR` sigue existiendo (lo
  usan otros combates y sus pruebas unitarias `prueba_tactica_flanqueo`).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Retardo hasta que se alzan F2–F4 | 0,6 s | sí | `TramoRuinasCombates.retardo_flancos` |
| Velocidad del cerco | 0,8 m/s | sí | `Esqueleto.vel_acorralar` |
| Radio mínimo del cerco | 3 m | sí | `Esqueleto.radio_cerco` |
| Puestos de las 3 salidas | a ~7 m del centro, uno por salida | sí | `MapaRuinas.PLAZA_SALIDAS` |

### 5. Mago negro herido en pleno vuelo

- `MagoNegro.recibir_golpe()` (rama de daño real, tras `Efectos.destello`) **reproduce `recibir_dano`** (18 fotogramas,
  ya en `CLIPS` y en `clips_mago_negro.py`) como reacción sin dejar de flotar: es un clip de «encajar», no un estado.
  Tras el clip vuelve a `flotar` con fundido (`_poner_bucle(&"flotar", 0.0, FUNDIDO_CLIP)`), como hacen ya
  `_cancelar_aturdimiento()` y `_recuperarse()`.
- **Excepciones (no se interrumpe):** en el aturdimiento (clip `aturdido`, `_aturdiendo`), en el cambio de fase, en la
  derrota (`_derrotado`) y mientras lanza una bola o conjuro grande (`lanzar`, `conjuro_grande`): ahí solo destello,
  como hoy, para no cancelar el ataque. Un golpe seguido a otro reinicia el clip (rafaga, `Golpe.id_rafaga`), sin
  acumular más de uno por 0,3 s (ajustable) para que una ráfaga no lo deje temblando.
- Hay que comprobar que, mientras dura el clip, el movimiento del vuelo (`_paso_vuelo`, `volar_a`) y la elección
  automática de clip de vuelo (`_bucle_libre`) no lo pisan: la reacción pone `_bucle_libre = false` y lo restaura al
  acabar, igual que `lanzar`.
- Se aplica también a su fase de suelo (corro del ritual, clip `reposo`): allí el clip entra igual (también «encaja»).
- **No** se modifica Blender: el clip ya está.
- El esqueleto mago de los magos del foso (M1–M4) no flota: queda fuera (ya usa `recibir_dano` del `Enemigo`).

### Casos límite

- Aviso de fijar: el caballero fija a otro enemigo, o fija y suelta antes de que el esqueleto se alce: solo cuenta
  `fijado != null` con el esqueleto alzado. Caballero muerto: el aviso se retira.
- Aviso del parry: reiniciar la partida lo rearma (`parry_visto = false` ya lo hace `reiniciar_partida()`).
- Pausa / menú de equipo: los avisos son de interfaz y no avanzan en pausa (sin cambios).
- Con mando y con teclado: la marca `{fijar}` sale en la familia de iconos activa (`IconosEntrada`).
- Plaza: si el caballero muere durante el cerco, `NivelTutorial` ya devuelve a su puesto a los vivos de la zona con la
  vida llena; los que no se habían alzado siguen dormidos y el trigger no se repite (regla actual, sin cambios en esta
  tarea; la tarea `muerte-souls` la cambiará).
- Mago: golpe mientras vuela de un punto a otro (`volar_a`): el clip se superpone sin parar el desplazamiento.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Reparto de la petición | Dos tareas: esta y `muerte-souls` | Una sola: la muerte toca estado, jugador, interfaz, mundo y pruebas, y retrasaría el pulido | Álvaro |
| Textura de la tienda | Sombreador de lona con trama triplanar | Cambiar la malla: sin UV; hornear texturas: sin necesidad | Claude |
| Aviso de fijar | Sale al alzarse el esqueleto, se va al fijar; en secuencia con «Atacar» | A la vez que atacar: un solo hueco de aviso | Claude |
| Parry | Dura toda la pelea contra B | Dura un tiempo fijo: la ventana sigue siendo arbitraria | Álvaro |
| Plaza | F2, F3 y F4 se alzan a la vez en las salidas y avanzan a 0,8 m/s hasta un cerco de 3 m | Mantener F4 a los 5 s y flanqueo: errático | Álvaro / Claude |
| Mago | Reacción `recibir_dano` sin cortar vuelo ni ataques | Estado `HERIDO` con parada: rompería las rondas de vuelo | Claude |

## Impacto en lo existente

- `tutorial` (ficha): beats ⑧⑨ (fijar) y ⑭ (parry) y la plaza ⑥ cambian: actualizar la ficha.
- `enemigos` (ficha): táctica `ACORRALAR` y la plaza.
- Guiones `t2_emboscada` y `t2_muerte_plaza` asumen F2/F3 en los flancos y F4 a los 5 s: se rehacen. `tutorial_combate1` y
  `tutorial_parry` (o los guiones del tutorial que miren los avisos) deben cubrir las reglas nuevas. Mirar
  `juego/pruebas/cobertura.txt` para saber qué guiones tocan estos archivos.
- Ninguna contradicción con `muerte-souls`, salvo la regla de muerte de la plaza (arriba).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/decorado_tutorial.gd` | `tienda()`, `tienda_en_pie()`, `estandarte()` (paño): material de lona (`_mat_lona`) |
| `juego/arte/shaders/lona.gdshader` (nuevo) | Trama triplanar, relieve, manchas, `no_tapar` |
| `juego/scripts/nucleo/iconos_entrada.gd` | Marca `{fijar}` en las tres familias |
| `juego/datos/textos.csv` | `tut_fijar` |
| `juego/scripts/nucleo/estado_juego.gd` | `fijar_visto` y su reinicio |
| `juego/scripts/escenario/tutorial_combate.gd` | `_vigilar_combate()`: aviso de fijar en secuencia con atacar |
| `juego/scripts/escenario/secuencia_ruinas.gd` | `_vigilar_aviso_parry()`: sale al acabar la secuencia, se va al caer B |
| `juego/scripts/escenario/mapa_ruinas.gd` | `PLAZA_SALIDAS`; limpiar `PLAZA_F2/F3/F4` |
| `juego/scripts/escenario/tramo_ruinas_combates.gd` | `_crear_plaza()`, `_physics_process()`, quitar `_sacar_f4()` y `retardo_f4` |
| `juego/scripts/personajes/esqueleto.gd` | `Tactica.ACORRALAR`, `vel_acorralar`, `radio_cerco` |
| `juego/scripts/personajes/mago_negro.gd` | `recibir_golpe()`: reacción `recibir_dano` |
| `juego/pruebas/…` | Ver «Pruebas» |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/tutorial.md`, `enemigos.md`, `jefe_mago_negro.md`,
  `acabado_visual.md`, `interfaz_y_controles.md`; `ia/conocimiento/estructura/escenario_tramos.md`,
  `escenario_niveles.md`, `personajes.md`, `interfaz.md`, `arte.md` (sombreadores) y `pruebas.md`.
- **Actualizar o crear al terminar:** `tutorial.md` (avisos y plaza), `enemigos.md` (`ACORRALAR`, números nuevos),
  `jefe_mago_negro.md` (reacción al daño), `acabado_visual.md` (lona de las tiendas), `arte.md` (sombreador `lona`) y
  `pruebas.md` (guiones tocados); archivo nuevo `lona.gdshader` en su ficha (lo exige `prueba_conocimiento`).
- **Corregido durante el refinado:** nada (las fichas coincidían con el código).

## Arte y sonido

- Sombreador y textura (`tejido.png`, ya existe). Sin sonido nuevo. Validación visual: captura de las tiendas a la
  distancia del juego y de cerca, junto a un personaje con tela (referencia: el granjero y el herrero,
  `arte/previews/aldeano/godot/dos_en_godot.png`).
- Mago: el clip ya existe; solo se enseña un GIF de un golpe en vuelo.

## Plan de implementación

1. Tiendas: sombreador `lona.gdshader`, material compartido, captura de validación.
2. Marca `{fijar}`, `tut_fijar`, `EstadoJuego.fijar_visto`; aviso de fijar en secuencia con atacar.
3. Aviso del parry: nueva regla (sale al acabar la secuencia, se va al caer B); guion.
4. Plaza: datos `PLAZA_SALIDAS`, táctica `ACORRALAR`, nueva secuencia de aparición; rehacer `t2_emboscada` y
   `t2_muerte_plaza`; GIF de la plaza.
5. Mago negro: reacción `recibir_dano`; GIF.
6. Actualizar el conocimiento y pasar `pruebas.bat cambios`.

## Criterios de aceptación

- [x] **CA1** — Las tiendas y el paño del estandarte muestran trama de tela y variación de tono a la distancia del juego; no hay blanco puro; siguen
  volviéndose transparentes cuando tapan al caballero. · *Captura + Álvaro jugando*
- [x] **CA2** — Con el primer esqueleto de pie sale «Fija al enemigo con {fijar}» (R3 / Q según el mando) y se va en el
  fotograma en que `fijado != null`; después sale «Atacar» hasta el primer ataque. · *Guion `tutorial_combate1` ampliado*
- [x] **CA3** — El aviso del parry sale al devolver el control tras la cinemática y se mantiene aunque el caballero sea
  golpeado o ruede, hasta que B muere o hay un parry. · *Guion del tutorial de combate con B*
- [x] **CA4** — En la plaza, F2, F3 y F4 se alzan a la vez en las salidas oeste, este y sur, y quedan a ≥ `radio_cerco`
  del centro; avanzan a ~0,8 m/s; solo uno ataca a la vez. · *Guion `t2_emboscada` rehecho*
- [x] **CA5** — Matar a uno no recoloca al resto. · *Guion `t2_emboscada`*
- [x] **CA6** — Un golpe al mago negro en vuelo reproduce `recibir_dano` y vuelve a `flotar`; no corta un `lanzar`,
  `conjuro_grande`, aturdimiento, cambio de fase ni derrota. · *Guion de las fases de vuelo (`t3_…`) y GIF*
- [x] **CA7** — `pruebas.bat cambios` en verde, sin `ERROR` ni fugas. · *Informe `juego/pruebas/resultado.txt`*
- [ ] **CA8** — Álvaro valida jugando las tiendas, los dos avisos y la plaza. · *Álvaro jugando*

## Pruebas

- Unitaria de marcas de icono (si existe `prueba_iconos`) con `{fijar}`; guiones `tutorial_combate1` (fijar → atacar),
  el del combate con B (parry), `t2_emboscada` y `t2_muerte_plaza` (cerco), y el de vuelo del mago.
- Cada una se valida **rompiendo el código a propósito**: no retirar `tut_fijar` al fijar; retirar el aviso del parry
  al ser golpeado; sacar F4 a los 5 s; saltarse la reacción del mago. Todas deben fallar.

## Riesgos

- Una trama muy fina se pierde con la cámara isométrica a distancia (por eso «trama bastarda» y captura obligatoria).
- El cerco mal ajustado puede dejar al caballero sin salida real (3 m de radio mínimo): se ajusta jugando.
- `recibir_dano` en el mago: el clip mueve la pose y el movimiento de vuelo es por código; hay que comprobar que no
  se pisan.

## Preguntas abiertas

- (Ninguna. Resuelta: las telas del decorado, es decir las tiendas y el estandarte, llevan la trama.)

## Historial

- 2026-12-20 — creada (la muerte Souls se separa en `muerte-souls`).
- 2026-12-20 — aprobada por Álvaro; las telas del decorado (estandarte incluido) llevan la trama.
- 2026-12-20 — añadido por Álvaro: al revivir en un memorial sale «Siempre queda un rayo de esperanza» (`esperanza_rayo`, `checkpoint_es_memorial`).
- 2026-12-20 — implementada. Desviación: el mago solo encaja el golpe mientras flota y no reinicia el clip. CA8 pendiente de Álvaro.
