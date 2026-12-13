# Los Rumes: la raza, su molde y los tres primeros

- **Tarea:** `diseno-rumes`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-13 · **Última revisión:** 2026-12-13

## Petición original

> Vamos a diseñar a los Rumes, una raza de humanoides antiguos que viven bajo tierra. Tienen rasgos que recuerdan a los
> elfos (gran altura, largas orejas picudas, magia relacionada con la tarulaeza, vestimentas suaves, muy ornamentadas)
> mezclados con rasgos que recuerdan a los enanos (robustez, manos grandes y fuertes, grandes barbas, narices gruesas).
> Recuerda que deben seguir con esa estética de "juguete", piel de madera, ropajes de tela bordada (como la del mago negro
> pero sin parches), etc.
> Habrá varios NPCs pertenecientes a esta raza, no sé si merece la pena diseñar una tanda de ellos de golpe, o crear primero
> uno que nos sirva de base y luego hacer variaciones sobre ese.

## Resumen

Un **molde parametrizado** de Rume (un solo script con una tabla de variantes) y los tres primeros que salen de él: un
**anciano sabio** completo, con seis clips, y una **mujer** y un **artesano** que solo tienen el reposo y prueban que el
molde da gente distinta. Los tres se ven en la sala del trono hasta que exista su poblado (`poblado-rume`).

## Experiencia de juego buscada

- Al lado del caballero se sienten **grandes, viejos y amables**: alguien a quien apetece acercarse.
- A la distancia del juego se reconoce la raza por cuatro cosas, en este orden: altura, orejas, barba o trenzas, manazas.
- Su magia es la naturaleza **de bajo tierra** (raíces, setas que brillan, musgo), no la del bosque.

## Alcance

- **Incluye:** el molde, los tres modelos, sus clips, holguras, importación, tres escenas, su sitio provisional en la sala
  del trono, pruebas y fichas.
- **No incluye:** el poblado (tarea `poblado-rume`), diálogos, interacción, reacciones al caballero, vida o combate,
  efectos de partículas de la magia, sonidos, más variantes, ni cambios en la estatua de la diosa o en otros personajes.

## Diseño

### Rasgos de la raza (lo que el molde comparte)

| Pieza | Cómo es |
|---|---|
| Proporción | Alto y ancho: la cabeza es el 35-40 % de la altura (no el 50 %), torso largo, hombros anchos, piernas cortas pero más largas que las del caballero. |
| Cara | Rostro estándar (`kit.rostro` con `barbilla=False`: en los hombres la tapa la barba y en la mujer se leería como una boca), **sin ojos ni boca**, con una **nariz gruesa tallada**: una pieza de la misma madera, de puente ancho y punta redonda, que asoma ≈ 4 cm entre las dos sombras en L. |
| Orejas | Largas y picudas, de la misma madera, hacia fuera, algo hacia atrás y hacia arriba. Asoman entre el pelo. Rígidas. La derecha lleva un aro de cobre. |
| Manos | De madera, ≈ ×1,6 las del caballero, con cuatro dedos gruesos y redondeados. |
| Pelo y barba | En tiras (regla de la biblia), con muelles. |
| Ropa | Tela suave con trama visible, pero más fina que la arpillera del mago negro. **Sin remiendos ni jirones.** |
| Bordados | En relieve, con hilo grueso: ribetes en bajo, puños y cuello, y motivos de raíces que se ramifican y setas. |
| La llama | Todos llevan bordada en algún sitio la **llama de la diosa** (la del pedestal de la estatua). Cuenta que la estatua es obra suya. Hilo crema, **sin brillo**: el blanco que brilla es solo de la esperanza. |
| Setas | Dos o tres pequeñas, que brillan en verde azulado, crecidas en el propio personaje. |

### Los tres

| | Anciano sabio (`rume_anciano`) | Mujer (`rume_mujer`) | Artesano (`rume_artesano`) |
|---|---|---|---|
| Silueta | Alto, algo encorvado (torso 5°) | Alta, erguida, hombros algo más estrechos | Más bajo y el más ancho |
| Pelo | Blanco musgo, largo hacia atrás; coronilla despejada con diadema de cobre | Castaño; **dos trenzas enormes** que caen por delante hasta la cintura, con anillos de cobre y una seta | Corto, recogido en un moño |
| Barba | Enorme, hasta la cintura, con dos anillos de cobre y una seta | No | Corta y ancha, cuadrada |
| Ropa | Túnica hasta los pies, sobretúnica abierta, estola con la llama y mangas anchas | Vestido largo con faja ancha y capelina corta | Túnica a la rodilla, mangas remangadas, delantal de cuero y botas |
| Lleva | **Cayado** de raíz en la mano derecha, más alto que él, con setas arriba | Cesta de setas a la cadera | Maza de tallista al cinto |
| Madera | Olivo viejo, veta muy marcada | Olivo claro | Tejo, rojizo |

