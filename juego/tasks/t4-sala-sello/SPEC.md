# La sala del sello: la puerta drazga y sus dos cristales

- **Tarea:** `t4-sala-sello`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> t4-sala-sello El puzle de la sala del sello: una puerta drazga sostenida por dos cristales que solo se alcanzan fijándolos. Lee docs/niveles/tutorial_04_prompt.md, beats ⑦, ⑧ y ⑨, §5.5, §5.7, §7 y §9; mira docs/niveles/tutorial_04_mapa.png. Fichas: camara_y_fijado, proyectiles, escenario_tramos (PuertaDrazga).
>
> Alcance:
> - PuertaDrazga gana abrir_con_atascos() y estremecer(), con valores por defecto que dejan la del tramo 2 igual. La grande, de 6 × 4,5 m, en (29, 11,5) a (35, 11,5), con SelloPuerta (dos mitades) y un HiloLuz desde cada cristal.
> - CristalDrazgo CO (26,5, 15) y CE (37,5, 15): ×1,0, centro a 3,6 m, fijables a 14 m, no interactuables, sobre sus pedestales.
> - La puerta interactuable: t4_puerta_sellada; la primera vez arranca la cuenta de 60 s; si no se ha fijado ningún cristal, t4_fijar.
> - Romper un cristal: su hilo se recoge, su mitad del sello se apaga, la puerta se estremece y el otro cristal se intensifica. Romper los dos: el sello se deshace y la puerta se hunde con sus dos atascos; la cámara se deja llevar hacia ella (peso 0,5) sin quitar el control.
> - SalaSello reúne todo; indicadores y recarga de §5.7.
>
> Hecha cuando: entro y entiendo sin texto qué sostiene la puerta; sin fijar, la bola revienta contra el plinto; fijando, rompo los dos en cualquier orden y noto el avance en cada uno; la puerta tarda, se atasca y pesa; si me quedo atascado, al minuto sale la pista. Guion t4_sala_sello (orden CO-CE y CE-CO, y la pista). GIF de la apertura.

## Resumen

La sala del sello (Z18, tramo 4) pasa de greybox (cajas y una losa estirada) a puzle jugable. Una puerta drazga de 6 × 4,5 m,
con un sello cobalto partido en dos mitades, la sostienen dos cristales altos (CO y CE) unidos a ella por hilos de luz. Solo se
alcanzan **fijándolos**: la bola sin fijar revienta contra el plinto. Cada cristal roto apaga su mitad del sello y hace gemir
a la puerta; al romper los dos, el sello se deshace y la losa se hunde pesadamente, atascándose dos veces. Cierra el
tutorial 04 (beats ⑦, ⑧, ⑨) y, con ello, la fase F6 del prompt.

## Experiencia de juego buscada

- **Se lee sin texto.** Entras y ves una losa enorme con un círculo cobalto partido, dos cristales que brillan y laten
  y dos rayos finos que unen cada cristal con su mitad del sello. Los hilos llevan pulsos de luz hacia la puerta (uno por
  segundo): esos cristales **alimentan** el sello. No hay flecha ni cartel.
- **Rompes uno y se nota.** Su hilo se recoge hacia la puerta de un latigazo, su mitad del sello se apaga, la puerta gime y
  baja 5 cm con polvo del dintel, y el otro cristal brilla más, late más rápido y su hilo engorda. Cada cristal es un paso
  visible, en el orden que quieras.
- **La puerta pesa.** Al romper el segundo, pausa, el sello se junta, da un fogonazo y se disuelve en motas. La losa baja
  despacio, se atasca al 30 % y al 65 % (tirón, polvo, piedrecillas) y rechina todo el rato. La cámara se asoma a ella sin
  quitarte el control. Detrás, el aire frío de la noche: el primer cielo.
- **Sin castigo.** Nada hiere al caballero en esta sala. Si te atascas, a los 60 s de leer la puerta sale «Puedes fijar
  objetivos con {fijar}.» (una vez, 8 s).
- Referentes: los sellos de Zelda (cada cristal, un paso visible) y las puertas ancestrales de Dark Souls (pesadas, lentas).

## Alcance

