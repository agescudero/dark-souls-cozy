# /game-commit — guardar, sincronizar con main y subir

Etapa 3 del flujo. Entrada opcional: nombre de tarea o pista para el mensaje (los argumentos del comando).

Contexto: las tareas viven en la rama `tarea/<T>`, en el worktree `.claude/worktrees/<T>/`; la carpeta principal del
repo está siempre en `main` porque Álvaro tiene ahí abierto Godot (ver `ia/comandos/rama_de_trabajo.md`). En
adelante, `PRINCIPAL` es la carpeta principal (`git worktree list`, primera línea).

## 0. Dónde estamos

- **En el worktree de una tarea** (`tarea/<T>`): el caso normal. Si la pista nombra otra tarea, entra en su worktree
  con EnterWorktree (`path`).
- **En `PRINCIPAL`, en `main`, sin pista de tarea**: cambio pequeño hecho sin el flujo (lo permite `CLAUDE.md`). Se
  guarda directamente en `main`: haz los pasos 1, 2 y 3 y salta el 4 y el 5.
- **En `PRINCIPAL` con una pista de tarea que tiene worktree**: entra en ese worktree con EnterWorktree.
- `PRINCIPAL` en otra rama que no es `main`: para y avisa; no la cambies tú.

## 1. Revisar qué se va a guardar

- `git status` y `git diff --stat`; mira el diff de lo que no tengas claro.
- **Que no se cuele nada que no deba ir:** `herramientas/`, `juego/.godot/`, `fotogramas/`, vídeos `*.avi`,
  `juego/pruebas/resultado.txt`, `.claude/worktrees/`, `.claude/settings.local.json`, temporales, secretos o
  credenciales. Si algo así no está ignorado, añádelo a `.gitignore` y dilo.
- Un binario de más de 50 MB fuera de Git LFS (`.gitattributes`): para y avisa.
- **Conocimiento al día:** si el diff cambia comportamiento, números o archivos del juego y no toca `ia/conocimiento/`,
  algo falta. Corrígelo siguiendo `ia/comandos/mantener_conocimiento.md` (en un cambio pequeño en `main`, también).
  `pruebas.bat unitarias` (30 s) lo comprueba en parte con `prueba_salud`.
- Averigua si la tarea está **terminada**: SPEC `implementada` y `pruebas.bat cambios <bloques del SPEC>` en verde después del último cambio en
  `juego/`. Si el SPEC está `borrador` o `en curso`, es un guardado intermedio: se sube la rama y **no** se fusiona en
  `main` (dilo). Si hay cambios en `juego/` sin la batería pasada, pasa `pruebas.bat cambios` (con los bloques que
  diga el SPEC) antes. **La completa no se pasa** salvo que Álvaro la pida expresamente, tampoco para fusionar.
- Si no hay nada que guardar pero la rama tiene commits sin subir o sin fusionar, sigue en el paso 3.

## 2. Commit

- `git add -A` (respeta `.gitignore`).
- Mensaje en español:
  - **Primera línea**, de 72 caracteres como mucho, en imperativo, que diga qué cambia en el juego:
    `Añade ataque cargado con la espada`. Si los cambios son de una tarea, empieza por `[<T>]`.
  - **Cuerpo:** viñetas con lo importante, agrupado (mecánica, arte, sonido, pruebas, conocimiento y docs). Si se
    mezclan temas sin relación, que el cuerpo los nombre todos.
- Nunca `--amend` ni `--no-verify`.

## 3. Traer lo nuevo de main antes de subir (evitar choques)

Si no hay remoto (`git remote -v` vacío), **no lo crees tú**: deja el commit en local y explica a Álvaro cómo
conectarlo. Sin remoto, la referencia es `main` local.

1. `git fetch origin`.
2. ¿Hay algo en `main` que la rama no tenga? `git rev-list --count HEAD..origin/main` (y `HEAD..main`, por si `main`
   local lleva commits sin subir). Si los dos dan 0, no hace falta merge: ve al punto 6.
3. Si hace falta: `git merge origin/main` (o `main`) **en la rama de la tarea**, con un merge normal: nunca rebase ni
   nada que reescriba historia. En `main` mismo (cambio pequeño), es `git merge origin/main`.
