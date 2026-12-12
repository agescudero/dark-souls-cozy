# La estatua de la diosa

- **Tarea:** `estatua-diosa`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-12 · **Última revisión:** 2026-12-12

## Petición original

> Diseñar la estatua de la diosa, que será recurrente en muchas partes del juego. Se trata de una estatua de piedra
> gris oscura, de una mujer joven mirando hacia el cielo con rostro hierático. Tiene un único ala surgiendo de su
> espalda (como sephoroth en modo one winger angel).
> Lleva una antorcha en cada mano y una armadura de batalla que recuerda a la de algunas representaciones de atenea.
> Representa la esperanza.

## Resumen

Un modelo de escenario estático, por código (Blender), y una escena reutilizable `estatua_diosa.tscn` con dos estados:
apagada, o encendida con la llama blanca de la esperanza. Mide unos 3 m con su pedestal. Se coloca una, encendida y
solo decorativa, en la zona de inicio de la demo.

## Experiencia de juego buscada

El jugador la reconoce de un vistazo por su silueta: un ala, una antorcha en alto y el rostro vuelto al cielo. Es
solemne y serena, no amenazante. Encendida, es la luz blanca de un lugar que conserva la esperanza; apagada, piedra
muda. Con la cámara isométrica (bajada ≈ 35°), el rostro levantado queda de cara al jugador. No se controla ni suena.

## Alcance

- **Incluye:** modelo y `.glb`; sombreador de piedra tallada; escena y script con los dos estados; una estatua en la
  demo; ficha de diseño, pruebas y conocimiento.
- **No incluye:** interactuar con ella, gastar u ofrecer esperanza, curar, guardar o reaparecer; transición animada al
  encender; sonido; colocarla en el tutorial; variantes rotas; nombre o historia de la diosa; destello `BrilloUsable`
  (significa «se puede usar», y todavía no se puede).

## Diseño

### Figura (Blender: frente = −Y, su derecha = −X, arriba = +Z; origen en el suelo, centro del pedestal)

- **Proporción:** esbelta, **no cabezona**. La figura mide ≈ 2,2 m de pies a coronilla; la cabeza, ≈ 0,44 m (1/5).
- **Pedestal:** bloque de planta cuadrada con zócalo, cuerpo y cornisa, cantos biselados y mellados. En la cara
  frontal, una llama tallada en relieve.
- **Pose:** de pie, peso en una pierna (la otra rodilla se insinúa bajo la túnica), hombros abiertos. Cabeza echada
  hacia atrás ≈ 35–40°, mirando al cielo.
- **Brazo izquierdo (+X):** alza la antorcha, abierto hacia fuera para no tapar la cara.
- **Brazo derecho (−X):** adelanta la antorcha a la altura de la cintura, abierto hacia su lado, como guiando a alguien.
- **Ala única, en el lado derecho (−X), el de la antorcha baja:** nace en el omóplato; **desplegada y alzada**, hacia
  arriba y hacia fuera, con la punta por encima de la cabeza. Brazo del ala grueso y tres capas de plumas (coberteras
  cortas, secundarias y primarias largas); cada pluma es una pieza geométrica con grosor. Se queda en el plano de la
  espalda o detrás: nunca por delante del cuerpo. En el lado izquierdo no hay nada, ni muñón.
- **Rostro estándar del juego** (`kit.rostro`; `docs/biblia_arte.md`, «Rostros»): elipsoide **sin ojos ni boca**, con
  cejas, nariz y barbilla. Las sombras van en la misma piedra oscurecida (≈ ×0,7) y la nariz lleva un relieve leve.
  `kit.rostro` está medido para un radio de 0,18–0,19 m: se construye a esa escala bajo un vacío escalado.
- **Pelo:** mechones gruesos tallados (no tiras con muelles), recogidos, que asoman bajo el yelmo por la nuca.
- **Armadura, a lo Atenea:**
  - yelmo corintio **echado hacia atrás**, apoyado sobre la frente y la coronilla, con cresta; deja la cara libre;
  - peto con égida de escamas sobre los hombros y, en el centro, una **llama** en relieve (en vez de la Medusa);
  - cinturón y faldellín de tiras (pteruges) sobre una túnica larga de pliegues verticales hasta los pies;
  - brazales, hombreras pequeñas y sandalias. Sin escudo, lanza ni espada.
- **Antorchas:** mango, anillas y cuenco de piedra. Dentro de cada cuenco, un vacío `llama_alta` / `llama_baja` marca
  dónde va la llama. **La llama no está en el `.glb`.**
- **Conservación:** antigua pero entera. Cantos mellados y alguna grieta; no le falta nada.

### Material

