# Tutorial «El santuario de Elanda» — sonido

Lista de lo que suena en el tramo 2 y de lo que falta por sonar, para buscar grabaciones **CC0** (dominio público: sin
atribución ni regalías) o del paquete Sonniss GDC (ver `juego/audio/LEEME.md`). **No se ha descargado nada.** Mismo
formato y mismas fuentes que `tutorial_01_audio.md`.

Los emisores son nodos con nombre bajo `Nivel/Tramo2/Atmosfera/Sonido`, con sus posiciones en
`MapaRuinasAtmosfera` (coordenadas locales del tramo: x, z).

## Ya suenan (con eventos que existían)

| Emisor | Dónde | Evento | Suena hoy | Palabras clave para la grabación definitiva | Notas |
|---|---|---|---|---|---|
| `VientoTerraza` | terraza ⑭, (87,5, 12,5) | `viento` | bucle, posicional, hasta 40 m | wind high place loop, open hilltop wind | Más abierto que el del bosque; hoy comparte carpeta con él |
| `BrasasBrasero1`…`5` | repisa, lo alto de la escalinata (2) y sala del foso (2) | `brasas` | bucle, hasta 16 m | brazier fire loop, embers | Fuego contenido en metal |
| `BrasasAntorcha1`…`2` | (23,5, 43,5) y (34, 13,8) | `brasas` | bucle, más bajo, hasta 10 m | torch flame loop | |
| `ExplosionesLejanas` | (111,8, 12,65) | `fuego_explota` | con cada fogonazo (cada 3 s), hasta 60 m | distant muffled explosion, far fire blast | Lo ideal es una toma apagada, como oída tras un muro |
| `ExplosionesCercanas` | antesala, (101,2, 23) | `fuego_explota` | con cada fogonazo, más fuerte, hasta 24 m | fire blast behind wall, muffled explosion | |

Los fogonazos y sus explosiones se apagan al empezar la cinemática del foso y no vuelven. Al caer el último mago, los
ocho bucles bajan 40 dB 2,5 s y vuelven en 1,5 s.

## Mudos (el nodo está, sin sonido)

`AudioStreamPlayer3D` con `stream` nulo. No están dados de alta en `Sonidos.EVENTOS` a propósito: darlos de alta les
pondría un provisional sintetizado. Cuando haya grabación, se crea el evento, se deja en `juego/audio/<evento>/` y se le
asigna al emisor.

| Emisor | Dónde y cuándo debería sonar | Palabras clave | Notas |
|---|---|---|---|
| `GoteoHornacina` | hornacina ④, (51, 57), en bucle | water drip cave loop, slow dripping stone | Gotas sueltas, con algo de eco |
| `ConjuroMago` | galería de los magos, mientras uno carga | magic charge, dark spell build up | 0,5–1 s, crece hasta soltar |
| `ConjuroTriple` | galería de los magos, los tres a la vez en la cinemática ⑰ | dark magic chord, triple spell charge | |
| `ArcoTensa` | galería de los arqueros, antes de cada tiro | bow draw, bowstring creak | El disparo ya suena con `esqueleto_dispara` |
| `SalvaFlechas` | galería de los arqueros, en cada salva | arrow volley, multiple arrows whoosh | |
| `FlechaEnMadera` | poste del presagio ⑧, (50,5, 16,6) | arrow hit wood, arrow thunk | Seco, con vibración del astil |
| `LosaPuerta` | puerta de salida ⑲, al hundirse (3 s) | stone door grinding, heavy slab slide | Hoy suena `memorial_piedras`, que sigue |

## Ya existentes que se usan sin emisor nuevo

`pasos_piedra` (las losas), `huesos`, `aviso_ataque`, `esqueleto_dispara`, `flecha_impacta`, `fuego_lanzar`,
`fuego_devuelto`, `fuego_explota`, `esperanza`, `moneda` y los de combate. Su lista, en `juego/audio/LEEME.md`.
