# Estructura: pruebas (`juego/pruebas/`)

> La batería, la base de las unitarias, el piloto automático y qué cubre cada guion. **Palabras clave:** prueba,
> batería, unitaria, guion, piloto, resultado, comprobación, rendimiento, fuga.

**Cómo se lanza:** `pruebas.bat` (todo, ≈ 4-5 min) · `pruebas.bat unitarias` (25 s) · `pruebas.bat cambios` (solo lo que
toca lo que has cambiado; ver abajo) · `pruebas.bat <guion> <guion>…` ·
`pruebas.bat secuencial`. Sale con 0 si todo va bien. **Lee el informe en `juego/pruebas/resultado.txt`**, no la salida
de la consola. Detalle (incluido el cierre brusco conocido de Godot 4.7.2 sin ventana): `juego/pruebas/LEEME.md`.

## Infraestructura
- `ejecutar.gd`: el ejecutor. Corre las unitarias y lanza un proceso por guion (4 a la vez); lee las líneas
  «✓ / ✗ / RESULTADO»; cuenta como fallo cualquier `ERROR` de Godot y cualquier fuga al cerrar.
- `seleccion.gd` y `cobertura.txt`: la opción `cambios` del ejecutor. `cobertura.txt` es el mapa «prefijo de ruta → guiones»
  (hay que añadir la fila de cada guion nuevo y de cada archivo de `juego/` nuevo que no entre en una existente);
  `seleccion.gd` es la lógica pura (leer el mapa, elegir guiones, detectar huecos).
- `prueba.gd`: base de las unitarias (como una clase de JUnit): cada método `prueba_*` es un caso.
- `piloto/piloto.gd`: base de los guiones (`limite_s()`: 240 s antes de darse por colgado; un guion largo lo amplía). Juega sin nadie a los mandos; utilidades para moverse, saltar, atacar,
  pulsar botones, comprobar (`comprobar()`), terminar y quitar el sigilo a los enemigos colocados a mano.
  Lo añade el autoload `Arranque` con `-- --piloto --guion=<nombre>`.
- `piloto/piloto_camara.gd`: base de los guiones `t3_*` (los `t4_*` van con `piloto.gd` y su `_mundo()` del tramo 4; `Arranque.PREFIJOS_TUTORIAL` los juega en el tutorial) (preparar la cámara de la llama, `_andar_local`, `_hasta`, `_matar`, `_golpear_al_mago`, `_cruzar_a(fase)`, `_esperar_cerca`, `_guardia_contra_el_jefe`).
- `datos/ruta_tutorial.gd`: recorrido de referencia del tutorial (de ① a ⑮).
- Los guiones que empiezan por `tutorial_` o `t2_` juegan el tutorial; los `muestra_`, la escena de muestra; los demás, la demo.

