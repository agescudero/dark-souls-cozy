# Estatua de Elanda: variantes «musgo» y «rota»

- **Tarea:** `estatua-elanda-variantes`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-14 · **Última revisión:** 2026-12-14

## Petición original

> Dos variantes nuevas de la estatua de la diosa (que ya se llama Elanda, diosa de la esperanza) para las ruinas
> drazgas del tutorial 02. Lee docs/estatua_diosa.md, la ficha de arte_reglas y docs/niveles/tutorial_02_prompt.md §5.6.
>
> - No toques la estatua original: añade un parámetro de variante a arte/escenario/estatua_diosa/estatua_diosa_v1.py y
>   exporta aparte estatua_diosa_musgo.glb y estatua_diosa_rota.glb.
> - musgo: piedra más oscura y gastada, musgo en el pedestal, los pies, los pliegues y los hombros (nunca en el
>   rostro), hiedra trepando por el pedestal, antorchas apagadas, alguna grieta. Si piedra_tallada.gdshader necesita un
>   parámetro para subir el musgo, añádelo sin cambiar el aspecto de la estatua de la demo.
> - rota: la mitad superior se ha partido a la altura de la cintura, con un corte irregular, y sus trozos (la cabeza
>   velada, el brazo con la antorcha alta y algún fragmento) están caídos alrededor, con musgo. Los trozos, como piezas
>   sueltas que se puedan colocar.
> - Mismas medidas que la original; triángulos dentro del presupuesto de arte_reglas.
>
> Hecha cuando: me enseñas la hoja de vistas de las dos variantes junto a la original (frente, juego y detalle del
> corte) y doy el visto bueno.

## Resumen

Dos modelos nuevos de la estatua, sacados del mismo script que la original, con sus escenas de Godot listas para
colocar: `musgo` (entera, comida por el bosque) y `rota` (partida por la cintura, con los trozos en el suelo). Serán las
Elandas E1–E5 del santuario. La estatua de la demo no cambia en nada.

## Experiencia de juego buscada

Se reconoce de un vistazo que es la misma diosa, abandonada desde hace siglos. La `musgo` es solemne y apagada. La
`rota` duele un poco, sin ser macabra: la cabeza caída sigue mirando al cielo (rota, pero aún diosa de la esperanza).
No suena ni se usa.

## Cambios tras ver la hoja (2026-12-15, mandan sobre lo de abajo)

Álvaro: «la del musgo tiene muy poco musgo, parece la original; tiene que parecer invadida por la naturaleza. La rota,
prefiero dejarle parte del torso y la mano que tiene más alta alzada: da más sensación de derrumbada por el tiempo; así
parece que alguien la ha talado».

- `musgo`: invadida (musgo abundante, enredaderas, colgantes, raíces, maleza, cojines), nunca en el rostro. CA2 y CA5:
  límite 22.000 triángulos (decisión de Claude, solo esta variante); CA3: las medidas son las de la piedra, las
  plantas sobresalen al pie.
- `rota`: corte en diagonal; en pie, parte del torso y el brazo de la antorcha alta (CA3: hasta 3,2 m). Cae el brazo de
  la antorcha baja en su lugar, con `llama_baja` (decisión de Claude: su lado del pecho se hunde).

## Alcance

- **Incluye:** parámetro de variante en el script; los dos `.glb` (en `arte/exportados/` y copiados a
  `juego/arte/estatua_diosa/`); parámetros nuevos del sombreador; las dos escenas de Godot con material y colisión; los
  trozos como piezas que se pueden pedir y colocar por separado; prueba unitaria; hoja de vistas; documentación y fichas.
- **No incluye:** colocarlas en el santuario ni tocar `MapaRuinas`, `TramoRuinas` o sus peanas provisionales; el
  «Observar» y el mensaje (tarea `t2-desvios-estatuas`); haces de luna y atmósfera (`t2-atmosfera`); velo en la cabeza;
  el brazo de la antorcha baja caído; cascotes sueltos pequeños; cambiar la estatua original o la demo.

## Diseño

### Común

- Coordenadas y medidas de la original (`docs/estatua_diosa.md`): pedestal 1,1 × 1,1 × 0,65 m, misma figura, frente
  −Y en Blender (+Z en Godot), origen en el suelo en el centro del pedestal.
- Uso del script: `blender --background --python …/estatua_diosa_v1.py -- variante musgo|rota [vistas]`. Sin
  `variante`, hace lo de hoy. **Una variante nunca escribe `estatua_diosa_v1.glb`.**
- La geometría propia de las variantes (hiedra, cortes, trozos, máscara de musgo) puede ir en un módulo aparte junto al
  script (`variantes.py`), para no pasar el original de unas 600 líneas; el parámetro vive en `estatua_diosa_v1.py`.

