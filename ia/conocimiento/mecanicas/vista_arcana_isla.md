# La isla arcana del tramo 5 — mecánica

> El segundo uso de la [vista arcana](vista_arcana.md): un secreto del «Descenso de los Caídos» (beat ⑧). **Palabras
> clave:** isla arcana, puente arcano, terraplén, hondonada, altar vacío, ObjetoPendiente, tramo 5, secreto.

## Qué hace (para el jugador)
- En el terraplén del campo de los troncos, junto a su borde oeste, se oye el zumbido; desde el campo de abajo, no. Es la
  única pista. Sin túnica solo hay una hondonada hasta el arroyo y no se pasa del borde.
- Con la túnica se forman, del terraplén hacia fuera, un puente al oeste y una isla de 12 × 12 m a +9: siete vasijas con
  21 monedas y un altar vacío. Vale todo lo de la vista arcana (no se cambia de atuendo encima, no se cae uno).
- Está activa desde el principio. No mueve la cámara ni cuenta como «primera vez».
- El altar no se usa ni brilla: tiene un `Marker3D` `ObjetoPendiente` para un objeto por decidir.

## Reglas y números (locales del tramo 5)
| Regla | Valor | Dónde |
|---|---|---|
| Puente | (30,5, 120) → (24, 120), 2,5 m | `MapaDescenso.PUENTE`, `ARCANO_ANCHO_PUENTE` |
| Isla | octógono, a +9 | `MapaDescenso.ISLA`, `ALTURA_TERRAPLEN` |
| Boca, huella y tapón | borde en x 30; la huella empieza en 29,8; tapón en 29,75 | `ARCANO_BOCA`, `ARCANO_BOCA_HUELLA`, `ARCANO_TAPON_X` |
| Límites | 3 m | `ARCANO_ALTO_LIMITE` |
| Vasijas y oro | 7; 3,2,4,3,2,4,3 | `ARCANO_VASIJAS`, `ARCANO_ORO` |
| Altar | (15, 120), 0,7 m | `ARCANO_ALTAR`, `ARCANO_ALTO_ALTAR` |
| Zumbido | en (30,8, 118,4), 7 m | `ARCANO_ZUMBIDO`, `ARCANO_RADIO_ZUMBIDO` |
| Hondonada | terreno a +5,8 o menos hasta 2 m de la huella; luego sube 1 m por metro | `ARCANO_FONDO`, `ARCANO_MARGEN_HONDO`, `CampoDescenso._retocar()` |
| Sin árboles | a menos de 2 m; lo arcano cuenta como pisable a +9 para lo que tapa | `ARCANO_MARGEN_ARBOL`, `TramoDescenso.tapa_lo_pisable()` |

**Ojo:** la huella no puede alcanzar a quien está en el terraplén contra el tapón; si no, el puente se ve y nunca choca.

## Cómo está hecho
`ArcanoIsla` (hija de `Tramo5`, `TramoDescenso.arcano`) → [escenario_tramos](../estructura/escenario_tramos.md). El puente y
la isla **no son terreno** (no están en `MapaDescenso.FORMAS`): `distancia_arcana()` es lo que preguntan la altura, los
pasos, los árboles, la orla y el esparcido.

## Pruebas
Guion `t5_isla` (`--capturas`: el terraplén sin y con túnica y la isla) y `prueba_mapas_descenso` (`prueba_vista_arcana`).

## Historia
- Tarea `t5-isla-arcana`: la isla; sustituye al suelo provisional del greybox. Álvaro eligió hondonada vacía y zumbido solo arriba.
