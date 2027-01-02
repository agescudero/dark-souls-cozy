# Mundo continuo — mecánica

> El juego es un único escenario: de una zona a otra se anda, sin pantallas de carga. **Palabras clave:** mundo, tramo,
> continuo, costura, pantalla de carga, zona nueva, desplazamiento, ampliar el nivel, horneado, arranque, santuario, foso, rampa, ladera, cámara de la llama, tramo 3, tramo 4, sello, sala del sello, mirador, bajada, jefe, lejos, dormir, rendimiento, MultiMesh.

## Qué hace (para el jugador)
- Se pasa de una zona a la siguiente andando, sin fundidos ni cargas, y no se nota dónde acaba una.
- En el tutorial: con el memorial del aliado formado, el derrumbe tras el arco roto deja un paso entre dos rocas hacia
  el **santuario de Elanda** (de momento en greybox; con estatuas de Elanda, vasijas y llamitas): atrio, patio de las raíces, hornacina, plaza, paso
  y patio del arquero con su rampa, pasaje, escalinata con galería, terraza, sala del foso y puerta de salida. Tras
  ella, el pasillo, la escalinata y la **cámara de la llama** (tramo 3: piedra monumental y noche de `t3-atmosfera`, con el mago negro como jefe) y, al
  cruzar el arco de su salida (solo con los sellos apagados, tras inspeccionar el sombrero del mago), el **tramo 4**: el pasillo del relieve con su escalinata, la sala del sello (con la puerta grande, cerrada por ahora) y el mirador (en greybox, sin enemigos); al final, la bajada, que sigue en el **tramo 5** (`t5-greybox`: el descenso hasta el poblado, en greybox; de momento, solo con enemigos en [el campo de los troncos](troncos_rodantes.md), y la [isla arcana](vista_arcana_isla.md) al oeste del terraplén); en su último recodo, «Continuará…» y la demo (provisional).
- Caer al foso devuelve a la plataforma, lejos del borde, con un rombo menos.

- **Carga por proximidad** (`carga-por-proximidad`): al jugar, tras la pantalla de carga solo está montado lo cercano a donde aparece el caballero (el campamento y lo que quede a < 45 m); cada zona se monta mientras se anda, a trozos de 4 ms por fotograma, desde que está a < 80 m, y antes de los 45 m está entera. Lo montado ya no se borra. Con el piloto y en las utilidades, todo de golpe (`MontajeTramos`, `NivelPorTramos.iniciales()` / `asegurar()`).
- **Un tramo nuevo declara `pasos()` y `recursos()`** y **no empieza nada visible ni sonoro al montarse** (puede montarse a media partida o tras la pantalla de carga): lo de empezar la partida espera a la señal `completado` (como `TutorialInicio`).
- **Ni mide el suelo con un rayo al montarse:** tras la pantalla de carga la escena está parada, y a medio montar el tramo no procesa y sus cuerpos no están en la física, así que el rayo no encuentra nada. La altura se da con datos (`MapaX.ALTURA…`) y el rayo, si lo hay, solo la afina (`MagoNegro._apoyar_en()`). Los guiones cargan de golpe: solo `tutorial_carga` lo ve.

