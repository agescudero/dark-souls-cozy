# Estructura: escenario — niveles (`juego/scripts/escenario/`, parte de niveles)

> Construcción por código de los niveles (demo y tutorial), sus datos, decorado, atmósfera, cámara y las secuencias
> del tutorial. **Palabras clave:** nivel, zona, pasillo, poblada, suelo, mapa, terreno, decorado, atmósfera, niebla,
> luz, cámara, zoom, toma, cinemática, beat, geometría, malla por código.

Los objetos sueltos (rompibles, monedas, memorial…) están en [escenario_objetos](escenario_objetos.md).
Contrato del nivel activo, usado por personajes y componentes: grupo `mapa` → `zona_en(p)` y `suelo_en(p)`;
grupo `nivel` → `zona_poblada_en(p)`. Lo cumplen `Nivel` y `NivelTutorial`.

## Demo

### `nivel.gd` — `Nivel` (Node3D, @tool; 498 l.; en `escenas/demo.tscn`)
Escenario de la demo construido desde listas de datos (se ve en el editor). La cabecera del archivo describe las zonas
con sus coordenadas: INICIO, RUINAS (foso y pilares), ALDEA, ARENA, CRIPTA (anexo de sigilo), TRONO y
POBLADO_RUME (anexos de inicio; del poblado, solo los suelos). Los pasillos no son de ninguna zona: nadie sigue al caballero por ellos.
- **Entrada:** `zona_en(p)`, `es_poblada(zona)`, `suelo_en(p)`, `zona_poblada_en(p)`; constante `ZONAS`;
  «# --- Memorial» (`_caido_de_inicio()`); construcción: `_bloque()`, `_casa()`, `_pozo()`,
  `_sala_trono()`.
- **Pruebas:** guiones `zonas`, `carrera`, `foso`, `poblado`. **Mecánicas:** [niveles_demo](../mecanicas/niveles_demo.md).

### `poblado_rume.gd` — `PobladoRume` (Node3D; en `escenas/demo.tscn`)
Anexo subterráneo de la zona de inicio: todo menos los suelos (que son `Nivel.BLOQUES`). La planta son cajas de choque
(`CAJAS`, `ARBOL`, `CURVA`, `MIRADOR`…), todas hasta 2,6 m; lo que se ve son los `.glb` de
`arte/poblado_rume/` (`PIEZAS`), sin choque. La pasarela tiene la misma planta en `poblado_rume_v1.py`.
- **Entrada:** `_pasarela()`, `_pieza()`, `_material()`, `_viva()` (savia), `_suelo()`, `_luz()`, `_copos()`; `LUCES` y los colores en sus `@export`. **Pruebas:** guion `poblado_rume`.
- **Mecánicas:** [niveles_demo](../mecanicas/niveles_demo.md).

### `poblado_aldea.gd` — `PobladoAldea` (Node3D; en `escenas/demo.tscn`)
El poblado de la zona `aldea` (x ±21): con primitivas pone huerto, leñera, fragua, horno, estanque, corral, taberna, mercadillo y farolillos, los `Puesto` que ocupan los vecinos (`PUESTOS`: tipo, x, z, a dónde mira, aforo) y el nodo `VidaAldea`. Solo choca lo grande. Las casas y el pozo siguen en `Nivel` (`CASAS`, `POZO`).
- **Entrada:** `_ready()`, `_puesto()`, `_banco()`, un método por zona (`_huerto()`, `_fragua_y_horno()`…); materiales por clave en `Recursos`. **Pruebas:** guion `poblado`. **Mecánicas:** [niveles_demo](../mecanicas/niveles_demo.md).

### `composiciones_poblado.gd` — `ComposicionesPoblado` (RefCounted; datos puros)
Kit de poblado (tarea kit-poblado): `PIEZAS` (planta y choque), `PEQUENAS`, `REPETIDAS`, `COMPOSICIONES` en coordenadas locales.
- **Entrada:** `colocadas(nombre, origen, giro)`. **Pruebas:** unitarias `prueba_modelos`, `prueba_mapas_ruinas_escenario`.

### `kit_poblado.gd` — `KitPoblado` (Node3D; lo crea `PobladoAldea._decorado()`)
Un material para todo el kit (`arte/shaders/poblado.gdshader`), mallas fundidas por composición, `MultiMesh` para lo repetido y cajas de choque. Grupo `kit_poblado`.
- **Entrada:** `poner()`, `cerrar()`. Dónde va cada composición: `PobladoAldea.COMPOSICIONES`. **Pruebas:** guion `poblado`; medidas, `aldea_rendimiento` (manual).

