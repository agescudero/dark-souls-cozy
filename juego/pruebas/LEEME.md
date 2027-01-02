# Batería de pruebas

**Regla: ningún desarrollo se da por terminado sin lanzar `pruebas.bat cambios` y verla en verde** (o explicar cada fallo); la batería completa, **solo cuando Álvaro la pide**.

**Cómo elige `cambios`:** compara el árbol de trabajo con `main` (`git merge-base`), añade los archivos sin seguir y junta: los guiones de las filas de `cobertura.txt` que encajen (`ruta | guiones y @bloques`, `-` = ninguno), los de los bloques que le nombres y, si hay algo que jugar, el bloque `humo`. Nunca pasa la batería entera: los archivos compartidos (`nucleo/`, el caballero, los enemigos…) piden el humo, y la zona la ponen los demás archivos y los bloques del SPEC.

**Bloques** (líneas `@nombre = guiones` de `cobertura.txt`): `humo`, `mec.combate`, `mec.equipo`, `mec.partida`, `demo`, `t1`, `t2.santuario`, `t2.foso`, `t3`, `t4`, `t5.mapa`, `t5.muro`, `t5.terraplen`, `t5.zarzal`, `t5.vigia`, `t5.explanada`. `prueba_salud` obliga a que cada guion esté en uno (además del humo), salga en alguna fila y que cada archivo de `juego/` tenga fila.

## Cómo se lanza

Desde la raíz del repositorio (doble clic o consola):

```
pruebas.bat                    todo menos los manuales (≈ 7 min; solo si la pide Álvaro)
pruebas.bat extra              solo los 8 guiones manuales (fps, cronometrajes y atmósfera a ojo): t3_pelea, tutorial_rendimiento, tutorial_atmosfera, t2_atmosfera, t3_atmosfera, aldea_rendimiento, base_rendimiento, tutorial_base_rendimiento
pruebas.bat cambios            unitarias + humo + los guiones de lo que has tocado respecto a main
pruebas.bat cambios t5.muro    lo mismo y, además, los bloques que nombres
pruebas.bat t3 t4              solo esos bloques (las unitarias siempre van)
pruebas.bat cambios desde=X    lo mismo, comparando con la rama o el commit X en vez de con main
pruebas.bat rendimiento        con ventana: órdenes de dibujo y percentil 99 de cada punto (rendimiento/presupuesto.gd); la rápida (solo dibujo) va sola en la completa y en «cambios» si toca arte o niveles
pruebas.bat unitarias          solo las unitarias (30 s)
pruebas.bat equipo foso        solo esos guiones (las unitarias siempre van)
pruebas.bat errata             un nombre que no es guion, bloque ni opción: falla sin lanzar nada
pruebas.bat secuencial         guiones de uno en uno en vez de 8 a la vez
pruebas.bat real               en tiempo real, sin reloj simulado (para diagnosticar)
pruebas.bat paralelo=4         otro número de guiones a la vez
```

Sale con código 0 si todo va bien y 1 si algo falla. El informe completo queda en `juego/pruebas/resultado.txt`.

**Reloj simulado.** Los guiones van con `--fixed-fps 60`: un fotograma es 1/60 s y el motor corre todo lo que puede (la
completa pasó de 19 min a ≈ 7). Por eso nada mide el tiempo con `Time.get_ticks_*`: se usa `Recursos.ahora_ms()`.
Lo que va de verdad en tiempo real (el hilo de audio) se espera por el reloj del PC, como en `Sonidos.salir()`.

**Cola.** Con más de 4 guiones, solo corre una batería a la vez en el PC, sea del worktree que sea; las demás esperan
(«en cola…») y esa espera no cuenta en el total. Lánzala en segundo plano. Las ramas sin este cambio no hacen cola.

## Qué hay (en términos de Java)

| Nivel | Dónde | Equivale a | Qué prueba |
|---|---|---|---|
| Unitarias | `pruebas/unitarias/prueba_*.gd` | tests de JUnit | lógica pura (catálogo y reglas de equipo, velocidad, vida y maná, radios), mallas del escenario cerradas y con las caras hacia fuera, árboles del decorado en rincones, todos los modelos importados con el acabado (grano, poro y relieve), madera en la piel, las sombras de la cara y los huesos justo donde dice `Maderas` y trama de tejido en las telas, sin costuras (`prueba_acabado_personajes`), que todos los scripts compilan **con tipos obligatorios**, que todas las escenas se instancian y no llevan código de pruebas, que cada acción tiene tecla y botón de mando, que cada sonido tiene algo que sonar, iconos de botón en los textos (`prueba_iconos`), claves y textos del tutorial sin texto escrito a mano (`prueba_textos`), apoyos de la marcha cruzados y suelo de cada zona de la demo (`prueba_pasos`) |
| De juego | `pruebas/guiones/<nombre>.gd` (base común: `pruebas/piloto/piloto.gd`) | tests de integración / end-to-end (como Selenium) | arranca la demo de verdad, sin ventana, y la juega un piloto automático: mueve, salta, pelea, abre menús, pulsa botones simulados. Cada guion anota `✓` o `✗` con el valor medido |

Además, en cada guion cuenta como fallo, aunque sus comprobaciones pasen:

- **cualquier `SCRIPT ERROR` o `ERROR:` de Godot**: así se cazan errores como el de reiniciar desde el menú de pausa;
- **cualquier aviso de fuga de memoria al cerrar** (`leaked`).

Si un guion acaba con una fuga o con un cierre brusco (código distinto de 0 y 1), el informe muestra también sus
últimas líneas de salida, marcadas con `│`, para poder diagnosticarlo. Esas líneas no cuentan como fallos.

