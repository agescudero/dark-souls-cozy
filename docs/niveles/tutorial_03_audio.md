# Tutorial 03, «La cámara de la llama» — sonido

Lista de lo que debería sonar, para buscar grabaciones **CC0** (dominio público: sin atribución ni regalías) o del paquete Sonniss GDC (ver `juego/audio/LEEME.md`). **No se ha descargado nada.** Mismo formato que `tutorial_02_audio.md`. Coordenadas locales del tramo 3 (x, z).

**Estado tras `t3-atmosfera`:** los emisores de lo que ya tiene sonido están puestos en `AtmosferaCamara` (nodo `Sonido`, datos en `MapaCamaraAtmosfera.EMISORES`) y suenan con eventos existentes; `CantoRitual` y `GoteoPasillo` (el pasillo, mudo hasta tener un goteo lejano) están puestos y mudos (`EMISORES_MUDOS`) esperando grabación. El resto de eventos de abajo son de actores (el mago, los esqueletos, el sombrero, el farolillo) y los reproducirá cada tarea cuando haya grabación: no tienen emisor propio.

## Falta por grabar

| Evento propuesto | Cuándo suena | Cómo tiene que sonar | Palabras clave |
|---|---|---|---|
| `canto_ritual` | **Emisor `CantoRitual`, puesto y mudo.** En bucle desde la pila, (20, 16,5), audible desde el pie de la escalinata, (20, 36,6). Se corta en seco cuando el farolillo se traga la llama | Voces graves sin palabras, muy lentas, casi un zumbido | dark chant drone loop, low choir hum, ritual |
| `llama_robada` | La llama de la pila entra en el farolillo (④) | Un soplo hacia dentro que acaba en un cristal | reverse whoosh, flame sucked, glass seal |
| `mago_negro_fastidio` | Se gira hacia el caballero (④) | Gruñido corto, más molesto que feroz | creature annoyed grunt, small goblin growl |
| `mago_negro_vuelo` | En bucle mientras vuela; el tono sube con la velocidad | Tela y aire, con algo de brasa | cloth flutter loop, magic hover |
| `mago_negro_herido` | Cada golpe que le entra | Quejido agudo y madera que cruje | creature hurt short, wood crack |
| `mago_negro_enfado` | Cada cambio de fase | Chillido que crece y acaba en un golpe grave | creature scream rage, dark magic burst |
| `carga_rafaga` | Antes de las tres bolas (fases 3 y 4). Distinto del aviso de una sola | Tres latidos que suben | magic charge triple, spell build up |
| `hilo_resurreccion` | A los 5,5 s de la cuenta, del bastón a los huesos | Cuerda tensa que vibra; si se rompe, un chasquido | magic tether loop, string tension, snap |
| `huesos_a_la_vez` | Los nueve giran la cabeza (④), se alzan (⑧) o se desmoronan (⑥ y ⑨) | Un solo golpe de muchos huesos, no nueve sueltos | bones rattle group, skeleton horde rise |
| `sello_prende`, `sello_apaga` | Los sellos de brasas se encienden (③) y se apagan (⑩) | Llamarada ancha; un soplo largo | fire ignite whoosh, fire extinguish |
| `sombrero_cae` | Fotograma 66 de la derrota | «Pof» sordo de tela pesada | cloth drop heavy, felt thud |
| `farolillo_rompe` | Fotograma 54: se rompe y salen las llamitas | Cristal pequeño y, detrás, la campanilla de la esperanza | small glass break, chime |
| `equipo_nuevo` | Panel de la túnica y el bastón | Breve y cálido; pariente de `esperanza` | item acquired, warm chime |

## Ya existen y se reutilizan (lo que suena ya, en negrita)

| Evento | Para qué |
|---|---|
| `fuego_lanzar`, `fuego_explota`, `fuego_devuelto` | Las bolas del jefe y de los magos |
| `huesos`, `esqueleto_muere`, `esqueleto_herido`, `esqueleto_dispara`, `aviso_ataque` | Los nueve esqueletos |
| `bloqueo_espada` | Golpe que rebota en el jefe invulnerable |
| `esperanza` | Las llamitas |
| `brasas` | **Suena ya:** emisores `BrasasBrasero1…4` (2 dB, 16 m) en P1–P4 y `BrasasAntorcha` (−4 dB, 10 m) en el recodo, en bucle |
| `viento` | **Suena ya:** emisor `VientoArco` detrás del arco de salida, (20, 4), a 3 m, 30 m de alcance |
| `pasos_piedra`, `aterrizaje_piedra` | Las losas |

## Silencios que importan

- Entre la puerta de la sala del foso y la escalinata no suena nada más que los pasos. El cántico entra al pie de la escalinata.
- Después de que el farolillo se trague la llama, un segundo sin nada: es cuando se da cuenta de que hay alguien.
- Al caer el sombrero, 1,5 s de silencio antes de que vuelvan las brasas.