- **Incluye:**
  - `PuertaDrazga`: `abrir_con_atascos()`, `estremecer()` y la variante grande (pieza `puerta_losa_grande` del kit, con marco).
  - Clases nuevas: `SelloPuerta`, `HiloLuz`, `SalaSello` (§5.5 del prompt).
  - `DecoradoSello`: los dos plintos pasan de cajas a la pieza `pedestal_alto` (con columna y remate) y la puerta, de losa estirada a la pieza grande.
  - Los dos `CristalDrazgo` CO y CE y el anillo vedado de 0,9 m alrededor de cada plinto.
  - La puerta interactuable y la pista de 60 s.
  - Los indicadores de §5.7 que son de la sala (`cristal_sello_oeste_roto`, `cristal_sello_este_roto`, `puerta_sello_abierta`) y la recarga coherente.
  - `CamaraIso.enfocar()` con peso opcional.
  - Los puntos «sala del sello» y «mirador» de `NivelTutorial.AVANCES` con túnica y bastón puestos.
  - Sonidos sintetizados de la sala, textos `t4_abrir` y `t4_puerta_sellada`, guion `t4_sala_sello` y GIF de la apertura.
- **No incluye:**
  - La panorámica, el trigger de z = 9,5, el «Contemplar» y su texto `t4_contemplar` (`t4-panoramica`); `EstadoJuego.panoramica_vista` también es suyo.
  - La atmósfera y las luces del tramo 4 (`t4-atmosfera`), el haz de luna de la sala incluido.
  - Cambiar el modelo del cristal (sigue el procedural de `CristalDrazgo`) ni el comportamiento de `Fijador` o de `BolaFuego`.
  - La vista arcana y el relieve del pasillo.

## Diseño

### Montaje de la sala (`SalaSello`, hija de `TramoSello`)

Coordenadas del tramo 4 (el tramo se desplaza (188, 0, −115)). Altura del suelo de la sala: +11,5.

| Pieza | Dónde | Notas |
|---|---|---|
| Puerta grande | de (29, 11,5) a (35, 11,5), centro (32, 11,5) | Pieza `puerta_losa_grande` (7,6 × 5,4 m con marco): `Marco` fijo, `Losa` que se hunde con `SelloIzq` y `SelloDer` como hijas, y `CentroSello` en (0, 3,0, 0,4). El frente (con el sello) mira al sur, a la sala; **no** se gira (la pieza ya va a lo largo de X). Colisión: marco (3 cajas) y `ChoqueLosa` (6 × 4,5 × 0,8). |
| Pedestal CO / CE | (26,5, 15) y (37,5, 15) | Pieza `pedestal_alto`: plinto de 2,4 × 2,4 × 1,3 m y columna de radio 0,35 hasta 3,0 m, con nodo `Cristal` en (0, 3,6, 0). Sustituye a las cajas de `DecoradoSello._pedestales`. |
| Cristal CO / CE | sobre cada pedestal, centro a 3,6 m | `cristal_drazgo.tscn`: escala ×1,0, `altura_centro` 3,6, `alcance_fijado` 14, `interactuable` falso, `periodo_pulso` 2,0. |
| Hilo CO / CE | del centro del cristal al `CentroSello` (3,0 m de alto) | `HiloLuz`, grosor 0,05 m; pulsos hacia la puerta, 1 por segundo. |
| Anillo vedado | 0,9 m alrededor de cada plinto | Muro invisible de capa `Capas.LIMITES` (lo atraviesan los proyectiles, no el caballero), como `MuestraCristal`. Sin él, pegado al plinto, la bola nace dentro y su explosión no llega al cristal. |
| Interactuable de la puerta | en el centro del umbral de la sala, radio 1,8 m | Aviso `t4_abrir` («{interactuar} Abrir»). |

- Orientación de las mitades: **`SelloIzq` es la del cristal oeste (CO) y `SelloDer` la del este (CE)**, vistas desde la sala
  (mirando al norte, el oeste queda a la izquierda). Se comprueba en una captura; si la pieza las trae al revés, se cruzan en `SalaSello`.
- Cada mitad del sello **late con el periodo de su cristal** (2,0 s; 1,0 s el que se intensifica), en cobalto con emisión.
- Entre ellos, los cristales ven la puerta, y nada que no sea fuego rompe un cristal: la espada rebota (comportamiento heredado de `CristalDrazgo`).

### `PuertaDrazga` (amplía la del tramo 2)

- `abrir_con_atascos(segundos: float, atascos: Array)`: cada atasco es `[fracción, pausa]`. La losa baja en `segundos` s
  **de movimiento**; al llegar a cada fracción se queda `pausa` s quieta, da un tirón (una sacudida breve, polvo o piedrecillas) y sigue.
  `abrir()` pasa a ser `abrir_con_atascos(t_abrir, [])`: la puerta del tramo 2 queda como está.
- `estremecer(cm: float, segundos: float)`: la losa baja `cm` cm en `segundos` s, con polvo del dintel y una sacudida de cámara pequeña. **El descenso se acumula**: el hundimiento final parte de donde esté, sin saltos.
- Con la pieza grande, la losa que se hunde es el nodo `Losa` de la pieza (con el sello dentro); el marco no se mueve. La colisión de la losa se mantiene hasta el final del hundimiento y entonces se desactiva (`_terminar()`).
- Estado nuevo: `abriendose` ya existe; `abrir_ya()` durante una apertura la corta y deja la puerta abierta (F9 y guiones).

