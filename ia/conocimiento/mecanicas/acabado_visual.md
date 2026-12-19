# Acabado visual — mecánica (presentación)

> Cómo se ve el juego: texturas de ruido, madera y tejido de los personajes, sombreadores del escenario, luz y paleta
> sombría, atmósfera nocturna del tutorial. **Palabras clave:** acabado, textura, grano, poro, relieve, madera, veta,
> barniz, tejido, sombreador, shader, escenario, agua, hierba, luz, sombra, niebla, atardecer, paleta, viñeta, no tapar,
> penumbra, raíces, setas, subterráneo, savia, venas, latido, bioluminiscente, copos.

## Qué hace (para el jugador)
- Todo se genera por código, sin pintar a mano ni UV.
- **Personajes:** manchas suaves y poro fino, bultos en la luz y algo de contorno. La piel visible (realeza, corte,
  aldeanos) y las sombras de la cara son **madera tallada y barnizada**, cada personaje de su especie; los huesos de
  los esqueletos son boj; las telas llevan una trama de tejido y el pelo de rey, reina y la barba del curandero, hebras (`hebras.png`).
- **Escenario de la demo:** sillares con juntas, musgo, humedad, hierba, adobe, tablas con veta, tejas con verdín;
  agua oscura con espuma, islotes, árboles, matas que se mecen.
- **Luz «más Dark Souls»:** atardecer con un sol cálido bajo como única nota cálida; ambiente gris azulado, SSAO
  fuerte, saturación 0,8, contraste 1,12; viñeta en los bordes.
- **Tutorial:** noche con niebla volumétrica, haces de luna, luces cálidas con parpadeo (nunca blancas: el blanco es
  de la esperanza), brasas, luciérnagas y niebla en el arroyo.
- **Santuario de noche (tramo 2):** kit drazgo, Elandas con musgo y rotas, raíces, hiedra y árboles entre losas; la luz guía
  (haces sobre las Elandas, braseros hacia delante, luciérnagas por el camino principal tras la plaza; la cornisa de D2 no lleva). Cuanto más se sube, menos niebla. Antes de
  entrar en la sala del foso se ve cada 3 s un fogonazo naranja o violeta; los magos se iluminan de violeta al conjurar.
- **Escaleras del santuario:** las rampas se ven como escalones de piedra (`EscalerasRuinas`) y se pisan como rampas. El muro de contención es una ruina (`MuroRetenRuinas`).
- **Poblado Rume:** penumbra según por dónde va el caballero por el túnel (si se para, la luz también), setas verde azuladas y
  ventanas ámbar; una niebla negra tapa el agua de alrededor. Al salir, la luz queda exactamente igual. Por raíces, casas y suelo
  corren venas finas de savia que laten despacio, en una onda que sale del árbol (las tablas cortadas no llevan); flotan unos copos de luz.
- Lo que tapa al caballero desde la cámara se vuelve transparente.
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
| Fogonazo de presagio | cada 3 s, 0,5 s, energía 3, 13 m | `AtmosferaRuinas.periodo_fogonazo`, `t_fogonazo`, `energia_fogonazo`, `alcance_fogonazo` |
| Luz de conjuro | `#9A6BFF`, energía 1,2, 3,5 m, se apaga en 0,3 s | `LuzConjuro.energia`, `alcance`, `t_apagar` |
| Blanco puro | solo esperanza: llamitas, farolillo del mago negro y antorchas de la diosa | regla de color de `docs/biblia_arte.md` |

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
- Tutorial: `AtmosferaTutorial`, `LuzParpadeo`, `suelo_tutorial.gdshader`, `copa.gdshader`, `madera_decorado.gdshader`,
  `Esparcido`, `DecoradoTutorial`.
- Las vistas de Blender no llevan madera: solo existe en Godot.
- Archivos: [arte](../estructura/arte.md) (sombreadores, texturas, importación), [escenario_niveles](../estructura/escenario_niveles.md).

## Pruebas
- Unitarias `prueba_acabado_personajes`, `prueba_escenario`, `prueba_estatua_diosa`, `prueba_penumbra_rume`; guiones `estatua`, `poblado_rume`, `juguetes`, `tutorial_atmosfera`, `t2_atmosfera`, `tutorial_decorado`, `tutorial_rendimiento` (≥ 60 fps).

## Historia
- Prueba del acabado final y versión sombría; tarea `juguetes` (madera y tejido); tareas `tutorial-v1` (F6) y `mejora-tutorial`.

- Tarea `estatua-diosa`: piedra tallada y la estatua de la diosa.
- Tarea `estatua-elanda-variantes`: variantes con musgo y rota de Elanda.
- Tarea `poblado-rume`: la penumbra y la madera viva.
- Tarea `t2-atmosfera`: el santuario de noche.

## Más detalle
- `docs/biblia_arte.md`, «Acabado e iluminación», «Maderas» y las paletas.
