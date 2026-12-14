# Poblado Rume: anexo subterráneo de la demo

- **Tarea:** `poblado-rume`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-13 · **Última revisión:** 2026-12-13
- **Depende de:** `diseno-rumes` implementada y en `main` (sus modelos y escenas viven aquí).

## Petición original

> (Al refinar `diseno-rumes`. «Opción 1» era: el anciano se coloca ya en el juego y la estatua de la diosa es obra de los
> Rumes.) Opción 1, pero creando una pequeña area, anexa al inicio, que haga de mini demo de "Poblado Rume". Es un lugar
> subterráneo, con estética similar a Guadosalam de Final Fantasy X. Algo pequeño, solo de ejemplo.

## Resumen

Un anexo pequeño de la demo, al oeste de la zona de inicio: se cruza un túnel de raíces y se llega a la plaza de un
poblado dentro de un nudo de raíces gigantes, con dos casas, una pasarela y setas que alumbran. Al entrar, el atardecer se
apaga. Ahí viven los tres Rumes, que dejan la sala del trono.

## Experiencia de juego buscada

- **Cambio de mundo en pocos pasos:** del atardecer gris a una penumbra verde y cálida. Tranquilo y acogedor.
- **Guadosalam, en palabras:** aldea metida en las raíces de un árbol inmenso; suelos y pasarelas curvos de madera viva,
  casas que son bultos de la propia raíz con puertas redondas, nada recto, penumbra con luces suaves. Se toma el ambiente,
  no se copia ningún diseño.

## Alcance

- **Incluye:** zona `poblado_rume`, túnel, plaza, árbol-raíz central, dos casas cerradas, pasarela con rampa, setas, cambio
  de luz, traslado de los Rumes y guion de prueba.
- **No incluye:** interiores, diálogos, comercio, misiones, enemigos, objetos rompibles, sonido ambiente, cambio de escena
  ni el diseño de niveles definitivo del poblado.

## Diseño

### Planta (coordenadas de Godot; norte = −Z, la cámara mira desde +X +Z)

| Pieza | Dónde y cómo |
|---|---|
| Entrada | Hueco en `muro_inicio_izq` (x −4 → −3,6), z 13,6 → 15,2: 1,6 m, como la de la sala del trono. Lo enmarcan dos raíces que se cruzan. |
| Túnel | x −7 → −4, z 13,6 → 15,2, a ras de suelo. Tres arcos de raíz con aire entre ellos. No es de ninguna zona. |
| Plaza (zona `poblado_rume`) | `Rect2(-17, 12.6, 10, 9)`: x −17 → −7, z 12,6 → 21,6. Poblada. |
| Límites | Norte y oeste, pared de raíces y roca de ≤ 2,6 m. Sur y este, raíces bajas de 0,5 m, para no tapar, con un **tope invisible** hasta 2,6 m: si no, se saltarían. El túnel lleva el mismo tope a los lados. |
| Árbol-raíz central | En (−12,3, 17,2), radio ≈ 0,8 m, alto ≈ 2,4 m: raíces retorcidas con setas y la llama de la diosa tallada, hacia la cámara. |
| Casa 1 | Junto a la pared norte, hacia (−10, 13,9), puerta al sur. |
| Casa 2 | Junto a la pared oeste, hacia (−15,7, 19,6), puerta al este. |
| Pasarela | Esquina noroeste, a 0,9 m de alto y 1,4 m de ancho, curva. Se sube por una rampa de ≥ 2,6 m (≤ 20°). Arriba, un mirador sobre la plaza. |
| Setas | Grupos en bordes y casas; como mucho seis con luz propia. |