| Parámetro | Valor | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Hundimiento (solo movimiento) | 7,0 s | sí | `SalaSello.t_hundir` |
| Atascos | al 30 % (0,5 s) y al 65 % (0,7 s) | sí | `SalaSello.atascos` |
| Total de la apertura | 7,0 + 0,5 + 0,7 = 8,2 s | derivado | |
| Estremecimiento por cristal | 5 cm en 0,6 s, sacudida 0,15 | sí | `SalaSello.cm_estremece`, `t_estremece`, `sacudida_estremece` |
| Sacudida mientras se hunde | 0,1, polvo continuo del dintel | sí | `SalaSello.sacudida_hundir` |
| Tirón del atasco | sacudida más fuerte en el segundo atasco (0,2 frente a 0,12) y piedrecillas | sí | `SalaSello` |

### Secuencia de la sala

1. **Entrar.** Nada se activa solo. Los cristales laten cada 2,0 s, los hilos pulsan, la puerta está cerrada.
2. **Interactuar con la puerta.** Mensaje narrativo `t4_puerta_sellada` (cada vez). **La primera vez** arranca la cuenta de 60 s.
3. **Pista:** a los 60 s, si **no se ha fijado ningún cristal** (ni uno solo, en ningún momento) y la puerta sigue cerrada, sale
   `t4_fijar` durante 8 s, **una sola vez** (`mostrar_aviso`). La cuenta solo corre con el juego sin pausar. No se guarda: tras recargar, si sigue haciendo falta, empieza otra vez.
   Siempre es `t4_fijar`: para llegar a la sala hay que haber cambiado de atuendo en la cámara (decisión de Álvaro).
4. **Romper un cristal** (el primero, CO o CE, en cualquier orden):
   - estalla (el estallido de §5.4, ya más pequeño por su escala ×1,0);
   - su hilo se recoge hacia la puerta en 0,4 s (`HiloLuz.recoger`, sonido `hilo_recoge`);
   - su mitad del sello se apaga (`SelloPuerta.apagar_mitad`, 0,6 s, `sello_mitad_apaga`);
   - la puerta se estremece (`estremecer`: 5 cm en 0,6 s, gime y suelta polvo);
   - el otro cristal se **intensifica** (`CristalDrazgo.intensificar()`: late cada 1,0 s, brillo ×1,6, zumba 3 dB más y su hilo engorda ×1,5, que ya está en `hilo_intensidad`);
   - se guarda `EstadoJuego.cristal_sello_oeste_roto` o `…_este_roto`.
5. **Romper el segundo:** lo mismo (también estremece la puerta: son 5 cm por cristal) y, además:
   1. pausa de 0,6 s;
   2. el sello se deshace (`SelloPuerta.deshacer`): las dos mitades se juntan, fogonazo cobalto y se disuelven en motas, 1,0 s (`sello_deshace`);
   3. la losa se hunde (§ tabla) con retumbo continuo y rechinar; en cada atasco, golpe seco y piedrecillas;
   4. **cámara:** `CamaraIso.enfocar(centro de la puerta, 1,0 s, peso 0,5)` desde el inicio de la pausa; el caballero conserva el control y puede andar; al terminar el hundimiento, `volver_al_jugador(1,2)`;
   5. al terminar: colisión fuera, `abierta`, `EstadoJuego.puerta_sello_abierta = true`, el interactuable desaparece y la puerta queda abierta (el `FinProvisional` ya la espera).
   - El interactuable se desactiva en cuanto se rompe el segundo (no se puede volver a leer ni a contar la pista).
6. **Mientras se hunde:** el aire frío de la noche (viento) y el cielo tras el hueco son de la atmósfera (`t4-atmosfera`); aquí solo se hace el sonido del hundimiento.

### Indicadores y recarga (§5.7)

- `EstadoJuego` gana `cristal_sello_oeste_roto`, `cristal_sello_este_roto` y `puerta_sello_abierta`, a falso en `reiniciar_partida()`.
- `SalaSello._ready()` monta la sala según ellos (la recarga es reconstruir el tramo; no hay nada más que guardar):
  - cristal roto: no se crea ese cristal ni su hilo; su mitad del sello nace apagada;
  - si solo uno está roto, el otro nace **intensificado** (hilo ×1,5);
  - `puerta_sello_abierta`: la puerta nace hundida (`abrir_ya()`), sin sello y sin interactuable;
  - la cuenta de la pista no se guarda.