### El molde

Un solo script, `rume_v1.py`, con `VARIANTES: dict[str, dict]`. Añadir un Rume nuevo es añadir una entrada. Parámetros:
altura de piernas y de torso, ancho de hombros y de tronco, encorvado, escala de cabeza y de nariz, largo y ángulo de
orejas, peinado (`largo`, `trenzas`, `mono`), barba (`None`, `corta`, `larga`), ropa (`tunica_larga`, `vestido`,
`tunica_corta`), colores y accesorios. Cada pieza, una función; nada de copiar y pegar por variante.

### Paleta (valores iniciales, ajustables a ojo en el juego)

| Material | Color | Uso |
|---|---|---|
| `rume_musgo` | `#4C5A34` | túnica del anciano |
| `rume_musgo_osc` | `#3D4B2D` (aclarado: `#2F3A24` se veía negro) | sobretúnica, forros |
| `rume_crema` | `#CFC3A0` | estola, vestido de la mujer, camisa del artesano |
| `rume_liquen` | `#7C8A63` | capelina y faja de la mujer, túnica del artesano |
| `rume_hilo_cobre` | `#B0703C` | bordado de raíces y ribetes |
| `rume_hilo_crema` | `#E6DCBC` | llama de la diosa (no brilla) |
| `rume_cobre` | `#A8622F` (metal) | diadema, anillos, aro, hebillas |
| `rume_cuero` | `#4A3424` | botas, delantal, cinturones |
| `rume_pelo_viejo` / `rume_pelo` | `#C9CDB8` / `#5B3F2A` | pelo y barba |
| `rume_raiz` | `#54402C` | cayado, maza |
| `rume_seta` | `#E9D9B4` | pie y sombrero de las setas |
| `rume_seta_luz` | `#5FE0B8` (brilla) | láminas y motas de las setas |

Maderas nuevas en `Maderas.ESPECIES` (claro / veta, espaciado 0,035 m): `olivo_viejo` (`#B59A63` / `#5F4A2A`, contraste
0,75), `olivo` (`#CDB582` / `#8A6C3F`, 0,5) y `tejo` (`#B9784A` / `#6E3B22`, 0,5). Sombras de la cara: la misma madera ×0,7.
`rume_musgo`, `rume_musgo_osc`, `rume_crema` y `rume_liquen` van en `TELAS` y en `TELAS_BASTAS`, con paso 0,008 m (la trama
normal es 0,006 y la del mago negro, 0,011-0,014).

### Medidas (valores iniciales, ajustables salvo los límites)

| Parámetro | Valor | Dónde vive |
|---|---|---|
| Altura (sin cayado) anciano / mujer / artesano | 1,35 / 1,32 / 1,22 m (caballero 0,95) | `VARIANTES` |
| Pivote de piernas y torso (anciano) | z = 0,32 m (caballero 0,20) | `VARIANTES` |
| Pivote de la cabeza (anciano) | 0,50 m sobre el del torso (caballero 0,22) | `VARIANTES` |
| Hombros (anciano) | x = ±0,26, z = 0,46 sobre el torso; brazo de 0,30 m, en la **misma dirección** que el del caballero (`BRAZO_LOCAL`) | `VARIANTES` |
| Cabeza | `kit.rostro` con radio 0,20 y la escala estándar | `VARIANTES` |
| Largo de oreja | 0,20 m (mujer 0,22; artesano 0,16) | `VARIANTES` |
| Escala en el juego | 1,0: el modelo ya sale a su tamaño | `.tscn` |
| Colisión (cápsula) | alto 1,3 / 1,28 / 1,18 m, radio 0,30 m | `.tscn` |
| Triángulos | < 9.000 el anciano, < 8.000 los otros | límite, no ajustable |

Si sobran triángulos: se simplifican primero los bordados de la espalda y los anillos; orejas, nariz, manos y barba se quedan.

### Clips (24 fps, en el sitio)

