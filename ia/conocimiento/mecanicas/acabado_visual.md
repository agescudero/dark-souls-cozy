# Acabado visual — mecánica (presentación)

> Cómo se ve el juego: texturas de ruido, madera y tejido de los personajes, sombreadores del escenario, luz y paleta
> sombría, atmósfera nocturna del tutorial. **Palabras clave:** acabado, textura, grano, poro, relieve, madera, veta,
> barniz, tejido, sombreador, shader, escenario, agua, hierba, luz, sombra, niebla, atardecer, paleta, viñeta, no tapar,
> penumbra, raíces, setas, subterráneo, savia, venas, latido, bioluminiscente, copos.

## Qué hace (para el jugador)
- Todo se genera por código, sin pintar a mano ni UV.
- **Personajes:** manchas suaves y poro fino, bultos en la luz y algo de contorno. La piel visible (realeza, corte,
  aldeanos) y las sombras de la cara son **madera tallada y barnizada**, cada personaje de su especie; los huesos de
  los esqueletos son boj; las telas llevan una trama de tejido (también la lona de las tiendas de campaña y el paño del estandarte, sombreador `lona`, con costuras) y el pelo de rey, reina y la barba del curandero, hebras (`hebras.png`).
- **Escenario de la demo:** sillares con juntas, musgo, humedad, hierba, adobe, tablas con veta, tejas con verdín;
  agua oscura con espuma, islotes, árboles, matas que se mecen.
- **Luz «más Dark Souls»:** atardecer con un sol cálido bajo como única nota cálida; ambiente gris azulado, SSAO
  fuerte, saturación 0,8, contraste 1,12; viñeta en los bordes.
- **Tutorial:** noche con niebla volumétrica, haces de luna, luces cálidas con parpadeo (nunca blancas: el blanco es
  de la esperanza), brasas, luciérnagas y niebla en el arroyo.
- **Santuario de noche (tramo 2):** kit drazgo, Elandas con musgo y rotas, raíces, hiedra y árboles entre losas; la luz guía
  (haces sobre las Elandas, braseros hacia delante, luciérnagas por el camino principal tras la plaza; la cornisa de D2 no lleva). Cuanto más se sube, menos niebla. Antes de
  entrar en la sala del foso se ve cada 3 s un fogonazo naranja o violeta; los magos se iluminan de violeta al conjurar.
- **Pasillo y escalinata del tramo 3:** muros del kit con una hornacina, raíces, hiedra y musgo por los bordes, losas levantadas, sillares caídos, polvo en dos lunas sin sombra, chispas en la antorcha y luciérnagas fuera del pretil.
- **Cámara de la llama de noche (tramo 3):** muros de 5 m del kit con los cinco grabados, contrafuertes, media columna, pila y círculo de diez lunas en el suelo; un haz de luna con sombra sobre la pila, cuatro braseros sin sombra (naranja, violeta en las fases 3 y 4, naranja débil al caer el jefe), antorcha del recodo y un resplandor blanco azulado que late en lo alto de la escalinata y se apaga con la llama de la pila. Raíces sobre los muros, hiedra en los bordes de G1 y G4 (nunca sobre el grabado), losas levantadas junto a los muros y un derrumbe fuera del arco; el suelo de la pelea, limpio. Motas blancas sobre la pila y luciérnagas tras el arco.
- **Escaleras del santuario:** las rampas se ven como escalones de piedra (`EscalerasRuinas`) y se pisan como rampas. El muro de contención es una ruina (`MuroRetenRuinas`).
- **Poblado Rume:** penumbra según por dónde va el caballero por el túnel (si se para, la luz también), setas verde azuladas y
  ventanas ámbar; una niebla negra tapa el agua de alrededor. Al salir, la luz queda exactamente igual. Por raíces, casas y suelo
  corren venas finas de savia que laten despacio, en una onda que sale del árbol (las tablas cortadas no llevan); flotan unos copos de luz.
