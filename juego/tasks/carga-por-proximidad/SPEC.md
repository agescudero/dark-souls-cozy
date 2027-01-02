# carga-por-proximidad — Construir cada zona según te acercas, sin cargas ni tirones

- **Estado:** borrador
- **Creada:** 2027-01-02 · **Última revisión:** 2027-01-02
- **Cuándo toca:** después de `arranque-suelo` y antes de `aldea-de-lejos`.
- **Cómo se sigue:** `/game-refine carga-por-proximidad`, con esto de partida.

## Petición original

> Esto es importante. Creo que la buena es el 1 [hacer antes `arranque-suelo`]. La aldea será una zona con mucha carga,
> que no tiene sentido que se cargue si no se necesita. Habrá que implementar técnicas de cargado gradual a medida que
> nos acercamos. Si hace falta una tarea expresa para esto, prepárala. Quiero siempre la opción más óptima, aunque
> implique más trabajo. (Álvaro, 2027-01-02)

## Problema

Hoy todos los tramos se construyen al arrancar. `ActivacionTramos` solo **duerme** los lejanos (ocultos y sin procesar,
a más de 45 m): ahorra fotogramas, pero no arranque ni memoria. Con la aldea, que será pesada, no sirve.

## Objetivo

- Un tramo lejano no se construye hasta que el caballero se acerca, y se construye mientras se juega: sin pantalla de
  carga, sin fundido y sin tirones.
- El arranque no crece al añadir zonas.
- La norma sigue siendo la de `docs/arquitectura.md` §7: un único escenario; «Así, más adelante, se podrá construir y
  borrar por proximidad sin reescribirlo».

## Punto de partida técnico (a confirmar al refinar)

- **Terreno horneado** (`arranque-suelo`, implementada): suelo, límites, relieve y bosque se leen de
  `juego/datos/horneado/`; leer su SPEC antes de refinar.
- **Ya existe:** `NivelPorTramos.separar_tramos()` / `anadir_tramo()` / `completar()` (un tramo por fotograma tras la
  pantalla de carga). No basta: un tramo entero en un fotograma es un tirón.
- **Datos en otros núcleos** (`WorkerThreadPool`): medida y malla del suelo (lo abre `arranque-suelo`), relieve y reparto
  de bosque (hoy ya horneados; revisar si sigue haciendo falta).
- **Nodos repartidos por fotogramas**, con un presupuesto de tiempo por fotograma (propuesta: ≤ 4 ms).
- **Recursos en segundo plano** (`ResourceLoader.load_threaded_request`).
- **Vecinos:** el suelo de un tramo pregunta datos a los demás (`NivelPorTramos.muestra`, `dueno`). Los datos puros
  (`Mapa…`) tienen que estar disponibles sin construir el tramo.
- **Lo que no va en un tramo:** una maqueta barata para verlo de lejos (la usa `aldea-de-lejos`).
- **Lo que se salta la aproximación** (reaparecer en un memorial, «Avanzar», «Reiniciar»): el destino se construye antes
  de soltar el control, detrás del fundido que ya exista.
- **Pruebas:** los guiones necesitan poder cargar todo de golpe; y uno tiene que recorrer el juego con la carga gradual.

## Criterios de aceptación (borrador)

- Recorriendo el juego entero, ningún fotograma pasa de 33 ms por construir un tramo y el p99 sigue < 16,7 ms.
- El tramo está completo antes de que se vea (ni árboles ni suelo apareciendo en pantalla).
- El arranque no sube respecto al medido tras `arranque-suelo`, y baja lo que pesen los tramos que ya no se cargan.
- Alturas, límites y bosque, idénticos a los de la carga de golpe (huella comparada).

## Preguntas abiertas (para el refinado)

- ¿Se **borra** de memoria lo que queda muy atrás, o solo se duerme? Propuesta: borrar, guardando en `EstadoJuego` lo que
  deba recordarse (puertas abiertas, jefes, caídos). Es la parte con más riesgo.
- ¿Se aplica a todos los tramos o solo a los nuevos? Propuesta: a todos, porque es lo que baja el arranque.

## Historial

- 2027-01-02 — creada como borrador desde el refinado de `aldea-de-lejos`.