Sombreador nuevo `piedra_tallada.gdshader`: piedra gris oscura con manchas, grano y bultos finos; churretes de humedad
verticales; musgo en el pedestal y, muy poco, en los pies. **Nunca musgo en la cara.** Incluye `no_tapar.gdshaderinc`.
Calcula el dibujo en coordenadas del modelo, para que no cambie al colocarla en otro sitio. Se aplica al instanciar, con
un material por tono guardado en `Recursos.obtener()`.

### Escena y estados

`estatua_diosa.tscn`: raíz `StaticBody3D` (`EstatuaDiosa`), modelo y una caja de colisión.

- `@export var encendida := false`, con setter: funciona al colocarla y también en marcha.
- Encendida: en cada vacío, una llama blanca con el aspecto de `LlamaEsperanza` (núcleo, halo y chispas) a mayor escala,
  y una `OmniLight3D` blanca **sin sombras** con una oscilación suave.
- Apagada: sin llamas, luces ni partículas; los cuencos quedan vacíos.
- El aspecto de la llama **se comparte** con `LlamaEsperanza` mediante una función estática; no se copia. La llama de
  la estatua no entra en el grupo `llamas_esperanza`, no vuela hacia el caballero ni suma esperanza.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Altura del pedestal | 0,65 m | sí | `estatua_diosa_v1.py` |
| Lado del pedestal | 1,1 m | sí | `estatua_diosa_v1.py` |
| Altura hasta la coronilla / con la cresta | ≈ 2,85 m / ≈ 3,0 m | sí | `estatua_diosa_v1.py` |
| Punta del ala y cuenco alto | 3,1–3,4 m | sí | `estatua_diosa_v1.py` |
| Saliente del ala desde el eje | ≤ 1,4 m | sí | `estatua_diosa_v1.py` |
| Triángulos | < 8.000 | no | `kit.tri_count` |
| Color de la piedra (oscuro / claro) | `#3A3B40` / `#55565B` | sí | `EstatuaDiosa` |
| Escala de la llama frente a la llamita | ×0,9 de ancho, ×1,7 de alto | sí | `EstatuaDiosa.escala_llama` |
| Energía / alcance de cada luz | 1,1 / 4 m | sí | `EstatuaDiosa.energia_luz`, `alcance_luz` |
| Colisión | caja 1,1 × 3,0 × 1,1 m, capa `Capas.ESCENARIO` | sí | `estatua_diosa.tscn` |
| Posición en la demo | (−2,9, 0, 12,55), mirando a +X | sí | `demo.tscn`, nodo `EstatuaDiosa` |

### Casos límite

- **Golpes, flechas y fuego:** se comporta como un pilar. No implementa el contrato golpeable ni se rompe.
- **Saltar al pedestal:** imposible; la caja de colisión llega hasta arriba. El ala y los brazos no chocan.
- **Tapar al caballero:** la piedra se trama, como los pilares. Las llamas no.
- **Pausa, muerte, reinicio y descanso en el memorial:** no cambia de estado.
- **Cambiar `encendida` varias veces seguidas:** nunca duplica llamas ni luces.
- **Zoom cerca, normal y lejos:** la silueta se reconoce en los tres.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Antorchas | Dos estados, con llama blanca | Siempre blanca (sin contraste entre lugares); fuego cálido (no dice «esperanza»); llamas de piedra | Álvaro |
| Proporción | Monumental y esbelta, ≈ 3 m | Cabezona (menos solemne; ala y armadura diminutas); 2 m (impone menos) | Álvaro |
| Pose | Una antorcha alta y otra baja | Las dos en alto; las dos a media altura | Álvaro |
| Rostro | Estándar, sin ojos ni boca | Ojos lisos y boca cerrada (propuesta de Claude); ojos cerrados | Álvaro |
| Ala | Desplegada y alzada | Medio plegada (menos silueta); horizontal (ocupa y tapa demasiado) | Álvaro |
| Conservación | Antigua pero entera | Intacta; en ruina (las mismas roturas se repetirían) | Álvaro |
| Alcance | Modelo, escena y una en la demo, encendida | Darle función ahora (otra tarea) | Álvaro |
| Lado del ala y de la antorcha alta | Ala a su derecha; antorcha alta a su izquierda | Mismo lado: se enredan y descompensan la silueta | Claude |
| Emblema | Llama | Medusa: mitología real y poco legible a esta escala | Claude |
| Sombreador | Uno nuevo | `escenario.gdshader`: en las caras que miran arriba pinta losas y musgo, y eso caería en el rostro | Claude |
| Importación | Con `importar_personaje.gd`, como los demás `.glb` | Sin él (lo previsto): la batería exige el acabado en todos. No afecta: el material se sustituye entero al instanciar | Claude |
| Colocación | Nodo en `demo.tscn` | Por código en `Nivel`: lo colocado a mano va en la escena | Claude |