**Cierre al arrancar** (mismo código, antes de que el guion empiece; ≈ 1 de cada 160 arranques). Era el juego: el relieve
de los tramos se calculaba con GDScript repartido en hilos. Arreglado en `bateria-estable` (960 arranques sin cierres);
`prueba_salud` impide volver a lanzar hilos.

**Antes de la batería,** `preparar.gd` reimporta el proyecto si algún `class_name` está sin registrar (tras fusionar, o en
un worktree nuevo); sin eso fallaba en bloque con «Could not find type».

**Cierre brusco del motor al salir.** De vez en cuando, un guion que ya ha terminado bien se cierra con el código
−1073741819 (acceso a memoria inválido, en Windows). Pasa en el apagado del motor, sin traza. Investigado el 2026-12-10
(tarea `guardar-armas`, con un guion mínimo y tiradas de 40 a 80):
- es un fallo del **renderizado ficticio** de Godot 4.7.2 (el de `--headless`): con ventana, 0 de 40; con ventana y
  `--rendering-driver dummy`, 3 de 40; con ventana y audio ficticio, 0 de 40. **Al jugar no ocurre**;
- lo favorece pasar la escena como argumento (≈ 1 de cada 10): por eso la batería ya no la pasa y entra por el menú,
  como el juego (0 de 60);
- y, sobre todo, **instanciar una segunda copia de la escena** en un guion y tirarla: `zonas` lo hacía para leer dónde
  empieza el caballero y caía 3 de cada 10 veces; ahora lo lee del `SceneState` (`_posicion_en_escena`) y 0 de 40.
  No instancies escenas enteras en un guion solo para leer un dato.

La batería sigue repitiendo una vez el guion que cae así y lo avisa con una línea `⚠`. Si vuelve a pasar, cuenta como
fallo. Cualquier otro cierre anómalo falla a la primera.

**«ERROR: Parameter "material" is null»** (`material_get_instance_shader_parameters`, renderizado ficticio). Es otro
fallo, con traza y no un cierre: salía cuando la escena se descargaba (al recargar o en `Sonidos.salir`) con un
`material_overlay` temporal puesto, sobre todo el destello del caballero al recibir un golpe. Hacía fallar `memoria` en
1 de cada 5 tiradas. Arreglado el 2026-12-10 (tarea `fallo-memoria-materiales`): el material se quita al salir la
malla del árbol (`Efectos._superponer`). Lo reproduce el guion `recarga_efectos` (sin el arreglo, 8 de 8 tiradas).

Primera investigación, anterior (lanzando cada guion cientos de veces, 4 a la vez); coincide: lo dispara tener una
segunda copia de la escena, al recargarla o al instanciarla:
- Solo pasa en los guiones que **recargan la escena** (`memoria`, `reinicio`): 2–4 de cada 100. Uno que no recarga
  (`acoso`) no falló ninguna de 100 veces.
- **No depende de las texturas:** con las antiguas, `reinicio` falló 4 de 200; con las nuevas, 5 de 200. Además los
  guiones van con `--headless`, sin tarjeta gráfica.
- Tampoco del `static var` del guion: cambiado por un metadato del motor, sigue fallando igual.
- Muere **después de `quit()`**, al liberar lo que queda vivo (autoloads), antes de que el motor apague sus servidores.
  Con `--verbose`, `Sonidos.salir()` escribe cada paso del cierre («salir: …»); en los que mueren, la última línea
  es «salir: quit». Vaciar la caché de `Recursos` antes de salir no lo evita. Sin símbolos de depuración del motor
  no se puede afinar más: es un fallo del apagado de Godot tras recargar una escena, no del juego.

El piloto no está en las escenas del juego. Lo añade el autoload `Arranque` cuando se lanza con `-- --piloto --guion=<nombre>`.

**Qué escena juega cada guion:** los que empiezan por `tutorial_` juegan el nivel tutorial (`tutorial.tscn`); los
demás, la demo (`demo.tscn`), para la que se escribieron. La batería no le pasa la escena a Godot: arranca en el menú
y `Arranque` cambia a la que toca (`Arranque.escena_inicial()`) nada más arrancar, igual que lanzado a mano.
El tutorial empieza con el despertar (tendido, sin armas, a oscuras): los guiones que no prueban el principio llaman
antes a `NivelTutorial.inicio.omitir()` (de pie, armado, sin fundido). Un guion que no compila falla al momento (no se
queda colgado hasta el límite de 240 s).

Fotos del tutorial (con ventana; la carpeta, con ruta absoluta):
`herramientas\godot\Godot_v4.7.2-stable_win64_console.exe --path juego --resolution 1280x720 res://escenas/tutorial.tscn -- --piloto --guion=tutorial_recorrido --capturas=C:\...\arte\previews\tutorial`

La escena empieza en la zona de inicio, pero el piloto coloca al caballero donde diga el método `inicio()` del guion.
Por defecto es (0, 0, 3), la entrada de las ruinas, donde estaban escritos los guiones antiguos. Un guion lo cambia
sobrescribiendo `inicio()`; a mitad de guion se teletransporta con `_colocar(p)`.

El piloto quita las teclas y botones reales de todas las acciones, para que nada pulsado en el PC estropee la
prueba. Para probar el mapeo de verdad, por ejemplo mandando eventos de mando con `Input.parse_input_event`, se le
devuelven a una acción con `_restaurar_eventos(accion)`. Después hay que esperar un instante: Godot rehace su caché
de acciones.