### `penumbra_rume.gd` — `PenumbraRume` (Node; en `escenas/demo.tscn`)
Apaga el sol, el relleno y el ambiente de la demo según dónde esté el caballero en el túnel del poblado Rume.
- **Entrada:** `cantidad(p)` (pura), `aplicada`; valores de dentro en sus `@export`.
- **Pruebas:** unitaria `prueba_modelos`, guion `poblado_rume`. **Mecánicas:** [acabado_visual](../mecanicas/acabado_visual.md).

### `decorado.gd` — `Decorado` (Node3D, @tool)
Agua alrededor de las ruinas, islotes con árboles, hierba que se mece, flores y piedras; semilla fija. No puede nombrar
a `Nivel` (fuga por referencia cruzada): lo común va a `Geometria`.
- **Entrada:** `construir(piedra, ruido, zonas)`. **Pruebas:** unitaria `prueba_mapas_ruinas_escenario`.
- **Mecánicas:** [acabado_visual](../mecanicas/acabado_visual.md).

### `geometria.gd` — `Geometria` (Object; funciones estáticas puras)
Mallas por código compartidas: caja biselada, roca, mata, flor; marcas para el sombreador del escenario.
- **Entrada:** `marcar()`, `caja_biselada()`, `roca()`, `mata()`, `flor()`, `con_grano()`, `distancia_forma()` y `caja_forma()` (formas de los mapas de tramo), distancias a segmentos, polígonos y polilíneas. **Pruebas:** unitaria `prueba_mapas_ruinas_escenario`.

### `camara_iso.gd` — `CamaraIso` (Camera3D)
Cámara isométrica ortográfica (45° en Y, ~35° hacia abajo) que sigue al jugador; zoom en tres encuadres; tomas y
enfoques para cinemáticas; sacudida.
- **Entrada:** `acercar()`, `alejar()`, `encuadre(n)`, `ajustar_zoom()`, `toma_desde()`, `cortar_toma()`, `en_toma()`, `forzar_nivel(nivel)` / `soltar_nivel()` (impone un zoom: `CERCA` en la caída del mago negro),
  `enfocar(punto, duracion)`, `enfocar_nodo(nodo, duracion, desfase)` (sigue al nodo en vivo), `volver_al_jugador()`, `asomar(punto, ida, peso, total, vuelta)` (va y vuelve en su propio tween), `soltar_enfoque()` (al reaparecer), `saltar_a_objetivo()`, `sacudir()`, `aterrizaje()`, `forzar_lejos()`;
  **duelo** (`t3-fases-vuelo`): `duelo(jefe, centro)`, `terminar_duelo()`, `en_duelo()` y `foco_meta()` (el foco que persigue: con duelo,
  mezcla `peso_duelo_caballero` 0,35 + `peso_duelo_jefe` 0,45 + `peso_duelo_centro` 0,2 y encuadre ×`factor_duelo` 1,35, sin sumar el peso del fijado).
- **Pruebas:** guiones `zonas` y `t3_limites`. **Mecánicas:** [camara_y_fijado](../mecanicas/camara_y_fijado.md).

## Tutorial «El campamento caído» (escena `escenas/tutorial.tscn`)

### `mapa_tutorial.gd` — `MapaTutorial` (RefCounted; datos y reglas puras)
Geometría del tutorial como datos: zonas, caminos, arroyo, puente, alturas y objetos, en las coordenadas del mapa de
Álvaro (X = este, Z = sur). La pieza central es `transitable(p)`, una distancia con signo.
- **Entrada:** `suelo_en()`, `zona_en()`, `objeto(nombre)`, `sentado()`, `vistas()`, `copa_tapa_vista()`,
  `en_arboleda_muerta()`, `transitable()`, `en_puente()`, `altura()`, `altura_pisable()`, `surcos()`, losas
  (`losa_en()`, `azar_losa()`, `estado_losa()`, `en_hueco_de_losa()`; misma cuenta que `suelo_tutorial.gdshader`).
- **Constantes de datos:** `OBJETOS`, `SENTADOS`, `VISTAS`, zonas y beats; de la atmósfera, `HACES` (haces de luna),
  `LUCES_CALIDAS`, `LUCIERNAGAS`, `RASTRO_SALIDA`, `BUHO`.
- **Pruebas:** unitaria `prueba_mapa_tutorial`; guiones `t2_limites`, `tutorial_inicio`.