## Impacto en lo existente

- **Regla del blanco:** `LlamaEsperanza` dice ser «lo único blanco puro». La regla (el blanco es de la esperanza) se
  mantiene; hay que actualizar ese comentario y `docs/biblia_arte.md` para incluir las antorchas de la diosa.
- **Proporción cabezona:** la estatua es una excepción, porque es una escultura y no un personaje. Se anota en la biblia.
- **Zona de inicio:** el hueco está entre `CajaInicio2` (−2,1, 11,4) y `VasijaInicio3` (−3,0, 13,7), junto al muro
  oeste, lejos de la cámara. El caballero sale en (0, 0, 13): la ve a su lado y no le corta el paso.
- **Hierba:** `Decorado` planta matas en la zona; hay que añadir el pedestal a `Decorado.SIN_HIERBA`. Eso mueve algunas
  matas de sitio (cambia la secuencia aleatoria): es solo estético.
- No hay otras tareas abiertas. `juego/tareas_pendientes.txt` recoge «Ofrecer esperanza en el templo para iluminar el
  pueblo»: esta estatua queda preparada para esa mecánica.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/escenario/estatua_diosa/estatua_diosa_v1.py` | Nuevo: modelo, `.glb` y vistas (patrón: `trono_v1.py`, `memorial_v1.py`) |
| `arte/exportados/estatua_diosa/`, `juego/arte/estatua_diosa/` | Nuevos: `estatua_diosa_v1.glb` y su copia |
| `arte/previews/estatua_diosa/` | Nuevo: vistas de Blender y capturas del juego |
| `juego/arte/shaders/piedra_tallada.gdshader` | Nuevo |
| `juego/scripts/escenario/estatua_diosa.gd` | Nuevo: `EstatuaDiosa` |
| `juego/escenas/estatua_diosa.tscn` | Nuevo |
| `juego/escenas/demo.tscn` | Nodo `EstatuaDiosa`, con `encendida = true` |
| `juego/scripts/escenario/llama_esperanza.gd` | Sacar la construcción de la llama a una función estática con escala; comentario del blanco |
| `juego/scripts/escenario/decorado.gd` | `SIN_HIERBA`: rectángulo del pedestal |
| `juego/pruebas/unitarias/prueba_estatua_diosa.gd`, `juego/pruebas/guiones/estatua.gd` | Nuevos |
| `docs/estatua_diosa.md` (nuevo), `docs/biblia_arte.md` | Ficha de diseño; paleta, excepción de proporción y regla del blanco |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/arte_reglas.md`, `arte.md`, `escenario_objetos.md`,
  `escenas.md`, `pruebas.md`, `herramientas.md`; `ia/conocimiento/mecanicas/acabado_visual.md` y `niveles_demo.md`.
- **Actualizar al terminar:**
  - `estructura/arte.md`: script, carpeta `estatua_diosa`, sombreador y comando;
  - `estructura/escenario_objetos.md`: `EstatuaDiosa` y la función compartida de la llama;
  - `estructura/escenas.md`: la escena y el nodo de la demo;
  - `estructura/pruebas.md`: la unitaria y el guion; `estructura/documentacion.md`: `docs/estatua_diosa.md`;
  - `mecanicas/niveles_demo.md` y `mecanicas/acabado_visual.md`: la estatua y la regla del blanco;
  - los dos índices: palabras clave «estatua, diosa, ala, antorcha, esperanza, piedra tallada».
- **Corregido durante el refinado:** `niveles_demo.md` (−Z avanza hacia arriba a la **derecha** en pantalla) y
  `escenas.md` (los tronos llevan colisión). La cabecera de `nivel.gd` (línea 7) repite el error de la dirección:
  corregir ese comentario al implementar.

## Arte y sonido

- Sin animaciones ni sonido. El modelo se construye con `kit.py` y se funde en pocas mallas, por tono (piedra y sombra
  del rostro).
- **Vistas de Blender:** frente, espalda, los dos lados, cámara de juego desde sus dos tres cuartos (azimut 225 y 315,
  elevación 35) y primer plano de la cara.
- **Cruces que hay que medir** (`comprobar_choques.py` no cubre esta figura; la medida va en el propio script): yelmo
  con ala y espalda; antorcha alta con cabeza, cresta y ala; antorcha baja con ala, túnica y peto. Todas ≥ 1 cm.
- Referencias: ninguna imagen. «Sephiroth one-winged angel» vale solo por la idea de un ala única grande y
  desplegada; el diseño es propio.

## Plan de implementación

1. **Volúmenes:** pedestal, cuerpo, cabeza, brazos, antorchas y ala en bruto. Vistas y medidas de cruces.
   **Enseñárselo a Álvaro antes de detallar.**