| Clip | Fotogramas | Bucle | Quién | Qué hace |
|---|---|---|---|---|
| `reposo` | 48 | sí | los tres | Respira despacio; el anciano, apoyado en el cayado |
| `caminar` | 24 | sí | anciano | Paso corto y pausado; el cayado toca el suelo una vez por ciclo |
| `correr` | 16 | sí | anciano | Trote pesado, con el cayado llevado en el aire |
| `saludar` | 40 | no | anciano | Mano izquierda al pecho e inclinación lenta de cabeza y torso |
| `hablar` | 72 | sí | anciano | Cabecea y gesticula con la izquierda abierta, **al lado** de la barba y por debajo del hombro |
| `magia` | 60 | no | anciano | Levanta un palmo el cayado (1-14), golpea el suelo (18), mantiene la izquierda abierta al frente (18-44) y vuelve (60) |

- `saludar`, `hablar` y `magia` empiezan y acaban en la pose del fotograma 1 de `reposo`.
- Fotograma 18 de `magia`: ahí irán brotes y luz cuando haya efecto. Se copia a su ficha de diseño.
- Nada por encima del hombro ni por detrás de la cabeza (`arte_reglas`).

### En el juego (provisional, sala del trono)

- **Anciano:** `rume_anciano.tscn`, `Deambulante`, `vel_caminar` 0,5 y `vel_correr` 1,6 m/s, `prob_correr` 0,1,
  `radio_paseo` 1,5 m.
- **Gestos:** `Deambulante` gana `@export var gestos: Array[StringName]` (vacío por defecto) y `prob_gesto` (0,5). Al
  empezar una pausa, con esa probabilidad hace uno al azar y no echa a andar hasta acabarlo. De un gesto en bucle
  (`hablar`) se reproduce una vuelta. Con la lista vacía nada cambia para los demás.
- **Mujer y artesano:** `rume_mujer.tscn` y `rume_artesano.tscn`, con un script nuevo, `figurante.gd` (`Figurante`,
  `StaticBody3D`, capa `NEUTRALES`, cápsula): reproduce `reposo` en bucle, con desfase al azar. No pasean: no traen
  `caminar` ni `correr`, que `Animador` necesita.
- Los tres, en un nodo nuevo `Rumes` de `demo.tscn`, en huecos libres de la sala del trono y sin tapar el pasillo central.
- El brillo de las setas es solo del material: sin `OmniLight3D` en los personajes.

### Casos límite

- En pausa, los tres se quedan quietos (`process_mode` heredado).
- No reciben golpes ni se pueden fijar, como los demás deambulantes.
- El caballero choca con ellos y no puede subirse encima de un salto (miden 1,18 m o más; el salto alcanza 1 m).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cómo abordar la raza | Uno completo + 2 variantes del mismo molde | Solo uno (no prueba el molde); tanda de 3-4 animados (si cambia la base se rehacen todos) | Álvaro |
| Proporción | ×1,4, alto y ancho | ×1,2 (apenas se nota); ×1,7 (pierde el estilo) | Álvaro |
| Tema | Raíz y seta luminosa, musgo, crema y cobre | Cristal y plata; otoño ámbar (se acerca a la brasa del mago negro) | Álvaro |
| Primer Rume | Anciano sabio | Rume corriente; artesano | Álvaro |
| Variantes | Mujer y artesano, solo con `reposo` | Quietas (parecerían estatuas); con marcha (más holguras que medir) | Álvaro |
| Mujeres | Sin barba, trenzas enormes en su sitio | Barba trenzada; melena suelta | Álvaro |
| Clips del anciano | Básicos + saludar, hablar y magia | Solo básicos | Álvaro |
| La estatua de la diosa | Es obra de los Rumes; llevan su llama bordada | Sin relación | Álvaro |
| El poblado | Tarea aparte, `poblado-rume`, después de esta | Una sola tarea por fases | Álvaro |
| Cómo se consigue la altura | Pivotes propios, más separados | Escalar el muñeco (como el rey): sale un gigante cabezón | Claude |
| Bordado | Geometría fina con la misma piel que la tela | Dibujarlo en un sombreador: no hay UV y se deslizaría sobre la tela al moverse | Claude |
| Ojos | Ninguno | Que brillen: en la biblia es señal de corruptos y criaturas | Claude |
| Gestos en `Deambulante` | Lista opcional | No usarlos todavía: no se verían en el juego | Claude |

## Impacto en lo existente

- **Biblia de arte:** pide la cabeza al 50 %. Se añade a los Rumes como segunda excepción, junto a las esculturas. La nariz
  tallada es propia de la raza: `kit.rostro` no cambia.
- **Medidas fijas en `animaciones_v3.py`**, pensadas para el cuerpo del caballero: la cápsula de la pierna en
  `colision_faldon()` (largo 0,15, radio 0,09) pasa a leerse de `MEDIDAS` con **el valor actual por defecto**. Revisar
  igual `SUELO_FALDON`, `radio_tronco()` (usar `tronco_perfil`) y `colision_capa()`.
