# Estructura: arte (`arte/` y `juego/arte/`)

> Modelos y animaciones como código (Python sobre Blender), lo exportado y cómo entra en Godot. **Palabras clave:**
> Blender, modelo, animación, clip, kit, glb, exportar, importar, render, vistas, GIF, holguras, sombreador, textura,
> madera, muelles, tela, tabas, cuerno, empujar, atrezo, mago negro, mago enemigo, hechicero, estatua, diosa, piedra tallada.

**Antes de tocar un modelo o una animación, lee [arte_reglas](arte_reglas.md).** Blender:
`C:\Program Files\Blender Foundation\Blender 5.3\blender.exe` (abajo, `blender`).

## Fuente: `arte/` (Python; la fuente de verdad, nunca los `.glb`)

### `arte/kit/`
- `kit.py` (778 l.): biblioteca de modelado por código: primitivas (`box`, `cylinder`, `sphere`, `prism`, `tube` (`estable=True` si la curva es cerrada),
  `anillo`, `band`), materiales y paleta (`material`, `srgb`), suavizado (`suavizar`), piezas comunes (`armadura`,
  `piel`, `rostro`, `pincelada`, `placa_cabeza`), tela y pelo con muelles (`faldon`, `manga`, `capa_larga`,
  `cabellera`, `tiras_pelo`, `pesos_banda`), cámaras y render (`setup_preview`, `camera`, `render`), `tri_count`.
  Una pieza que sirve para más de un personaje va aquí.
- `huella.py`: hash de un modelo para comprobar que una refactorización no lo cambia.
- `hoja_png.py`: junta los PNG de una carpeta en una hoja de contactos con el Python de Blender (sin Pillow): `blender -b --python arte/kit/hoja_png.py -- <carpeta absoluta> <salida.png> [columnas]`. Con las variables `SOLO=<clips>` (sin exportar, ≈ 6 s), `PASO`, `ELEV`, `RES`, `ESCALA` y `AZIMUT` de `animaciones_v3.py` sirve para iterar un clip.
- `gif.py`: GIF de vista previa (necesita Pillow, que no está instalado; alternativa: `utilidades/hoja_fotogramas.gd`).

### `arte/personajes/caballero/` (el muñeco base que comparten casi todos)
- `caballero_v3.py`: el caballero (modelo, penacho `penacho()`, capa con esqueleto).
- `animaciones_v3.py` (1700 l.: **nunca entero**): todos los clips de todos los personajes del muñeco (el protagonista, además, los del despertar: `despertar`, `levantarse_dificil`, `cojear`, `lamentar`, sin armas, medidos con `comprobar_choques.py` como los del memorial); lista `ANIMS`
  (el orden importa: ver lecciones), muelles por personaje (`MUELLES`), medidas (`medidas()`), modos `render` y
  `personaje <nombre>`.
- `comprobar_choques.py` (743 l.): holguras fotograma a fotograma (control de calidad obligatorio).
- `fundas.py`: copias de las armas a la espalda («cruz baja»).
- `hechicero_v2.py`: túnica de mago del protagonista (la que usa el juego). `hechicero_v1.py`: el mago enemigo o «mago negro»
  (`docs/mago_enemigo.md`): exportado en `arte/exportados/mago_enemigo/`, fuera del juego y sustituido por `mago_negro`.
- El esqueleto de espada suma sus clips del descenso desde `esqueleto/clips_esqueleto.py` (tarea `clips-esqueleto-descenso`):
  `filas()` los mete en `ANIMS` antes de `rodar`; sus constantes `F_…`, `SIN_ARMAS`, `TRONCO_DIST` y `preparar_render()`
  (armas en el suelo, cuerno y sustitutos de tronco y tabas en los renders). Holguras: `medir_sin_armas()` y
  `medir_golpe()` de `comprobar_choques.py`.
- `historico/`: versiones antiguas (no se usan; no leer).