4. **Choques:**
   - Resuelve tú los evidentes (líneas distintas del mismo archivo, documentación, listas que crecen por los dos
     lados: hay que quedarse con ambas).
   - **Índices de `ia/conocimiento/`:** quédate con las filas de las dos ramas, sin duplicados y en orden alfabético.
   - **Fichas de conocimiento:** junta los cambios de las dos ramas y contrasta con el código ya fusionado (si las dos
     tocaron el mismo número, manda el código).
   - Un `.glb` o cualquier binario en conflicto **no se elige a ciegas**: resuelve los scripts de Python de los que sale
     y regenéralo (arte como código). Igual con escenas `.tscn` que no se entiendan.
   - **Terreno horneado** (`juego/datos/horneado/`): no se elige un lado. Quédate con cualquiera para cerrar el choque y,
     con los mapas ya fusionados, lanza `hornear.bat` y añade el resultado. Hazlo también si `main` trae cambios de mapas
     sin conflicto (la firma ya no coincide).
   - Si el choque toca diseño (las dos ramas cambian la misma mecánica de forma distinta) o no estás seguro, para,
     enseña a Álvaro qué choca y pregunta. `git merge --abort` deja todo como estaba.
5. **Ajustes al juntar:** aunque no haya conflictos de git, lo que entró de `main` puede dejar desfasada una ficha que
   esta rama tocó (o al revés). Mira qué fichas de `ia/conocimiento/` cambiaron en los dos lados
   (`git diff --name-only <base>..origin/main -- ia/` frente a lo de la rama) y concílialas. Si entró algo en `juego/`
   o hubo conflictos, **vuelve a pasar `pruebas.bat cambios <bloques del SPEC>`** (con `prueba_salud`) antes de subir; si cambiaste fichas,
   haz un commit con ellas.
6. Sube: `git push` (la primera vez, `git push -u origin <rama>`).
   - **Nunca** `--force` ni reescribir historia, ni tocar la configuración global de git.
   - Si el remoto aun así rechaza el push (alguien subió mientras tanto), repite desde el punto 1.
   - Si falla la autenticación: Git for Windows abre el navegador para iniciar sesión en GitHub; explícaselo.

## 4. Fusionar en main (solo si la tarea está terminada)

Así el Godot de Álvaro, abierto sobre `main`, recibe la tarea completa.

1. `PRINCIPAL` tiene que estar limpia: `git -C <PRINCIPAL> status --porcelain`. Si hay cambios (Godot a veces toca
   `.import`, `.uid` o `project.godot`), **para**: enséñalos y pregunta si se guardan antes en `main` (con
   `/game-commit` desde allí) o se descartan. Nunca los descartes tú.
2. Pon `main` al día: `git -C <PRINCIPAL> merge --ff-only origin/main`. Si falla porque `main` local tiene commits sin
   subir, `git -C <PRINCIPAL> merge origin/main` (sin conflictos: si los hay, `--abort` y pregunta).
3. Fusiona: `git -C <PRINCIPAL> merge --no-ff tarea/<T> -m "Fusiona tarea/<T>: <primera línea del commit principal>"`.
   Como la rama ya trae `main` (paso 3), no debería chocar; si choca, `--abort` y vuelve al paso 3.
   Si Windows no deja escribir un archivo porque Godot lo tiene abierto, pide a Álvaro que cierre el editor y repite.
4. `git -C <PRINCIPAL> push origin main`.
5. Limpia, en este orden y sin forzar nada:
   - sal del worktree con ExitWorktree (`keep`; la sesión vuelve a `PRINCIPAL`);
   - `git worktree remove .claude/worktrees/<T>` (si se niega por archivos sin seguimiento, enséñalos y pregunta: nada
     de `--force` sin permiso);
   - `git branch -d tarea/<T>` (con `-d`, que solo borra si está fusionada) y `git push origin --delete tarea/<T>`;
   - `git worktree prune` (quita registros de worktrees que ya no existen).
6. Avisa a Álvaro: Godot detectará los archivos nuevos al volver a la ventana; si pregunta, que recargue.

## 5. Informe

Una o dos líneas: hash corto y primera línea del commit, rama y remoto (o «solo en local»), si hubo merge de `main`
(y conflictos o fichas conciliadas) y si la tarea quedó fusionada en `main` o sigue en su rama, con el motivo.