### Musgo pintado (las dos variantes)

- El musgo se pinta desde Blender en el canal **verde** del color de vértice (el rojo sigue siendo la oclusión).
- `piedra_tallada.gdshader` gana `musgo_pintado` (**0 por defecto**) que mezcla el musgo donde diga `COLOR.g`, roto
  con ruido para que no quede una mancha lisa. Con 0, el sombreador da exactamente lo de hoy (la original lleva la
  oclusión repetida en los tres canales, así que no puede activarse sola).
- No se sube `musgo_hasta`: a la altura de los hombros llenaría también el ala y los brazos.
- Dónde: pedestal (además del que ya pone la altura), pies, fondo de los pliegues de la túnica, hombros y hombreras, y
  en los trozos caídos, la cara que mira arriba. **Máscara 0 en cara, nariz y sombra del rostro, siempre.**
- Si la malla no tiene vértices suficientes para que la mancha se lea en una zona, se subdivide solo esa zona dentro
  del presupuesto.

### Variante `musgo`

- Misma pose y mismas piezas que la original.
- Piedra más oscura: unas 0,8 veces los colores actuales (ajustable, se valida en captura de noche).
- Gastada: mellas del pedestal más hondas y el desgaste que dé el sombreador. No faltan piezas.
- Alguna grieta más: parámetro nuevo del sombreador, `grietas_extra`, 0 por defecto.
- Hiedra: tallos y hojas de geometría que trepan por dos o tres caras del pedestal y asoman a la cornisa, **sin tapar
  la llama en relieve** del frente. Malla aparte (`hiedra`) con material verde propio (`liso.gdshader` o equivalente
  con `no_tapar`), no piedra.
- Antorchas apagadas (`encendida = false`); conserva `llama_alta` y `llama_baja`.

### Variante `rota`

- **Corte:** irregular, a la altura del cinturón (z ≈ 1,80 m ± 0,10 m), con la superficie de rotura cerrada y
  facetada: nada de huecos ni de verse la malla por dentro.
- **En pie:** pedestal, pies, túnica hasta el corte y faldellín de tiras.
- **Caídos**, cada uno una malla con su nombre, cerrada por la rotura, con su origen en el punto en que apoya en el
  suelo (para colocarlo sin calcular alturas):

  | Malla | Qué es |
  |---|---|
  | `trozo_cabeza` | La cabeza con yelmo, cresta y pelo, partida por el cuello; rostro hacia arriba |
  | `trozo_brazo` | El brazo izquierdo desde el hombro, con su antorcha; conserva el vacío `llama_alta` |
  | `trozo_torso` | El pecho con la égida y la llama del peto |
  | `trozo_ala_raiz`, `trozo_ala_punta` | El ala partida en dos |

- El brazo derecho (antorcha baja) no aparece: se da por perdido. No hay vacío `llama_baja`.
- El `.glb` trae un reparto por defecto alrededor del pedestal, con los trozos a ≤ 2,2 m del eje, apoyados (ni
  flotando ni hundidos más de 5 cm), sin cruzarse entre sí ni con el pedestal, y sin tapar la llama del frente.
- Musgo en la piedra en pie y en los trozos.

### Godot

- `escenas/estatua_elanda_musgo.tscn`: `EstatuaDiosa` con el modelo `musgo`, tono oscuro, `musgo_pintado` y
  `grietas_extra`, por propiedades exportadas cuyos valores por defecto dejan la original igual.
- `escenas/estatua_elanda_rota.tscn`: clase pequeña `EstatuaRota` (`StaticBody3D`): pone el material, enseña u oculta
  los trozos (`con_trozos`, `true`) y da una copia suelta de uno (`trozo(nombre) -> Node3D`, con material y colisión)
  para colocarlo donde se quiera.
- El material de piedra sale de una sola función compartida por las dos clases. **Cada combinación de parámetros
  necesita su propia clave en `Recursos.obtener()`**; si reutiliza `estatua_piedra`, contamina la de la demo.
- Colisión (capa `Capas.ESCENARIO`, no golpeables): `musgo`, la caja de hoy (1,1 × 3,0 × 1,1 m); `rota`, pedestal y
  tronco en pie (1,1 × 1,9 × 1,1 m), más caja para `trozo_cabeza` y `trozo_torso`. Ala y brazo, sin colisión (planos;
  E2 está en mitad de la plaza de la emboscada y no deben enganchar).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Triángulos por variante (`.glb` entero) | ≤ 10.000 | no | `kit.tri_count`, unitaria |