- «Avance» del menú: `sala_sello` llega con los dos cristales enteros (flags a falso) y `mirador` con los dos rotos y la puerta abierta (los pone `NivelTutorial.aplicar_avance`).
- **Sin peligro no hay muerte.** Si se muere (depuración), la reaparición es la de siempre y el tramo 4 no se reinicia.

### `HiloLuz` y `SelloPuerta` (clases nuevas)

- **`HiloLuz`** (Node3D): un rayo fino (0,05 m, `engordar(factor)`) del cristal a un punto de la puerta, de material cobalto sin sombras, con pulsos (esferas pequeñas) que viajan del cristal a la puerta, 1 por segundo; bucle de sonido `hilo_luz` muy bajo. `recoger(segundos)`: el extremo del cristal se retrae hacia la puerta y se borra solo al terminar; señal `recogido`.
- **`SelloPuerta`** (Node3D): envuelve los nodos `SelloIzq` y `SelloDer` de la pieza. `late(izq_periodo, der_periodo)` (la emisión sigue a su cristal), `apagar_mitad(lado, segundos)` (la emisión baja a 0 y el color se oscurece a piedra), `deshacer(segundos)` (se juntan, fogonazo y motas; luego se ocultan). Estado público: `izq_encendida`, `der_encendida`, `deshecho`.

### Casos límite

- **Dos cristales a la vez** (una explosión no los alcanza a los dos: están a 11 m, pero un guion o una bola devuelta podrían): cada `roto` se procesa en orden; el segundo, aunque llegue en el mismo fotograma, hace la pausa y la apertura una sola vez (`_abriendose`).
- **Se rompe un cristal mientras la puerta ya se hunde:** imposible (hay dos; el segundo dispara la secuencia).
- **Pausa o menú abierto durante la apertura:** todo (tweens, esperas con `esperar()`) se congela; al salir sigue. «Reiniciar» desde la pausa recrea el tramo y los indicadores van a falso.
- **Muerte a mitad de la apertura:** no hiere nada, pero si ocurre (depuración), la secuencia continúa sola (es del escenario, no del jugador).
- **F9 / `abrir_ya()` durante la apertura:** corta la animación y deja la puerta abierta.
- **Maná:** 3 puntos y hacen falta 2 (una bola por cristal). Se recupera 1 cada 3 s (ya existe en `Jugador`); sin maná, el chisporroteo de siempre.
- **Sin túnica:** no se puede disparar y la pista dice `t4_fijar`. Se da por imposible en el juego normal (la cámara obliga a cambiar de atuendo); el guion parte de túnica puesta.
- **Mando y teclado:** los mismos botones; los textos llevan `{interactuar}` y `{fijar}` y salen con el icono del dispositivo en uso (`IconosEntrada`).
- **Fijado tras romper el primero:** lo decide `Fijador`, sin tocarlo (ver Preguntas abiertas): si el otro cristal cae dentro de su radio de refijado, el fijado salta solo; si no, se suelta.
- **Espada contra un cristal:** rebota (`golpeado_con_acero`); aquí no hay texto de «el acero no lo dañará» (era de la cámara).
- **Sin fijar:** la bola corre a 0,35 m del suelo, revienta contra el plinto, la explosión no llega a más de 3 m y el cristal solo parpadea (`eco_explosion`). Sin texto.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Pista de los 60 s | Siempre `t4_fijar` | `t4_atuendo` si nunca cambió de atuendo: no hace falta, a la sala solo se llega habiendo cambiado de atuendo para romper el cristal de la pila | Álvaro |
| Qué pasa con el fijado al romper un cristal | Se deja como está en `Fijador` | Auto-saltar al otro cristal en código de la sala: duplica lo que `Fijador` ya hace | Álvaro (ver Preguntas abiertas: el motor ya refija solo) |
| Piezas de la sala | Las del kit: `pedestal_alto` y `puerta_losa_grande` | Seguir con cajas y la losa estirada: no se ve el sello ni las columnas | Claude |
| Duración de la puerta | 7,0 s de movimiento + 1,2 s de atascos (≈ 8,2 s) | 7,0 s en total incluyendo atascos: los tirones quedarían apresurados | Claude |
| Estremecimiento | Permanente y acumulado (5 cm por cristal), también en el segundo | Que vuelva a subir: la puerta no «retrocede», cede | Claude |
| Mitades del sello | Izquierda = CO, derecha = CE (vistas desde la sala) | | Claude |
| Los dos cristales de la sala | Procedural de `CristalDrazgo`; no se cambia el modelo | Usar la pieza `cristal_drazgo` del kit: es otra tarea y toca el acabado de las tres copias | Claude |
| Sonidos | Sintetizados en `Sonidos.EVENTOS` (`hilo_luz`, `hilo_recoge`, `sello_mitad_apaga`, `sello_deshace`, `puerta_estremece`, `puerta_grande_hunde`) | Descargar recursos | Claude |
| Anillo vedado | Muro invisible de capa `LIMITES`, 0,9 m, como la muestra | Dejarlo al jugador: el fallo «no llega al cristal» sería invisible | Claude |
| F9 de depuración | Se queda (abre la puerta con `abrir_ya()`) | Quitarlo (decía el comentario de t4-greybox): sirve para recorrer el tutorial | Claude |
| Guion | Uno nuevo, `t4_sala_sello` | Meterlo en `t4_recorrido`: no maneja la sala entera ni la cámara | Álvaro lo pidió |
| Cámara | `enfocar(punto, s, peso := 1,0)`: el valor por defecto no cambia nada | Una función nueva `dejarse_llevar`: duplica | Claude |