### Otros personajes (`arte/personajes/<nombre>/<nombre>_v1.py`)
Todos sobre el mismo muñeco y medidas que el caballero; sus clips salen de `animaciones_v3.py -- personaje <nombre>`.
- `esqueleto/atrezo_esqueleto_v1.py`: `montar()`/`exportar()` de `atrezo_esqueleto_v1.glb` (espada clavada, escudo apoyado
  y cuerno); usa `_espada()` y `_escudo()` de `esqueleto_v1.py`.
- `aldeano/aldeano_v2.py` (tarea `mejorar-aldeanos`): los 12 tipos del poblado (`VARIANTES`, `TOCADOS`, `UTENSILIOS`); vistas con `-- <tipo>` en `arte/previews/aldeano/` (`hoja_plantel_v2.png`, `con_realeza.png`). Sustituirá a `aldeano_v1.py`.
- `aldeano/clips_aldeano.py` (tarea `mejorar-aldeanos`): clips propios de los 12 tipos (`anims(A)`; `OFICIO` = los de cada tipo, `COMUNES`, `F_GOLPE`); los carga `animaciones_v3.py -- personaje aldeano_<tipo>` (`ALDEANOS_V2`) y exporta `aldeano_<tipo>_v1_animado.glb`.
- `esqueleto/esqueleto_v1.py` (variantes: espada, `arquero`, sin escudo, mago),
  `realeza/realeza_v2.py` (`rey`, `rey_oscuro`, `reina`, `reina_oscura`; v2 de `mejora-modelos-realeza`, 15.000 triángulos, `DETALLE` 4; `realeza_v1.py` queda de referencia: `ARTE_V1=1` en `animaciones_v3.py`/`comprobar_choques.py` construye la v1 para comparar holguras), `capitan/capitan_v2.py` (v2 de `mejora-modelos-realeza`: el cuerpo heredado del caballero se construye con `DETALLE_CUERPO` 2,0 para caber en 16.000; `capitan_v1.py` queda de referencia),
  `sacerdote/sacerdote_v2.py`, `curandero/curandero_v2.py` (v2 de `mejora-modelos-realeza`; de referencia quedan `sacerdote/sacerdote_v1.py` y `curandero/curandero_v1.py`), `hechicero_oscuro/hechicero_oscuro_v1.py`.
- `mago_negro/mago_negro_v1.py` (modelo del mago negro v2, minijefe; `docs/mago_negro.md`) y
  `mago_negro/clips_mago_negro.py` (sus 16 clips propios, `anims()`; `tras_claves()` fija el sombrero de la derrota en el
  mundo y `tras_hornear()` saca `sombrero_caido_v1.glb`). Aún sin escena ni IA.
- `rume/rume_v1.py` (molde de la raza Rume; `DETALLE` y modo `-- contar`: tabla `VARIANTES`, `construir()`, `medidas()`, `MUELLES`; `docs/rumes.md`) y
  `rume/clips_rume.py` (sus clips propios, `anims()`; `tras_claves()` apoya las botas y lleva el cayado por su contera).
  Cuerpo con otras medidas que el del caballero.
- Su ficha de diseño está en `docs/<nombre>.md` (ver [documentacion](documentacion.md)).

### Escenario (`arte/escenario/`)
- `estatua_diosa/estatua_diosa_v1.py` (estatua de la diosa, `docs/estatua_diosa.md`: `construir()`, `medir()` con sus
  propios cruces, `fundir()` con la oclusión en el color de los vértices). La diosa es **Elanda**.
- `estatua_diosa/variantes_estatua.py`: variantes `musgo` y `rota` de Elanda (`aplicar()`; `CORTE` en diagonal,
  `_superficie_partida()`, `CAIDA` = dónde cae cada trozo, máscara de musgo en el verde del color de vértice).
- `estatua_diosa/naturaleza_estatua.py`: las plantas de `musgo` (`invadir()`: enredaderas, colgantes, raíces,
  maleza y cojines de musgo); sus colores en el juego, `EstatuaDiosa.PLANTAS`.