**Por qué ahí:** la cripta acaba en z = 10 y queda detrás desde la cámara. Una pared de 2,6 m tapa ≈ 2,6 m hacia −Z, así que
con el borde norte en z = 12,6 no tapa la cripta. Si la pared sube, hay que alejarla.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Luz de las setas | `#5FE0B8`, energía 1,0, alcance 3,5 m, sin sombras | sí | `PobladoRume` |
| Ventanas | ámbar `#FFC27A`, solo material que brilla, sin luz | sí | `PobladoRume` |
| Sol dentro | 1,4 → 0,05 | sí | `PenumbraRume` |
| Relleno dentro | 0,22 → 0,08 | sí | `PenumbraRume` |
| Ambiente dentro | color → `#2E4A44`, energía 0,5 → 0,35 | sí | `PenumbraRume` |
| Triángulos del poblado | < 40.000 | no | — |

### El cambio de luz

- Depende de **dónde está el caballero, no de un temporizador**: una función pura `PenumbraRume.cantidad(p)` da 0 fuera y 1
  dentro, con transición suave a lo largo del túnel (x −4,5 → −7). Si se para a mitad, la luz también.
- El valor aplicado persigue al pedido en ≈ 0,5 s, para que una reaparición no dé un salto brusco.
- Los valores de fuera se leen de la escena al empezar, no se copian en el código. Al salir quedan **exactamente** iguales.
- Con la penumbra también se oscurece lo poco del inicio que se vea por el borde. Es lo buscado.

### Casos límite

- **Muerte, «Reiniciar» o salir al menú dentro:** la luz vuelve a la de fuera; el `Environment` no se queda modificado al
  recargar la escena.
- **Pausa dentro:** la luz se queda quieta.
- **Armas:** al ser zona poblada se guardan solas, como en la aldea.
- **Pasarela:** caer son 0,9 m, sin daño. Desde ella (0,9 m + 1 m de salto) no se superan las paredes de 2,6 m.
- **Lo que tapa al caballero** (túnel, árbol, casas) se vuelve transparente: todo lo alto usa `no_tapar.gdshaderinc`.
- **Nadie entra ni sale:** los Rumes no cruzan el túnel (`Deambulante` no sale de su zona) y no hay enemigos cerca.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Tarea propia | Sí, después de `diseno-rumes` | Todo en una: demasiado larga | Álvaro |
| Subterráneo | Anexo, la luz cambia al entrar | Escena aparte: al volver se reinicia la demo | Álvaro |
| Contenido | Plaza, dos casas, árbol-raíz, pasarela y setas | Solo la plaza; interior visitable (hay que resolver la cámara) | Álvaro |
| Estética | Guadosalam (FFX) | — | Álvaro |
| La estatua | Obra de los Rumes: su llama, tallada en el árbol. La estatua no cambia | — | Álvaro |
| Lado del inicio | Oeste | Este: ocupado por el trono. Sur: queda delante de la cámara y taparía el inicio | Claude |
| Altura del suelo | A ras, sin bajar | Hundirlo: obliga a rampas largas y se acerca al agua (−2,2 m) | Claude |
| Sin techo | Paredes, penumbra y arcos sugieren la cueva | Techo: con cámara isométrica taparía todo | Claude |
| Raíces | Modeladas en Blender por código (`kit.tube`) | Bloques de `Nivel`: son cajas, y aquí nada es recto | Claude |
| Colisiones | Cajas y cápsulas simples puestas en Godot | Colisión por malla: el caballero se engancharía en las raíces | Claude |

## Impacto en lo existente

- **`nivel.gd` tiene 486 líneas** (límite ≈ 600): solo recibe la zona, el hueco del muro y los bloques de suelo. El resto va
  en componentes.
- **`Decorado`:** el islote de (−7,2, 14,0) ocupa el túnel: se mueve o se quita. Comprobar que los de (−13,0, 11,6) y
  (−13,6, 3,0) no asoman. La hierba se siembra por `ZONAS`: excluir el poblado.