| Guion | Comprueba |
|---|---|
| `combate` | fijar y cambiar de fijado (cruceta y stick derecho: un golpe de stick, un cambio), parry (quita 2), defensa perfecta (aturde), remate |
| `arquero` | la flecha hiere sin escudo, el escudo la para, se puede fijar al arquero |
| `contraparry` | parry del esqueleto con escudo al atacar (tarea `mejora-esqueletos`), en las ruinas: machacar atacar de frente acaba en su parry mientras prepara el tajo, el espadazo no le quita vida, el caballero queda aturdido con estrellas y su tajo le quita 1 (las estrellas se van al herirle); brilla el canto del escudo sin sonar `aviso_parry` (el «tin» se quitó: tarea `parry-esqueleto`) y suenan `parry_esqueleto` y `aturdido`; aturdido dura 1,0 s, solo retrocede 0,3 m, atacar, rodar, saltar, defender y moverse no hacen nada y al acabar no sale nada del búfer; en su preparación, por la espalda le hiere y de frente es parry; en su recuperación le entra de frente; la estocada en carrera le rompe la guardia sin aturdir al caballero; el ataque en caída le quita 2; sin escudo no hay parry; la pausa congela el aturdimiento; muere aturdido y reaparece libre sin estrellas. Con `--capturas`, el brillo del escudo, el aturdido y el castigo (`arte/previews/contraparry/`) |
| `carrera` | correr (tarea `correr`), en el pasillo de la sala del trono: pulsación corta = voltereta al soltar; mantener sin moverse no hace nada; corre a 3,72 m/s con coraza y escudo y 5,32 con túnica, también con el stick a 0,4 (o Ctrl), y se ve `esprintar`; la guardia lo corta y al soltarla vuelve; el salto en carrera mide y despega igual que trotando; con fijado corre mirando adonde va; la estocada en carrera sale tras ≥ 0,3 s con espada (antes, el golpe 1; con bastón, la bola), quita 1 y empuja 1,5 m al de delante y nada al de detrás; contra la guardia alzada no daña, aturde 1 s con estrellas y empuja 1,5 m sin rebote; no encadena ni se cancela antes del fotograma 16 |
| `curar` | curarse (tarea `curar-tutorial-esperanza-menus`), en el pasillo de la sala del trono: Y empieza el gesto `curar`; durante él no ataca ni rueda y anda al 30 %; en el fotograma 8 la vida se llena y gasta 1 esperanza, con luz blanca; un golpe antes del 8 lo corta sin curar ni gastar, uno después no deshace la cura; con la vida llena o sin esperanza no hace nada (sin esperanza, el contador parpadea con el 0 y se vuelve a ocultar); F cura igual; con la pausa abierta, Y no cura |
| `esperanza_enemigos` | sorteo de esperanza al morir (tarea `esperanza-enemigos`), en la demo y con el piloto apagando el sorteo por defecto: los 13 enemigos lo traen encendido con la probabilidad de su tipo; con el seguro a punto, un golpe mortal suelta una llamita a los ≥ 0,8 s junto al cuerpo que se recoge (+1); revivido y muerto otra vez, sortea de nuevo; `morir_ya()` y el sorteo apagado no sueltan ni cuentan; dos muertes seguidas con el contador en 3 y el dado perdido: la primera deja 4 y la segunda cobra el seguro; empujado vivo o muerto que resbala al foso, la llamita sale sobre suelo a ≥ 0,3 m del borde y se recoge; arquero y mago dejan la suya sobre su pilar (desde el pie el imán no llega); un jefe suelta una sola llamita grande que suma 3; la primera llamita saca su mensaje también en la demo y la segunda no; morir el caballero no toca el contador. Con `--capturas`, las llamitas (`arte/previews/esperanza_enemigos/`) |
| `funda` | guardar las armas a la espalda (tarea `guardar-armas`), en la aldea: al entrar andando se guardan solas (con el clip de brazos, sin dejar de andar, y la marcha pasa a la de brazos sueltos en ≈ 0,2 s); guardadas, solo se ven las copias de la espalda; atacar junto a un aldeano solo las saca, sin dañarle; cruceta abajo y ↓ (eventos reales) guardan y sacan; defender saca y alza la guardia si sigue pulsado; con la guardia alzada no se guardan; fijar fija y saca; en el aire ni se guardan ni se sacan; la voltereta corta la transición; un golpe no las saca; lo que se pone con ellas guardadas va a la espalda; la túnica las quita (fuera) y el bastón guardado va más atrás y al sacarlo no lanza ni gasta maná; al salir no se sacan solas; aparecer en la sala del trono las guarda al instante; reaparecer fuera las deja en la mano y en la aldea las guarda; sin nada equipado abajo no hace nada; suenan `guardar_armas` y `sacar_armas` |
| `ajustes` | menú de pausa con teclado (atacar y saltar eligen sin actuar), el foco salta al morir el fijado, machacar atacar no abre siempre el parry, parry fallido (tarea `revisa-parry`: un «tac» y una señal por fallo, desactivado 0,75 s, pulsar en ese tiempo reinicia la cuenta, después vuelve), al caer se suelta el foco |
| `atuendo_rapido` | cambio rápido de atuendo (demo): cruceta ←→ alterna caballero y hechicero en 0,35 s, vida con la regla única (conserva el daño, mínimo 1, sin curarse alternando), maná conservado, se ignora en el aire / atacando / rodando / aturdido / sin control, la cruceta ya no cambia de fijado, la rueda cambia de objetivo con enemigo fijado y hace zoom sin él |
| `equipo` | menú (I abre, círculo cierra; Start lo abre y cierra, Y ya no), reglas de compatibilidad y de vida, bola de fuego (daño 2, bloqueada 1, radio 1,5 m, fijado, maná y recarga), rompe escenario sin herir, guardia solo con escudo, velocidad por equipo; cada vestimenta enseña su capa y la cara del mago es negra sin luz (mago-v2) |
| `foso` | el foso se puede saltar con cada combinación de equipo |
| `reinicio` | Back / Select abre y cierra la pausa y no reinicia; «Reiniciar» del menú de pausa y la tecla R recargan la escena sin errores |
| `memoria` | tras una ráfaga de efectos, bolas y objetos rotos, el número de nodos vuelve al de partida, sin huérfanos, y la caché de `Recursos` no crece; con el juego en pausa, un esqueleto muerto no avanza hacia su rearme; recargar con esperas pendientes no da errores |
| `recarga_efectos` | recargar (3 veces) y cerrar la escena en mitad del brillo del canto, un destello y las estrellas del caballero no da `ERROR` (antes, «material is null»); un destello que acaba quita su material y no deja conexiones colgadas. `--caso=brillo / destello / estrellas` enciende solo ese efecto |
| `zonas` | la escena empieza en la zona de inicio y sin enemigos; los pasillos llevan de zona en zona; ni los esqueletos de las ruinas ni los de la arena entran en un pasillo; los magos solo disparan dentro de la arena |
| `arena` | el esqueleto sin escudo no alza guardia y un golpe de frente le entra; el mago tiene 2 de vida; su bola de fuego, parada con el escudo, no hace daño y, si impacta, quita 2; cae con dos golpes |
| `bloqueo_fuego` | devolver bolas de fuego (tarea `bloqueo-fuego`), en la arena, con bolas lanzadas por el guion: con la guardia alzada de antes se bloquea y estalla sin daño, con un solo golpe; con la ventana de parry sale devuelta y alcanza al mago, sin contraataque ni «tac»; con el mago fijado va a por él aunque haya otro más cerca en el cono, y sin fijado al cercano; con la defensa perfecta la devuelta mata al mago y el caballero ni pierde vida ni retrocede; sin nadie delante rebota a 45° ± 2° del frente hacia el lado del reflejo, a 9 m/s, y rompe una vasija en esa línea; por la espalda y sin escudo hiere (2). Con `--capturas`, la bola devuelta en vuelo y el rebote (`arte/previews/bloqueo_fuego/`) |
| `poblado_rume` | poblado Rume (tarea `poblado-rume`): del inicio se va andando por el túnel a la plaza, se le da la vuelta y se vuelve sin engancharse; al entrar se guardan las armas; la luz baja según por dónde va por el túnel, se para con él y en pausa, y fuera queda exactamente igual, también la de la escena guardada; se sube al mirador por la rampa sin saltar; saltando contra cada borde, desde el suelo, la pasarela y el túnel, no se sale; el anciano Rume pasea sin salir del poblado y hace sus tres gestos en el sitio, y la mujer y el artesano respiran en bucle y se paran en pausa; la savia corre por la madera viva y no por las tablas, y flotan unos pocos copos. Con ventana mide además ≥ 60 fps en la plaza |
| `caida` | ataque en caída: sale saltando desde el pilar y quita 2, imbloqueable (atraviesa una guardia de frente), la onda de radio 1 alcanza al pegado y no al que está más lejos; no vale cayendo por un borde, ni por debajo de 0,95 m, ni desde el llano, ni con el bastón |
| `sigilo` | sigilo (tarea `sigilo`), en la cripta: al empezar todos los esqueletos de la demo están desprevenidos con los ojos al 25 %; trotando en los pasillos nadie se alerta; el vigía mira 4,0 s al rincón, avisa 0,6 s (un crujido solo ahí) y mira 2,5 s a la entrada (±5°); andando hasta la espalda del quieto nadie se entera; el golpe furtivo quita 2, lo alerta, suena y sale el «!»; el vigía se alerta por su grupo entre 0,25 y 0,5 s después y nadie de otra zona; alertado, por la espalda quita 1; fuera de la cripta vuelven a su puesto, a su orientación, a los ojos al 25 % y a los vistazos; la columna tapa la vista y al salir le ve; a 61° no le ve y a 59° sí, y de frente a 4 m; ruido de andar, guardia y aire 0, trotar, rodar y aterrizar 8, correr 12; trotando por detrás le oye a 4,25 m y no a 5, y corriendo desde más lejos; caída furtiva 4 (y alerta al grupo), rearmado vuelve desprevenido, la explosión de la bola alerta por ruido y la bola furtiva hace 4. Con `--capturas`, la cripta con los tres zooms (`arte/previews/sigilo/`). Los guiones que colocan enemigos a mano y no prueban la detección llaman a `_quitar_sigilo()` |
| `muestra_drazgo` | escena de muestra del kit drazgo (tarea `kit-drazgo`): el caballero cruza el arco, sube la rampa hasta la puerta, la losa le cierra el paso y no atraviesa la columna; y, en el rincón de la cámara (tarea `kit-drazgo-camara`), llega andando, no atraviesa el muro monumental ni la pila y pisa el círculo; y, en el rincón del sello (tarea `kit-drazgo-sello`), llega andando, no atraviesa el pedestal ni la puerta grande ni la balaustrada entera y pasa por el hueco de la rota. Con `--capturas`, fotos desde la cámara de juego, también detrás de la columna y del arco, y el relieve, la puerta, los pedestales y la balaustrada del sello (`arte/previews/drazgo/muestra/`) |
| `t3_atmosfera` (manual, `extra`) | cámara de la llama de noche (`t3-atmosfera`): los muros de 5 m no llevan caja y los viste el kit (13 piezas) con los cinco grabados colgados de su `Hueco`; hay `Raices`, `Hiedra`, `Losas` y `Derrumbe` sin colisión; a lo sumo dos luces con sombra (la luna y un brasero); `LuzBrasero1…4` y `LuzAntorcha`; la pila (llama, luz, resplandor de la escalinata y motas) se apaga con su llama y vuelve; emisores con nombre (cántico mudo); tras ④ la pila queda a oscuras y en ⑨ la llama la vuelve a encender con su luz y sus motas; en la derrota el ambiente se calla, los braseros bajan al 35 % y no hay violeta, y al apagarse el sello de salida se enciende su haz. Con `--capturas`, una foto por beat y fase (`arte/previews/tutorial_03/`) |
| `t3_limites` | cámara de la llama (`t3-greybox`): no se sale por 20 bordes corriendo, saltando ni rodando; ni troncos, ni límites invisibles ni árboles en lo que se pisa; desde cada punto pisable de la cámara y el pasillo, ningún muro, tronco ni árbol tapa al caballero mirando desde la cámara; con el encuadre de combate (14,3 m, 40°, foco 40/40/20) se ven las cuatro esquinas y el 10 % de abajo queda libre. Con `--capturas`, las cuatro esquinas |
| `t5_vado` | el vado (tarea `t5-vado`): nadie dispara antes de la línea; una bola cada 2,6 s alternando (igual con un mago); cámara de lejos y desplazada, con los dos magos en pantalla desde la orilla sur; rescate del agua sin daño y sin que le hieran, con 1,5 s de respiro; bola devuelta desde una piedra; cruce saltando hasta el zarzal; el fuego de un mago quema al del escudo; el del escudo no cruza y, al agua, se desmorona con la llamita en la orilla; al morir vuelven los tres |
| `t4_recorrido` | tramo 4 (`t4-greybox`): de la salida de la cámara de la llama a la bajada andando por el pasillo, la escalinata, la sala del sello y el mirador, sin atascos ni caídas ni checkpoint nuevo; la puerta grande cerrada no se cruza y, con `abrir_ya()`, sí; los seis `Marker3D` a ras de suelo; en la línea x = 19, «Continuará…» (y no en el tramo 3) y la demo con la esperanza y el oro. Con `--capturas`, una foto por beat (`arte/previews/tutorial_04/greybox/`). `t4-panoramica`: la panorámica de Lordania entera (trigger, plano, fotos A/B/C en `arte/previews/tutorial_04/panoramica/`, restauración, «Contemplar», la vista libre); `mejoras-mirador`: en cada encuadre se ve la cabeza del caballero y mira adonde la cámara y el «Continuará…» que exige haberla visto |
| `t4_limites` | tramo 4 (`t4-greybox`): F9 apaga los sellos de la cámara y abre la puerta; no se sale por 23 bordes corriendo, saltando ni rodando; ni troncos, ni límites invisibles ni árboles en lo que se pisa; el límite del mirador sube ≥ 3 m; desde cada punto pisable ningún muro, tronco ni árbol tapa al caballero, salvo el marco de la puerta al salir al mirador (piedra del kit, que se desvanece). Con `--capturas`, el relieve al subir los peldaños y el marco al salir |
| `t5_ejercito_espada` | el ejército de la explanada (`t5-ejercito`) a espada: espera en bloque, aviso y marcha a 1,6 m/s, rotura a 6 m, el cerco, anillos y hasta dos tajos a la vez, huida y vuelta a formar, morir y vencerlos. Con `--capturas`, los fotogramas de la marcha |
| `t5_ejercito_fuego` | con la túnica, dos bolas fijando al bloque en marcha: rompen filas y caen al menos tres |
| `t5_ejercito_memorial` | el caído ocre: el memorial solo con los dieciséis caídos; con uno en pie vuelven todos; vencidos no vuelven (sin formarlo y formado). Con `--capturas`, el caído, sus huesos y el túmulo |
| `t5_troncos` | el campo de los troncos (`troncos-rodantes`): el tronco sigue su calle, cae y se rompe; quita 1 andando y con escudo, 0 saltando o rodando; 2 y guardia rota 2 s a un esqueleto; turnos de 2,5 s buscando la calle; cruzar sin reaccionar con coraza y con túnica; flechas cada 2,5 s y rocas. Con `--capturas`, `salto_*` |
| `t5_terraplen` | subir por las tres rocas con coraza y túnica, los leñeros sacan la espada, la cuña (3 golpes), el atropello y su encuadre, el fuego y el reinicio. Con `--capturas`, `atropello_*` |
| `t4_sala_sello` | sala del sello (`t4-sala-sello`): puerta grande, dos cristales fijables con hilos y sello partido; la pista de 60 s; sin fijar la bola revienta contra el plinto; romper cada cristal (en los dos órdenes) y la apertura con dos atascos y la cámara a medias; recargas con uno y con los dos cristales rotos |
| `vista_arcana` | vista arcana (`vista-arcana`): zumbido desde el fotograma 84, puente y pretil con y sin túnica, tapón, cinemática de la primera vez (sin control, cámara y mensaje), losa de la boca sobre el suelo, negación del cambio de atuendo (cruceta y menú) sobre el puente, vasijas, oro y llamita, cambios forzados, recarga y árboles; (`sala-magica`) que pilares y pretiles no son cajas y los suelos llevan el material de suelo |
| `t5_isla` | isla arcana del tramo 5 (`t5-isla-arcana`): zumbido, sin y con túnica, boca, bordes, vasijas, altar y árboles; desde el terraplén, la primera túnica no mueve la cámara del mago y reaparecer suelta el encuadre; `--capturas` |
| `t3_ritual` | ritual de la cámara de la llama (tarea `t3-ritual-fase1`): antes del umbral los nueve y el mago, quietos en el corro y de espaldas, sello de salida ardiendo; cruzar z = 25 lanza la cinemática de 6,6 s (pila apagada, giro, mago elevado, barra, sello de entrada) sin control ni menú; al acabar, fase 1, control, entrada cerrada y cada uno en su puesto. Con `--capturas`, un fotograma cada 0,2 s |
| `t3_fase1` | fase 1 del mago negro: bola cada 8 s, nunca dos tajos ni dos proyectiles en vuelo, tiros por turnos, escoltas y acosadores, herir al mago (aturdido, retirada a B3 con escoltas) y tope a 30 (nueve desmoronados, mago invulnerable al centro, sin golpes) |
| `t3_resurreccion` | anillo, huesos (6 s), hilo (8,5 s) y alzado a los 10 s; herir al mago antes del hilo reinicia la cuenta y con el hilo lo corta (se hunde); aviso «ve a por él» tras 3 resurrecciones y se quita al herirle; los nueve sortean esperanza. Con `--capturas`, la resurrección cortada |
| `t3_muerte_jefe` | morir en fase 1 y con el tope a 30: reaparece fuera y la sala vuelve entera al corro (jefe lleno y de espaldas, sin barra ni proyectiles, entrada abierta); al volver, entrada corta sin cinemática |
| `t3_derrota` | la derrota del mago (`t3-derrota-sombrero`): último golpe en cámara lenta 0,3× × 0,6 s, cámara al mago con zoom cercano y de vuelta al caballero en zoom normal en el fotograma 84; los nueve desmoronados sin esperanza; rayos en 6, 14, 22 y 32, explosión en 54, golpe del sombrero en 66 y cambio en 84; dos llamitas al caballero (+2) y la tercera a la pila, que se enciende; braseros naranja, barra fuera, sellos ardiendo y sombrero usable |
| `t3_sombrero` | el sombrero y la salida: aviso y brillo solo desde el 84; con los sellos ardiendo «Continuará…» no salta ni plantado en su línea; bloqueo suave en z = 10,9 (aviso, paso atrás, sin repetir antes de 3 s); andar, arrodillarse, hurgar, incorporarse y panel `t3_tunica`; túnica y bastón obtenidos al cerrar, coraza, espada y escudo puestos y el menú los ofrece; los dos sellos se apagan en ≈ 1,2 s; solo entonces sale «Continuará…» |
| `t3_recarga` | recargar con el jefe vencido (tres pasadas): morir tras vencer no reinicia la sala y deja la entrada abierta; vencido sin inspeccionar (sin jefe ni esqueletos, sombrero en (20, 19,7) con aviso y brillo, salida ardiendo, entrada abierta, bloqueo en pie); vencido e inspeccionado (sellos apagados, túnica y bastón otra vez, `Reiniciar` a cero) |
| `t2_atmosfera` (manual, `extra`) | Santuario de noche: kit drazgo y Elandas puestas, haces y luces (sombras), niebla por altura, luz de conjuro, fogonazo, emisores y silencio; con `--capturas` (y ventana), una foto por beat y la luminancia del foso |
| `t2_emboscada` | santuario (`t2-emboscada`): ⑥ el trigger de z = 27 (una vez), F1 por su recorrido, F2, F3 y F4 a los 0,6 s en sus tres salidas y cerrando el cerco a ≈ 0,8 m/s, zoom ×1,15, un solo atacante, ≥ 0,9 s entre miembros, tajos por el lado, vuelven a su puesto sin recuperar vida, solo F1 suelta llamita y el encuadre vuelve. Con `--capturas`, fotos (`arte/previews/t2_emboscada/`) |
| `t2_muerte_plaza` | santuario (`t2-emboscada`): morir con F1 en su recorrido y F4 sin salir (CP3, vivos a su puesto de pie, trigger una vez, encuadre normal); el contador de F4 solo corre en la plaza; morir con F4 fuera: muertos siguen muertos, vivos de pie con la vida llena; esperanza y oro se conservan |
| `t2_salvas` | santuario (`t2-arqueros`): ⑪ primera salva sin adelanto en tiempo normal, aviso de rodar, una voltereta la esquiva; ⑫ salvas cada 3 s (un rombo como mucho), zoom lejos obligado, G1 baja pegado al suelo al cruzar z = 34; muerte (CP4, G1 a su puesto, el aviso vuelve si no rodó) |
| `t2_galeria` | santuario (`t2-arqueros`): ⑬ reagrupación de A1–A3 en línea, turnos de 2 s en total y salvas a menos de 9 m, G1 sin correa tras el muro, G3 se alza detrás del caballero, muerte (todo a su sitio), el arquero tapado espera, `grupo_derrotado`, D3 |
| `t2_foso_cinematica` | santuario (`t2-sala-foso`): ⑯⑰ la escena de K, una sola vez; con `--capturas`, una foto de cada momento |
| `t2_foso_devolver` | santuario (`t2-sala-foso`): ⑱–⑳ turnos, devolver las tres bolas, avisos, columna, llamita, puerta, memorial de K y salir al pasillo del tramo 3 sin carga |
| `t2_foso_muerte` | santuario (`t2-sala-foso`): morir a mitad de la sala: CP5, sin cinemática, los magos caídos siguen caídos |
| `t2_foso_caida` | santuario (`t2-sala-foso`): caer al foso quita un rombo; con el último, muerte y CP5 |
| `t2_limites` | santuario (`t2-greybox`): no se sale por 27 bordes corriendo, saltando ni rodando; el foso devuelve a la plataforma; flechas desde la galería alcanzan la escalinata; sin troncos ni límites en lo pisable; en la sala del foso la cámara se ve de lejos sin poder acercar |
| `tutorial_inicio` | tutorial (fase 2): empieza tendido y sin armas, se levanta con un movimiento o solo a los 4 s y sale «{mover} Moverse», que se va al andar 2 m; desarmado no ataca ni se cubre; la salida ③ le hace retroceder; Start abre el menú (solo lo obtenido) y delante de las armas Y las recoge (visibles y obtenidas) sin curar aunque falte vida; el juego de ② está entero (sin fragmentos) y brilla; ya no hay pergamino (tarea `mejora-tutorial`). Con `--capturas`, fotos de cada momento (`arte/previews/tutorial/f2/`) |
| `tutorial_combate1` | tutorial (fase 3): corriendo por el sendero, el presagio cruza la arboleda muerta y se ve ≥ 2 s en el tercio superior (encuadre de 16:9), sin fijarse ni chocar, y desaparece; el umbral ⑧ alza al esqueleto en 1,5 s sin que ataque mientras sube y abre el encuadre un 15 %; su tajo suena (`aviso_ataque`), se prepara como en la demo (≈ 0,4 s) y le brillan los ojos ×6; en cuanto está de pie (no antes) sale «{atacar} Atacar», que se va al primer ataque y no vuelve; fuera de la correa vuelve a su sitio con la vida llena; muerto, suelta una llamita que no vuela hasta pasados 0,8 s, a 2,9 m no se mueve y a 2,2 m se recoge sola; contador «1» simétrico a la vida, mensaje una sola vez; no se rearma; la del desvío suma 1 (total 2). Con `--capturas`, fotos (`arte/previews/tutorial/f3/`) |
| `tutorial_ruinas` | tutorial (fase 4): una parada de impacto durante la cámara lenta no devuelve el tiempo a 1 (CA15); los choques se oyen desde el puente y no desde el claro, y A golpea el escudo del aliado al ritmo del sonido; cruzar la entrada de las ruinas quita el control, el caballero anda solo, barras de cine y cámara a la pelea; el aliado pelea en medio de A y B, en línea de través en la pantalla; su parry de ataque (un tajo, 0,3× durante 0,5 s reales) manda a A hacia atrás (> 0,6 m) y antes de 1 s B lo mata por la espalda; A se desmorona entre 0,2 y 0,4 s tras el parry, antes de que caiga el aliado (tarea `mas-mejoras-tutorial`), el aliado cae y se queda, se apagan los choques, vuelven la cámara y el control y B pasa a la IA; en todo el combate con B, ni cámara lenta, ni desaturado, ni avisos; el piloto gana a B bloqueando y contraatacando y recoge su llamita; volver a cruzar no repite la escena; por el arco roto y el derrumbe, al final del camino nuevo sale «Continuará…» y carga la demo con la esperanza (el guion sigue en la demo). Con `--capturas`, fotos (`arte/previews/tutorial/f4/`) |
| `tutorial_muerte` | tutorial (fase 5, CA20): pasar por CP1 lo guarda; el esqueleto vive en la zona del claro; morir en el claro reaparece en CP1 mirando al claro con la vida llena, y el esqueleto que seguía en pie vuelve a su puesto con la vida llena; la esperanza se conserva; muerto el esqueleto, morir otra vez en el claro: sigue muerto y su llamita sin recoger sigue donde cayó; CP2 se guarda; morir en plena lección (0,1×) devuelve el tiempo a 1 antes del fundido; reaparece en CP2 sin cinemática; B espera en su puesto con la vida llena y no se mueve con el caballero a más de 6 m; la lección se rearma; a menos de 6 m, B va a por él |
| `tutorial_carga` | la pantalla de carga: menú → tutorial, «Avanzar», demo y «Reiniciar» con la transición de verdad |
| `tutorial_atmosfera` (manual, `extra`) | tutorial (fase 6, lo medible de CA22): niebla volumétrica, ACES y resplandor; luna con sombras desde el noroeste y un foco pálido que sigue al caballero; la hoguera con llamas (partículas aditivas) y luz rojiza con sombras de ≥ 9 m; rastro de luciérnagas hacia la salida del campamento; 6 haces con su radio (dos sobre caballeros sentados) que se ven en la niebla; 5 luces cálidas que parpadean (el brasero, la más fuerte); ninguna luz blanca salvo las llamitas; luciérnagas, brasas y humo; niebla en cada tramo del arroyo; ambientes en bucle sonando; pasos de tierra y de madera en el puente; al morir B el ambiente calla 2,5 s y vuelve |
| `tutorial_rendimiento` (manual, `extra`) | tutorial (`t2-greybox`, `t2-atmosfera`, `t3-atmosfera`, `t4-atmosfera`: el tramo 4 con `--solo_t4`): con ventana a 1920×1080, fps medios ≥ 60 en 6 sitios del mundo, 8 más del santuario, el combate de los magos conjurando y la cámara de la llama (5 sitios y la pelea del mago negro en las 4 fases, con los diez en pie en la 1 y la 4); imprime el arranque; en la batería, sin ventana, solo recorre los sitios |
| `aldea_rendimiento` (manual, `extra`) | tarea `kit-poblado`: la aldea de la demo en tres sitios × tres zooms a 1080p sin vsync (ms, draw calls, triángulos, memoria de vídeo); con los vecinos quietos, lo que añade el kit (≤ 1 ms, 30 draw calls, 40.000 triángulos) |
| `base_rendimiento`, `tutorial_base_rendimiento` (manuales, `extra`) | medición base (`rendimiento-base`): cinco puntos con ms, p99, CPU de render, GPU, proceso, física, draws y triángulos; sin ventana solo comprueban que cada punto se monta. La tanda completa, `rendimiento.bat` con Godot cerrado |
| `tutorial_decorado` | tutorial (fase 6b; `pulido-tutorial`: 7 tiendas y estandarte con sombreador `lona`, fotos de telas con `--capturas`): ninguna caja de greybox a la vista y cada objeto con su malla; 8 cuerpos tendidos y 4 sentados (④ y los tres de `mas-mejoras-tutorial`), 9 con armas rotas al lado y el de ② sin ellas, ninguno con espada, escudo ni bastón a la vista, ninguno brilla y todos con los materiales oscurecidos; todo el decorado con un sombreador con `no_tapar`; solo brillan las brasas, en naranja; ninguna copa entre la cámara y los sentados o el estandarte, ni a < 4 m del carro ni a < 9 m de su lado de la cámara; el árbol hueco con su boca. Tarea `mejora-tutorial`: ninguna madera lisa (asientos y hoguera, troncos cortados; los de la hoguera, quemados); 7 tiendas, 2 en pie; 9 grupos de fragmentos del `.glb` de armas rotas (2–3 de espada, 1–2 de escudo), apagados; piedrecitas, hojas y matas esparcidas, sin sombras, fuera de losas (salvo matas en los huecos), agua, puente y objetos, y hierba en los huecos; surcos del carro dibujados en el suelo; copas con relieve y troncos con corteza; puente de tablones (≥ 15) con vigas, postes, nudos, barandilla de cuerda y ataduras, con la colisión de antes y la cara de arriba a ±1 cm; pilares y arco de piedra vieja tambor a tambor. Con `--capturas`, fotos de cada sentado y del carro (`arte/previews/tutorial/mas_mejoras/`) |
| `t5_muro_estocada`, `t5_muro_fuego`, `t5_muro_tronco`, `t5_muro_senda` | el muro de escudos (`t5-muro-escudos`): que de frente se pierde y que se gana con la estocada, con el fuego, con el tronco (cuña delante) o por la senda alta; salvas, el mago de arriba, encuadre, huida y reinicio |
| `tutorial_memorial` | tutorial (`mecanica-memorial`): sin el memorial formado, la salida norte para al caballero, lo gira, lleva la cámara al aliado y vuelve, «Presenta tus respetos a los caídos», retrocede y nadie le ataca mientras; con B vivo no hay aviso de Y y con B muerto sí; el ritual con sus fases, el túmulo con cinta azul noche y candil, el aliado enterrado; cura sin tocar la esperanza ni reiniciar enemigos; descansar; morir reaparece junto al túmulo; tras recargar sigue el túmulo sin el aliado y la salida deja pasar hasta «Continuará…», al final del camino nuevo |
| `t5_cornisa` | tramo 5 (`t5-tabas-vigia`): los dos de las tabas, sin escudo, distraídos y con sorteo de esperanza; trotando por la cornisa no se enteran y sin distraer sí; juegan y al alertarse paran; saltar a su lado sin atacar les alerta; el ataque en caída mata a uno de un golpe furtivo, también cayendo encima; el reinicio los repone. Con `--capturas`, la partida fotograma a fotograma (`arte/previews/tutorial_05/encuentros/`) |
| `t5_vigia` | tramo 5 (`t5-tabas-vigia`): el vigía y sus tres dormidos. Corriendo se le alcanza y muere sin sonar el cuerno (con un golpe tropieza y sigue); trotando o dejándole, toca, los tres se alzan a la vez y acuden; un golpe mientras toca corta el toque; siluetas con la túnica a 12 m o menos; reinicio a media carrera y a medio alzar; a más de 40 m, sin proceso. Con `--capturas`, siluetas, cuerno y pelea |
| `t5_zarzas` | tarea `t5-zarzal`: las zarzas solo arden con fuego, la del rincón cierra el paso, queman 1 y vuelven con el mundo; los dos dormidos se alzan a 3 m, la túnica los delata, mueren asomando si arde su zarza y vuelven a dormir |
| `t5_refugiado` | tarea `t5-refugiado`: el niño del árbol hueco: miedo y sollozo, invulnerable, «Ofrecer esperanza» con y sin ella, marcha al norte fuera de cuadro y persistencia (ni él ni su zarza vuelven). Con `--capturas`, la secuencia |
| `t5_tablones` | tarea `t5-zarzal`: los tablones solo ceden al ataque en caída; hoyo, llamita, vasijas, salida y esqueleto empujado |