2. **Detalle:** rostro, yelmo, égida, pteruges, pliegues, plumas, emblema y desgaste. Medir, contar triángulos y enseñar.
3. Exportar, copiar a `juego/arte/` e importar. Escribir `piedra_tallada.gdshader`.
4. Extraer la llama de `LlamaEsperanza` sin cambiar su aspecto (guion `curar` y unitarias en verde).
5. Prueba unitaria y después `EstatuaDiosa` y su escena, con los dos estados.
6. Colocarla en la demo, `SIN_HIERBA` y guion `estatua` con capturas. Ajustar luz y color, y enseñárselo a Álvaro.
7. Actualizar `docs/` y el conocimiento.
8. Verificación final: romper cada prueba a propósito y `pruebas.bat` en verde.

## Criterios de aceptación

- [ ] **CA1** — Se reconocen la mujer, el ala única, las dos antorchas y la armadura a lo Atenea. · *Cómo se comprueba:* hoja de vistas; lo valida Álvaro.
- [x] **CA2** — La cara se ve entera desde los dos tres cuartos con la cámara de juego; no la tapan brazos, antorchas, yelmo ni ala. · *Cómo se comprueba:* vistas a azimut 225 y 315, elevación 35. · *Evidencia:* `juego_225.png`, `juego_315.png`
- [x] **CA3** — Las medidas cumplen la tabla, tiene < 8.000 triángulos y los cruces medidos dan ≥ 1 cm. · *Cómo se comprueba:* salida del script de Blender. · *Evidencia:* 7.862 triángulos; cruce mínimo 3,2 cm; ala 3,45 m y saliente 1,36 m (5 cm más alta de lo orientativo)
- [x] **CA4** — Apagada no tiene luces, llamas ni partículas; encendida tiene dos llamas y dos luces blancas en sus vacíos; alternar 5 veces no duplica nada. · *Cómo se comprueba:* unitaria `prueba_estatua_diosa`. · *Evidencia:* unitaria `prueba_estatua_diosa`
- [x] **CA5** — Sus llamas no están en `llamas_esperanza`, y quedarse a su lado 3 s no cambia la esperanza. · *Cómo se comprueba:* unitaria y guion `estatua`. · *Evidencia:* unitaria y guion `estatua`
- [x] **CA6** — El caballero choca con el pedestal y no puede subirse saltando. · *Cómo se comprueba:* guion `estatua`. · *Evidencia:* guion `estatua`
- [x] **CA7** — El camino de la zona de inicio a las ruinas y a la sala del trono sigue libre. · *Cómo se comprueba:* guiones `recorrido` y `trono`. · *Evidencia:* guiones `recorrido` y `trono`
- [ ] **CA8** — En la demo se lee como piedra gris oscura, sin musgo en la cara, y se trama cuando tapa al caballero. · *Cómo se comprueba:* capturas encendida, apagada, con los tres zooms y con el caballero detrás; lo valida Álvaro.
- [ ] **CA9** — Las llamitas de esperanza se ven y se recogen igual que antes. · *Cómo se comprueba:* guiones `curar` y `tutorial_combate1`; captura antes y después. · *Evidencia:* guiones en verde; el código de la llama se movió sin cambiar valores. Falta la captura de antes y después.
- [x] **CA10** — `pruebas.bat` en verde, sin errores de Godot ni fugas. · *Cómo se comprueba:* `juego/pruebas/resultado.txt`. · *Evidencia:* batería completa: 0 fallos

## Pruebas

| Prueba | Qué cubre | Qué se rompe a propósito |
|---|---|---|
| Unitaria `prueba_estatua_diosa` | Estados, número de llamas y luces, color blanco, vacíos del `.glb`, grupo, capa de colisión | No borrar las llamas al apagar; meterlas en `llamas_esperanza` |
| Guion `estatua` | Choque, salto al pedestal, esperanza sin cambios; capturas | Quitar la colisión; bajar la caja a la altura del pedestal |

## Riesgos

- **Figura orgánica por código:** es lo que peor sale (`docs/biblia_arte.md`). Se mitiga con formas geométricas
  (pliegues, escamas y plumas repetidos) y con la validación de volúmenes del paso 1.
- **Demasiado gris sobre gris:** puede confundirse con el escenario. Se ajustan el tono y la luz de las llamas.
- **Luz blanca en la primera pantalla:** puede quemar al caballero o parecer un objeto que se recoge. Se ajusta la
  energía y se valida jugando.
- **Que parezca usable:** sin destello ni aviso; si aun así confunde, se adelanta la tarea de su función.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-12 — creada; dos rondas de preguntas con Álvaro.
- 2026-12-12 — aprobada por Álvaro.
- 2026-12-12 — implementada. Álvaro dio por buenos los volúmenes. Quedan CA1 y CA8 (los valida él) y la captura de CA9.
