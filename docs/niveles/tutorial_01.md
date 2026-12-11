# Nivel tutorial 01 — «El campamento caído»

Lo que se ha construido (tarea `tutorial-v1`, diciembre 2026). El diseño completo, con todas las decisiones y su
porqué, está en `juego/tasks/tutorial-v1/SPEC.md`; el prompt original, en su carpeta `recursos/`. El mapa de Álvaro:

![Mapa del tutorial](tutorial_01_mapa.png)

## En una frase

El caballero despierta de noche entre los cuerpos de su compañía, recoge espada y escudo, sigue un sendero por el
bosque, aprende a atacar contra un esqueleto que se alza de un montón de huesos, encuentra la esperanza, ve morir a un
aliado en las ruinas y se enfrenta solo al esqueleto que lo mató. Acaba con «Continuará…», que lleva a la demo.

## Recorrido

Coordenadas del mapa en metros (X = este, Z = sur, origen arriba a la izquierda), las mismas en Godot.

| Beat | Dónde | Qué pasa | Quién lo lleva |
|---|---|---|---|
| ① | campamento (12, 37) | despierta tendido; se levanta al moverse o a los 4 s | `TutorialInicio`, `GuionJugador` |
| ② | junto a la hoguera | recoge espada y escudo del suelo, junto a un cuerpo (Y) | `TutorialInicio`, `Interactuable` |
| ②b | campamento | ya armado, 4 cajas que sueltan 2 monedas de oro cada una (se recogen pisándolas; contador abajo a la derecha) | `Destructible`, `MonedaOro`, `ContadorOro` |
| ③ | salida del campamento | desarmado, no le deja salir; un rastro de luciérnagas marca la salida | `TutorialInicio`, `AtmosferaTutorial` |
| ④ | sendero | caballero sentado contra un árbol muerto, con su farol; tres más por el camino (salida del campamento, curva y arboleda muerta), cada uno con su postura | decorado (`CuerpoCaido`, `MapaTutorial.SENTADOS`) |
| ⑤ | sendero | carro volcado que cierra medio camino; sin copas que lo tapen desde el camino | decorado (`MapaTutorial.VISTAS`) |
| ⑥ | arboleda muerta | presagio: algo se mueve entre los troncos | `TutorialCombate` |
| ⑦ | piedra con farol | ~~pergamino con los controles de ataque~~ quitado en la tarea `mejora-tutorial`: el aviso «{atacar} Atacar» sale al alzarse el esqueleto de ⑧ y se va al primer ataque | — |
| ⑧ ⑨ | el claro (42, 8) | el esqueleto se alza del montón de huesos; primer combate; suelta una llamita | `TutorialCombate`, `Enemigo` |
| ⑩ | desvío al árbol hueco | segunda llamita, opcional | `TutorialCombate`, `LlamaEsperanza` |
| ⑪ | hondonada y puente | choques de espadas a lo lejos que guían hacia las ruinas | `SecuenciaRuinas`, `EmisorChoques` |
| ⑫ ⑬ | ruinas | cinemática: el aliado azul hace un parry de ataque a A, que recula y cae, y en ese instante B lo mata por la espalda | `SecuenciaRuinas`, `Aliado` |
| ⑭ | ruinas | combate con B, sin ayudas; muerto B, el cuerpo del aliado se vuelve memorial (Y: respetos, rodillas, hurgar, negro y túmulo con cinta azul noche y candil; cura y es punto de reaparición, no reinicia enemigos) | `SecuenciaRuinas`, `Memorial` |
| ⑮ | salida norte | sin el memorial formado, no se sale: el caballero se para y se gira, la cámara va al caído y vuelve, «Presenta tus respetos a los caídos» y retrocede 1,5 m. Formado: «Continuará…» y paso a la demo con la esperanza conservada | `SecuenciaRuinas` |

Checkpoints: **CP1** a la entrada del claro y **CP2** al pie de la rampa de las ruinas (`Checkpoint`, en `EstadoJuego`).
Al morir se reaparece en el último; los enemigos vivos de la zona vuelven a su puesto con la vida llena.

## Cómo está hecho

- **Datos puros:** `MapaTutorial` tiene toda la geometría (zonas, caminos, arroyo, puente, rocas, objetos, luces,
  haces, luciérnagas, beats) y la prueba `prueba_mapa_tutorial` la comprueba sin motor.
