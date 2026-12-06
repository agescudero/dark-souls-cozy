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
| Godot 4 (versión estándar, no .NET) | motor del juego | un solo `.exe`, sin instalador; la 4.8 estable está a punto de salir |
| VS Code + extensión godot-tools | opcional: leer y editar código cómodamente | |

No hace falta instalar Python aparte: Blender trae el suyo. Solo `arte/kit/gif.py` necesita Pillow.

## Motor: decisión pendiente

- **Godot (recomendado):** licencia MIT sin umbrales; escenas y recursos en texto (Claude Code puede leer y
  editar todo el proyecto); ligero; ejecutable desde consola; glTF es su formato preferido, así que el
  `.glb` del caballero entra con sus clips tal cual; físicas Jolt por defecto en 3D desde la 4.6.
- **Unity 6 Personal (alternativa viable):** gratis mientras lo que genere el uso de Unity no pase de
  200.000 $/año; C# (cercano a Java); 3D más maduro y más tutoriales del género; existe un MCP comunitario
  gratuito para Claude Code. Con glTF las animaciones entran por el sistema Legacy: convendría exportar FBX.
- Plan para decidir: dos sesiones cortas, una por motor, haciendo lo mismo con Claude Code (cámara isométrica,
  caballero que se mueve y ataca, una caja que se rompe) y quedarse con el que funcione mejor.

## Lenguaje

- Con Godot: GDScript con tipos estáticos (es el lenguaje principal del motor; sin compilación aparte).
- Con Unity: C#.

## Más adelante

- Steam: SDK de Steamworks + GodotSteam (MIT) para logros, guardado en la nube y la interfaz de Steam.
- Audio: Audacity (edición), LMMS (música), Freesound filtrando por CC0. Evitar licencias "NC".
- 2D/interfaz: Krita.