## Añadir pruebas

- **Unitaria:** en un archivo `pruebas/unitarias/prueba_<tema>.gd` que empiece por `extends "res://pruebas/prueba.gd"`,
  escribe métodos `func prueba_<algo>() -> void:` y usa `comprobar(condición, "qué")`, `iguales(a, b, "qué")` o
  `casi(a, b, "qué")`. El ejecutor los encuentra solo.
- **De juego:** crea `pruebas/guiones/<nombre>.gd` que empiece por `extends "res://pruebas/piloto/piloto.gd"`,
  implementa `func guion() -> void:`, usa `_comprobar(condición, "<nombre>: qué", "detalle medido")` y termina
  con `_terminar()`. La batería lo encuentra sola. Las utilidades (`_ir_a`, `_saltar_a`, `_pulsar`, `_apartar`...)
  están en la base.
- **Antes de crear un guion, busca el de su zona o mecánica y añade ahí tus comprobaciones.** Un guion nuevo solo si necesita un escenario o una configuración que ninguno tiene (y dilo en el SPEC). Medidas y capturas van a los manuales (`MANUALES` en `ejecutar.gd`). Los guiones no se funden en uno: cada uno asume una escena recién cargada y recargarla provoca los cierres bruscos de arriba; si dos se parecen, se borra el redundante (tarea `limpieza-test`).
- Cada mecánica nueva llega con su prueba, y cada error encontrado con la prueba que lo habría cazado.
- **Valida cada prueba nueva rompiendo el código a propósito**: si no falla, no prueba nada.

## Lo que no cubre

- **El arte:** las holguras de las animaciones se miden aparte, con Blender (`comprobar_choques.py`).
- **Cómo se ve y cómo suena:** eso sigue siendo cosa de capturas, vídeo y oído.
- **El mando real:** se simulan sus botones, pero no se prueba un mando físico.
