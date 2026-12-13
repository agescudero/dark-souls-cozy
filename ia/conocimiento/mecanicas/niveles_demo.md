# Niveles de la demo — mecánica

> Cómo es la demo: zonas, pasillos, anexos y qué hay en cada una. **Palabras clave:** demo, zona, pasillo, inicio,
> ruinas, foso, pilares, aldea, pozo, arena, cripta, sala del trono, probador, zona poblada, suelo.

## Qué hace (para el jugador)
Zonas unidas por pasillos (el recorrido avanza hacia −Z, arriba a la derecha en pantalla):
| Zona | Qué hay |
|---|---|
| **inicio** | Tranquila, sin enemigos; vasijas y cajas; un caído para el memorial; la estatua de la diosa, encendida, junto al muro oeste (decorativa). Aquí empieza el caballero. |
| **ruinas** | La sala original: foso de 1,6 m, cuatro pilares escalonados (0,45 · 0,95 · 1,5 · 2,05 m), tres esqueletos de escudo y el arquero. |
| **aldea** | Cuatro casas, un pozo (interior negro) y cinco aldeanos. Zona poblada; suelo de tierra. |
| **arena** | Dos pilares con un esqueleto mago encima (con escalón) y cinco esqueletos sin escudo abajo. |
| **cripta** | Anexo de sigilo al oeste de las ruinas (entrada por el pasillo inicio → ruinas): columnas, un esqueleto quieto de espaldas y un vigía. |
| **trono** | Sala del trono anexa a inicio (pasillo en su muro derecho): columnas, estrado, dos tronos; pasean la realeza, el capitán, la corte y el anciano Rume, con la mujer y el artesano Rumes quietos entre las columnas (el «probador» de personajes). Zona poblada. |

- **Los enemigos solo actúan en su zona:** los pasillos no son de ninguna, así que nadie sigue al caballero por ellos.
- **Zona poblada** (aldea, trono): las armas se guardan solas y se ve el oro.
- Al salir del tutorial, «Continuará…» carga la demo conservando esperanza y oro.

## Cómo está hecho
- `Nivel` construye el escenario desde listas de datos (`ZONAS`, bloques, casas, pozo, sala del trono) y responde al
  contrato del nivel: `zona_en()`, `suelo_en()` (tierra en la aldea, piedra en lo demás), `zona_poblada_en()`.
- Lo colocado a mano (enemigos, aldeanos, vasijas, marcadores de reaparición) está en `escenas/demo.tscn`.
- Archivos: [escenario_niveles](../estructura/escenario_niveles.md), [escenas](../estructura/escenas.md).

## Pruebas
- Guiones `estatua`, `zonas`, `recorrido`, `foso`, `trono`, `aldea`, `arena`, `sigilo`.

## Relacionadas
- [enemigos](enemigos.md), [npc](npc.md), [sigilo](sigilo.md), [armas_guardadas](armas_guardadas.md), [tutorial](tutorial.md).

## Más detalle
- Cabecera de `juego/scripts/escenario/nivel.gd` (coordenadas de cada zona); `juego/README.md`, «El nivel de la demo».