| Triángulos de la original | < 8.000 (hoy 7.862) | no | unitaria |
| Altura del corte | 1,80 ± 0,10 m | sí | script de Blender |
| Radio del reparto de trozos | ≤ 2,2 m | sí | script de Blender |
| Tono de la piedra `musgo` y `rota` | × 0,8 | sí | escenas |
| `musgo_pintado` / `grietas_extra` en la original | 0 / 0 | no | sombreador |

### Casos límite

- Golpes, flechas y fuego: como un pilar. Pausa, muerte, reinicio y memorial: no cambian.
- Tapar al caballero: piedra e hiedra se traman (`no_tapar`).
- `musgo` con `encendida = true`: funciona como la original (no se usa en el santuario).
- `rota`: no tiene estado encendido. `trozo()` con un nombre que no existe: `push_error` y `null`.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Presupuesto de las variantes | ≤ 10.000 triángulos | Mantener 8.000: habría que simplificar escamas, tiras y plumas | Álvaro |
| «Cabeza velada» | La cabeza de la original, con yelmo | Velo solo en la caída, o en las dos variantes | Álvaro |
| Trozos | Cabeza, brazo alto, ala y torso | Brazo de la antorcha baja y cascotes: no elegidos | Álvaro |
| Entrega | Modelos, escenas y prueba | Colocarlas en el nivel (es de `t2-desvios-estatuas`); solo `.glb` | Álvaro |
| Cómo sube el musgo | Máscara pintada en el canal verde | Subir `musgo_hasta`: cubriría ala y brazos | Claude |
| Ala rota | En dos trozos | Uno de ≈ 1,6 m: difícil de encajar en la hornacina | Claude |
| Colisión de los trozos | Solo cabeza y torso | Todos (enganchan en el combate) o ninguno (se atraviesa una cabeza de piedra) | Claude |
| Hoja de vistas | Capturas de Godot | Renders de Blender: no llevan el sombreador, ni musgo ni tono | Claude |

## Impacto en lo existente

- El límite de 8.000 (`docs/estatua_diosa.md`, `prueba_estatua_diosa`) sigue para la original; las variantes, 10.000.
  `arte_reglas` no fija presupuesto de estatuas.
- `tutorial_02_prompt.md` §5.6 dice «cabeza velada»: al implementar, se corrige a la cabeza con yelmo.
- `EstatuaDiosa._actualizar()` supone los dos vacíos: por eso `rota` tiene su propia clase.
- **Para `t2-desvios-estatuas`:** el diseño pone E1, E4 y E5 «mirando al sur», pero la cámara está al sureste, o sea a
  la izquierda de la estatua, y desde ahí el ala se ve escorzada (≈ la mitad de su ancho). Mirando al sureste se ve
  entera. No se cambia aquí; la hoja de vistas enseña las dos orientaciones para que Álvaro decida.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/escenario/estatua_diosa/estatua_diosa_v1.py` | Parámetro de variante en `construir()`, `medir()`, `fundir()`, `exportar()` y `__main__` |
| `arte/escenario/estatua_diosa/variantes.py` (nuevo) | Hiedra, corte, trozos, máscara de musgo |
| `arte/exportados/estatua_diosa/`, `juego/arte/estatua_diosa/` | `estatua_diosa_musgo.glb`, `estatua_diosa_rota.glb` y sus `.import` (con `importar_personaje.gd`) |
| `juego/arte/shaders/piedra_tallada.gdshader` | `musgo_pintado`, `grietas_extra` |
| `juego/scripts/escenario/estatua_diosa.gd` | Propiedades de tono y musgo; material compartido; material de la hiedra |
| `juego/scripts/escenario/estatua_rota.gd` (nuevo) | `EstatuaRota` |
| `juego/escenas/estatua_elanda_musgo.tscn`, `estatua_elanda_rota.tscn` (nuevas) | Las dos escenas |
| `juego/pruebas/unitarias/prueba_estatua_diosa.gd` | Comprobaciones de las variantes |
| `juego/utilidades/hoja_estatuas.gd` (nuevo) | Capturas en Godot para la hoja de vistas |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/arte_reglas.md`, `arte.md`, `escenario_objetos.md`
  (`estatua_diosa.gd`), `ia/conocimiento/mecanicas/acabado_visual.md`, `docs/estatua_diosa.md`.
- **Actualizar o crear al terminar:** `arte.md` (variantes, `variantes.py`, comandos, sombreador),
  `escenario_objetos.md` (`EstatuaRota`), `escenas.md`, `pruebas.md`, `herramientas.md` (`hoja_estatuas.gd`),
  `documentacion.md`, `acabado_visual.md`; índices con la palabra clave **Elanda**; `docs/estatua_diosa.md` (nombre,
  variantes, medidas, triángulos), `docs/biblia_arte.md` (paleta) y `tutorial_02_prompt.md` §5.6.
