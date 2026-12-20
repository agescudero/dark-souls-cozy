# Mundo continuo — mecánica

> El juego es un único escenario: de una zona a otra se anda, sin pantallas de carga. **Palabras clave:** mundo, tramo,
> continuo, costura, pantalla de carga, zona nueva, desplazamiento, ampliar el nivel, santuario, foso, rampa, ladera, cámara de la llama, tramo 3, jefe.

## Qué hace (para el jugador)
- Se pasa de una zona a la siguiente andando, sin fundidos ni cargas, y no se nota dónde acaba una.
- En el tutorial: con el memorial del aliado formado, el derrumbe tras el arco roto deja un paso entre dos rocas hacia
  el **santuario de Elanda** (de momento en greybox; con estatuas de Elanda, vasijas y llamitas): atrio, patio de las raíces, hornacina, plaza, paso
  y patio del arquero con su rampa, pasaje, escalinata con galería, terraza, sala del foso y puerta de salida. Tras la
  puerta. Tras ella, el pasillo, la escalinata y la **cámara de la llama** (tramo 3: piedra monumental y noche de `t3-atmosfera`, con el mago negro como jefe) y, al
  cruzar el arco de su salida (solo con los sellos apagados, tras inspeccionar el sombrero del mago), «Continuará…» y la demo (provisional).
- Caer al foso devuelve a la plataforma, lejos del borde, con un rombo menos.

## Reglas (norma para todo el proyecto)
La norma está en `docs/arquitectura.md`, «7. Mundo continuo». Lo esencial: zona nueva = tramo, no escena; un tramo no
nombra a otro; excepciones admitidas, menú → partida, «Reiniciar» y «Continuará…» → demo (temporal).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Desplazamiento del Tramo2 | (74, 0, −55,5) | `MapaRuinas.DESPLAZAMIENTO` |
| Camino de entrada | 4 m de ancho, a Y +0,5 | `MapaRuinas.CAMINO`, `ANCHO_CAMINO`, `ALTURA` |
| Rocas del derrumbe (mundo) | (83,5, 5,7) y (88,8, 4,9); paso ≈ 2,66 m | `MapaTutorial.ROCAS` |
| «Continuará…» (local del Tramo3) | segmento (18, 5)–(22, 5), a ≤ 0,8 m | `MapaCamara.FIN_A`, `FIN_B`, `FinProvisional.distancia` |
| Desplazamiento del Tramo3 | (188, 0, −71) | `MapaCamara.DESPLAZAMIENTO` |
| Dibujo del Tramo2 / del Tramo3 | el del 2 acaba en x = 125 (x = 11 del 3); el del 3 es `Rect2(11, 0, 40, 58)`: las celdas de la cámara son del 3 | `MapaRuinas.MAPA`, `MapaCamara.MAPA` |
| Alturas de la cámara de la llama | pasillo +8,5; escalinata de z = 35 a z = 29 (14°); cámara y salida +10 | `MapaCamara.altura_escalinata()` |
| Muros de la cámara | 5 m al norte y al oeste, 1 m al sur y al este (cajas) | `MapaCamara.MUROS` |
| Alturas del santuario | de +0,5 (atrio) a +8,5 (lo alto); ninguna pendiente > 16,5° | `MapaRuinas`, `prueba_mapa_ruinas` |
| Rampa del arquero | zigzag de 2,4 m: (69, 22) → (69,5, 17,5) → (68,5, 15,8) → (60, 15,5) → (61,5, 12) | `MapaRuinas.RAMPA` |
| Foso | x 104–119,5, z 16,65–20 (3,35 m de hueco); punto seguro a ≥ 1 m del borde | `MapaRuinas.FOSO`, `MARGEN_SEGURO` |
| Muro de contención | x 81–85, sigue la escalinata + 0,6 (tope 8,5) | `MapaRuinas.alto_muro_reten()` |
| Claro del bosque ante estatuas, vasijas, llamitas y arbustos | 5,5 m hacia la cámara; radio 1,8 m (estatuas, 2,8) | `MapaRuinas.CLARO_LARGO`, `CLARO_RADIO`, `CLARO_RADIO_ESTATUA`, `tapa_desvio()` |
| Aumento de arranque que obliga a preguntar | más de 1 s en una tarea | `docs/arquitectura.md` §7 |

## Cómo está hecho
- `NivelPorTramos` compone; cada `Tramo` trabaja en sus coordenadas locales y colgado de su nodo desplazado.
- En la costura: lo pisable es el máximo de los tramos, la altura es continua y cada celda de suelo la construye un
  solo tramo. El bosque y el esparcido se reparten como si el tramo estuviera solo y luego se filtran.
- Las rocas del derrumbe antiguo (`MapaTutorial.DERRUMBE_ANTIGUO`) solo se usan para que el bosque del tramo 1 salga
  árbol por árbol igual que antes.
- Los límites invisibles van en su capa (`Capas.LIMITES`): personajes, escombros y monedas chocan; flechas y bolas de
  fuego pasan. La vista de los enemigos (`vigilancia.gd`) **todavía se corta en ellos**: `t2-arqueros` tiene que revisarlo.
- Archivos: [escenario_tramos](../estructura/escenario_tramos.md).

## Pruebas
- Unitarias `prueba_tramos` (costura) y `prueba_mapa_ruinas` (alturas, pendientes, nada tapa); guiones
  `tutorial_costura` (la costura), `t2_recorrido` (del derrumbe a ⑳, con fotos), `t2_exploracion` (desvíos) y `t2_limites` (bordes, foso, flechas), `t3_recorrido` (de la puerta del foso a ⑩ y «Continuará…») y `t3_limites` (bordes, nada tapa, encuadre de combate); unitaria `prueba_mapa_camara`.

## Relacionadas
- [tutorial](tutorial.md), [vida_muerte_reaparicion](vida_muerte_reaparicion.md) (sitio de reaparición), [memorial](memorial.md).

## Historia
- Tarea `t2-mundo-continuo`: primer reparto por tramos. (El SPEC está en `juego/tasks/t2-mundo-continuo/`.)
- Tarea `t2-greybox`: el santuario entero en greybox.
- Tarea `t2-desvios-estatuas`: estatuas, vasijas, llamitas y arbustos; claro del bosque delante de ellos.
- Tarea `t3-greybox`: el tramo 3 (cámara de la llama) en greybox; el «Continuará…» pasa a su salida; `MapaRuinas.MAPA` se recorta a 125 y el relieve se comparte (`CampoRelieve`).
- Tarea `t3-atmosfera`: la cámara de la llama pasa de greybox a piedra monumental con luz, vegetación, partículas y sonido (`AtmosferaCamara`, `VegetacionCamara`).

## Más detalle
- `docs/niveles/tutorial_02_prompt.md`, §5.1 y §5.2.
- Tarea `t3-ritual-fase1`: la cámara del jefe es un tramo con sellos de brasas (`Capas.LIMITES`) que cierran entrada y salida; sigue sin cambio de escena ([jefe_mago_negro](jefe_mago_negro.md)).
