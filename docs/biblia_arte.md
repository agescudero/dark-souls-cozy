# Biblia de arte (v0)

Reglas para que todo lo que se modele por código sea coherente y barato de producir.

## Estilo

- Low-poly con **sombreado plano**, vista isométrica, inspirado en *Tunic*.
- Fantasía oscura "cozy": tono de *Dark Souls* (ruinas, armaduras, criaturas inquietantes) con personajes
  cabezones y entrañables.
- **Sin texturas pintadas:** colores sólidos de una paleta fija.
- La coherencia importa más que el número de polígonos.

## Proporciones

- Cabeza ≈ 50 % de la altura del personaje; extremidades cortas.
- **Caras siempre tapadas:** yelmos, máscaras, capuchas, calaveras. Ahorra animación facial y encaja con la estética.
- Armas y escudos exagerados (la espada del caballero ≈ su altura).

## Qué se modela bien por código (y qué no)

- Bien: formas geométricas y de superficie dura — armaduras, yelmos, armas, esqueletos, gólems, construcciones,
  cristales, setas, criaturas blandas, ruinas, arquitectura, objetos, piezas modulares de escenario.
- Mal: formas orgánicas — caras, pelaje, pliegues de tela, pelo, anatomía muscular. Si hace falta algo así, se
  reinterpreta en clave geométrica (un dragón de placas o de huesos).

## Construcción

- Personajes como **muñeco articulado**: piezas rígidas colgadas de pivotes, que serán los huesos.
- Elementos flexibles (capas, penachos, colas) como mallas con esqueleto y pesos calculados por código,
  con movimiento simulado y horneado.
- Esqueletos compartidos entre personajes del mismo tipo para reutilizar animaciones.
- Escenario por piezas modulares sobre una cuadrícula fija.
- Presupuesto orientativo: protagonista < 3.000 triángulos; enemigos comunes < 2.000.

## Paleta actual (caballero)

| Nombre | Color | Uso |
|---|---|---|
| acero | `#6A717C` | yelmo, hombreras, peto |
| acero_oscuro | `#3B4049` | coraza, faldón, escarpes |
| acero_negro | `#26292F` | brazos, muslos |
| oro | `#C8962E` | ribetes, guarda, borde y estrella del escudo |
| rojo | `#A3211C` | capa, penacho |
| rojo_oscuro | `#6E1512` | mechones del penacho |
| azul_escudo | `#2C5B91` | campo del escudo |
| cuero | `#6A4122` | cinturón |
| cuero_oscuro | `#33221A` | empuñadura |
| hoja | `#C9CED4` | hoja de la espada |
| acanaladura | `#8A919A` | acanaladura de la hoja |
| rendija | `#0E0F11` | rendija y respiraderos |

## Animación

- 24 fps, clips en el sitio, empiezan y acaban en reposo salvo bucles y caídas.
- La cabeza enorme manda: nada de armas por encima del hombro ni por detrás de la cabeza; el escudo nunca hacia la cara.
- Medir cruces con `comprobar_choques.py` antes de dar una animación por buena.