- **`CORTE`** supone un personaje por script. Los `rume_*` necesitan su rama, como la realeza: carpeta `rume`, módulo
  `rume_v1`, variante = nombre, `ARCHIVO = rume_<x>_v1_animado.glb`.
- **`ANIMS`:** los clips nuevos se exportan solo para `rume_anciano` y van **antes de `rodar`**. Si se separan en un archivo
  propio como `clips_mago_negro.py`, hay que generalizar la rama de `CLIPS_PROPIOS`, que hoy solo admite al mago negro.
- **Los `.glb` de los demás personajes no se regeneran** y sus poses no cambian.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/personajes/rume/rume_v1.py` (nuevo) | `VARIANTES`, `pivotes()`, `rigs()`, `medidas()`, `construir(variante)`, `CLIPS` por variante, `MUELLES` (`rig_barba`, `rig_trenzas`), vistas y comparativa |
| `arte/personajes/rume/clips_rume.py` (nuevo, si se separan) | `saludar`, `hablar`, `magia` |
| `arte/personajes/caballero/animaciones_v3.py` | Rama `rume_*`, `TELA_SI`, medidas con valor por defecto, clips |
| `arte/personajes/caballero/comprobar_choques.py` | Pares de los Rumes (ver «Arte y sonido») |
| `arte/exportados/rume_*/`, `arte/previews/rume/` (nuevos) | `.glb`, vistas y hojas |
| `juego/arte/rume/` (nuevo) | Los tres `.glb`, con `importar_personaje.gd` en su `.import` |
| `juego/arte/maderas.gd` | Tres especies, tres personajes, telas |
| `juego/scripts/personajes/deambulante.gd` | `gestos`, `prob_gesto`; `_ready()` (pasarlos a `Animador`) y `_parar()` |
| `juego/scripts/personajes/figurante.gd` (nuevo) | `Figurante` |
| `juego/escenas/rume_anciano.tscn`, `rume_mujer.tscn`, `rume_artesano.tscn` (nuevas), `demo.tscn` | Escenas y nodo `Rumes` |
| `juego/pruebas/unitarias/prueba_rumes.gd` (nueva), `juego/pruebas/guiones/trono.gd` | Ver «Pruebas» |
| `docs/rumes.md` (nuevo), `docs/biblia_arte.md` | Ficha de la raza; proporciones, maderas y paleta |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/arte_reglas.md`, `arte.md`, `personajes.md`, `pruebas.md` y
  `herramientas.md`; `ia/conocimiento/mecanicas/npc.md`; `docs/mago_negro.md`, `docs/sacerdote.md` (báculo, estola),
  `docs/realeza.md` (pelo, tela, muelles) y `docs/biblia_arte.md`, «Rostros» y «Maderas».
- **Actualizar o crear al terminar:**
  - `mecanicas/npc.md`: los Rumes, los gestos y `Figurante`. Palabras clave: rume, raza, anciano, artesano, orejas, barba.
  - `mecanicas/niveles_demo.md`: quién hay en la sala del trono.
  - `estructura/arte.md`, `personajes.md`, `escenas.md`, `pruebas.md`, `documentacion.md`: archivos nuevos.
  - `estructura/arte_reglas.md`: lección sobre cuerpos con otras proporciones en los clips del caballero.
  - Los dos índices: palabras clave nuevas.
- **Corregido durante el refinado:** nada.

## Arte y sonido

- **Referencias en el repo:** acabado de tela y madera, `arte/previews/mago_negro/en_el_motor.png`; barba y pelo en tiras,
  `arte/previews/realeza/rey_frente.png`; prenda larga con estola, `arte/previews/sacerdote/sacerdote_frente.png`.
  No hay imagen de los Rumes: manda el texto de «Diseño».
- **Holguras (≥ 0, con las mallas deformadas):** manos, mangas y cayado frente a cabeza, nariz, **orejas**, barba o trenzas
  y tronco; barba o trenzas frente al tronco; cayado-suelo; tela-piernas; bajo-suelo; orejas-hombros al girar la cabeza.
- **Sonidos:** ninguno.

## Plan de implementación

1. **Anciano quieto.** Molde y anciano sin clips. Vistas `frente`, `cara`, `juego` (35°), `espalda` y comparativa con el
   caballero, el rey y el mago negro. **Parada: enseñárselo a Álvaro y no seguir hasta que lo apruebe.**