- Lo que tapa al caballero desde la cámara se vuelve transparente.
- **Aldea de la demo, decorado vivido (tarea `kit-poblado`):** composiciones con historia (leña a medio apilar, taberna, mercado, corral con la cerca rota, telar a medias, carro recién llegado), en colores fríos y apagados.
- «Lo que brilla se puede usar» (`BrilloUsable`).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Texturas de ruido | 1024 px (poro 512), sin pérdida, anisótropo ×16 | `utilidades/generar_texturas.gd` |
| Grano / poro | ~10 cm / ~2 cm | `importar_personaje.gd` |
| Barniz de la madera | rugosidad 0,45, capa de brillo 0,3 | `madera.gdshader` |
| Especies por personaje | tabla | `Maderas` (`juego/arte/maderas.gd`) |
| Sol / relleno / ambiente en el poblado Rume | 0,4 / 0,2 / `#5C7A6E` a 1,1 | `PenumbraRume.sol_dentro`, `relleno_dentro`, `ambiente_dentro`, `energia_dentro` |
| Luz de las setas (6 luces) | `#5FE0B8`, energía 1, 3,5 m, sin sombras | `PobladoRume.color_setas`, `energia_setas`, `alcance_setas`, `LUCES` |
| Savia en raíces / suelo | 0,36 / 0,34 en lo alto del latido (entre latidos, el 20 %) | `PobladoRume.brillo_savia`, `brillo_savia_suelo` |
| Latido | doble, cada 5 s; se aleja del árbol a 2,2 m/s | `LATIDO`, `VEL_LATIDO` en `raiz.gdshader` |
| Copos de luz | 24, de 12 s de vida | `PobladoRume.copos` |
| Niebla volumétrica en el santuario | 0,012 a Y ≤ 0,5 → 0,006 a Y ≥ 8,5 | `MapaRuinasAtmosfera.NIEBLA_ABAJO`, `NIEBLA_ARRIBA` |
| Antorchas / braseros | 1,2 a 5 m / 1,8 a 7 m; sombra solo en `Brasero2` y `Brasero3` | `MapaRuinasAtmosfera.FUEGOS` |
| Sombra direccional (sol de la demo, luna del tutorial) | alcance 40 m, desenfoque 1,2; modo y tramos por defecto de Godot (4) | `demo.tscn` (`Sol`), `tutorial.tscn` (`Luna`) |
| Otras luces con sombra del tutorial | la luna que sigue al caballero (foco), la hoguera (omni), un haz en la sala del sello y otro en el ejército | `AtmosferaTutorial._luna_jugador()`, `_luces_calidas()`; `HAZ_SOMBRA` de `MapaSelloAtmosfera` y `MapaDescensoAtmosfera` |
| Mapas y filtro de sombra (direccional y de focos) | mapas de 2048 (`sombras-y-luces`; antes 4096) y filtro por defecto (`SOFT_LOW`). `SOFT_VERY_LOW` granula el borde y `SOFT_MEDIUM` cuesta más de lo que ahorra el mapa | `project.godot`, `[rendering]` |
| Fogonazo de presagio | cada 3 s, 0,5 s, energía 3, 13 m | `AtmosferaRuinas.periodo_fogonazo`, `t_fogonazo`, `energia_fogonazo`, `alcance_fogonazo` |
| Luz de conjuro | `#9A6BFF`, energía 1,2, 3,5 m, se apaga en 0,3 s | `LuzConjuro.energia`, `alcance`, `t_apagar` |
| Blanco puro | solo esperanza: llamitas, farolillo del mago negro y antorchas de la diosa | regla de color de `docs/biblia_arte.md` |
| Cámara de la llama: haz de luna / braseros / antorcha | 3,4 m con sombra / 1,8 a 7 m sin sombra / 1,2 a 5 m | `MapaCamaraAtmosfera.HAZ_PILA`, `FUEGOS` |
| Pila: latido / resplandor de la escalinata | 4 s, 1,2 a 9 m / 0,9 a 7,5 m, `#BDD6FF` | `MapaCamaraAtmosfera.LATIDO_PILA`, `ENERGIA_PILA`, `RESPLANDOR_ESCALINATA` |
| Kit de poblado: un material; color × oclusión en el vértice; topes por pieza | 150 / 500 / 1.500 triángulos, color ≤ 0,90 | `poblado_v1.py` (`PIEZAS`), unitaria `prueba_modelos` |
| Kit de poblado: color ganado (sin usar aún) / rango de visión de lo pequeño | 0 / 55 m | `ganado` en `poblado.gdshader`, `KitPoblado.VISTA_PEQUENAS` |
| Braseros al caer el jefe | 35 % de su energía en 2,5 s | `MapaCamaraAtmosfera.ENERGIA_BAJA`, `T_BAJAR`; `BraserosCamara.bajar()` |
| Suelo de la pelea limpio | nada que sobresalga a más de 1 m del borde de la sala | `MapaCamaraAtmosfera.admite_estorbo()` |

