# Acabado visual — mecánica (presentación)

> Cómo se ve el juego: texturas de ruido, madera y tejido de los personajes, sombreadores del escenario, luz y paleta
> sombría, atmósfera nocturna del tutorial. **Palabras clave:** acabado, textura, grano, poro, relieve, madera, veta,
> barniz, tejido, sombreador, shader, escenario, agua, hierba, luz, sombra, niebla, atardecer, paleta, viñeta, no tapar.

## Qué hace (para el jugador)
- Todo se genera por código, sin pintar a mano ni UV.
- **Personajes:** manchas suaves y poro fino, bultos en la luz y algo de contorno. La piel visible (realeza, corte,
  aldeanos) y las sombras de la cara son **madera tallada y barnizada**, cada personaje de su especie; los huesos de
  los esqueletos son boj; las telas llevan una trama de tejido.
- **Escenario de la demo:** sillares con juntas, musgo, humedad, hierba, adobe, tablas con veta, tejas con verdín;
  agua oscura con espuma, islotes, árboles, matas que se mecen.
- **Luz «más Dark Souls»:** atardecer con un sol cálido bajo como única nota cálida; ambiente gris azulado, SSAO
  fuerte, saturación 0,8, contraste 1,12; viñeta en los bordes.
- **Tutorial:** noche con niebla volumétrica, haces de luna, luces cálidas con parpadeo (nunca blancas: el blanco es
  de la esperanza), brasas, luciérnagas y niebla en el arroyo.
- Lo que tapa al caballero desde la cámara se vuelve transparente.
- «Lo que brilla se puede usar» (`BrilloUsable`).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Texturas de ruido | 1024 px (poro 512), sin pérdida, anisótropo ×16 | `utilidades/generar_texturas.gd` |
| Grano / poro | ~10 cm / ~2 cm | `importar_personaje.gd` |
| Barniz de la madera | rugosidad 0,45, capa de brillo 0,3 | `madera.gdshader` |
| Especies por personaje | tabla | `Maderas` (`juego/arte/maderas.gd`) |
| Blanco puro | solo esperanza: llamitas, farolillo del mago negro y antorchas de la diosa | regla de color de `docs/biblia_arte.md` |

## Cómo está hecho
- Al importar cada `.glb` de personaje, `importar_personaje.gd` da el acabado y aplica `Maderas`. **Cambiar la tabla o
  ese script no reimporta los `.glb`:** hay que forzarlo (tocar sus `.import` o borrar sus entradas de
  `juego/.godot/imported/`) y lanzar `--import`.
- Escenario: `escenario.gdshader` (+ `no_tapar.gdshaderinc`), `Decorado`, `Geometria.con_grano()`; paleta en
  `Nivel.MATERIALES`, `MUSGO`, `TIERRA`; luz y ambiente en `demo.tscn`.
- Estatua de la diosa (`EstatuaDiosa`): `piedra_tallada.gdshader`, con la oclusión calculada en Blender en el color de
  los vértices; apagada o encendida con la llama de `LlamaEsperanza.crear_llama()`.
- Tutorial: `AtmosferaTutorial`, `LuzParpadeo`, `suelo_tutorial.gdshader`, `copa.gdshader`, `madera_decorado.gdshader`,
  `EsparcidoTutorial`, `DecoradoTutorial`.
- Las vistas de Blender no llevan madera: solo existe en Godot.
- Archivos: [arte](../estructura/arte.md) (sombreadores, texturas, importación), [escenario_niveles](../estructura/escenario_niveles.md).

## Pruebas
- Unitarias `prueba_acabado_personajes`, `prueba_escenario`, `prueba_estatua_diosa`; guiones `estatua`, `juguetes`, `tutorial_atmosfera`, `tutorial_decorado`, `tutorial_rendimiento` (≥ 60 fps).

## Historia
- Prueba del acabado final y versión sombría; tarea `juguetes` (madera y tejido); tareas `tutorial-v1` (F6) y `mejora-tutorial`.

- Tarea `estatua-diosa`: piedra tallada y la estatua de la diosa.

## Más detalle
- `docs/biblia_arte.md`, «Acabado e iluminación», «Maderas» y las paletas.
