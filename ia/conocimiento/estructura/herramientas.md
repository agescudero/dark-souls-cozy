# Estructura: herramientas (`juego/utilidades/`, programas del PC, audio y textos)

> Rutas de los programas, utilidades de Godot por línea de comandos y los datos que no son código.
> **Palabras clave:** Godot, Blender, Git, ruta, consola, headless, importar, utilidad, iconos, texturas, hoja de
> contactos, hoja de fotogramas, audio, WAV, textos, traducción, exportar, plantillas, preset, rendimiento, medición.

## Programas en el PC (Windows)
| Herramienta | Ruta |
|---|---|
| Godot 4.7.2 (portátil) | `herramientas\godot\Godot_v4.7.2-stable_win64.exe` (editor) y `…_win64_console.exe` (consola, `--headless`) |
| Blender 5.3 | `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe` |
| Git for Windows | `C:\Program Files\Git` (Git LFS activo, ver `.gitattributes`) |

- `herramientas/` no se versiona; en un worktree no existe y `pruebas.bat` usa el Godot de la carpeta principal.
- Python y Pillow **no** están instalados: las hojas de fotogramas se montan con Godot.
- Cuando salga Godot 4.8 estable, sustituir la carpeta `herramientas\godot` antes de avanzar mucho en `juego/`.

## Comandos de Godot (abajo, `godot` = el ejecutable de consola)
```bash
godot --headless --path juego --import                                   # importar tras copiar un .glb a juego/arte/
godot --headless --path juego -- --piloto --guion=<nombre>               # un guion del piloto (o pruebas.bat <nombre>)
godot --headless --path juego --script utilidades/generar_texturas.gd [-- tejido|hebras]   # texturas de ruido
godot --headless --path juego -s res://utilidades/generar_iconos.gd      # iconos de botón (ui/iconos/xbox/)
godot --path juego --script utilidades/hoja_fotogramas.gd -- <salida.png> <lado> <carpeta>:<f1,f2...>
godot --path juego --script utilidades/hoja_contactos.gd -- <carpeta> <desde> <hasta> <paso> <salida.png> [recorte]
```

## Exportar y medir el rendimiento
- Plantillas de exportación 4.7.2 en `%APPDATA%\Godot\export_templates\4.7.2.stable\` (solo las de Windows; de la publicación oficial de Godot en GitHub). No se versionan.
- `juego/export_presets.cfg`, preset `Medicion`: incluye `pruebas/` y los `.json`; sale a `juego/export/` (ignorada). **No es el preset para publicar.**
- `rendimiento.bat` (raíz): medición base completa, con Godot cerrado (ver [pruebas](pruebas.md)).

## Utilidades (`juego/utilidades/`)
- `generar_texturas.gd`: genera `juego/arte/texturas/` (son la fuente de verdad de esas texturas).
- `generar_iconos.gd`: genera los SVG de botón del mando de Xbox que usa `IconosEntrada`.
- `hoja_fotogramas.gd`: hoja de fotogramas de Blender sobre fondo claro (sustituye a Pillow).
- `hoja_contactos.gd`: hoja de contactos de capturas del piloto, para validar movimiento.
- `hoja_estatuas.gd`: capturas en Godot de Elanda y sus variantes, con la cámara del juego, de día y de noche
  (`godot --path juego -s res://utilidades/hoja_estatuas.gd -- <carpeta>`; con ventana).
- `generar_cuerno.gd`: sintetiza las tres variantes del cuerno del vigía; la elegida (la «c») está en `juego/audio/cuerno_vigia/`
  (`godot --headless --path juego -s res://utilidades/generar_cuerno.gd -- <carpeta>`).
- `inspeccionar.gd`: imprime el árbol del caballero importado y sus animaciones.
- `hornear_terreno.gd`: calcula el terreno de los tramos y lo guarda en `juego/datos/horneado/` ([escenario_tramos](escenario_tramos.md)).
  Se lanza con `hornear.bat` desde la raíz (también en un worktree), después de cambiar un mapa o un constructor.

## Datos que no son código
- `juego/datos/textos.csv` (+ `textos.es.translation`): todos los textos del juego con su clave; marcas de botón
  `{accion}`. Prueba: unitaria `prueba_interfaz`.
- `juego/audio/<evento>/`: WAV/OGG/MP3 reales por evento (vacío = sonido provisional). Instrucciones y lista de
  eventos: `juego/audio/LEEME.md`.
- `juego/ui/iconos/`: iconos de botón generados.
