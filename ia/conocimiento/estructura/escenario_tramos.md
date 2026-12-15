# Estructura: escenario — tramos (`juego/scripts/escenario/`, el mundo continuo)

> Cómo se construye y se compone un nivel por tramos dentro de una sola escena. **Palabras clave:** tramo, mundo
> continuo, costura, zona nueva, desplazamiento, terreno, rejilla, límites invisibles, bosque, esparcido, santuario,
> foso, rampa, ladera.

## Base y composición

### `tramo.gd` — `Tramo` (Node3D)
Contrato de un tramo, en **coordenadas locales** (su origen es el desplazamiento): cada subclase sobrescribe lo suyo.
- **Entrada:** datos (`desplazamiento()`, `mapa()`, `margen()`, `transitable()`, `altura()`, `altura_pisable()`,
  `zona_en()`, `suelo_en()`), aspecto (`color_suelo()`, `material_suelo()`), ganchos del bosque y del esparcido
  (`arboles_fijos()`, `admite_arbol()`, `estorba_arbol()`, `arbol_muerto()`, `objetos_solidos()`,
  `admite_esparcido()`, `esparcido_hasta()`), relieve (`altura_fondo()`, `hueco()` y `caja_hueco()` para suelos que
  faltan, `suelo_seguro()`) y `construir_suelo()` / `construir_bosque()` / `construir_esparcido()`.

### `nivel_por_tramos.gd` — `NivelPorTramos` (Node3D)
La lista de tramos y la conversión mundo ↔ local. Compone lo pisable (máximo), la altura (continua) y el dueño de cada
celda (orden de la lista y `mapa()`). Grupos `mapa` y `nivel`.
- **Entrada:** `agregar_tramo()`, `zona_en()`, `suelo_en()`, `zona_poblada_en()` (false), `tramo_en()`, `dueno()`,
  `muestra()`, `vecindad()`, `transitable()`, `altura()`, `altura_pisable()`, `color_suelo()`, `suelo_seguro()`.

## Constructores (los usan los tramos)

### `constructor_terreno.gd` — `ConstructorTerreno` (RefCounted)
Rejilla de 0,5 m alineada en el mundo: malla «Terreno», colisión «SueloColision» y «Limites» invisibles (capa
`Capas.LIMITES`: los personajes chocan, las flechas pasan). En un hueco sin suelo no hay malla, colisión ni pared. Fuera
de `vecindad()` mide con los datos del tramo (es casi todo el mundo y ahorra segundos).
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
El santuario de Elanda en greybox: suelo, `DecoradoRuinas`, bosque, esparcido, un `Marker3D` por beat (`T2_B01`…`T2_B20`), los combates (`TramoRuinasCombates`, atajo `combates`),
CP3–CP5 y `FinProvisional`. Lo pisable y la altura salen de `campo()` (un `CampoRuinas`, calculado al primer uso).
- **Entrada:** el contrato de `Tramo`.


### `tramo_ruinas_combates.gd` — `TramoRuinasCombates` (Node3D; hijo de `Tramo2`, lo crea `TramoRuinas`)
Los combates del santuario: ③ patio (P1, P2) y ⑥ plaza (F1–F4), con sus triggers, el recorrido de F1, la salida de F4,
el zoom ×1,15, la llamita de F1 y la cancelación del recorrido al morir el caballero (el resto de la muerte lo hace
`NivelTutorial._al_reaparecer` por zona). Modelo: `TutorialCombate`.
- **Entrada:** `apagar()` (los guiones `t2_recorrido`, `t2_limites` y `t2_exploracion` juegan sin enemigos); estado público `p1`…`f4`,
  `patio_activado`, `plaza_activada`, `f4_salio`, `combate_activo`; todos los valores, exportados.
- **Secciones:** «Construcción» (`_crear_patio()`, `_crear_plaza()`), «Bucle» (`_physics_process()`, `_mover_ruta()`,
  `_sacar_f4()`, `_vigilar_zoom()`).
- **Pruebas:** guiones `t2_patio`, `t2_emboscada`, `t2_muerte_plaza`. **Mecánicas:** [tutorial](../mecanicas/tutorial.md).

### `mapa_ruinas.gd` — `MapaRuinas` (RefCounted; datos puros, coordenadas locales)
Los datos de `docs/niveles/tutorial_02_nivel.json`: `FORMAS` (polígonos, discos y caminos), `PENDIENTES`, `RAMPA`,
`FOSO`, muros, pilares, columnas, árboles, `BEATS`, `CHECKPOINTS`, `PUESTOS_ARQUEROS`, `FIN_A` / `FIN_B` y los puestos de los
combates (`PATIO_*`, `PLAZA_*`, `PLAZA_F4`).
- **Entrada:** `transitable()`, `altura()`, `forma_en()`, `zona_en()`, `suelo_en()`, `en_foso()`, `altura_escalinata()`,
  `altura_rampa()`, `alto_muro_reten()`, `admite_arbol()`, `tapa_desvio()`.
- **Secciones:** formas, muros y piezas, puntos, consultas; la rampa en zigzag, al final.

### `campo_ruinas.gd` — `CampoRuinas` (RefCounted)
El relieve en una rejilla de 0,5 m: distancia a lo pisable y altura. Fuera de lo pisable es una ladera que cae y **nunca
tapa** a quien está detrás (se recorre de noroeste a sureste, como mira la cámara). Las filas se miden en paralelo.
- **Entrada:** `s()`, `h()`, `losas()`.

### `encuadre_zona.gd` — `EncuadreZona` (Node)
Zona en la que la cámara se pone de lejos y no deja acercarse (hoy, la sala del foso: `TramoRuinas.encuadre_foso`).
- **Entrada:** `sostener(activo)`: la mantiene aunque el caballero salga (un combate con gente viva).

### `decorado_ruinas.gd` — `DecoradoRuinas` (RefCounted)
Las primitivas de greybox con colisión: muros del atrio y del foso, arco, muro de contención, paredes del foso, pilares,
columnas, árboles y arbustos sueltos, poste, relieve, puerta y peldaños pintados (`solidos`).

### `desvios_ruinas.gd` — `DesviosRuinas` (Node3D)
Lo que premia explorar el santuario: las estatuas de Elanda E1–E5 (`EstatuaDiosa` apagada y oscurecida, con su
«Observar» en E1–E4), las ocho vasijas y las dos llamitas, según `MapaRuinas.ESTATUAS`, `VASIJAS` y `LLAMITAS`. El
«Observar» de una estatua en zona de enemigos se apaga mientras quede alguno en pie (`Memorial.vivos()`).
- **Entrada:** `solidos` (huella de las estatuas), `_observar()`. **Pruebas:** guion `t2_exploracion`.

### `fin_provisional.gd` — `FinProvisional` (Node3D)
Segmento que, al llegar a él, saca «Continuará…» y carga la demo (`a`, `b`, `escena_siguiente`, tiempos; `cruzado`).
En el santuario está en la puerta de salida (⑳).

## Pruebas y mecánicas
- Unitarias `prueba_tramos`, `prueba_mapa_ruinas`; guiones `tutorial_costura`, `tutorial_limites`, `tutorial_rendimiento`,
  `t2_recorrido`, `t2_limites`, `t2_exploracion`, `t2_patio`, `t2_emboscada`, `t2_muerte_plaza`.
- [mundo_continuo](../mecanicas/mundo_continuo.md), [tutorial](../mecanicas/tutorial.md). El resto del escenario:
  [escenario_niveles](escenario_niveles.md).
