# Estructura: escenario — tramos (`juego/scripts/escenario/`, el mundo continuo)

> Cómo se construye y se compone un nivel por tramos dentro de una sola escena. **Palabras clave:** tramo, mundo
> continuo, costura, zona nueva, desplazamiento, terreno, rejilla, límites invisibles, bosque, esparcido.

## Base y composición

### `tramo.gd` — `Tramo` (Node3D)
Contrato de un tramo, en **coordenadas locales** (su origen es el desplazamiento): cada subclase sobrescribe lo suyo.
- **Entrada:** datos (`desplazamiento()`, `mapa()`, `margen()`, `transitable()`, `altura()`, `altura_pisable()`,
  `zona_en()`, `suelo_en()`), aspecto (`color_suelo()`, `material_suelo()`), ganchos del bosque y del esparcido
  (`arboles_fijos()`, `admite_arbol()`, `estorba_arbol()`, `arbol_muerto()`, `objetos_solidos()`,
  `admite_esparcido()`) y `construir_suelo()` / `construir_bosque()` / `construir_esparcido()`.

### `nivel_por_tramos.gd` — `NivelPorTramos` (Node3D)
La lista de tramos y la conversión mundo ↔ local. Compone lo pisable (máximo), la altura (continua) y el dueño de cada
celda (orden de la lista y `mapa()`). Grupos `mapa` y `nivel`.
- **Entrada:** `agregar_tramo()`, `zona_en()`, `suelo_en()`, `zona_poblada_en()` (false), `tramo_en()`, `dueno()`,
  `muestra()`, `vecindad()`, `transitable()`, `altura()`, `altura_pisable()`, `color_suelo()`.

## Constructores (los usan los tramos)

### `constructor_terreno.gd` — `ConstructorTerreno` (RefCounted)
Rejilla de 0,5 m alineada en el mundo: malla «Terreno», colisión «SueloColision» y «Limites» invisibles. Fuera de
`vecindad()` mide con los datos del tramo (es casi todo el mundo y ahorra segundos).
- **Entrada:** `construir()`, `punto()`, `s_en()`, `s_propio_en()`, `h_en()`.

### `constructor_bosque.gd` — `ConstructorBosque` (RefCounted)
Muros de árboles y bosque de fondo («Troncos», `Arboles*`). Reparte con lo pisable del propio tramo y **filtra
después** (`_se_queda()`): filtrar dentro del reparto cambiaría las variantes de todo el bosque.
- **Entrada:** `construir()`.

### `esparcido.gd` — `Esparcido` (Node3D)
Piedrecitas, hojas y matas con `MultiMeshInstance3D`, según la distancia a lo transitable; semilla fija.

## Los tramos del tutorial

### `tramo_campamento.gd` — `TramoCampamento` (Tramo), «Tramo1», posición (0, 0, 0)
El tutorial de `MapaTutorial`: puente, agua, bosque, rocas, objetos y un `Marker3D` por beat. Crea `TutorialInicio`,
`TutorialCombate`, `SecuenciaRuinas`, `AtmosferaTutorial`.
- **Secciones:** «Puente y agua», «Bosque», «Rocas, objetos y marcadores».

### `tramo_ruinas.gd` — `TramoRuinas` (Tramo), «Tramo2», posición (74, 0, −55,5)
El santuario (de momento, solo el camino de entrada desde el derrumbe). Crea `FinProvisional`.

### `mapa_ruinas.gd` — `MapaRuinas` (RefCounted; datos puros, coordenadas locales)
`DESPLAZAMIENTO`, `MAPA`, `CAMINO`, `ALTURA`, `FIN_A` / `FIN_B`; `transitable()`, `altura()`.

### `fin_provisional.gd` — `FinProvisional` (Node3D)
Segmento que, al llegar a él, saca «Continuará…» y carga la demo (`a`, `b`, `escena_siguiente`, tiempos; `cruzado`).
Se moverá a la salida del santuario (⑳).

## Pruebas y mecánicas
- Unitaria `prueba_tramos`; guiones `tutorial_costura`, `tutorial_limites`, `tutorial_rendimiento`.
- [mundo_continuo](../mecanicas/mundo_continuo.md), [tutorial](../mecanicas/tutorial.md). El resto del escenario:
  [escenario_niveles](escenario_niveles.md).