## Impacto en lo existente

- `DecoradoSello._puerta()` crea hoy una `PuertaDrazga` con la pieza `puerta_losa` estirada y girada 90°. Pasa a la pieza grande, sin girar; `TramoSello.puerta` sigue siendo una `PuertaDrazga` (el `FinProvisional` y los guiones `t4_recorrido`, `t4_limites` y `tutorial_avance` la usan).
- `DecoradoSello._pedestales()` crea cajas (con entradas en `solidos` que usa el bosque para no plantar árboles): se conservan las entradas de `solidos` y se cambia la malla por `pedestal_alto`. Su choque es el de `KitDrazgo` (caja del plinto y prisma octogonal de la columna).
- `NivelTutorial.aplicar_avance`: hoy `sala_sello` y `mirador` no dan túnica ni bastón. Han de darlos y **equipar la túnica** (si no, el piloto no puede disparar). Afecta al guion `tutorial_avance`, que debe seguir en verde.
- `NivelTutorial.abrir_paso_de_depuracion` (F9): se queda; hay que corregir su comentario, que dice que esta tarea lo quitaría.
- `FinProvisional.puerta`: ya espera la puerta abierta; sin cambios.
- `CristalDrazgo.marcar_fijado(bool)` hoy no avisa a nadie: la cuenta de la pista necesita saber si «se ha fijado alguno». Se añade `fijado_alguna_vez` (o una señal `fijado`), sin tocar el contrato «fijable».
- `CamaraIso.enfocar()`: `peso: float = 1.0` nuevo; las llamadas existentes no cambian.
- La zona de los plintos puede tapar al caballero: el plinto de 1,3 m no, pero la columna de 3,0 m sí si el caballero está detrás. Mismo mecanismo de transparencia del kit (`KitDrazgo.material` se desvanece si tapa); se comprueba a ojo con el GIF.
- Texto: las claves `t4_abrir` y `t4_puerta_sellada` no existen en `datos/textos.csv` (las de la sala, `t4_fijar`, sí): se añaden con los textos de §9 del prompt (`prueba_textos` y `prueba_iconos` vigilan el formato).

### Archivos que se tocarán

| Archivo | Qué cambia (función o sección, si se sabe) |
|---|---|
| `juego/scripts/escenario/puerta_drazga.gd` | `abrir_con_atascos()`, `estremecer()`, variante con la pieza grande, `abrir_ya()` que corta una apertura; `abrir()` delega con los valores por defecto |
| `juego/scripts/escenario/sello_puerta.gd` (nuevo) | `SelloPuerta` |
| `juego/scripts/escenario/hilo_luz.gd` (nuevo) | `HiloLuz` |
| `juego/scripts/escenario/sala_sello.gd` (nuevo) | `SalaSello`: montaje, hilos, interactuable, pista, secuencia, recarga, cámara |
| `juego/scripts/escenario/decorado_sello.gd` | `_pedestales()` con `pedestal_alto`; `_puerta()` con la pieza grande |
| `juego/scripts/escenario/tramo_sello.gd` | crea `SalaSello` como hija tras el decorado |
| `juego/scripts/escenario/mapa_sello.gd` | constantes de la sala (centros de cristales, `CENTRO_SELLO`, radios); `PUERTA_TAM` revisado |
| `juego/scripts/escenario/cristal_drazgo.gd` | `fijado_alguna_vez` o señal; el estallido por escala si no lo hace ya |
| `juego/scripts/escenario/camara_iso.gd` | `enfocar(punto, duracion, peso := 1.0)` |
| `juego/scripts/escenario/nivel_tutorial.gd` | `aplicar_avance`: túnica y bastón puestos; `mirador` rompe los dos cristales y abre; comentario de F9 |
| `juego/scripts/nucleo/estado_juego.gd` | los tres indicadores, a falso en `reiniciar_partida()` |
| `juego/scripts/nucleo/sonidos.gd` | seis sonidos nuevos (`EVENTOS` y su síntesis) |
| `juego/datos/textos.csv` | `t4_abrir`, `t4_puerta_sellada` |
| `juego/pruebas/guiones/t4_sala_sello.gd` (nuevo) | el guion |
| `juego/pruebas/unitarias/prueba_jefe.gd` o la que encaje | reglas puras (perfil de apertura, pista de la sala) |
| `juego/pruebas/cobertura.txt` | filas de los archivos nuevos y del guion; `puerta_drazga` hoy sale en `t2_foso_devolver` |
| `juego/pruebas/guiones/tutorial_avance.gd` | la túnica puesta en los avances |
| `ia/conocimiento/...` | ver «Conocimiento» |