- **Construcción por código:** `NivelTutorial` monta terreno, límites, bosque (MultiMesh), objetos y marcadores, y crea
  los guiones de cada tramo (`TutorialInicio`, `TutorialCombate`, `SecuenciaRuinas`) y la atmósfera
  (`AtmosferaTutorial`).
- **Noche:** entorno con ACES, niebla volumétrica y luna en `tutorial.tscn`; haces de luna, luces cálidas con parpadeo
  (`LuzParpadeo`), fuego, brasas, humo, luciérnagas y niebla del arroyo en `AtmosferaTutorial`. **El blanco puro solo
  está en las llamitas de esperanza.**
- **Decorado:** mallas low-poly por código (`DecoradoTutorial`); las cajas de *greybox* quedan solo como colisión.
  Cuerpos con el modelo del caballero y materiales apagados (`CuerpoCaido`), con armas rotas al lado. Nada de sangre.
- **Acabado (tarea `mejora-tutorial`):**
  - toda la madera con veta (`madera_decorado.gdshader`: tablas, o tronco cortado con corteza y anillos; los de la
    hoguera, quemados); el carro, con herrajes de hierro;
  - 7 tiendas en corro (2 en pie, con su hueco oscuro, palos y vientos);
  - armas rotas: fragmentos de la espada y el escudo reales del caballero, cortados en Blender
    (`arte/escenario/armas_rotas/armas_rotas_v1.py`); el juego de ② sigue entero y es lo único que brilla;
  - suelo con grano, piedrecitas pintadas, tonos, zonas húmedas y relieve (`suelo_tutorial.gdshader`); piedrecitas,
    hojas y matas esparcidas con MultiMesh (`EsparcidoTutorial`); dos surcos de derrape ante el carro
    (`MapaTutorial.surcos()`) y rodadas a lo largo del sendero;
  - copas con matas de hojas, degradado y sin brillo, y troncos con corteza (`copa.gdshader`);
  - puente de tablones con rendijas sobre vigas, postes con nudos, barandilla de cuerda combada y ataduras (la
    colisión es la de antes);
  - ruinas de piedra vieja: pilares y arco con `escenario.gdshader` (musgo arriba de cada tambor) y losas con musgo en
    las juntas, grietas y losas hundidas o que faltan (con hierba en el hueco), con la misma cuenta en GDScript
    (`MapaTutorial.losa_en`, `azar_losa`) y en el sombreador.
- **Más mejoras (tarea `mas-mejoras-tutorial`):** tres caballeros sentados más (con dos haces de luna pequeños sobre
  los que quedaban en sombra), el carro despejado de copas, cajas con oro en el campamento (`EstadoJuego.oro`, que se
  conserva al morir y al pasar a la demo) y A cae tras un traspié corto, antes que el aliado. Fotos en
  `arte/previews/tutorial/mas_mejoras/`.
- **Sonido:** ambientes en bucle, búho y pasos según el suelo. Todo provisional sintetizado; lo que hace falta grabar
  está en [tutorial_01_audio.md](tutorial_01_audio.md).
- **Textos:** en `juego/datos/textos.csv`, con iconos de botón (`IconosEntrada`).

## Pruebas

Los guiones del piloto que empiezan por `tutorial_` juegan este nivel: `tutorial_recorrido`, `tutorial_limites`,
`tutorial_inicio`, `tutorial_combate1`, `tutorial_ruinas`, `tutorial_muerte`, `tutorial_reinicio`,
`tutorial_atmosfera`, `tutorial_decorado`, `tutorial_oro` y `tutorial_rendimiento` (ver `juego/pruebas/LEEME.md`). Fotos por beat en
`arte/previews/tutorial/` (`mejora/` es la última: el acabado de la tarea `mejora-tutorial`).

## Pendiente

- Validar jugando (Álvaro): fotos de los beats (CA4), la cinemática se entiende sin texto (CA19), la noche se lee y
  las luces guían (CA22), y ≥ 60 fps en su PC (CA23; medido aquí tras `mejora-tutorial`: 168 fps en el campamento y
  180 en las ruinas a 1080p).
- Sustituir los sonidos provisionales por grabaciones CC0.
- Las secciones del prompt más allá de la quinta (el tutorial sigue en la demo).