- **`VasijaInicio3`** (−3,0, 13,7) tapa la entrada: moverla, p. ej., a (−1,9, 16,2).
- **Estatua de la diosa:** su pedestal acaba en z = 13,1; la entrada queda a 0,5 m. No se mueve.
- **`Nivel.suelo_en()`:** `madera` en el poblado (los pasos ya la conocen).
- **`prueba_zonas_pobladas`** y el guion `trono` cambian: los Rumes dejan la sala del trono.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/escenario/poblado_rume/poblado_rume_v1.py` (nuevo) | Piezas: arco, pared de raíces, árbol-raíz, casa, pasarela, setas. Modelo a imitar: `estatua_diosa_v1.py` |
| `juego/arte/poblado_rume/` (nuevo) | Los `.glb`, con `importar_personaje.gd` en su `.import` (lo exige `prueba_modelos_con_acabado`) |
| `juego/arte/shaders/` | Reutilizar `madera_decorado.gdshader` (modo 0, eje de la veta en el color del vértice). Uno nuevo solo si no basta |
| `juego/scripts/escenario/poblado_rume.gd` (nuevo) | `PobladoRume`: coloca piezas, colisiones, luces y materiales |
| `juego/scripts/escenario/penumbra_rume.gd` (nuevo) | `PenumbraRume`: `cantidad(p)` y aplicación a `Sol`, `Relleno` y `Entorno` |
| `juego/scripts/escenario/nivel.gd` | `ZONAS`, `POBLADAS`, `BLOQUES` (muro oeste partido, suelos), `suelo_en()`, cabecera |
| `juego/scripts/escenario/decorado.gd` | `ISLOTES`, hierba |
| `juego/escenas/demo.tscn` | Nodo `Rumes` (posiciones nuevas), `Reaparicion/PobladoRume`, `VasijaInicio3`, los dos componentes |
| `juego/pruebas/guiones/poblado_rume.gd` (nuevo), `trono.gd`, `unitarias/prueba_escenario.gd`, `unitarias/prueba_penumbra_rume.gd` (nueva) | Ver «Pruebas» |

## Conocimiento

- **Leer para implementar:** `mecanicas/niveles_demo.md`, `mecanicas/acabado_visual.md`, `mecanicas/npc.md`;
  `estructura/escenario_niveles.md`, `escenas.md`, `arte.md`, `arte_reglas.md`, `pruebas.md`; `docs/rumes.md` (lo crea
  `diseno-rumes`).
- **Actualizar o crear al terminar:** `mecanicas/niveles_demo.md` (zona nueva), `mecanicas/npc.md` (dónde están los Rumes),
  `mecanicas/acabado_visual.md` (penumbra), `estructura/escenario_niveles.md`, `escenas.md`, `arte.md`, `pruebas.md` e
  índices. Palabras clave: poblado, rume, raíces, setas, subterráneo, túnel, penumbra, pasarela.
- **Corregido durante el refinado:** nada.

## Arte y sonido

- **Paleta:** raíz `#54402C` / `#33261B`, musgo `#3E4F2C`, roca la `piedra` de `Nivel`, puertas con cerco de cobre
  `#A8622F`, setas `#E9D9B4` con luz `#5FE0B8`. **Ninguna luz blanca:** es de la esperanza.
- **Raíces:** pocas y gruesas, que se lean de lejos: 8-14 cm de radio las finas, 25-40 cm las gordas.
- **Sonidos:** ninguno nuevo. Los pasos, sobre madera.

## Plan de implementación

1. **Greybox jugable:** zona, hueco, túnel, plaza, pasarela y rampa con cajas; topes, islote, hierba y vasija. Se recorre
   entero. **Parada: Álvaro lo recorre y valida tamaño y planta.**
2. `PenumbraRume` con su unitaria.
3. Piezas en Blender, con vistas. **Segunda parada: enseñarlas.**
4. Importarlas y sustituir el greybox; colisiones simples, materiales y setas.
5. Trasladar a los Rumes: el anciano pasea por la plaza, la mujer junto a la casa 1 y el artesano junto a la 2.
6. Guion, capturas y rendimiento. **Tercera parada: capturas del conjunto.**
7. Actualizar el conocimiento.
8. `pruebas.bat` en verde.

## Criterios de aceptación