### `nivel_tutorial.gd` — `NivelTutorial` (NivelPorTramos)
Compone los tramos del tutorial (`TramoCampamento`, `TramoRuinas`, `TramoCamara`, `TramoSello`; ver [escenario_tramos](escenario_tramos.md)). `AVANCES` (`camara`, `sala_sello`, `mirador`): puntos del menú «Avanzar».
Atajos al tramo 1: `inicio`, `combate`, `ruinas`, `atmosfera`, `copas`, `esparcido`.
- **Entrada:** `aplicar_avance()` (fija el sitio de reaparición del avance; los de tras el jefe apagan los sellos de la cámara y el del mirador abre la puerta), `abrir_paso_de_depuracion()` (tecla F9 solo en depuración: apaga el combate y los sellos de la cámara y abre la puerta de la sala del sello; provisional). La muerte y el reinicio ya no están aquí: `Jugador` + `ReinicioMundo` + `reiniciar_mundo()` de cada encuentro. **Mecánicas:** [tutorial](../mecanicas/tutorial.md), [mundo_continuo](../mecanicas/mundo_continuo.md).

### `tutorial_inicio.gd` — `TutorialInicio` (Node3D)
Beats ① despertar (cinemática de ≈ 16 s: `Fase` TENDIDO → DESPERTAR → LEVANTARSE → COJEAR → LAMENTAR, `_avanzar_cine()`, sonidos en `SONIDOS_CINE`; una vez por partida con `EstadoJuego.despertar_visto`), ② recoger las armas, ③ no salir desarmado. **Entrada:** `omitir()` (apaga la cinemática), `direccion_salida()`, `fase`.
**Pruebas:** guion `tutorial_inicio`.

### `tutorial_combate.gd` — `TutorialCombate` (Node3D)
Beats ⑥ presagio, ⑧ umbral (el esqueleto se alza), ⑨ combate 1 y ⑩ llamita de esperanza. **Entrada:** `en(p)`,
`soltar_llamita()`. **Pruebas:** guion `tutorial_combate1`.

### `secuencia_ruinas.gd` — `SecuenciaRuinas` (Node3D)
Beats ⑪ pelea en bucle, ⑫ ⑬ cinemática del aliado (parry con cámara lenta y su caída), ⑭ B, ⑭b memorial sobre el
aliado y ⑮ salida cerrada mientras no esté el memorial (el «Continuará…» está en `FinProvisional`).
- **Señales:** `cinematica_terminada`, `b_murio`, `memorial_listo`, `salida_cerrada`.
- **Pruebas:** guiones `tutorial_ruinas`, `tutorial_memorial`.

### `emisor_choques.gd` — `EmisorChoques` (Node3D)
Choques metálicos de la pelea de ⑪ que guían hacia las ruinas; avisa antes de cada choque para sincronizar el golpe.
- **Entrada:** `audible_desde()`, `pausar()`, `apagar()`. **Señales:** `va_a_chocar`, `choque`.

### `atmosfera.gd` — `Atmosfera` (Node3D)
Piezas comunes de la atmósfera de cualquier tramo, sin datos de ningún mapa: haces de luna, partículas y sus materiales,
emisores en bucle y su silencio. Cada tramo la extiende y sobrescribe `_en()` (dónde está su suelo).
- **Entrada:** `callar_ambiente()`, `emisores`, `quad()` (estática, también la usa el poblado Rume); las mezclas de partículas comunes `_pm_brasas`, `_pm_motas`, `_pm_polvo`, `_pm_luciernagas`, `_pm_rastro` (la cámara de la llama y el tramo 4 las comparten).

### `atmosfera_tutorial.gd` — `AtmosferaTutorial` (Atmosfera)
Noche del tramo 1: haces de luna, luces cálidas con parpadeo, partículas, niebla del arroyo y ambientes en bucle.
- **Entrada:** `callar_ambiente()`. **Secciones:** «Luz», «Partículas y niebla», «Sonido».
- **Pruebas:** guiones `tutorial_atmosfera`, `tutorial_rendimiento`. **Mecánicas:** [acabado_visual](../mecanicas/acabado_visual.md).

### `decorado_tutorial.gd` — `DecoradoTutorial` (RefCounted; funciones estáticas; 703 l.)
Mallas low-poly por código de cada objeto de `MapaTutorial.OBJETOS` (la colisión la pone `TramoCampamento`).
- **Entrada:** `pieza(nombre, tam)`; **Secciones:** «Campamento» (`hoguera()`, `tienda()`, `puente()`…),
  «Sendero» (`carro()`, `caja()`, faroles), «Claro y hondonada» (`huesos()`, `arbol_hueco()`…), «Ruinas» (`pilar()`,
  `brasero()`), «Armas rotas» (`armas_rotas()`).
- **Pruebas:** guion `tutorial_decorado`.

### `luz_parpadeo.gd` — `LuzParpadeo` (OmniLight3D)
Luz cálida de fuego que oscila con ruido; sin sombras salvo la hoguera.
