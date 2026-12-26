# /game-refine — pulir una tarea antes de implementarla

Etapa 1 del flujo. Entrada: `NOMBRE_TAREA` y la petición (los argumentos del comando).

- La **primera palabra** es `NOMBRE_TAREA`. Normalízala a kebab-case, en minúsculas y sin tildes
  (`Ataque_Cargado` → `ataque-cargado`). Si la cambias, díselo a Álvaro.
- **El resto** es la petición. Si no hay petición:
  - si ya existe `juego/tasks/<NOMBRE_TAREA>/SPEC.md`, léelo y pregunta qué quiere cambiar (se sigue refinando);
  - si no existe, pide la petición y espera.
- Si la petición cita imágenes o archivos, ábrelos y míralos. Copia las imágenes de referencia a
  `juego/tasks/<NOMBRE_TAREA>/recursos/` y enlázalas desde el SPEC.
- Si una imagen solo se pegó en el chat (no existe en disco), la sesión que implemente **no podrá verla**: describe en
  el SPEC, con palabras, todo lo que importe de ella, y pide a Álvaro que la guarde en `recursos/` si hace falta verla.

**Regla de oro: en esta etapa no se toca código, arte ni escenas.** Solo se lee, se pregunta y se escribe en
`juego/tasks/<NOMBRE_TAREA>/` y en `ia/conocimiento/` (correcciones), dentro del worktree de la tarea.

## 0. Rama de trabajo (lo primero, antes de leer o escribir nada)

Entra en la rama `tarea/<NOMBRE_TAREA>`, en su worktree, creándola desde `main` si no existe: sigue
`ia/comandos/rama_de_trabajo.md`. Todo lo que viene después se hace dentro de ese worktree. Esta etapa no hace commit.

## 1. Contexto, por el camino corto (protocolo de lectura de `CLAUDE.md`)

1. `ia/conocimiento/mecanicas/INDICE.md`: abre solo las fichas que toque la petición (normalmente 1–3) y las
   «Relacionadas» que de verdad hagan falta.
2. `ia/conocimiento/estructura/INDICE.md`: abre solo las fichas de los dominios afectados.
3. Código, escenas y pruebas: solo los tramos que nombren las fichas (`grep -n` de la función y lectura de ese tramo).
4. Otras tareas: mira solo sus estados (`grep -m1 "Estado:" juego/tasks/*/SPEC.md`) y abre las que no estén
   `implementada` **y** toquen lo mismo. El SPEC de una tarea ya hecha, solo si una ficha lo cita y necesitas el porqué.
5. `docs/`: solo la sección que cite una ficha.

No preguntes nada que puedas averiguar así. **Si al leer el código ves que una ficha está incompleta o equivocada,
corrígela ya** (`ia/comandos/mantener_conocimiento.md`) y anótalo para el SPEC.

## 2. Análisis

1. **Qué pide**, reformulado en 2–4 frases. Separa lo que pide de lo que tú supones.
2. **Contradicciones e incompatibilidades** con lo existente, citando ficha, archivo, regla o spec. Por ejemplo:
   - mecánicas que chocan o que dejan otra inútil (combo, parry, defensa perfecta, voltereta, ataque en caída,
     bola de fuego, reglas de equipo, sigilo, memorial);
   - reglas de código de `CLAUDE.md`: radios en personajes, `Capas`, tipado, arquitectura, memoria;
   - reglas de arte (`ia/conocimiento/estructura/arte_reglas.md`) si toca modelos o animaciones;
   - presupuesto de triángulos, otras specs abiertas, pruebas que dejarían de valer.
3. **Ambigüedades**: todo lo que cambiaría lo que se construye. Valores sin definir y casos límite: qué pasa si
   muere a mitad, en pausa, con un menú abierto, al reiniciar, con cada pieza de equipo, con cada tipo de enemigo,
   con las armas guardadas, en el tutorial y en la demo, con mando y con teclado.