## Reglas (norma para todo el proyecto)
La norma está en `docs/arquitectura.md`, «7. Mundo continuo». Lo esencial: zona nueva = tramo, no escena; un tramo no
nombra a otro; excepciones admitidas, menú → partida, «Reiniciar» y «Continuará…» → demo (temporal).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Desplazamiento del Tramo2 | (74, 0, −55,5) | `MapaRuinas.DESPLAZAMIENTO` |
| Camino de entrada | 4 m de ancho, a Y +0,5 | `MapaRuinas.CAMINO`, `ANCHO_CAMINO`, `ALTURA` |
| Rocas del derrumbe (mundo) | (83,5, 5,7) y (88,8, 4,9); paso ≈ 2,66 m | `MapaTutorial.ROCAS` |
| «Continuará…» (local del Tramo5) | segmento (60, 2,5)–(64, 2,5), a ≤ 0,8 m, sin condiciones | `MapaDescenso.FIN_A`, `FIN_B`, `FinProvisional.distancia` |
| Desplazamiento del Tramo5 | (184, 0, −295); el tramo 4 le cede su dibujo al oeste de x₄ = 14 | `MapaDescenso.DESPLAZAMIENTO`, `MapaSello.CEDE_OESTE`, `Tramo.cede()` |
| Desplazamiento del Tramo3 | (188, 0, −71) | `MapaCamara.DESPLAZAMIENTO` |
| Dibujo del Tramo2 / del Tramo3 | el del 2 acaba en x = 125 (x = 11 del 3); el del 3 es `Rect2(11, 0, 40, 58)`: las celdas de la cámara son del 3 | `MapaRuinas.MAPA`, `MapaCamara.MAPA` |
| Alturas de la cámara de la llama | pasillo +8,5; escalinata de z = 35 a z = 29 (14°); cámara y salida +10 | `MapaCamara.altura_escalinata()` |
| Muros de la cámara | 5 m al norte y al oeste, 1 m al sur y al este (cajas) | `MapaCamara.MUROS` |
| Desplazamiento del Tramo4 | (188, 0, −115); su dibujo es `Rect2(0, 0, 48, 46)`: lo de z ≥ 46 es del tramo 3 (z₄ = z₃ + 44) | `MapaSello.DESPLAZAMIENTO`, `MAPA` |
| Alturas del tramo 4 | pasillo +10 hasta z = 43; escalinata de z = 43 a z = 37 (14°); sala, mirador y bajada +11,5 | `MapaSello.altura_escalinata()` |
| Muros del tramo 4 | 3,5 m al oeste y al norte del pasillo (rematado por un pretil de 1 m desde z = 29), 5 m al norte, noroeste, noreste y oeste de la sala, pretil de 1 m en el resto y en la balaustrada del mirador (cajas) | `MapaSello.MUROS` |
| Puerta de la sala del sello | pieza `puerta_losa_grande` (losa de 6 × 4,5 × 0,8 m con marco y sello partido) en (32, 11,5), cerrada; se abre rompiendo los dos cristales CO (26,5, 15) y CE (37,5, 15) fijándolos (hilos, mitades del sello, estremecimiento de 5 cm y apertura de ≈ 8,2 s con dos atascos, la cámara a medias hacia ella); `puerta.abrir_ya()` y la tecla F9 (solo depuración) la abren de golpe | `MapaSello.PUERTA`, `TramoSello.sala`, `SalaSello`, `NivelTutorial.abrir_paso_de_depuracion()` |
| Saltos del menú «Avanzar» | `camara`, `sala_sello` (32, 22) del tramo 4, `mirador` (32, 10,4: justo tras la puerta, un paso al norte y salta la panorámica) con la puerta abierta y los dos cristales rotos; los dos últimos con los sellos de la cámara apagados y la túnica puesta con el bastón | `NivelTutorial.AVANCES`, `AVANCES_TRAS_EL_JEFE` |
| Alturas del santuario | de +0,5 (atrio) a +8,5 (lo alto); ninguna pendiente > 16,5° | `MapaRuinas`, `prueba_mapas_ruinas_escenario` |
| Rampa del arquero | zigzag de 2,4 m: (69, 22) → (69,5, 17,5) → (68,5, 15,8) → (60, 15,5) → (61,5, 12) | `MapaRuinas.RAMPA` |
| Foso | x 104–119,5, z 16,65–20 (3,35 m de hueco); punto seguro a ≥ 1 m del borde | `MapaRuinas.FOSO`, `MARGEN_SEGURO` |
| Muro de contención | x 81–85, sigue la escalinata + 0,6 (tope 8,5) | `MapaRuinas.alto_muro_reten()` |
| Claro del bosque ante estatuas, vasijas, llamitas y arbustos | 5,5 m hacia la cámara; radio 1,8 m (estatuas, 2,8) | `MapaRuinas.CLARO_LARGO`, `CLARO_RADIO`, `CLARO_RADIO_ESTATUA`, `tapa_desvio()` |
| Aumento de arranque que obliga a preguntar | más de 1 s en una tarea | `docs/arquitectura.md` §7 |

