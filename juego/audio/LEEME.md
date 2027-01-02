# Sonidos

El juego busca los sonidos de cada evento en su carpeta: `juego/audio/<evento>/`. Basta con soltar dentro uno o varios
archivos `.wav`, `.ogg` o `.mp3`. Godot los importa solo al abrir el editor o al lanzar el juego. Si hay varios, se
elige uno al azar en cada disparo, con una pequeña variación de tono: varias tomas por evento suenan menos repetitivas.

**Mientras una carpeta esté vacía**, suena un **provisional sintetizado** (ruido y senos generados en
`scripts/nucleo/sonidos.gd`). Sirve para tener respuesta sonora, pero no es sonido final.

| Carpeta (evento) | Cuándo suena | Qué buscar en el paquete (palabras clave en inglés) |
|---|---|---|
| `espadazo` | la espada corta el aire (cada golpe del combo) | sword swing, swish, whoosh short |
| `impacto` | un golpe hiere: al caballero (espada) o a un enemigo; también al golpear vasijas y cajas | sword hit flesh, body impact, punch, armor hit |
| `bloqueo_espada` | espada contra escudo (el caballero o el esqueleto paran; también parry y defensa perfecta) | sword block, shield hit, metal clang, sword on wood |
| `bloqueo_flecha` | flecha parada con el escudo | arrow hit shield, arrow impact wood, knock |
| `flecha_impacta` | flecha que se clava en el caballero o en el escenario | arrow impact, arrow hit body, thud |
| `esqueleto_herido` | un esqueleto recibe daño | bone crack, bone hit, skeleton hit, crunch |
| `esqueleto_muere` | un esqueleto se desmorona | bones collapse, skeleton fall, rattle, debris bones |
| `esqueleto_dispara` | el arquero suelta la flecha | bow release, bow shot, string twang |
| `fuego_lanzar` | sale la bola de fuego del bastón (extra) | fireball cast, fire whoosh, magic fire |
| `fuego_devuelto` | el escudo devuelve la bola de fuego de un mago con tiempo perfecto | fire whoosh, shield deflect, magic reflect |
| `fuego_explota` | la bola de fuego explota (extra) | fire explosion small, fire burst, fireball impact |
| `fuego_fallo` | atacar con el bastón sin maná (extra) | fizzle, sizzle, steam short |
| `aldeano_reverencia` | un aldeano saluda al caballero con coraza: «hum» grave | male hum, low murmur, mm-hmm |
| `aldeano_susto` | un aldeano se asusta del hechicero: «uoooh» grave | male gasp, scared oh, surprised low voice |
| `aldeano_herido` | un aldeano recibe un golpe (extra) | male grunt, pain short |
| `aldeano_muere` | un aldeano cae (extra) | male death groan, dying |
| `despertar_respira` | el caballero respira hondo al despertar y al levantarse (cinemática del tutorial ①) | heavy breath, labored breathing, male inhale exhale |
| `despertar_quejido` | el caballero se queja, herido, al incorporarse (cinemática del tutorial ①) | male pained groan low, effort grunt |
| `armas_recoger` | el caballero recoge espada y escudo en el tutorial (②) | sword equip, armor pickup, metal gear |
| `esperanza` | el caballero recoge una llamita de esperanza (tutorial ⑨) | chime, soft bell, magic pickup, sparkle |
| `esperanza_recuperada` | el caballero recoge el montón de esperanza que dejó al morir (muerte-souls): alivio, acorde cálido descendente | relief chime, warm soft chord, gentle restore |
| `moneda` | el caballero recoge una moneda de oro pisándola (cajas del campamento del tutorial) | coin pickup, small metal clink, coins |
| `golpe_escudos` | el muro de escudos golpea antes de avanzar (tutorial 05 ⑬) | shields bang, war drum |
| `marcha_huesos` | pasos del muro al avanzar | bone footsteps marching |
| `arco_tensa` | los arqueros del muro empiezan a tensar | bow draw, creaking wood |
| `aviso_ataque` | el esqueleto del claro prepara su tajo (tutorial ⑨) | bone creak, low whoosh, warning swell |
| `huesos` | un esqueleto se alza de sus huesos o cruza a lo lejos (tutorial ⑥ ⑧) | bones rattle, skeleton rise, bone debris |
| `grillos` | ambiente en bucle del tutorial: grillos por el camino (emisor 3D) | crickets night loop, insects night |
| `viento` | ambiente en bucle del tutorial: viento suave que sigue al caballero | wind through trees loop |
| `brasas` | ambiente en bucle del tutorial: hoguera y brasero | campfire crackle loop, embers |
| `arroyo` | ambiente en bucle del tutorial: bajo el puente | small stream loop, creek |
| `buho` | el búho del tutorial, cada 15–30 s | owl hoot |
| `pasos_tierra`, `pasos_madera`, `pasos_piedra` | pasos del caballero (tutorial y demo) según lo que pisa, cada vez que apoya un pie en la animación (6–10 tomas cada uno) | footstep dirt / wood plank / stone |
| `aterrizaje_tierra`, `aterrizaje_madera`, `aterrizaje_piedra` | el caballero cae al suelo tras un salto o una caída (≥ 0,2 s en el aire), según lo que pisa (3–5 tomas cada uno) | body fall / landing dirt, wood, stone; armor thud |