- `poblado_rume/poblado_rume_v1.py` (piezas del poblado Rume: `PIEZAS`, una función por pieza, `raiz()`, `fundir()`; paredes,
  túnel y pasarela van modeladas en su sitio con `P(x, alto, z)` de Godot; la planta, la misma que `PobladoRume`).
- `poblado/poblado_v1.py` (kit de decorado de aldeas, tarea kit-poblado: `PIEZAS` con su tope de triángulos, clase `Pieza` (formas y color por vértice), `medir()`, `hoja()`; exporta `poblado_<id>_v1.glb` y lo copia a `juego/arte/poblado/`; sombreador `juego/arte/shaders/poblado.gdshader`).
- `drazgo/drazgo_v1.py` (kit drazgo, `docs/drazgos.md`: `PIEZAS`, una función por pieza, `construir()`, `medir()`, `hoja()`;
  admite ids o `hoja` como argumentos) y `drazgo/tallas.py` (las formas compartidas: `sillar()`, `dovela()`, `fuste()`,
  `carnero()`, `emblema()`, `friso()`, `PALETA`). Exporta `drazgo_<id>_v1.glb`. Los **grabados** salen de
  `docs/niveles/tutorial_03_grabados.json` (`tallas.leer_motivo()`, `tallas.relieve()`): cambiar el JSON y regenerar
  (`-- grabado_g3_diosa_luna`) cambia el `.glb`; los `saliente_cm` del JSON son los definitivos (`ESCALA_SALIENTE` = 1).
  Piezas monumentales: `muro_monumental()`, `contrafuerte_monumental()`, `media_columna()`, `pila_ritual()`,
  `circulo_ritual()` (con `anillo_plano()`, `prisma_plano()`, `contorno_luna()`). `hoja()` acepta `muro+grabado`.
- `drazgo/sello.py` (tarea `kit-drazgo-sello`, tutorial 04; `drazgo_v1.py` solo lo registra en `PIEZAS`): `cristal_drazgo()`
  (bipirámide hexagonal con el origen en su centro; materiales `drazgo_cristal_nucleo` y `_aristas`, con `emit`),
  `pedestal_alto()` (nodo `Cristal` a 3,6 m), `puerta_losa_grande()` (nodos `Marco`, `Losa`, `SelloIzq`, `SelloDer`, vacío
  `CentroSello`; cada malla lleva la propiedad `nodo` y `NODOS` se lo pasa a `fundir(nombre, nodos)`),
  `relieve_baston()` (panel de 2,4 × 1,6 m con el motivo de `docs/niveles/tutorial_04_relieve.json`, leído con
  `tallas.leer_motivo(id, fichero)`; cambiar el JSON y regenerar `-- relieve_baston` cambia el `.glb`) y las
  balaustradas `balaustrada_entera_2`, `_huecos_2`, `_caida_2`. Hoja de vistas: `-- hoja_sello` →
  `arte/previews/drazgo/hoja_sello.png`. `poblado_rume_v1.fundir(nombre, nodos=None)` admite nodos con origen propio.
- `trono/trono_v1.py` (los dos tronos), `memorial/memorial_v1.py` (túmulo), `armas_rotas/armas_rotas_v1.py`
  (trozos de la espada y el escudo del caballero).