## Unitarias (`unitarias/`)
| Prueba | Qué cubre |
|---|---|
| `prueba_presupuesto_triangulos` | `PresupuestoTriangulos`: tabla de topes, cada `.glb` de personaje asignado, dentro de su tope y suelo (o de su cota en `PENDIENTES`) |
| `prueba_acabado_personajes` | Tabla `Maderas` y lo que hace `importar_personaje.gd` |
| `prueba_cobertura` | Selección de guiones por cambios (`seleccion.gd`) y que `cobertura.txt` no deje guiones sueltos ni nombre inexistentes |
| `prueba_conocimiento` | Que cada archivo del juego y del arte aparece en su ficha de `ia/conocimiento/estructura/` |
| `prueba_controles` | Mapa de botones (`Controles`): pausa, equipo, Y, atuendo en cruceta y flechas, fijado solo en stick y rueda |
| `prueba_curacion` | `Curacion` |
| `prueba_devolucion` | `Devolucion` |
| `prueba_equipo` | `Equipo` y `Pieza` |
| `prueba_ruleta_atuendos` | `Equipo.ATUENDOS` y `RuletaAtuendos`: disponibles, actual, siguiente y anterior con uno y con dos |
| `prueba_vida_por_equipo` | `VidaPorEquipo`: conserva el daño, mínimo 1, alternar no cura |
| `prueba_escenario` | `Geometria` y `Decorado` |
| `prueba_mapa_camara` | `MapaCamara` y `CampoCamara`: alturas, beats, zona `t3_camara`, costura, muros, sin escalones ni cuestas, nada tapa |
| `prueba_mapa_sello` | `MapaSello` y `CampoSello`: alturas, formas pisables, seis beats, costura con el tramo 3, muros, puerta, pedestales y relieve, sin escalones ni cuestas, nada tapa, ladera |
| `prueba_mapa_camara_atmosfera` | `MapaCamaraAtmosfera`: suelo de la pelea limpio, nada sobre los grabados, derrumbe fuera del camino de salida, nombres de las luces, un solo brasero con sombra y emisores con nombre único |
| `prueba_estado_juego` | `EstadoJuego` (también el contador del sorteo de esperanza) |
| `prueba_estatua_diosa` | Modelo y estados de `EstatuaDiosa`; variantes de Elanda (medidas, musgo, rostro limpio, trozos) y `EstatuaRota` |
| `prueba_sorteo_esperanza` | `SorteoEsperanza`: premio por tirada, seguro a las 4, jefe, contador, racha máxima y semilla |
| `prueba_funda` | `EstadoFunda` |
| `prueba_iconos` | `IconosEntrada` |
| `prueba_kit_drazgo` | `KitDrazgo`: modelos, planta, altura, triángulos, choque sin cilindros, materiales que se desvanecen, nodos `Hueco` y `Fuego`, que cada grabado cabe en el campo de su muro (`grabados_encajan`) y, del sello (`kit-drazgo-sello`): cristal de dos materiales cobalto sin blanco, pedestal (nodo `Cristal` a 3,6 m, plinto y columna de radio 0,35 sin cilindros), puerta grande (nodos, mitades del sello con material propio, `ChoqueLosa` aparte) y el JSON del relieve |
| `prueba_fases_jefe` | `FasesJefe`: umbrales 30/20/10, daño por tipo, tope de 5 por aturdimiento, daño sobrante perdido |
| `prueba_barra_jefe` | `BarraJefe`: llenado, rastro, marcas y latidos, ocultar |
| `prueba_plan_vuelo` | `PlanVuelo`: suavizado, arco del vuelo y elección del clip con histéresis |
| `prueba_plan_esquinas` | `PlanEsquinas`: orden con la primera más lejana, azar sin repetir con diagonales, salto a < 4 m |
| `prueba_pista_cristal` | `PistaCristal` (`t3-cristal-pila`): toca a los 30 s (`t4_atuendo`, o `t4_fijar` si ya cambió de atuendo), una sola vez; solo cuenta dentro de la cámara y sin pisar un nodo del grupo `arcanos`; se cancela con el cristal roto; `reiniciar` |
| `prueba_primer_fuego` | `PrimerFuego`: el gesto solo la primera vez y con maná, el cristal se enciende en el fotograma 8, el clip dura 22 fotogramas; `reiniciar_partida` pone a cero `primer_fuego_visto` y `cristal_pila_roto` |
| `prueba_cuentas_resurreccion` | `CuentasResurreccion`: cuenta de 10 s (hilo a los 8,5 s), duración propia por esqueleto, sorteo en rango y separado, herir al jefe las pone a 0 y devuelve las que tenían hilo, cuentas independientes, pausa |
| `prueba_plan_escolta` | `PlanEscolta`: punto de cada escolta junto al mago (1,4 lateral, 1,7 delante del caballero) y radio de pelea de 4,5 m |
| `prueba_mago_negro` | Clips y duraciones, piernas recogidas en vuelo, enlaces entre clips y final de `derrota` = `sombrero_caido_v1.glb` |
| `prueba_mapa_ruinas` | `MapaRuinas` y `CampoRuinas`: beats, alturas, pendientes, rampa, seto de la repisa, nada tapa, foso, zonas, puestos de los combates en su zona |
| `prueba_tactica_flanqueo` | `TacticaFlanqueo`: punto de flanco (lado, distancia, perpendicular al eje) y cadencia de grupo |
| `prueba_plan_disparos` | `PlanDisparos`: punto de mira con adelanto, instantes de la salva, rotación de turnos |
| `prueba_mapa_tutorial` | `MapaTutorial` |
| `prueba_memorial` | `ReglasMemorial` |
| `prueba_reglas_reinicio` | `ReglasReinicio`: quién se reinicia (jefe, lacayos, zona de memorial) y el valor del montón |
| `prueba_muerte_souls` | `EstadoJuego`: perder esperanza en un montón, segunda muerte, 1 al reaparecer, recoger, memorial activo y llamitas fijas |
| `prueba_recordatorio_devolucion` | `RecordatorioDevolucion`: 4 paradas o 3 impactos, y la devolución que pone a cero |
| `prueba_tramos` | Costura entre tramos: camino, altura, zonas y suelo |
| `prueba_pasos` | `Animador.apoyos_cruzados()` y suelo pisado |
| `prueba_penumbra_rume` | `PenumbraRume.cantidad()`: 0 en la demo, 1 en el poblado, sin saltos por el túnel |
| `prueba_percepcion` | `Percepcion` y `ConductaVistazos` |
| `prueba_proyecto` | Todos los scripts compilan con tipos obligatorios |
| `prueba_pulsacion_esquivar` | `PulsacionEsquivar` |
| `prueba_rumes` | Clips y duraciones de cada variante, gestos que enlazan con `reposo`, alturas |
| `prueba_plan_rutina` | `PlanRutina`: fases, elección de actividad por peso y puestos, reservas con aforo, parejas de charla |
| `prueba_textos` | `datos/textos.csv`: claves, traducciones y marcas de botón |