## Conocimiento

- **Leer para implementar:**
  - `ia/conocimiento/mecanicas/cristal_drazgo.md` (el cristal, el anillo vedado, el contrato fijable),
    `camara_y_fijado.md` (`Fijador`, `CamaraIso.enfocar`) y `proyectiles.md` (`BolaFuego`, línea de tiro).
  - `ia/conocimiento/estructura/escenario_tramos.md`: `tramo_sello`, `decorado_sello`, `mapa_sello`, `puerta_drazga`, `nivel_tutorial`;
    `escenario_objetos.md` (`CristalDrazgo`, `MuestraCristal`); `jugador.md` (`Fijador`); `nucleo.md` (`EstadoJuego`, `Sonidos`).
  - `juego/scripts/escenario/cristal_pila.gd` y `pista_cristal.gd` como modelo de la pista y los avisos; `inspeccion_sombrero.gd` (cómo se dan la túnica y el bastón).
  - `docs/niveles/tutorial_04_prompt.md` §⑦–⑨, §5.5, §5.7, §7 y §9; `docs/niveles/tutorial_04_audio.md`.
- **Actualizar o crear al terminar:**
  - `mecanicas/mundo_continuo.md` y `mecanicas/tutorial.md` (la sala del sello jugable; ya no hay greybox);
  - `mecanicas/cristal_drazgo.md` (la sala, los hilos, la intensificación enlazada, el fijado alguna vez);
  - `estructura/escenario_tramos.md` (`PuertaDrazga` ampliada, `SalaSello`, `SelloPuerta`, `HiloLuz`, el decorado nuevo) y `nucleo.md` (indicadores y sonidos);
  - `estructura/INDICE.md` y las palabras clave (hilo, sello, estremecer, atasco);
  - `mecanicas/camara_y_fijado.md` (`enfocar` con peso).
  - `prueba_salud` exige cada archivo nuevo en su ficha.
- **Corregido durante el refinado:** nada (las fichas coincidían con el código). Anotado: el comentario de `abrir_paso_de_depuracion` (en `nivel_tutorial.gd`) dice que esta tarea quitaría F9; no se quita.

## Arte y sonido

- **Arte:** no se modela nada nuevo: se usan `pedestal_alto`, `puerta_losa_grande` y el cristal procedural. Presupuesto de triángulos ya cumplido por las piezas (≤ 2.500). Los polvo y las motas son partículas pequeñas.
- **Colores:** cobalto #2A55FF con aristas #8FB0FF. **Nada de blanco.** La luz del sello (emisión de cada mitad) sin luces extra de sombra.
- **Sonidos** (síntesis en `Sonidos`, descripción en `tutorial_04_audio.md`):

| Clave | Cuándo | Idea |
|---|---|---|
| `hilo_luz` | bucle en cada hilo, muy bajo | zumbido fino que viaja |
| `hilo_recoge` | un hilo se recoge | latigazo de luz hacia dentro |
| `sello_mitad_apaga` | se apaga media marca | un acorde que pierde una nota |
| `sello_deshace` | el sello entero se disuelve | un acorde que se abre y se disuelve |
| `puerta_estremece` | la puerta baja 5 cm | piedra que cruje, polvo |
| `puerta_grande_hunde` | bucle durante el hundimiento; golpe seco en cada atasco | retumbo grave continuo, piedra que rechina |

- `cristal_zumbido` y `cristal_rompe` ya existen y valen para CO y CE.

## Plan de implementación

