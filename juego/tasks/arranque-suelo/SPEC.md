# arranque-suelo — Que el suelo de los tramos no alargue el arranque

- **Estado:** borrador
- **Cuándo toca:** antes de añadir el sexto tramo. Lo vigila `prueba_salud` (`prueba_arranque_pendiente`): con más de
  5 tramos y esta tarea sin `implementada`, la batería falla. Álvaro lo aprobó el 22-12-2026.
- **Cómo se empieza:** `/game-refine arranque-suelo`, con esto de partida.

## Problema
El tramo 5 sube el arranque de 7,1 a 9,4 s (medido en `t5-greybox`: `tutorial.tscn` en headless, con y sin el tramo,
alternados). Era 10,3 s antes de optimizar bosque y relieve. Lo que queda: suelo del tramo 1,1 s, relieve 0,5 s,
esparcido y decorado 0,3 s.

## Idea de partida
Repartir entre núcleos (`WorkerThreadPool`) la medida y la malla del suelo (`ConstructorTerreno._medir`, `_malla`), como
ya hace `CampoRelieve`. Afecta a **todos** los tramos (en los cinco, el suelo pasa de 3 s), así que puede dejar el
arranque por debajo del que había sin el tramo 5.

## Cuidado
`_medir` llama a `NivelPorTramos.muestra`, y esta a los tramos vecinos: antes de repartir hay que calcular en el hilo
principal todo lo que se crea la primera vez que se pregunta (`campo()`, diccionarios de caché) y comprobar que el
resultado es idéntico (huella de alturas y distancias, como en `t5-greybox`).

## Hecho cuando
Arranque medido antes y después, terreno idéntico y batería en verde.
