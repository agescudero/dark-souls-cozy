# Stack y herramientas

Todo gratuito. El único coste previsto es la tasa de Steam Direct al publicar (100 $ por juego,
recuperables al llegar a 1.000 $ de ingresos brutos ajustados) y, opcionalmente, la cuenta de
desarrollador de Apple si se quisiera versión para Mac.

## Instaladas en el PC de desarrollo (Windows)

| Herramienta | Para qué | Notas |
|---|---|---|
| Git for Windows | control de versiones; Git Bash para Claude Code | incluye Git LFS: ejecutar `git lfs install` una vez |
| Claude Code | desarrollo asistido | `irm https://claude.ai/install.ps1 \| iex` en PowerShell |
| Blender 5.3 | ejecutar los scripts de modelado y animación | añadir su carpeta al PATH para poder llamar a `blender` |
| Godot 4.7.2 (versión estándar, no .NET) | motor del juego | portátil en `herramientas\godot\` (sin instalador, no se versiona); sustituirlo cuando salga la 4.8 estable |
| VS Code + extensión godot-tools | opcional: leer y editar código cómodamente | |

No hace falta instalar Python aparte: Blender trae el suyo. Python y Pillow no están instalados en el PC, así que
`arte/kit/gif.py` no se usa: las hojas de fotogramas se montan con Godot (`juego/utilidades/hoja_fotogramas.gd`).

## Motor: Godot (decidido)

- **Godot 4.7**, por: licencia MIT sin umbrales; escenas y recursos en texto (Claude Code puede leer y editar todo
  el proyecto); ligero; ejecutable desde consola (pruebas automáticas con `--headless`); glTF es su formato preferido,
  así que los `.glb` entran con sus clips tal cual.
- **Física: Godot Physics**, el motor por defecto del proyecto (`physics/3d/physics_engine` sin tocar), no Jolt
  (comprobado en la tarea `error-puente`). Con él, los personajes chocan con **cápsula**: el cilindro se engancha en
  las aristas de las mallas.
- **Alternativa que se valoró: Unity 6 Personal** (gratis mientras lo que genere no pase de 200.000 $/año; C#; 3D más
  maduro y más tutoriales del género; con glTF las animaciones entran por el sistema Legacy).

## Lenguaje

GDScript con **tipos estáticos obligatorios** (declarar sin tipo es error de compilación en `project.godot`).

## Más adelante

- Steam: SDK de Steamworks + GodotSteam (MIT) para logros, guardado en la nube y la interfaz de Steam.
- Audio: Audacity (edición), LMMS (música), Freesound filtrando por CC0. Evitar licencias "NC".
- 2D/interfaz: Krita.