1. **Estado y textos.** Los tres indicadores en `EstadoJuego` (y su reinicio) y `t4_abrir`/`t4_puerta_sellada` en `textos.csv`. `pruebas.bat unitarias` en verde.
2. **`PuertaDrazga`:** `abrir_con_atascos()` y `estremecer()`, con la pieza grande. Reglas puras de la apertura (fracción de hundimiento según el tiempo y los atascos) en una función estática probada con la unitaria. `t2_foso_devolver` en verde (la del tramo 2 no cambia).
3. **`SelloPuerta` y `HiloLuz`** con sus sonidos.
4. **`CristalDrazgo`** (`fijado_alguna_vez` y estallido por escala) y **`CamaraIso.enfocar` con peso**.
5. **`DecoradoSello`:** pedestales y puerta con las piezas del kit; los choques por `KitDrazgo`.
6. **`SalaSello`:** montaje, anillo vedado, interactuable, pista, rotura de cristales (un cristal), secuencia de apertura, recarga por indicadores. Se ve en una captura desde la cámara del juego antes de seguir.
7. **Avances** de `NivelTutorial` con túnica puesta; `tutorial_avance` en verde.
8. **Guion `t4_sala_sello`** y su fila de cobertura; romper el código a propósito para ver cada comprobación fallar.
9. **GIF** de la apertura (`--capturas=`), enseñarlo con una hoja de capturas (sala entera, un cristal roto, atasco).
10. `pruebas.bat cambios` en verde.
11. Actualizar el conocimiento (fichas de «Conocimiento» e índices).

## Criterios de aceptación

- [x] **CA1** — La sala tiene la puerta grande (6 × 4,5 m) con el sello partido en dos mitades cobalto, dos pedestales con su cristal a 3,6 m (×1,0, alcance de fijado 14 m, no interactuables) y un hilo de cada cristal al centro del sello (a 3,0 m). · *Cómo se comprueba:* guion `t4_sala_sello` (posiciones, escala, alcance, `interactuable`, extremos del hilo) + captura de Álvaro.
- [x] **CA2** — Sin fijar, la bola revienta contra el plinto, el cristal sigue vivo (solo parpadea) y no sale texto. · *Cómo se comprueba:* guion `t4_sala_sello` (disparo sin fijar desde 4 m; `esta_roto()` falso; mensaje vacío).
- [x] **CA3** — Con el cristal fijado, una bola lo rompe desde cualquier punto de la sala (probado desde 3 puntos distintos), con la túnica puesta y 3 de maná. · *Cómo se comprueba:* guion `t4_sala_sello`.
- [x] **CA4** — Al romper un cristal: su hilo se recoge, su mitad del sello se apaga, la puerta baja 5 cm y el otro cristal se intensifica (periodo 1,0 s, brillo ×1,6, hilo ×1,5). Vale en los dos órdenes (CO-CE y CE-CO). · *Cómo se comprueba:* guion `t4_sala_sello` (dos pasadas con sala repuesta entre ellas).
- [x] **CA5** — Al romper el segundo: pausa de 0,6 s, el sello se deshace en 1,0 s y la losa se hunde en 7,0 s de movimiento con dos pausas (al 30 % de 0,5 s y al 65 % de 0,7 s); la colisión se mantiene hasta el final y la puerta emite `abierta`. · *Cómo se comprueba:* guion `t4_sala_sello` (se muestrea la altura de la losa cada fotograma y se mide la velocidad cero en cada atasco) + unitaria del perfil de apertura.
- [x] **CA6** — Durante la apertura, `peso_enfoque` de la cámara sube hasta ≈ 0,5 (±0,05) y el jugador conserva el control (`con_control()` verdadero); al terminar vuelve a 0. · *Cómo se comprueba:* guion `t4_sala_sello`.
- [x] **CA7** — Interactuar con la puerta da `t4_puerta_sellada`; la primera vez arranca la cuenta de 60 s y, si no se ha fijado ningún cristal, a los 60 s sale `t4_fijar` durante 8 s, una sola vez; si se fijó alguno antes, no sale. · *Cómo se comprueba:* guion `t4_sala_sello` con `t_pista` reducido por `@export` + unitaria de la regla pura.
- [x] **CA8** — Los indicadores `cristal_sello_oeste_roto`, `cristal_sello_este_roto` y `puerta_sello_abierta` se guardan y se ponen a falso en `reiniciar_partida()`; recargar la sala con ellos monta cristales rotos, hilos recogidos, mitades apagadas, el otro cristal intensificado o la puerta hundida. · *Cómo se comprueba:* guion `t4_sala_sello` (tres recargas: uno roto, otro roto, abierta) + `tutorial_avance`.
- [x] **CA9** — La puerta del tramo 2 se abre igual que antes (`abrir()` = `abrir_con_atascos(t_abrir, [])`). · *Cómo se comprueba:* guion `t2_foso_devolver`.
- [x] **CA10** — Los avances «sala_sello» y «mirador» dejan la túnica puesta y el bastón en el inventario; «mirador» deja la puerta abierta y los dos cristales rotos. · *Cómo se comprueba:* guion `tutorial_avance`.
- [ ] **CA11** — Entras en la sala y entiendes sin texto qué sostiene la puerta; al romper cada cristal notas el avance; la puerta pesa; la cámara se asoma sin quitar el control. · *Cómo se comprueba:* lo valida Álvaro jugando (avance «sala del sello»), con el GIF de la apertura.
- [x] **CA12** — Ningún `ERROR` de Godot, ninguna fuga al cerrar, todo creado se borra (`queue_free`) y el arranque del tramo no sube más de 1 s. · *Cómo se comprueba:* `pruebas.bat cambios` en verde y `prueba_salud`.

