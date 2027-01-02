# Tutorial 05, «El descenso» — sonido

Lo que debería sonar en el tramo 5, para buscar grabaciones **CC0** o del paquete Sonniss GDC (ver
`juego/audio/LEEME.md`). **No se ha descargado nada.** Ningún evento de esta lista tiene grabación todavía.
Coordenadas locales del tramo 5.

## Mudos: emisor puesto y con nombre, sin sonido

En `AtmosferaDescenso` (nodo `Sonido`, datos en `MapaDescensoAtmosfera.EMISORES_MUDOS`). Para que suenen hay que dar de
alta el evento en `Sonidos.EVENTOS` y ponerles el `stream`.

| Evento | Emisores | Cómo tiene que sonar | Palabras clave |
|---|---|---|---|
| `poblado_lejano` | `PobladoLejano1`–`4`, en las cuatro hondonadas, cada vez más fuerte (−12, −9, −6 y −3 dB) | Rumor de pueblo de noche, muy lejos: alguna campana, algo de gente | distant village night ambience |
| `perro` | `Perro`, (64, −5), en el remate | Un par de ladridos lejanos, espaciados | dog bark distant night |
| `puerta_poblado` | `PuertaPoblado`, (57, −7), en el remate | Una puerta de madera que se abre y se cierra, lejos | wooden door creak close distant |
| `voces` | `Voces`, (60,5, −8), en el remate | Murmullo tranquilo, sin palabras que se entiendan | distant murmur voices, calm crowd |

## Suenan, pero sintetizados (provisionales)

| Evento | Cuándo suena | Qué grabación hace falta |
|---|---|---|
| `zona_nueva` | El rótulo de la zona al empezar el tramo | Acorde corto y grave (reveal swell) |
| `tabas` | Las tabas del refugiado | Huesecillos que chocan (knucklebones, small bones rattle) |
| `cuerno_vigia` | El vigía toca el cuerno | Hecho: ronco y grave, con eco (`utilidades/generar_cuerno.gd`) |
| `tronco_rueda` | Un tronco baja por su calle (bucle) | Tronco pesado rodando (log rolling loop) |
| `tronco_astillas` | El tronco revienta | Madera que se parte (wood crash, splinter) |
| `cuna_golpe` | Se golpea la cuña de los troncos | Mazazo en madera (wooden wedge hit) |
| `marcha_huesos` | El muro de escudos y el ejército avanzan | Pasos de huesos al compás (skeleton march) |
| `golpe_escudos` | El muro golpea el escudo antes de avanzar | Espadas contra escudos, a una (shields bang, war drum) |
| `zarza_arde` | Una zarza prende | Ramas secas que arden (dry bush fire) |
| `tablon_cruje` | Un tablón podrido avisa | Crujido de madera (wood creak) |
| `tablon_rompe` | El tablón cede | Madera podrida que se rompe (rotten wood break) |
| `sollozo` | El refugiado llora (bucle) | Llanto bajo de niño (child weeping quietly) |
| `viento` | Entrada (14, 178), terraplén (34, 122) y rellano (60, 30); calla en el último recodo | Viento suave entre árboles (wind loop) |
| `grillos` | Cuatro emisores a lo largo del tramo; son lo único que queda en el remate | Grillos de noche (crickets night loop) |
| `arroyo` | Tres emisores junto al agua | Arroyo pequeño (small stream loop) |
| `brasas` | Los tres braseros y la antorcha | Fuego de brasero (campfire crackle loop) |

No tienen sonido: las piedrecillas que ruedan y el «Continuará…» (`fin_seccion`, ya pendiente en el tutorial 04).
