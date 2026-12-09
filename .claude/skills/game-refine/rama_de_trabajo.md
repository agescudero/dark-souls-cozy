# Rama de trabajo de una tarea (común a `/game-refine`, `/game-implement` y `/game-commit`)

## Por qué

Álvaro tiene el editor de Godot abierto sobre la carpeta principal del repo (`C:\Users\agesc\Gaming_Develop`), que
**siempre está en `main`**: ahí prueba lo terminado. Una carpeta de git solo puede tener una rama sacada a la vez, así
que las tareas no se hacen con `git switch` en esa carpeta (Godot vería los archivos cambiar por debajo), sino en un
**git worktree**: otra carpeta que comparte el mismo repositorio, con su propia rama.

| Qué | Valor |
|---|---|
| Rama | `tarea/<T>` |
| Carpeta | `.claude/worktrees/<T>/` (dentro del repo, fuera de `juego/`: Godot no la ve; ignorada en `.gitignore`) |
| Base | `main` al día (ver abajo) |

**Nunca** cambies de rama en la carpeta principal ni la dejes en otra rama que no sea `main`.

## Entrar en la rama de trabajo (paso 0 de `/game-refine` y `/game-implement`)

1. Si la sesión ya está dentro de `.claude/worktrees/<T>/` (`git rev-parse --show-toplevel`), no hagas nada.
2. Si `git worktree list` ya muestra `.claude/worktrees/<T>`: entra con la herramienta **EnterWorktree** y `path`
   (ruta absoluta). Si la sesión está en el worktree de **otra** tarea, avisa en una línea antes de cambiar.
3. Si no hay worktree pero existe la rama (`git branch --list tarea/<T>`, o `origin/tarea/<T>` tras `git fetch`):
   `git worktree add .claude/worktrees/<T> tarea/<T>` (si solo existe en remoto, git crea la local siguiéndola) y
   entra con EnterWorktree.
4. Si no existe nada, créala partiendo de `main` al día:
   - `git fetch origin`.
   - Elige la base: si `main` contiene a `origin/main` (`git merge-base --is-ancestor origin/main main`), la base es
     `main` (puede llevar commits sin subir); si `origin/main` contiene a `main`, la base es `origin/main`; si han
     divergido, **para** y explícaselo a Álvaro (hay que hacer `/game-commit` en `main` primero).
   - `git worktree add -b tarea/<T> .claude/worktrees/<T> <base>` y entra con EnterWorktree.
5. Los cambios sin commit de la carpeta principal **no viajan** al worktree. Si los hay y parecen de esta tarea,
   dilo en una línea (habrá que guardarlos antes con `/game-commit` en `main`).
6. Dile a Álvaro en una línea: rama, carpeta y base (hash corto).

Desde aquí, **todas las rutas son del worktree**: lee, edita y ejecuta dentro de `.claude/worktrees/<T>/`, nunca en
la carpeta principal.

## Diferencias al trabajar en el worktree

- `herramientas/` no se versiona y no está en el worktree. `pruebas.bat` ya busca Godot en la carpeta principal;
  para cualquier otro comando de Godot usa la ruta absoluta
  `C:\Users\agesc\Gaming_Develop\herramientas\godot\Godot_v4.7.2-stable_win64_console.exe`.
- La primera vez que se vaya a ejecutar Godot en el worktree (no existe `juego/.godot/`), importa antes:
  `<godot> --headless --path juego --import`.
- Blender tiene ruta absoluta y funciona igual.
