# Niveles de la demo — mecánica

> Cómo es la demo: zonas, pasillos, anexos y qué hay en cada una. **Palabras clave:** demo, zona, pasillo, inicio,
> ruinas, foso, pilares, aldea, pozo, kit, decorado, composición, arena, cripta, sala del trono, probador, zona poblada, suelo, poblado,
> rume, raíces, setas, subterráneo, túnel, penumbra, pasarela.

## Qué hace (para el jugador)
Zonas unidas por pasillos (el recorrido avanza hacia −Z, arriba a la derecha en pantalla):
| Zona | Qué hay |
|---|---|
| **inicio** | Tranquila, sin enemigos; vasijas y cajas; un caído para el memorial; la estatua de la diosa, encendida, junto al muro oeste (decorativa). Aquí empieza el caballero. |
| **ruinas** | La sala original: foso de 1,6 m, cuatro pilares escalonados (0,45 · 0,95 · 1,5 · 2,05 m), tres esqueletos de escudo y el arquero. |
| **aldea** | Poblado de 42 × 12 m (x ±21): ocho casas, un pozo (interior negro), huerto, leñera, fragua, horno, estanque, corral, taberna, mercadillo, bancos y 21 vecinos con oficios (`PobladoAldea`, `docs/aldeano.md`), decorada con composiciones del kit de poblado (`KitPoblado`: rincón del leñador, taberna, mercado, corral y huerto, patio con telar, carro en el camino). Zona poblada; suelo de tierra. |
| **arena** | Dos pilares con un esqueleto mago encima (con escalón) y cinco esqueletos sin escudo abajo. |
| **cripta** | Anexo de sigilo al oeste de las ruinas (entrada por el pasillo inicio → ruinas): columnas, un esqueleto quieto de espaldas y un vigía. |
| **trono** | Sala del trono anexa a inicio (pasillo en su muro derecho): columnas, estrado, dos tronos; pasean la realeza, el capitán y la corte (el «probador» de personajes). Zona poblada. |
| **poblado_rume** | Anexo subterráneo al oeste de inicio (túnel de raíces en su muro, junto a la estatua): plaza sobre el corte de un tocón gigante, árbol-raíz con la llama de la diosa tallada, dos casas cerradas, pasarela con rampa y mirador, setas que alumbran y los tres Rumes. Al entrar, el atardecer se apaga (ver [acabado_visual](acabado_visual.md)). Zona poblada; solo se sale por el túnel. |

- **Los enemigos solo actúan en su zona:** los pasillos no son de ninguna, así que nadie sigue al caballero por ellos.
- **Zona poblada** (aldea, trono, poblado_rume): las armas se guardan solas y se ve el oro.
- Al salir del tutorial, «Continuará…» carga la demo conservando esperanza y oro.

## Cómo está hecho
- `Nivel` construye el escenario desde listas de datos (`ZONAS`, bloques, casas, pozo, sala del trono) y responde al
  contrato del nivel: `zona_en()`, `suelo_en()` (tierra en la aldea, madera en el poblado Rume, piedra en lo demás), `zona_poblada_en()`.
- `PobladoRume` pone el poblado: choques con cajas sencillas (hasta 2,6 m, también sobre lo que se ve más bajo) y, encima, las
  piezas de Blender, que no chocan. La pasarela está a 0,9 m (`ALTO_PASARELA`).
- Lo colocado a mano (enemigos, aldeanos, vasijas, marcadores de reaparición) está en `escenas/demo.tscn`.
- Archivos: [escenario_niveles](../estructura/escenario_niveles.md), [escenas](../estructura/escenas.md).

## Pruebas
- Guiones `zonas`, `carrera`, `foso`, `poblado`, `arena`, `sigilo`, `poblado_rume`.

## Relacionadas
- [enemigos](enemigos.md), [npc](npc.md), [sigilo](sigilo.md), [armas_guardadas](armas_guardadas.md), [tutorial](tutorial.md).

## Historia
- Tarea `poblado-rume`: el poblado subterráneo, adonde se mudan los Rumes desde la sala del trono.
- Tarea `kit-poblado`: el decorado de la aldea, que sustituye a las primitivas de leñera, taberna, mercadillo, cerca y bancos.

## Más detalle
- Cabecera de `juego/scripts/escenario/nivel.gd` (coordenadas de cada zona); `juego/README.md`, «El nivel de la demo».