## Pruebas

- **Unitaria** (en la que ya prueba las reglas puras del jefe, sin añadir archivo):
  - perfil de apertura (`fraccion(t)`: monótono, con 2 pausas, sin saltos);
  - `PistaSello` (a los 60 s si no se fijó, no sale si se fijó, no sale dos veces, no avanza sin la primera lectura).
  - **Se romperá a propósito:** quitar una pausa del perfil y poner la pista antes de tiempo.
- **Guion nuevo `t4_sala_sello`** (hereda del piloto de la cámara, avance `sala_sello`):
  - CA1–CA8 y CA10; dos pasadas (CO-CE y CE-CO), la pista y las tres recargas;
  - `--capturas=<carpeta>` para el GIF de la apertura (la losa, el atasco, la cámara).
  - **Se romperá a propósito:** que `romper()` no llame a `intensificar()`, que `estremecer` no baje, que `SalaSello` no guarde el indicador y que el anillo vedado no exista (la bola dejaría de reventar contra el plinto).
- **Modificados:** `tutorial_avance` (túnica puesta).
- **Batería:** nada crece salvo el guion pedido. Entra en `cobertura.txt` con todos los archivos nuevos de `escenario/` de la sala.

## Riesgos

- **La pieza `puerta_losa_grande` no se ha usado nunca en el juego:** orientación, origen de las mitades y nodos (`Marco`, `Losa`, `SelloIzq/Der`, `CentroSello`) pueden pedir ajustes. Se mira en captura antes de seguir.
- **El choque del marco puede solaparse con los muros** de `MapaSello` (jambas de 0,8 m a cada lado del vano de 6 m). Se comprueba con `t4_recorrido` y `t4_limites`.
- **Plintos y columnas tapando al caballero** desde la cámara: la columna de 3,0 m. Si molesta, el material del kit ya se desvanece.
- **El refijado de `Fijador`** puede cambiar lo que cree el piloto del guion: el guion fija a mano antes de cada disparo.
- **Rendimiento:** 2 luces cobalto de cristal (ya existen), pulsos de hilo y partículas de polvo. Sin sombras, ≈ 0. Se mide con la batería `extra` solo si hace falta.

## Preguntas abiertas

- **Fijado tras romper el primer cristal.** Álvaro eligió «se suelta como con enemigos», pero `Fijador` no suelta: si el objetivo ya no es fijable salta al más cercano dentro de `radio_refijar()` (mitad del tamaño del encuadre) y solo si no hay ninguno se queda sin objetivo. Es el comportamiento de los enemigos. **Valor por defecto asumido: no tocar `Fijador`**; si Álvaro quiere que se suelte siempre en la sala, es una decisión nueva (un parámetro de `Fijador`).

## Historial

- 2026-12-21 — creada.
- 2026-12-21 — aprobada por Álvaro (fijado: se deja `Fijador` como está).
- 2026-12-21 — implementada. Desviaciones: el anillo vedado deja inaccesible el punto (37,5, 17,5) (el marcador `T4_B08` y el recorrido pasan a (37,5, 19,5)); `tutorial_avance` ahora exige túnica y bastón en «sala_sello» y «mirador». El GIF (19 MB) queda fuera del repo; en `recursos/apertura_hoja.png` hay una hoja de fotogramas.
- 2026-12-21 — a petición de Álvaro tras probarlo: (1) el campo invisible junto al pilar se queda en un bordillo bajo de piedra a 0,9 m del plinto con un muro invisible fino (0,2 m) en él: antes el muro de 1 m de grueso dejaba al caballero a ≈ 2,3 m de la base. Medido: la bola fijada rompe el cristal desde ≥ 1,35 m de la cara del plinto y falla desde ≤ 1,05 m, así que no se puede dejar llegar a la base sin tocar `BolaFuego`/`Jugador`. (2) Al estallar el cristal de la pila de la cámara del mago negro, la cámara se va a las llamas de la salida, las ve retirarse y vuelve al caballero (`CristalPila._asomar_a_la_salida`, sin quitar el control; no estaba en este SPEC).