- [x] **CA1** — Se va andando del inicio a la plaza y se vuelve, sin engancharse · *Cómo se comprueba:* guion `poblado_rume` · **guion `poblado_rume` en verde**
- [x] **CA2** — Se sube a la pasarela por la rampa y se llega al mirador sin saltar · *Cómo se comprueba:* guion `poblado_rume` · **guion `poblado_rume` en verde**
- [x] **CA3** — Solo se sale del poblado por el túnel, también si se salta en los bordes o desde la pasarela · *Cómo se comprueba:* guion `poblado_rume` · **guion `poblado_rume`: 17 bordes**
- [x] **CA4** — `cantidad(p)` vale 0 en el inicio y el resto de la demo, 1 en la plaza, y crece sin saltos por el túnel · *Cómo se comprueba:* `prueba_penumbra_rume.gd` · **`prueba_penumbra_rume` en verde**
- [x] **CA5** — Al salir, reaparecer fuera o recargar, la luz es exactamente la de antes · *Cómo se comprueba:* guion `poblado_rume` · **guion `poblado_rume`: al salir, al reaparecer fuera y en la luz guardada de la escena (no recarga la escena entera)**
- [x] **CA6** — Zona poblada: las armas se guardan al entrar · *Cómo se comprueba:* `prueba_escenario` y guion `poblado_rume` · **`prueba_escenario` y guion en verde**
- [x] **CA7** — Los tres Rumes están en el poblado y el anciano no sale de él · *Cómo se comprueba:* guion `poblado_rume` · **guion `poblado_rume` en verde**
- [x] **CA8** — Desde la cripta, las paredes del poblado no tapan nada · *Cómo se comprueba:* captura en el marcador `Cripta` · **`arte/previews/poblado_rume/juego/cripta.png`**
- [x] **CA9** — Se siente subterráneo, recuerda a Guadosalam y los Rumes se distinguen en la penumbra · *Cómo se comprueba:* capturas; lo valida Álvaro jugando · **aprobado por Álvaro: «Está perfecto»**
- [x] **CA10** — ≥ 60 fps a 1080p en la plaza · *Cómo se comprueba:* medida con ventana, como `tutorial_rendimiento` · **190 fps de media (ventana de 1920 × 1061, sin vsync)**
- [x] **CA11** — `pruebas.bat` en verde · *Cómo se comprueba:* `juego/pruebas/resultado.txt` · **batería completa, 0 fallos**

## Pruebas

- **Nuevas:** guion `poblado_rume` y unitaria `prueba_penumbra_rume`. Cambian `prueba_zonas_pobladas` y `trono`.
- **Se romperá a propósito:** cerrar el hueco del muro; rampa a 50°; no restaurar el ambiente al salir; quitar la zona de
  `POBLADAS`; quitar un tope invisible.

## Riesgos

- **Que no parezca subterráneo:** sin techo, todo depende de la luz. Por eso la penumbra va antes que el arte (paso 2).
- **Demasiado oscuro:** si los Rumes no se leen, subir el ambiente antes que añadir luces.
- **Agua y horizonte visibles por el borde:** si con la penumbra aún se ve el agua, rodear la plaza de roca oscura.
- **Curvas y colisiones:** aproximar las curvas con cajas cortas deja aristas; medir enganches en el guion.

## Preguntas abiertas

- Ninguna que cambie lo que se construye. La planta es un valor inicial: se valida en la parada del paso 1.

## Historial

- 2026-12-13 — creada durante el refinado de `diseno-rumes`.
- 2026-12-13 — aprobada por Álvaro.
- 2026-12-14 — implementada; planta y piezas aprobadas por Álvaro en sus paradas. Conjunto (CA9) aprobado por Álvaro. Valores de la penumbra y
  desviaciones, en `PROGRESO.md`.
- 2026-12-14 — añadido a petición de Álvaro tras aprobar el conjunto: venas de savia bioluminiscente con latido en la madera viva y copos
  de luz flotando, sutiles.
