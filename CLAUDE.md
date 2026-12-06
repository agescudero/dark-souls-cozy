# CLAUDE.md — Proyecto videojuego "dark souls cozy"

## Qué es esto

Un videojuego hecho desde cero por Álvaro con Claude: acción en 3D con vista isométrica,
low-poly y personajes cabezones (muy en la línea de *Tunic*), ambientación de fantasía oscura
tipo *Dark Souls* pero "cozy". Protagonista: un caballero con espada, escudo y un gran yelmo que
le tapa la cara. Objetivo inmediato: **una demo jugable pequeña**. Objetivo a largo plazo: poder
publicarlo en Steam. Todo el stack es gratuito.

## Cómo trabajamos

- **Idioma:** español en conversación, comentarios, nombres de archivos y de objetos.
- **Reparto:** Álvaro es el director de arte y de diseño. **No modela ni anima, y no quiere aprender a hacerlo.**
  Claude programa, modela y anima por código siguiendo sus descripciones e imágenes de referencia.
- **Álvaro es desarrollador Java** (Spring, Maven/Gradle). Domina la programación, no el desarrollo de
  juegos ni el 3D: explica las decisiones propias de juegos y de 3D, no las de programación general.
- **Sé directo.** Si una idea tiene un problema técnico, dilo y propón alternativas. Cuando se atasque
  (técnica o creativamente) quiere un compañero con quien pensar, no solo una solución cerrada.
- **Enseña siempre el resultado visual** (render, hoja de vistas o GIF) antes de dar algo por bueno.
  Él valida a ojo; tú validas también con medidas (ver «Control de calidad»).
- Las decisiones de diseño grandes (mecánicas, estilo, motor) se consultan. Los detalles técnicos los decides tú.

## Estado actual (diciembre 2026)

- Hecho: el caballero (modelo v3) con 13 animaciones exportadas en `arte/exportados/caballero/caballero_v3_animado.glb`.
  Ver `docs/caballero.md`.
- Pendiente de decidir: **motor**. Recomendación: Godot 4 (glTF nativo, todo texto, gratis siempre).
  Alternativa viable: Unity 6 Personal. Ver `docs/stack.md`.
- **Siguiente paso:** demo jugable en `juego/`: el caballero se mueve con teclado/mando, cámara
  isométrica, salta, rueda, combo de 5 ataques, defensa, recibe daño y cae. Un suelo o sala de prueba.

## Estructura

```
Gaming_Develop/
├─ CLAUDE.md                 este archivo
├─ README.md                 visión general y arranque rápido
├─ docs/                     stack.md, biblia_arte.md, caballero.md
├─ arte/
│  ├─ kit/                   kit.py (biblioteca de modelado por código), gif.py (vistas previas)
│  ├─ personajes/<nombre>/   scripts de cada personaje: modelo, animaciones, comprobaciones
│  ├─ exportados/<nombre>/   .glb generados (resultado, no fuente)
│  └─ previews/<nombre>/     hojas de vistas, GIFs, informes; fotogramas/ se ignora en git
├─ juego/                    proyecto del motor (vacío hasta elegirlo)
├─ herramientas/             programas portátiles (no se versiona)
└─ referencias/              imágenes de referencia de Álvaro (solo consulta, NO van al juego)
```

## Herramientas en este PC (Windows)

| Herramienta | Ruta | Estado |
|---|---|---|
| Godot 4.7.2 (portátil) | `herramientas\godot\Godot_v4.7.2-stable_win64.exe` (editor) y `Godot_v4.7.2-stable_win64_console.exe` (consola, `--headless`) | instalado |
| Blender 5.3 | `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe` | instalado |
| Git for Windows | `C:\Program Files\Git` | instalado; Git LFS activo (`.gitattributes`) |

Cuando salga Godot 4.8 estable, sustituir la carpeta `herramientas\godot` antes de avanzar mucho en `juego/`.

## Arte como código — reglas

1. **La fuente de verdad son los scripts de Python**, no los `.glb`. Nunca edites un `.glb` a mano ni en
   la interfaz de Blender: cambia el script y regenera.
2. Los scripts se ejecutan con Blender en modo consola:
   ```bash
   blender --background --python arte/personajes/caballero/caballero_v3.py          # modelo + 2 vistas
   blender --background --python arte/personajes/caballero/animaciones_v3.py        # .glb con 13 clips
   blender --background --python arte/personajes/caballero/animaciones_v3.py -- render combo defender
   blender --background --python arte/personajes/caballero/comprobar_choques.py -- defender rodar
   ```
   Si `blender` no está en el PATH, búscalo en `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`
   y anota aquí la ruta real.
3. Para un personaje nuevo: crea `arte/personajes/<nombre>/` y reutiliza `arte/kit/kit.py`.
   Si una pieza nueva sirve para más de un personaje, va al kit.
4. Los GIFs necesitan Pillow (`python -m pip install pillow`): `python arte/kit/gif.py --help`.
5. Versiona: si un cambio es grande, crea `_v4` y deja la versión anterior hasta que Álvaro la apruebe.

## Convenciones técnicas

- Escala 1 unidad = 1 m. Caballero ≈ 0,95 m sin penacho. Origen en los pies.
- En Blender: frente del personaje = -Y, su derecha = -X, arriba = +Z (el glTF lo convierte a +Y arriba).
- Cuerpo: **muñeco articulado** de piezas rígidas colgadas de pivotes vacíos
  (`Caballero` raíz, `torso`, `cabeza`, `pierna_R/L`, `hombro_R/L`, `mano_R/L`, `capa`). Sin rodillas ni codos aún.
- Capa y penacho: mallas con esqueleto (`rig_capa`, `rig_penacho`), pesos calculados por código.
  Su movimiento **no se anima a mano**: se simula con muelles y se hornea en cada clip.
- Animaciones a 24 fps y **en el sitio**: el motor desplaza al personaje.
- Poses por dirección: brazos, hoja y escudo se colocan con vectores (`br`, `esp`, `esc` en `animaciones_v3.py`),
  en marco del personaje o del mundo.
- Estilo y paleta: `docs/biblia_arte.md`. Presupuesto: protagonista < 3.000 triángulos.

## Control de calidad (obligatorio antes de enseñar animaciones)

- Ejecuta `comprobar_choques.py` sobre los clips tocados: **todas las holguras deben ser ≥ 0**.
  Mide escudo–yelmo y hoja–cabeza/coraza; no cubre aún otros pares.
- Revisa fotogramas clave renderizados, no solo el GIF a tamaño pequeño.

## Lecciones aprendidas (no repetir)

- La cabeza es enorme (≈50 % de la altura): **nada de preparaciones por encima del hombro ni molinetes por
  detrás**; los brazos levantados rectos acaban dentro del yelmo. Los tajos van a la altura del pecho y por delante.
- **El escudo nunca va hacia la cara.** La defensa es lateral (cuerpo ladeado, escudo en el flanco).
- Durante los ataques, el escudo se abre al costado y paralelo al cuerpo.
- Revisar solo a ojo dejó pasar cruces de escudo y espada con la cabeza: mide siempre.
- La espada mide casi lo que el caballero: vigila que la punta no atraviese el suelo (al correr, saltar, golpear).

## Motor (cuando se elija)

- **Godot:** importar el `.glb` en `juego/`; las 13 animaciones llegan como clips con nombre. GDScript con tipos.
  El combo se encadena con la tabla de `docs/caballero.md` (preparación, impacto, ventana de encadenado).
- **Unity:** añadir exportación FBX al script de animaciones (con glTF las animaciones entran por el sistema Legacy).