Los ambientes en bucle y su lista completa, en `docs/niveles/tutorial_01_audio.md`. Un WAV se repite solo; un OGG o MP3
también (se le activa el bucle al cargarlo).
| `curar` | el caballero se cura gastando una esperanza (Y / F) | heal, warm chime, magic restore, soft bell |
| `sollozo` | el refugiado del árbol hueco llora (bucle 3D, hasta que se le ayuda) | child sobbing quietly, soft weeping, loop |

Los eventos del tutorial 05 (el descenso), incluidos los emisores aún mudos (`poblado_lejano`, `perro`, `puerta_poblado`, `voces`), en `docs/niveles/tutorial_05_audio.md`.
| `curar_no` | quiere curarse con la vida llena o sin esperanza | dull knock, ui deny, wood tap |
| `guardar_armas` | se echa las armas a la espalda (abajo en la cruceta, o al entrar en una zona poblada) | sheath, holster, leather rustle |
| `sacar_armas` | saca las armas de la espalda | sword draw, unsheath, metal scrape |
| `parry_fallido` | la ventana de parry se agota sin golpe (atacó con la guardia alzada demasiado pronto) | shield tap, dull wood knock, muted |
| `esqueleto_alerta` | un esqueleto desprevenido descubre al caballero (uno por grupo; tarea `sigilo`) | bone snap, alert sting, rattle |
| `esqueleto_vigia` | el vigía de la cripta va a girarse hacia la entrada | bone creak soft, neck crack |
| `golpe_furtivo` | golpe crítico del caballero a un esqueleto desprevenido (doble de daño) | critical hit, heavy impact, bone crunch, sword ring, backstab |
| `zona_nueva` | el «shooon» al llegar a una zona con nombre, con su rótulo («Ruinas Drazgas») | area reveal, deep whoosh, low gong, boom reverb tail |
| `empezar_partida` | elegir en el menú de inicio: la campanada solemne que acompaña al fundido | deep bell toll, dark gong, long tail |
| `menu_mover` | el «tic» al pasar de una opción a otra en el menú de inicio | ui tick, soft click |
| `parry_esqueleto` | un esqueleto desvía con el escudo un espadazo del caballero | parry, sword deflect, sharp metal clash |
| `aturdido` | el caballero queda aturdido por ese parry | stun, dizzy, short ringing |
| `tronco_rueda` | un tronco rueda cuesta abajo (bucle que va con él; campo de los troncos) | log rolling loop, wooden rumble |
| `tronco_astillas` | el tronco se deshace al final de su calle | wood splinter, log break |
| `cuna_golpe` | la cuña del tronco del caballero recibe un golpe | wood knock, wedge hit |
| `zarza_arde` | una zarza seca prende | dry bush ignite, fire crackle |
| `cuerno_vigia` | el vigía toca el cuerno de alarma (tramo 5). Ya tiene `cuerno.wav`, sintetizado con `utilidades/generar_cuerno.gd` | war horn, alarm call, low |
| `tablon_cruje` | tablas podridas al pisarlas | old wood creak step |
| `tablon_rompe` | las tablas ceden | wood floor collapse, planks break |

Los tres `fuego_*` no estaban en la lista de la tarea, pero la bola de fuego necesitaba sonido.

## Cómo sacarlos del paquete Sonniss GDC 2026

1. Descarga gratis el *GDC 2026 Game Audio Bundle* desde sonniss.com (sección *GameAudioGDC*). Son unos **7,5 GB**
   de WAV en un .zip o por torrent. La licencia de los paquetes GDC de Sonniss permite usarlos en juegos comerciales,
   sin regalías ni atribución obligatoria. **Lee la licencia que viene dentro** antes de publicar en Steam: no la
   he podido comprobar para 2026.
2. Busca con las palabras clave de la tabla (los archivos llevan nombres descriptivos). Elige 2–3 tomas por evento.
3. Recórtalos cortos (0,1–0,6 s; sin silencio al principio) y, a ser posible, conviértelos a `.ogg`: pesan diez veces
   menos. Audacity, que es gratis, hace las dos cosas.
4. Déjalos en su carpeta y lanza el juego. El volumen base de cada evento está en `EVENTOS` de `scripts/nucleo/sonidos.gd`.

No he descargado el paquete en la sesión autónoma: son 7,5 GB y no puedo escuchar audio. Elegir los sonidos es
trabajo de oído: tiene que hacerlo Álvaro.