2. **Mujer y artesano quietos**, solo con entradas en `VARIANTES` y piezas nuevas. Vista de los tres juntos.
   **Segunda parada.**
3. Rama en `animaciones_v3.py`, muelles y `reposo` de los tres. Comprobar que los demás personajes no cambian.
4. `caminar` y `correr`; después `saludar`, `hablar` y `magia`.
5. Holguras y hojas de fotogramas. **Tercera parada: los clips.**
6. Copiar a `juego/arte/rume/`, maderas y telas, importar. Captura en el motor con la luz del juego.
7. `gestos`, `Figurante`, las tres escenas y el nodo `Rumes`. Pruebas.
8. Fichas de diseño, biblia y conocimiento.
9. `pruebas.bat` en verde.

## Criterios de aceptación

- [x] **CA1** — Álvaro aprueba el anciano quieto · *Cómo se comprueba:* vistas del paso 1
- [x] **CA2** — Álvaro aprueba a los tres juntos: misma raza, tres personas · *Cómo se comprueba:* vista del paso 2
- [x] **CA3** — El anciano mide 1,35 m ± 3 cm y su cabeza es el 35-40 % de la altura · *Cómo se comprueba:* medida en Blender → 1,341 m y 35 %
- [x] **CA4** — A tamaño de juego se distinguen orejas, barba o trenzas y manos · *Cómo se comprueba:* captura en el motor; lo valida Álvaro → visto bueno de Álvaro (2026-12-13)
- [x] **CA5** — Triángulos dentro del límite · *Cómo se comprueba:* `kit.tri_count` → 8.894 / 7.978 / 7.692
- [x] **CA6** — Los clips existen con su duración, cada variante solo los suyos, y los gestos enlazan con `reposo` · *Cómo se comprueba:* `prueba_rumes.gd` → `prueba_rumes`
- [x] **CA7** — Todas las holguras ≥ 0 · *Cómo se comprueba:* `comprobar_choques.py -- personaje rume_<x> <clips>` → `holguras.txt`: todas ≥ 0
- [x] **CA8** — Los demás personajes no cambian · *Cómo se comprueba:* holguras de `rey`, `sacerdote`, `hechicero_oscuro` y `mago_negro`, iguales antes y después del cambio → holguras idénticas antes y después
- [x] **CA9** — Piel de madera y telas con trama en el juego · *Cómo se comprueba:* `prueba_acabado_personajes` y captura → `prueba_acabado_personajes` y `arte/previews/rume/juego/`
- [x] **CA10** — El anciano pasea y hace los tres gestos sin salir de la sala; la mujer y el artesano respiran en su sitio · *Cómo se comprueba:* guion `trono` → guion `trono`
- [x] **CA11** — Álvaro aprueba los clips · *Cómo se comprueba:* hojas del paso 5
- [x] **CA12** — `pruebas.bat` en verde · *Cómo se comprueba:* `juego/pruebas/resultado.txt` → TODO BIEN, 0 fallos

## Pruebas

- **Nueva:** `prueba_rumes.gd` (clips, duraciones, enlaces, altura del modelo). `trono` comprueba a los tres.
- **Se romperá a propósito:** exportar el anciano sin `magia`; mover un brazo en el último fotograma de `saludar`; dejar
  `gestos` vacío; quitar el bucle de `reposo` en `Figurante`.
- **Ya existentes que lo vigilan:** `prueba_acabado_personajes`, `prueba_escenario` (acabado de los `.glb`),
  `prueba_conocimiento`.

## Riesgos

- **Barba y manos** (el mayor): la barba llega a la cintura y las manos son grandes. Los gestos van por fuera de ella; si
  no hay holgura, se acorta la barba antes que el gesto.
- **Clips heredados en un cuerpo distinto:** `caminar` y `correr` están hechos para piernas de 20 cm. Si los pies patinan,
  ajustar `zancada` y las velocidades de la escena.
- **Bordado que se lee como ruido** a distancia de juego: pocos motivos y grandes.
- **Verde musgo sobre suelo con musgo:** comprobar la silueta en el paso 6 y aclarar la túnica si se pierde.
- **Sala del trono llena:** ya pasean ocho. Es provisional; si se estorban, reducir `radio_paseo`.

## Preguntas abiertas

- Ninguna que cambie lo que se construye.

## Historial

- 2026-12-13 — creada. El poblado pedido por Álvaro se separa en `poblado-rume`.
- 2026-12-13 — aprobada por Álvaro.
- 2026-12-13 — implementada. CA4 validado por Álvaro.