## Cómo está hecho
- Al importar cada `.glb` de personaje, `importar_personaje.gd` da el acabado y aplica `Maderas`. **Cambiar la tabla o
  ese script no reimporta los `.glb`:** hay que forzarlo (tocar sus `.import` o borrar sus entradas de
  `juego/.godot/imported/`) y lanzar `--import`.
- Escenario: `escenario.gdshader` (+ `no_tapar.gdshaderinc`), `Decorado`, `Geometria.con_grano()`; paleta en
  `Nivel.MATERIALES`, `MUSGO`, `TIERRA`; luz y ambiente en `demo.tscn`.
- Estatua de la diosa (`EstatuaDiosa`): `piedra_tallada.gdshader`, con la oclusión calculada en Blender en el color de
  los vértices; apagada o encendida con la llama de `LlamaEsperanza.crear_llama()`.
- Variantes de Elanda (`musgo`, `rota`; colocadas en el santuario): piedra ×0,8, `musgo_pintado` y `grietas_extra`
  (`EstatuaDiosa`, `EstatuaRota`); musgo pintado en Blender, nunca en el rostro.
- Poblado Rume: `PenumbraRume` (sobre una copia del `Environment`), `PobladoRume._material()` y `raiz.gdshader` (veta por UV en
  raíces, anillos del suelo y roca).
- Santuario: `AtmosferaRuinas`, `VegetacionRuinas`, `DecoradoRuinas`, datos en `MapaRuinasAtmosfera`; comparte la base `Atmosfera`
  con el tramo 1.
- Cámara de la llama: `AtmosferaCamara`, `VegetacionCamara` (base común `Vegetacion`, también de `VegetacionRuinas`), `DecoradoCamara._monumental()` y datos en `MapaCamaraAtmosfera`.
- Tutorial: `AtmosferaTutorial`, `LuzParpadeo`, `suelo_tutorial.gdshader`, `copa.gdshader`, `madera_decorado.gdshader`,
  `Esparcido`, `DecoradoTutorial`.
- Las vistas de Blender no llevan madera: solo existe en Godot.
- Archivos: [arte](../estructura/arte.md) (sombreadores, texturas, importación), [escenario_niveles](../estructura/escenario_niveles.md).

## La vista de Lordania (t4-panoramica)
Lo que se ve desde el mirador, todo `visible = false` fuera del plano y sin texturas (no cuesta arranque; se construye al primer plano): **C1** real (`BosquePanoramica`: 7.000 árboles, 40 % copas redondas (icosaedro mellado) y el resto pinos, en dos `MultiMesh`; sin sombreado (el volumen va en el color de los vértices), más oscuros cerca y azulados lejos; las cimas van por elevación vista desde la cámara, de −33° a −14° y nunca sobre −13,5°, para tapar donde acaba el arte (−15°) sin tapar el poblado), **cuatro telones** `TelonPanoramica` (C2 600 m, C3 1.500, C4 3.000, C5 5.000; sector de 195° de −120° a +75°, con el arte definitivo `c2.png`…`c5.png` (de −15° a +30,24°, prolongado hacia abajo repitiendo la última fila; siluetas planas de `MapaPanoramica` solo si falta una textura), material sin sombreado, sin niebla, sin escritura de profundidad, `render_priority` de atrás adelante) y el **cielo** (220 estrellas y el disco de luna a +26° / 27°, azul pálido `#687A99` en el dato: el mapa de tonos filmic de la escena lo aclara ≈ 3 veces, y los telones y la luna se ajustaron con la foto). Arte definitivo (`arte-panoramica-lordania`, enchufado por `arreglo-panoramica`): `res://arte/panoramica/c2.png` … `c5.png` (RGBA 4096 × 1024, cilíndrica, filas lineales en tan); el contrato antiguo `telon_c<N>.png` de `t4-panoramica` ya no vale. Las texturas se piden en hilo al acercarse al mirador. **Luces lejanas** (69, de `luces.json`: 40 cálidas en el poblado, 3 en el cruce, 9 del pesquero, Galen Lorian, castillo, Catedral, fiordo, Atalaya y cementerio, más 5 columnas de humo y una neblina violeta sobre Galen Lorian, tenues y sin titileo; nunca blanco): `MultiMesh` de billboards con `luces_lejanas.gdshader` (aditivo, titileo en el sombreador solo si la frecuencia no es 0, intensidad en el alfa del color). **Aullido**: la malla del sector del arte (`TelonPanoramica` `&"aullido"`) con `aullido.png` como forma y `aullido.gdshader`: una tormenta viva (la forma se retuerce en torbellino alrededor del ojo, más deprisa en el centro; dos capas de ruido la ondulan y la hacen respirar; relámpagos suaves e irregulares, nunca blanco puro). **Sin «miopía»:** el tutorial lleva un desenfoque lejano (`CameraAttributesPractical`, 40 m) que borraba los telones (a 600–5.000 m); `CamaraVista` lleva sus propios atributos (`desenfoque_*`: empieza a 1.500 m, transición 3.500 m, cantidad 0,004; con 0,015 ya se notaba). Lección: los sombreadores propios necesitan `fog_disabled` (la niebla volumétrica los teñía de azul).
- Archivos: [escenario_tramos](../estructura/escenario_tramos.md).