- **Corregido durante el refinado:** nada.

## Arte y sonido

Sin animaciones ni sonido. `medir()` de cada variante imprime triángulos, alturas y holguras: en `musgo`, hiedra frente
a túnica, pies y llama del frente; en `rota`, trozos entre sí, con el pedestal y contra el suelo.

## Plan de implementación

1. **Antes de tocar nada:** huella de la original (`blender --background --python arte/kit/huella.py --
   ../escenario/estatua_diosa/estatua_diosa_v1`) y captura de referencia de la original en Godot.
2. Parámetro de variante sin cambios de modelo; la huella sigue igual.
3. `musgo`: máscara, hiedra, mellas; `.glb`. `rota`: corte y trozos; `.glb`. Vistas de Blender para revisar la forma.
4. Sombreador, clases y escenas; importar en Godot.
5. Unitaria, rotura a propósito y batería.
6. Hoja de vistas en `arte/previews/estatua_diosa/variantes/`: original, `musgo` y `rota` en columnas; frente, cámara
   del juego (de día de estudio y de noche, mirando al sur y al sureste) y detalle del corte. **Enseñarla y esperar el
   visto bueno.**
7. Actualizar el conocimiento y los documentos.

## Criterios de aceptación

- [x] **CA1** — La original no cambia. · misma huella; `git status` sin cambios en `estatua_diosa_v1.glb`; captura
  antes y después idéntica.
  - *Evidencia:* huella `d22d10d71f3eb19b` antes y después; `.glb` con el mismo hash; 7 capturas de la original idénticas píxel a píxel (antes de añadir la fila de zoom lejos).
- [x] **CA2** — Se exportan los dos `.glb`, cada uno ≤ 10.000 triángulos. · salida del script y unitaria.
  - *Evidencia:* `musgo` 9.946 y `rota` 7.246 triángulos; `prueba_estatua_diosa` (`musgo`, `rota`).
- [x] **CA3** — Mismas medidas: pedestal idéntico en planta y alto; `musgo` con la altura y envergadura de la original
  (la hiedra sobresale ≤ 5 cm); `rota` en pie hasta 1,9 m como mucho. · `medir()` y unitaria.
  - *Evidencia:* `musgo` con la caja de la original (< 6 cm), hiedra 4,3 cm; `rota` en pie 1,89 m; unitaria.
- [x] **CA4** — Ningún vértice del rostro tiene máscara de musgo. · comprobación en el script y en la unitaria.
  - *Evidencia:* aserción en `variantes_estatua.py` y unitaria (rostro y sombras a 0), vista fallar.
- [x] **CA5** — `musgo`: más oscura, con musgo en pedestal, pies, pliegues y hombros, hiedra, grietas y antorchas
  apagadas. · hoja de vistas, lo valida Álvaro.
- [x] **CA6** — `rota`: corte irregular cerrado a la cintura; los cinco trozos, apoyados y sin cruces. · `medir()`,
  detalle del corte, lo valida Álvaro.
- [x] **CA7** — Cada trozo se puede pedir y colocar por separado, con su material; `llama_alta` sigue en el brazo. ·
  unitaria.
  - *Evidencia:* unitaria `rota` y `rota_sin_trozos`.
- [x] **CA8** — Álvaro da el visto bueno a la hoja de vistas.

## Pruebas

En `prueba_estatua_diosa`: modelo y material de cada variante, triángulos, medidas, máscara nula en el rostro, trozos
sueltos, colisiones, y que el material de la original conserva `musgo_pintado = 0` aun creando antes una variante.
Romper a propósito: dar musgo al rostro, reutilizar la clave de `Recursos` y renombrar un trozo. Después, `pruebas.bat`.

## Riesgos

- El musgo por vértices puede quedar borroso en una malla tan ligera: se ajusta con el ruido del sombreador o
  subdividiendo dentro del presupuesto.
- Una piedra más oscura puede perderse de noche: por eso se captura de noche antes del visto bueno.
- El importador de Godot genera LOD: comprobar que no se come las hojas de la hiedra con el zoom lejos.

## Preguntas abiertas

- Ninguna que cambie lo que se construye. Por defecto aceptado al aprobar: el brazo de la antorcha baja se da por
  perdido y no hay cascotes sueltos.

## Historial

- 2026-12-14 — creada.
- 2026-12-14 — aprobada por Álvaro.
- 2026-12-14 — implementada; batería en verde. CA5, CA6 y CA8 esperan el visto bueno de Álvaro a la hoja.
- 2026-12-15 — cambios de Álvaro a la hoja: `musgo` invadida y `rota` derrumbada en diagonal. Pendiente su visto bueno.
- 2026-12-15 — Álvaro da el visto bueno a la hoja de vistas.
