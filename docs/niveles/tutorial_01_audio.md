# Tutorial «El campamento caído» — sonido

Lista de lo que suena en el nivel, para sustituir los provisionales sintetizados por grabaciones **CC0** (dominio
público: sin atribución ni regalías) o del paquete Sonniss GDC (ver `juego/audio/LEEME.md`). **No se ha descargado
nada.** Cada evento se cambia soltando archivos en `juego/audio/<evento>/`; mientras la carpeta esté vacía suena el
provisional de `scripts/nucleo/sonidos.gd`.

Fuentes CC0 donde buscar: Freesound (filtro de licencia «Creative Commons 0»), Sonniss GDC (no es CC0, pero permite
uso comercial sin atribución), OpenGameArt (filtro CC0), Kenney (paquetes de audio, CC0).

## Ambientes en bucle (emisores 3D: suenan desde un punto y bajan con la distancia)

| Carpeta | Dónde | Palabras clave | Notas |
|---|---|---|---|
| `grillos` | 6 puntos a lo largo del camino (`AtmosferaTutorial.GRILLOS`) | crickets night loop, insects night ambience | Bucle de 10–30 s sin cortes; mejor sin pájaros |
| `viento` | sigue al caballero (siempre se oye igual) | wind through trees loop, gentle forest wind | Muy suave: es la cama de todo |
| `brasas` | hoguera ① y brasero ⑪ | campfire crackle loop, embers | Fuego pequeño, sin llamarada |
| `arroyo` | bajo el puente | small stream loop, creek, brook | Agua tranquila, no un río |

Al morir B (⑭) los cuatro bajan 40 dB 2,5 s y vuelven en 1,5 s.

## Sueltos

| Carpeta | Cuándo | Palabras clave |
|---|---|---|
| `buho` | cada 15–30 s, desde (59,6, 21,2) | owl hoot, tawny owl |
| `pasos_tierra` | cada pisada (cuando apoya un pie en la animación; tarea `pasos`) por tierra y hojas | footstep dirt, footstep forest leaves |
| `pasos_madera` | cada pisada por el puente | footstep wood plank, wooden bridge step |
| `pasos_piedra` | cada pisada por las losas de las ruinas | footstep stone, footstep cobblestone |
| `memorial_piedras` | en el negro, al formar el memorial (tarea `mecanica-memorial`) | stones stacking, rock pile, gravel |
| `memorial_acorde` | al volver la imagen tras formarlo | soft bell chord, solemn chime |
| `memorial_descanso` | en el negro, al descansar en un memorial formado | soft bell, gentle chime |
| `memorial_candil` | bucle 3D del candil del túmulo (radio 5 m, muy bajo) | candle flame crackle, small fire loop |

Pasos: 6–10 tomas por suelo (se elige una al azar con algo de variación de tono); el caballero lleva armadura: mejor
pasos con algo de metal o cuero.

## Ya existentes que se usan en el tutorial

`armas_recoger` (②), `huesos` (⑥ ⑧), `aviso_ataque` (⑨), `esperanza` (⑨ ⑩ ⑭), `moneda` (oro de las cajas del
campamento; provisional sintetizado), `bloqueo_espada` (choques de ⑪ y
lecciones), y los de combate de la demo. Su lista y sus palabras clave, en `juego/audio/LEEME.md`.

## Pendiente (no hay nodo todavía)

- Música: el prompt no la pide en esta versión.
- Silbido de los haces de luna, crujido de las tiendas: no previstos.