- **Lo lejano no cuesta** (`solo-lo-que-se-ve`): un tramo a más de 45 m del caballero y de donde mira la cámara se duerme (oculto y sin procesar) a los 2 s y despierta a menos de 40 m; no si tiene enemigos en combate. Un personaje fuera de cámara y sin pelear se anima a 8 Hz; a más de 40 m se queda quieto. El bosque y el esparcido se reparten en celdas de 25 m (`Trozos`). `ReglasActivacion`, `ActivacionTramos`, `RitmoPersonajes`.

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
- Unitarias `prueba_mapas_camara_sello` (costura) y `prueba_mapas_ruinas_escenario` (alturas, pendientes, nada tapa); guiones
  `t2_limites` (bordes, foso, flechas, ni troncos ni límites invisibles) y `t3_limites` (bordes, nada tapa, encuadre de combate); `t4_recorrido` (de la salida de la cámara a la bajada, la puerta cerrada y abierta, «Continuará…» y la demo) y `t4_limites` (bordes, nada tapa salvo el marco de la puerta, F9); unitaria `prueba_mapas_camara_sello`.

## Relacionadas
- [tutorial](tutorial.md), [vida_muerte_reaparicion](vida_muerte_reaparicion.md) (sitio de reaparición), [memorial](memorial.md).

## Historia
- Tarea `t2-mundo-continuo`: primer reparto por tramos. (El SPEC está en `juego/tasks/t2-mundo-continuo/`.)
- Tarea `t2-greybox`: el santuario entero en greybox.
- Tarea `t2-desvios-estatuas`: estatuas, vasijas, llamitas y arbustos; claro del bosque delante de ellos.
- Tarea `t3-greybox`: el tramo 3 (cámara de la llama) en greybox; el «Continuará…» pasa a su salida; `MapaRuinas.MAPA` se recorta a 125 y el relieve se comparte (`CampoRelieve`).
- Tarea `t4-sala-sello`: la sala del sello jugable (dos cristales, hilos, sello partido, puerta con atascos); los avances «sala_sello» y «mirador» dan y equipan la túnica y el bastón.
- Tarea `t4-panoramica`: el mirador tiene su panorámica (`Panoramica`, hija de `Tramo4`: trigger en z = 9,5 entre x = 29 y 35, «Contemplar» en (32, 3,3)); el «Continuará…» de la bajada exige `panoramica_vista`; `TramoSello.apagar()` también apaga la panorámica. Sin cargas ni `change_scene`: es un plano dentro del mismo escenario.
- Tarea `t4-greybox`: el tramo 4 (pasillo del relieve, sala del sello, mirador y bajada) en greybox; el «Continuará…» pasa a su final; el menú «Avanzar» tiene submenú; F9 de depuración; `TramoCamara.tapa_lo_pisable()` mira todo el nivel.
- Tarea `t3-atmosfera`: la cámara de la llama pasa de greybox a piedra monumental con luz, vegetación, partículas y sonido (`AtmosferaCamara`, `VegetacionCamara`).

## Más detalle
- `docs/niveles/tutorial_02_prompt.md`, §5.1 y §5.2.
- Tarea `t3-ritual-fase1`: la cámara del jefe es un tramo con sellos de brasas (`Capas.LIMITES`) que cierran entrada y salida; sigue sin cambio de escena ([jefe_mago_negro](jefe_mago_negro.md)).
- Tarea `vista-arcana`: la cámara de la llama gana un conjunto arcano (pretil este que se esfuma con la túnica, puente y oratorio a +10 con vasijas y una llamita) y un «paso» en los límites del terreno (`Tramo.caja_paso()`); lo enciende la derrota en el fotograma 84 ([vista_arcana](vista_arcana.md)).

- Tarea `arranque-suelo`: el terreno va horneado (montar los cinco tramos pasó de 6,4 a 1,9 s). **Zona nueva o mapa cambiado:** `hornear.bat` ([escenario_tramos](../estructura/escenario_tramos.md)).
- Tarea `t5-atmosfera`: el remate de ⑭. Antes del «Continuará…» (`FinProvisional.antes` → `RemateDescenso`): el caballero sin control y a salvo, mirando al norte; la cámara va al poblado (2 s) y espera (4 s). No se salta; la pausa lo congela.