- `lordania/panoramica.py` + `lordania/siluetas.json` (tarea `arte-panoramica-lordania`, telón del tutorial 04): maqueta
  low-poly de Lordania vista desde el mirador. Los rumbos y capas salen de `docs/niveles/tutorial_04_panoramica.json`
  (cambiar un rumbo y volver a ejecutar mueve el lugar); la **forma** (cresta por capa, paleta, neblina, lugares, cintas,
  luces) vive en `siluetas.json`. Rumbo 0° = norte, positivo al este; cámara en el origen; Cycles CPU de noche.
  Salidas en `juego/arte/panoramica/`: `c2..c5.png` (RGBA 4096×1024, −120°…+75°, cilindro verdadero: filas lineales en
  tan(elevación), borde inferior −15°), `aullido.png` (capa aparte con alfa) y `luces.json` (datos para sprites de Godot:
  `id`, `capa`, `rumbo`, `elevacion`, `color`, `radio_px`, `intensidad`, `titila`, `periodo`; `tipo: humo` para el humo).
  Funciones: `cordillera()` (campo de altura polar con ruido ridged cizallado + color por cara), `hacer_el_cresta()`
  (los picos/lugares modifican la cresta), `lugar_*` (un constructor por tipo de lugar: ciudad, castillo, puertas,
  catedral, atalaya, costa, cementerio, poblado, plaza), `renderizar_capa`, `renderizar_aullido` (numpy),
  `escribir_luces`, `compuesto`/`encuadres` (hoja en perspectiva A/B/C), `comprobar`.
  Comandos: `blender -b --python arte/escenario/lordania/panoramica.py -- capa C2 C3 C4 C5 AULLIDO` ·
  `-- hoja C2 C3 C4 C5 AULLIDO` · `-- encuadres` · `-- comprobar`. Vistas en `arte/previews/lordania/`.

### Resultados
- `arte/exportados/<nombre>/`: `.glb` generados (resultado, no fuente). `anterior/`: versión previa pendiente de aprobar.
- `arte/previews/<nombre>/`: hojas de vistas, GIFs e informes (`fotogramas/` no se versiona).

## En el juego: `juego/arte/`
- `juego/arte/panoramica/`: salidas de `arte/escenario/lordania/panoramica.py` (capas `c2..c5.png`, `aullido.png`, `luces.json`). Las usan `TelonPanoramica` (`c<N>.png`, `aullido.png`) y `MapaPanoramica.luces()` (`luces.json`), tarea `arreglo-panoramica`.
- `juego/arte/<personaje>/`: copia del `.glb` (Godot solo importa lo que está dentro del proyecto). Carpetas:
  `caballero`, `esqueleto`, `arquero`, `esqueleto_sin_escudo`, `esqueleto_mago`, `aldeano`, `realeza`, `trono`,
  `capitan`, `sacerdote`, `curandero`, `hechicero_oscuro`, `mago_negro`, `rume`, `memorial`, `armas_rotas`, `estatua_diosa`, `poblado_rume`, `drazgo`.
- `importar_personaje.gd`: script de importación de cada `.glb` de personaje (en su `.import`:
  `import_script/path`). Da acabado a los materiales: grano, poro, madera y tejido. Un `.glb` nuevo tiene que llevarlo.
  Los de `PresupuestoTriangulos.ASIGNACION` salen además fundidos. Cambiar este script, `fundir_personaje.gd` o
  `maderas.gd` **no reimporta** los `.glb`: hay que tocar sus `.import` (p. ej. `nodes/root_name`), sin ningún editor de
  Godot abierto en esa carpeta (reimportaría con el script que tenga cargado).
- `fundir_personaje.gd` (tarea `fundir-personajes`; **entrada:** `fundir()`, `_grupo()`, `_grupo_caballero()`, `_datos()`,
  `_fundir_tela()`): funde un personaje en pocas mallas con `personaje_comun.tres`.
  - Las partes animadas son huesos de `Huesos`, cada una con su `BoneAttachment3D`; la raíz del muñeco sigue siendo un
    nodo (un hueso y un nodo no aplican igual la escala de «rodar»).
  - Una malla por grupo (lo que se oculta o se busca va aparte) y una o varias de solo sombra (`sombra_unida*`).
  - Sueltas: `escudo_borde` y `baston_cristal` del caballero (se les cuelgan cosas); `fundas` sigue siendo nodo.
  - Color y acabado viajan en el vértice. A un personaje se le cambia por instancia: `tinte_ropa` (vecinos, capa y
    penacho), `apagar_tela` (refugiado), `caido` (cuerpos). Un `Color` por instancia llega al sombreador ya en lineal.
  - Lo que brilla conserva su material.