## Guiones (`guiones/`)
| Guion | Qué cubre |
|---|---|
| `acoso` | Quieto con el escudo alzado mientras le acosan dos esqueletos |
| `ajustes` | Menú de pausa con teclado, foco al morir el fijado, machacar parry |
| `aldea` | Reverencia, susto, hostilidad, huida y muerte de los aldeanos (sin oficios) y el oro en la aldea |
| `poblado` | Los 21 vecinos con oficios: clips y puestos de cada perfil, reparto con aforo, charlas por parejas, reacciones y muerte sueltan el puesto, nadie sale de la aldea; con ventana, ≥ 60 fps con los 21 a la vista |
| `arena` | Esqueleto sin escudo y esqueleto mago |
| `arquero` | Flecha clavada y flechas paradas con el escudo |
| `bloqueo_fuego` | Devolver bolas de fuego |
| `caida` | Ataque en caída |
| `carrera` | Voltereta frente a correr; estocada |
| `combate` | Fijar, cambiar de fijado, parry, defensa perfecta y remate |
| `contraparry` | Parry de los esqueletos al atacar |
| `atuendo_rapido` | Cambio rápido de atuendo en la demo: alternar, 0,35 s, vida y maná, casos ignorados (aire, ataque, rodar, aturdido, cinemática), cruceta sin fijado, rueda contextual |
| `curar` | Curarse con esperanza |
| `esperanza_enemigos` | Sorteo de esperanza al morir en la demo: los 13 enemigos, seguro, recogida, revivir, morir_ya, dos a la vez, foso, pilares, jefe, mensaje de la primera llamita |
| `equipo` | Menú, reglas, maná, bola de fuego y velocidad |
| `estatua` | Estatua de la diosa: choque, salto, esperanza sin cambios |
| `estrategia` | Golpe de frente que rebota, rodar a la espalda; pausa |
| `foso` | Saltar el foso con cada equipo; caer en la demo no quita vida |
| `funda` | Guardar y sacar las armas |
| `guardia_bajada` | El escudo baja despacio; machacar defender no da perfectas |
| `juguetes` | Piel de madera de los personajes |
| `fijar_cristal` | Fijar blancos que no son enemigos (muestra de los cristales): jefe 20 m y resto 9 m, espalda cuenta más lejos, el cristal alto se fija y se rompe desde 6 puntos (hasta 13,4 m), sin fijar la bola revienta contra el plinto y solo parpadea, la espada rebota en el bajo, el bajo se rompe sin fijar, latido, aro y zumbido, romperse una sola vez, esquirlas borradas, anillo vedado |
| `lateral` | Rodear de lado a un fijado |
| `memoria` | Todo lo creado en juego se borra; esperas |
| `memorial` | Memorial en la demo |
| `muestra_drazgo` | Muestra del kit drazgo: arco, rampa, puerta cerrada, columna y, al este, el rincón de la cámara (se llega andando, no atraviesa el muro monumental ni la pila, pisa el círculo) y el del sello (no atraviesa pedestal, puerta grande ni balaustrada entera; pasa por el hueco de la rota); con `--capturas`, fotos |
| `muestra_mago_vuelo` | Muestra del mago negro (fase 2): herido en vuelo reproduce `recibir_dano` y sigue volando; vuelo sin saltos ni parpadeos de clip, mira al caballero, aro en el suelo, fijado a 20 m (9 m el resto); con `--capturas`, fotos del vuelo |
| `muestra_mago_devolver` | Bolas del mago negro: la devuelta NO le persigue (si se mueve, falla), ráfaga de 3 devuelta seguida (2+1+1), atraviesa y hiere a un esqueleto, el escudo baja en < 0,3 s tras devolver, la devuelta va a 13,5 m/s y fuego amigo (la bola del jefe quita 1 al esqueleto que se cruza) |
| `muestra_mago_aturdir` | Fase 1 del mago negro: tajo, aturdido 3 s, invulnerable y retirada 1,2 s, tope de 5 golpes y el quinto le despide |
| `muestra_mago_fases` | Cambios de fase a 30/20/10 (2,5 s, latido, braseros violetas), derrota, sombrero caído y barra oculta; con `--capturas`, fotos de la caída |
| `tutorial_atuendo` | Cambio de atuendo en el tutorial: sin la túnica la cruceta no hace nada; con ella, alterna |
| `tutorial_avance` | Submenú «Avanzar» del menú (abrir, saltos, volver, textos) y `NivelTutorial.aplicar_avance()` con `camara`, `sala_sello` y `mirador`: su sitio, equipo, 5 de esperanza, checkpoint, sellos apagados y puerta |
| `pasos` | Pasos con los pies |
| `poblado_rume` | Túnel y plaza de ida y vuelta, armas guardadas, rampa y mirador, saltos contra todos los bordes; la penumbra y su vuelta atrás; los Rumes (gestos, figurantes, el anciano no sale); savia y copos; fps en la plaza con ventana |
| `recarga_efectos` | Recargar en mitad de efectos no da errores |
| `recorrido` | Vasijas, voltereta, foso, pilares, defensa |
| `reinicio` | «Reiniciar» y la tecla R |
| `sigilo` | Desprevenidos, vista, oído, alerta, furtivo (en la cripta) |
| `trono` | Sala del trono y los que pasean |
| `zonas` | Zonas y pasillos; nadie sigue por un pasillo |
| `zoom` | Tres niveles de zoom |
| `tutorial_atmosfera` | Atmósfera (F6a) |
| `tutorial_combate1` | Presagio, umbral, combate 1, llamita |
| `t2_atmosfera` | Santuario de noche: kit drazgo y Elandas puestas, haces y luces (sombras), niebla por altura, luz de conjuro, fogonazo, emisores y silencio; con `--capturas` (y ventana), una foto por beat y la luminancia del foso |
| `t2_exploracion` | Santuario: «Observar» en las estatuas, vasijas con oro, llamitas y claro del bosque; con `--capturas`, fotos |
| `t2_limites` | Santuario: bordes, foso, flechas desde la galería, ni troncos ni límites en lo pisable |
| `t2_recorrido` | Santuario: del derrumbe a ⑳ andando, con los desvíos; con `--capturas`, una foto por beat |
| `t3_atmosfera` | Cámara de la llama de noche (`t3-atmosfera`): muros del kit sin cajas, cinco grabados en su `Hueco`, vegetación, ≤ 2 luces con sombra, pila y resplandor que se apagan con la llama, emisores con nombre (cántico mudo), derrota (braseros bajos, ambiente callado, haz de la salida). Con `--capturas`, una foto por beat y fase |
| `t3_recorrido` | Cámara de la llama: de la puerta del foso a ⑩ andando, sin carga ni atascos; diez marcadores; con `--capturas`, una foto por beat |
| `t3_limites` | Cámara de la llama: bordes, ni troncos ni límites ni árboles en lo pisable, ningún muro ni árbol tapa desde la cámara y se ven las cuatro esquinas con el encuadre de combate |
| `t4_recorrido` | Tramo 4 (`t4-greybox`): de la salida de la cámara a la bajada andando; la puerta de la sala cerrada no se cruza y, con `abrir_ya()`, sí; seis marcadores; sin checkpoint nuevo; «Continuará…» en x = 19 (y no en el tramo 3) y la demo con la esperanza y el oro; con `--capturas`, una foto por beat |
| `t4_limites` | Tramo 4: F9 (apaga los sellos y abre la puerta), bordes, ni troncos ni límites ni árboles en lo pisable, límite del mirador ≥ 3 m, ningún muro ni árbol tapa salvo el marco de la puerta (piedra del kit); con `--capturas`, el relieve al subir y el marco al salir |
| `t3_ritual` | Cámara de la llama, ritual (`t3-ritual-fase1`): los nueve y el mago quietos en el corro, sello de salida ardiendo; cruzar z = 25 lanza la cinemática (6,6 s: pila apagada, giro, elevación, barra, sello de entrada), sin control ni menú; después fase 1, entrada cerrada y cada uno en su puesto. Con `--capturas`, un fotograma cada 0,2 s |
| `t3_fase1` | fase 1: bola cada 8 s, nunca dos tajos ni dos proyectiles en vuelo, tiran por turnos, L1–L3 acosan y L4–L5 escoltan, herir al mago (aturdido, retirada a B3 con escoltas) y cambio a la fase 2 a 30 (invulnerable 2,5 s, nueve desmoronados al soltar el conjuro, vuelo) |
| `t3_resurreccion` | anillo, huesos (6 s), hilo (8,5 s) y alzado a los 10 s (guion con duración fijada a 10 s); herir al mago corta el alzado y reinicia la cuenta; aviso «ve a por él»; esperanza. Con `--capturas`, la resurrección cortada |
| `t3_muerte_jefe` | morir en fase 1, en pleno cambio a 30 y en las fases de vuelo 2, 3 y 4: reaparece fuera y la sala vuelve entera al corro (jefe lleno de espaldas, sin barra, sin duelo de cámara, braseros naranja); al volver, entrada corta sin cinemática |
| `t3_fase2` | fase 2 (`t3-fases-vuelo`): cambio de 2,5 s (invulnerable, sin fuego, los nueve se desmoronan, sube a 2,2 m), esquinas en orden (la primera, la más lejana), una bola cada 3,6 s, salto a < 4 m, el brasero llamea 0,5 s antes, recordatorio de devolver y una bola devuelta de verdad que le llega y quita 2 |
| `t3_fase3` | fase 3: cambio con temblor y braseros violeta, esquinas al azar sin repetir y con diagonales, ráfagas de tres a 10,5 m/s con 0,65 s, ciclo de 4 s y las tres devueltas seguidas (2 + 1 + 1) |
| `t3_fase4` | fase 4 y derrota: los nueve se alzan en el corro, L1–L5 acosan, L6–L9 solo tiran en el hueco entre ráfagas (nunca dos fuegos), cuentas de resurrección, y a 0 de vida clip de derrota, esqueletos desmoronados y fin del duelo |
| `t3_derrota` | la derrota del mago (`t3-derrota-sombrero`): último golpe en cámara lenta 0,3× × 0,6 s, cámara al mago con zoom cercano y de vuelta al caballero en zoom normal en el fotograma 84; los nueve desmoronados sin esperanza; rayos en 6, 14, 22 y 32, explosión en 54, golpe del sombrero en 66 y cambio en 84; dos llamitas al caballero (+2) y la tercera a la pila, de donde resurge el cristal drazgo (sin llama blanca); braseros naranja, barra fuera, sellos ardiendo y sombrero usable |
| `t3_sombrero` | el sombrero y la salida: aviso y brillo solo desde el 84; con los sellos ardiendo «Continuará…» no salta ni plantado en su línea; bloqueo suave en z = 10,9 (aviso, paso atrás, sin repetir antes de 3 s); andar, arrodillarse, hurgar, incorporarse y panel `t3_tunica`; túnica y bastón obtenidos al cerrar, coraza, espada y escudo puestos y el menú los ofrece; al cerrar el panel los sellos NO se apagan y no se sale con el cristal entero (`t3-cristal-pila`) |
| `t3_recarga` | recargar con el jefe vencido (cuatro pasadas): morir tras vencer no reinicia la sala y deja la entrada abierta; vencido sin inspeccionar (sin jefe ni esqueletos, sombrero en (20, 19,7) con aviso y brillo, cristal flotando sobre la pila cobalto, salida ardiendo, entrada abierta, bloqueos en pie); vencido e inspeccionado (túnica y bastón otra vez, salida aún ardiendo con el cristal entero); con `cristal_pila_roto` (sellos apagados, sin bloqueos, pila vacía y a oscuras; `Reiniciar` a cero) |
| `t4_cristal_pila` | el cristal de la pila (`t3-cristal-pila`, tutorial 04 ①–③): resurge en el fotograma 54 (×1,25, centro 1,3 m, fijable a 12 m; ni golpeable ni fijable mientras sube; pila a cobalto, sin llama blanca); antes del sombrero, examinarlo o golpearlo da `t3_bloqueo_salida`, giro y cámara al sombrero sin control (enfriamiento 6 s); al cerrar el panel los sellos no se apagan y sale `t4_atuendo`; después `t4_cristal_examinar` y `t4_cristal_acero` (cada 4 s, la espada no lo daña); bloqueos de z = 10,9 y z = 25,7 sin texto; pista (se para fuera de la cámara y sobre un nodo del grupo `arcanos`; `t4_atuendo` o `t4_fijar`); gesto del primer fuego (`mirar_baston`, cristal del bastón en el fotograma 8, bola a ≈ 1,05 s); la bola rompe el cristal y la onda apaga primero la salida (≈ 0,8 s) y luego la entrada (≈ 1,2 s); con `--capturas` guarda los fotogramas del GIF |
| `t3_camara_duelo` | cámara de duelo real: ×factor, foco 35 / 45 / 20, sin sumar el fijado, y caballero y jefe (con sombrero, a 2,2 m) siempre en pantalla con el 10 % de abajo libre, con el jefe en las cuatro esquinas y el centro |
| `t3_pelea` | la pelea entera de la fase 1 a la derrota jugada por el piloto (`T3_DEVUELVE` = fracción de bolas que devuelve) y cronometrada por fase; vuelca los tiempos en `juego/tasks/t3-fases-vuelo/recursos/pelea_<%>.txt` |
| `t2_patio` | Santuario ③: P1 de pie y P2 dormido, que se alza en 1,5 s al entrar en la zona (una vez); pelean, se les mata, sin llamitas ni zoom |
| `t2_emboscada` | Santuario ⑥: el trigger z = 27 (una vez), F1 por su recorrido, F2, F3 y F4 alzándose a la vez a los 0,6 s en las tres salidas (oeste, este, sur) y cerrando el cerco despacio (≈ 0,8 m/s), zoom ×1,15, un solo atacante, ≥ 0,9 s entre miembros, algún tajo por el lado, sin recuperar vida fuera de la zona, llamita solo de F1 |
| `t2_muerte_plaza` | Santuario ⑥: morir con F1 en su recorrido y F4 sin salir (CP3, vivos a su puesto, trigger una vez); el contador de F4 solo corre en la plaza; morir con F4 fuera: muertos siguen muertos, vivos de pie y con vida llena |
| `t2_presagio` | Santuario ⑧⑨: el trigger x = 46 (una vez) suelta una flecha inofensiva y permanente al poste; E1 y E2 esperan arriba de la rampa y pelean al subir, E2 suelta esperanza; vasijas de la repisa; S1 en su puesto |
| `t2_foso_cinematica` | Santuario ⑯⑰: cruzar la línea lanza la escena de K una sola vez; al acabar, M3 caído, K tendido en la plataforma y tres magos en pie |
| `t2_foso_devolver` | Santuario ⑱–⑳: turnos, bola de 1, columna, avisos, devolver las tres, calma tras devolver, llamita, puerta, memorial de K y salida |
| `t2_foso_muerte` | Santuario ⑱: morir a mitad devuelve a CP5 sin cinemática, con los magos caídos aún caídos y sin conjuros hasta cruzar |
| `t2_foso_sorpresa` | Santuario ⑮⑯: desde la llegada no se ve qué hay en la sala del foso; la oscuridad se levanta con la cámara de la cinemática |
| `t2_foso_caida` | Santuario ⑱: caer al foso quita un rombo sin empujón; con el último, muerte y CP5; un cadáver que cae o morir en el fundido del rescate reaparecen una sola vez |
| `t2_salvas` | Santuario ⑪⑫: la primera salva en tiempo normal (sin cámara lenta), el aviso de rodar, una voltereta la esquiva, salvas cada 3 s (un rombo como mucho), zoom lejos obligado, G1 baja pegado al suelo al cruzar z = 34, y la muerte (CP4, G1 a su puesto, el aviso vuelve si no rodó) |
| `t2_galeria` | Santuario ⑬: los arqueros se reagrupan en línea sin tirar, turnos de 2 s en total y salvas al acercarse, G1 sin correa tras el muro, G3 se alza detrás del caballero, la muerte lo devuelve todo a su sitio, el arquero tapado espera, `grupo_derrotado`, D3; G2 en su puesto |
| `tutorial_costura` | Del memorial del aliado, por el derrumbe, hacia el santuario (`tutorial_memorial` y `tutorial_ruinas` llegan además a ⑳) |
| `tutorial_cuerpos_solidos` | Cadáveres sólidos |
| `tutorial_decorado` | Sin cajas de greybox a la vista; tiendas y estandarte con trama de tela (`lona`) |
| `tutorial_inicio` | Despertar, recoger armas, salida |
| `tutorial_limites` | No se sale de lo transitable |
| `tutorial_memorial` | Memorial sobre el aliado |
| `tutorial_muerte` | Muerte tipo Souls en el tutorial: reaparece en el inicio, montón, el esqueleto del claro vuelve a dormir, llamita fija una vez, B espera |
| `muerte_souls` | Muerte tipo Souls en la demo: montón grande, 1 al reaparecer, segunda muerte, recogerlo (sonido y mensaje), sin esperanza |
| `tutorial_oro` | Cajas con oro y contador |
| `tutorial_puente` | Sin atascos al bajar del puente ni en la rampa |
| `tutorial_recorrido` | Recorrido de referencia de ① a ⑮ |
| `tutorial_reinicio` | Reiniciar con la partida avanzada |
| `tutorial_rendimiento` | ≥ 60 fps a 1080p (con ventana): tramo 1, santuario, foso y cámara de la llama (cinco sitios y la pelea en sus cuatro fases, con los diez en pie en la 1 y la 4) |
| `tutorial_ruinas` | De las ruinas al final del camino nuevo |