## El tramo 4 de noche (t4-atmosfera)
Pasillo, sala del sello y mirador, todo con piezas del kit drazgo (muros `muro_alto` de 2,56 m en el pasillo, monumentales en la sala; el cristal es la pieza `cristal_drazgo`). **Luz (§6 del nivel):** haces de luna (el de la sala es la **única luz con sombra** del tramo), antorcha cálida con parpadeo, luz cobalto de cada cristal (4 m), del sello (3 m de alto, 5 m de alcance, baja con cada mitad apagada) y de las motas de los hilos, brillo turquesa del oratorio y resplandor del valle `#D9A066` muy tenue bajo la balaustrada. **Paso del tiempo:** raíces, hiedra, losas, sillares y musgo, sin colisión y **nunca sobre el relieve ni en la línea de tiro de la sala** (zonas vedadas en `MapaSelloAtmosfera`). **Medido (1080p, con ventana):** 136–175 fps en el pasillo, la sala, la apertura y el mirador; 180 en la panorámica. Archivos: [escenario_tramos](../estructura/escenario_tramos.md). Sonido: [tutorial_04_audio](../../../docs/niveles/tutorial_04_audio.md).

## Pruebas
- Unitarias `prueba_modelos`, `prueba_mapas_ruinas_escenario`, `prueba_modelos`, `prueba_mapas_camara_sello`; guiones `poblado_rume`, `equipo`, `tutorial_atmosfera`, `t2_atmosfera`, `t3_atmosfera`, `tutorial_decorado`, `tutorial_rendimiento` (≥ 60 fps).

## Historia
- Prueba del acabado final y versión sombría; tarea `juguetes` (madera y tejido); tareas `tutorial-v1` (F6) y `mejora-tutorial`.

- Tarea `estatua-diosa`: piedra tallada y la estatua de la diosa.
- Tarea `estatua-elanda-variantes`: variantes con musgo y rota de Elanda.
- Tarea `poblado-rume`: la penumbra y la madera viva.
- Tarea `t2-atmosfera`: el santuario de noche.
- Tarea `t3-atmosfera`: la cámara de la llama de noche (piedra monumental, luz, paso del tiempo, partículas y sonido).
- Tarea `t4-panoramica`: telones, luces lejanas, Aullido y luna de la panorámica de Lordania.
- Tarea `arreglo-panoramica`: el mirador usa el arte definitivo (`c<N>.png`, `aullido.png`, `luces.json`) en vez de las siluetas provisionales; precarga en hilo.
- Tarea `t4-atmosfera`: el tramo 4 de noche (kit drazgo, luces cobalto, vegetación, partículas y emisores).
- Tarea `kit-poblado`: el decorado de la aldea (`poblado.gdshader`, `KitPoblado`, `ComposicionesPoblado`).

## Más detalle
- `docs/biblia_arte.md`, «Acabado e iluminación», «Maderas» y las paletas.

## El tramo 5 de noche (`t5-atmosfera`)
- Luz: cuatro haces (más el del caído ocre), sombra solo en el del ejército; antorcha y tres braseros; ambiente +15 % al bajar.
- El poblado: cuatro hondonadas fuera de lo pisable con 5, 9, 15 y ~40 luces cálidas (nunca blancas), tejados en las dos últimas. Datos en `MapaDescensoAtmosfera.POBLADO`; cada una se ve desde su mirador (la cuarta, en el remate). Las luces son decorado por punto de vista, no un pueblo en un sitio real.
- La cuesta se lee por el dibujo del suelo (regueros, hierba peinada, raíces) y las piedrecillas; no por inclinar el terreno.
- Aspecto: roca facetada (`MallasDescenso`), peñascos en el canto de los cortes, orilla, espuma, zarzas y tablones. Archivos en `estructura/escenario_tramos.md`.