4. **Coste y riesgo**: qué es caro (arte, animaciones, IA), qué puede romper y si conviene trocear la tarea en
   varias (`jefe-arena-1-arte`, `jefe-arena-2-combate`...). Si la tarea añade o cambia **arte o un nivel**, lee
   `ia/conocimiento/estructura/arte_reglas.md`, «Coste y ahorro», diseña dentro de esas directrices y rellena en el SPEC
   la sección «Coste de rendimiento». Si pide pasar un tope, se pregunta a Álvaro.

## 3. Mirada de diseño

Cuando la tarea define o toca una mecánica, o algo que el jugador vaya a notar, actúa como diseñador de juegos con
criterio, no como ejecutor. Busca lo que a Álvaro se le haya podido pasar:

- **Sensación:** qué debe sentir el jugador. Lectura de la acción (anticipación, impacto, recuperación) y respuesta
  al mando (búfer de entrada, cancelaciones, ventanas en fotogramas a 24 fps).
- **Riesgo y recompensa:** coste, contrajuego, equilibrio con lo que ya existe.
- **Tono «dark souls cozy»** y estilo *Tunic*: castiga sin frustrar; el mundo reacciona a lo que haces.
- **Sistemas:** cómo se cruza con el escenario, los enemigos, el equipo y las demás mecánicas.
- **Comunicación:** qué se ve, qué suena y qué muestra la interfaz; legibilidad con cámara isométrica.
- **Jugadores:** novato y experto, mando y teclado, accesibilidad.
- **Referentes** (Tunic, Dark Souls, Zelda, Death's Door, Hollow Knight...), solo cuando aclaren algo.

Termina con **1–3 propuestas concretas** (mejoras o alternativas), cada una con su porqué y su coste, marcadas como
recomendación tuya: decide Álvaro. No infles: si la idea es buena tal cual, dilo y no inventes problemas.

## 4. Preguntas

- Primero, en el chat, un resumen breve: qué has entendido, contradicciones encontradas y tus propuestas.
- Después pregunta con la herramienta AskUserQuestion: **como mucho 4 preguntas por ronda**, de más a menos
  importante, con tu opción recomendada la primera, marcada «(recomendado)».
- Los detalles técnicos los decides tú y los anotas en el SPEC como decisión de Claude.
- Haz las rondas necesarias hasta que no quede ninguna decisión que cambie lo que se construye.
- Si algo queda sin respuesta, propón un valor por defecto y déjalo en «Preguntas abiertas».

## 5. Escribir el SPEC

Crea o actualiza `juego/tasks/<NOMBRE_TAREA>/SPEC.md` con la plantilla `ia/comandos/plantilla_spec.md`:

- **Tiene que bastar por sí solo.** Otra sesión, sin memoria de esta conversación, lo ejecutará con `/game-implement`.
  Todo lo decidido va escrito, también lo descartado y por qué.
- **Sección «Conocimiento»** (obligatoria): las fichas que hay que leer para implementar (las que has usado), las que
  la implementación tendrá que actualizar o crear, y las correcciones que hiciste en esta etapa. Así `/game-implement`
  no tiene que volver a buscar.
- **Archivos que se tocarán**, con la función o sección concreta cuando la sepas.
- **Bloques de pruebas** (sección «Pruebas»): los de la zona y, si la tarea cambia una mecánica ya existente, todos los
  que la usen. La batería completa no se planifica: solo la pide Álvaro.
- Valores concretos, con unidades y en las convenciones del proyecto (radios en personajes, fotogramas a 24 fps),
  marcados como ajustables cuando lo sean.
- **Criterios de aceptación verificables**: cada uno dice cómo se comprueba (prueba unitaria, guion del piloto,
  holguras de Blender, captura, o «lo valida Álvaro jugando»).
- **Plan de implementación** en pasos ordenados que dejen el juego funcionando tras cada uno. El último antes de la
  verificación: actualizar el conocimiento.
- Si el SPEC ya existía, conserva lo decidido y anota el cambio en «Historial».

## 6. Cerrar

- Enseña el SPEC resumido y pregunta a Álvaro si lo aprueba.
- Si lo aprueba y no quedan preguntas abiertas que cambien lo que se construye, pon el estado en `aprobada`.
  Si no, sigue iterando.
- Indica el siguiente paso: `/game-implement <NOMBRE_TAREA>`.