- `presupuesto_triangulos.gd` — `PresupuestoTriangulos`: la directriz de triángulos por categoría (protagonista 20.000, jefe 18.000, realeza 16.000, común 12.000; tope duro y suelo del 85 %), qué `.glb` es de cada una, `PENDIENTES` (cotas provisionales de lo aún sin rediseñar) y `conjuntos()` (mide un `.glb` ya importado; el protagonista cuenta coraza y túnica por separado). Prueba: unitaria `prueba_salud`.
- `maderas.gd` — `Maderas`: tabla de qué madera lleva cada personaje (datos y consulta pura),
  qué materiales son tela (`TELAS`) y cuáles de trama gorda (`TELAS_BASTAS`). Cambiarla no reimporta
  los `.glb` por sí solo. Pruebas: unitaria `prueba_modelos`.
- `texturas/`: `grano`, `poro`, `ruido`, `relieve_n`, `tejido`, `hebras` (pelo de rey y reina: `Maderas.PELOS`; las genera `utilidades/generar_texturas.gd`).
- `shaders/`:
  | Sombreador | Para qué |
  |---|---|
  | `escenario.gdshader` | Acabado del escenario de la demo, pintado desde la posición en el mundo |
  | `no_tapar.gdshaderinc` | Común: lo que tapa al caballero se vuelve transparente |
  | `suelo_tutorial.gdshader` | Suelo del tutorial: musgo, tierra, losas (misma cuenta que `MapaTutorial.azar_losa`) y barro |
  | `agua.gdshader` | Agua alrededor de las ruinas |
  | `hierba.gdshader` | Matas y flores que se mecen |
  | `copa.gdshader` | Troncos y copas del bosque del tutorial (MultiMesh) |
  | `esparcido.gdshader` | Piedrecitas, hojas y matas esparcidas |
  | `raiz.gdshader` | Madera viva del poblado Rume: raíces y tablas (veta por UV), suelo con anillos de tocón y roca; venas de savia que laten (`a_la_vena()`, `brillo_savia()`) |
  | `piedra_ruina.gdshader` | Piedra vieja del santuario (escalones y muro de contención): color por vértice, grietas y musgo en coordenadas de mundo |
  | `piedra_tallada.gdshader` | Piedra de escultura (estatua de la diosa): dibujo en coordenadas del modelo, musgo solo abajo; `musgo_pintado` y `grietas_extra` para las variantes (0 en la original) |
  | `madera.gdshader` | Piel de madera y huesos de boj, antes de fundir |
  | `personaje_comun.gdshader` | El material de todos los personajes fundidos: calca `acabar()` y `madera.gdshader` leyendo del vértice. Si cambia uno, cambiarlo aquí |
  | `madera_decorado.gdshader` | Madera del decorado del tutorial |
  | `liso.gdshader` | Un solo color (greybox, puente…) con `no_tapar` |
  | `arcano.gdshader` | Vista arcana (`ConjuntoArcano`): piedra fantasma turquesa y violeta que fluye, formándose como niebla desde un origen del mundo (`progreso`, `origen`, `alcance`); con `suelo` = 1, losas de Voronoi, niebla debajo y fondo deformado (textura de pantalla y profundidad); UV2 = jirones y reborde (`RuinaArcana`); ruido de gradiente (el de valores deja manchas cuadradas); con `no_tapar` |
  | `silueta_arcana.gdshader` | La silueta de un dormido delatado (`MarcaDelatora`): turquesa sumada, sin prueba de profundidad, con más luz en el contorno de cada hueso y un pulso de 2 s; `presencia` por instancia |
  | `lona.gdshader` | Telas del decorado del campamento (lona de las tiendas, paño del estandarte): trama de tafetán (`tejido.png`) en triplanar a 1,4 m / 0,9 m por textura (un hilo cada 44 / 28 mm: se lee a la cámara), costuras cada 0,7 m, manchas de `ruido.png` y pie más oscuro (`rozadura`); doble cara y `no_tapar`. Lo monta `DecoradoTutorial._mat_lona()` |
  | `sombra_foso.gdshader` | Pasada a pantalla completa que oscurece la sala del foso antes de entrar (`SombraFoso`) |
  | `pared_foso.gdshader` | Paredes del foso del santuario: sillares en penumbra junto al borde que se funden a negro (`DecoradoRuinas._paredes_foso`) |
  | `luces_lejanas.gdshader` | Las luces del poblado y otros lugares de la panorámica (`Panoramica`): billboards aditivos en un `MultiMesh`, color por instancia (el alfa es la intensidad) y titileo con fase y frecuencia en `INSTANCE_CUSTOM` (frecuencia 0 = fija); `fog_disabled` (la niebla las teñía de azul) |
  | `aullido.gdshader` | El Aullido sobre la Catedral (`Panoramica`): la forma es `aullido.png` (uniform `forma`), retorcida en torbellino alrededor del ojo (uniforms `centro`, `radio_grados`, `giro`), ondulada y «respirando» por dos capas de ruido en sentidos opuestos, con relámpagos (`relampago`); `fog_disabled` |
  | `cinta.gdshader` | Cinta del túmulo que ondea |
  | `desaturar.gdshader` | Desaturado de pantalla (cine) |
  | `vineta.gdshader` | Viñeta de los bordes |
- **Mecánicas:** [acabado_visual](../mecanicas/acabado_visual.md).

## Comandos (desde la raíz del repo)
```bash
blender --background --python arte/personajes/caballero/caballero_v3.py          # modelo + 2 vistas
blender --background --python arte/personajes/caballero/animaciones_v3.py        # .glb con todos los clips (caballero + hechicero)
blender --background --python arte/personajes/caballero/animaciones_v3.py -- render combo defender   # fotogramas
blender --background --python arte/personajes/caballero/animaciones_v3.py -- render mago lanzar      # con la túnica
AZIMUT=190 blender --background --python arte/personajes/caballero/animaciones_v3.py -- render mago correr   # desde otro lado
blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje <nombre>      # .glb de otro personaje
#   <nombre>: esqueleto, arquero, esqueleto_sin_escudo, esqueleto_mago (+ conjurar), mago_enemigo, aldeano_<tipo> (granjero, lenador, panadera, herrero, pescador, pastora, anciana, nino, nina, mercader, tabernera, guardia),
#   rey, rey_oscuro, reina, reina_oscura, capitan, sacerdote, curandero, hechicero_oscuro, mago_negro,
#   rume_anciano, rume_mujer, rume_artesano
blender --background --python arte/personajes/caballero/comprobar_choques.py -- defender rodar            # holguras del caballero
blender --background --python arte/personajes/caballero/comprobar_choques.py -- personaje <nombre> <clips>  # holguras de otro
blender --background --python arte/personajes/caballero/hechicero_v2.py          # vistas del hechicero (v2)
blender --background --python arte/personajes/caballero/hechicero_v1.py -- enemigo   # vistas del mago enemigo (v1)
blender --background --python arte/personajes/caballero/fundas.py                # vistas con las armas a la espalda
blender --background --python arte/personajes/esqueleto/esqueleto_v1.py -- arquero    # vistas (igual: aldeano_v2.py -- granjero,
                                                                                      # realeza_v2.py rey reina, capitan_v1.py…)
blender --background --python arte/escenario/trono/trono_v1.py                   # vistas y .glb de los tronos (igual: memorial_v1.py, estatua_diosa_v1.py, poblado_rume_v1.py)
blender --background --python arte/escenario/poblado/poblado_v1.py                 # kit de poblado: .glb (también a juego/arte/poblado/) y hoja
blender --background --python arte/kit/huella.py -- realeza/realeza_v2 rey reina # huella: ¿cambió el modelo?
blender --background --python arte/escenario/estatua_diosa/estatua_diosa_v1.py -- variante rota   # o musgo (Elanda)
```
Tras regenerar un `.glb`: copiarlo a `juego/arte/<personaje>/` y lanzar Godot con `--import`
(ver [herramientas](herramientas.md)).
