# Progreso — juguetes

## Pasos
- [x] 1. Capturas «antes» — `arte/previews/juguetes/antes/` (retratos del guion `juguetes`, `trono/`, `ruinas/`).
- [x] 2. Sombreador y tabla — `juego/arte/shaders/madera.gdshader`, `juego/arte/maderas.gd` (`Maderas`).
- [x] 3. Madera al importar (probada primero con la reina) — `juego/arte/importar_personaje.gd`.
- [x] 4. Resto de pieles y sombras — tabla completa; guion `juguetes` y unitaria `prueba_acabado_personajes.gd`.
- [x] 5. Esqueletos de boj y montón de huesos del tutorial — `Maderas` (boj), `nivel_tutorial.gd` (`"hueso"` → `#D9C28F`).
- [x] 6. Tejido — `generar_texturas.gd` (`_tejido`, `tejido.png`/`tejido_n.png` con mipmaps), `Maderas.TELAS`,
  `importar_personaje.gd` (capa de detalle).
- [x] 7. Distancia: fotogramas seguidos en marcha con los zooms normal y lejos (`despues/hoja_marcha.png`). No se ve
  moiré: la veta y la trama se funden en un tono liso.
- [x] 8. Docs (`biblia_arte.md`, `realeza.md`, `sacerdote.md`, `curandero.md`, `aldeano.md`, `esqueleto.md`,
  `CLAUDE.md`, `pruebas/LEEME.md`), `pruebas.bat` completo en verde (0 fallos; dos ⚠ del cierre brusco ya conocido,
  repetidos y en verde) y capturas «después» (`arte/previews/juguetes/despues/`, `antes_despues.png`).

## Decisiones técnicas tomadas al implementar
- **Eje del tronco a un lado y detrás** (`eje = (−0,42, −0,12)` m en el plano XZ de la pieza), no justo detrás como
  decía el SPEC. Con el eje detrás, el frente de una cabeza queda casi tangente a los anillos: se probó y salía una
  sola mancha («diana») sobre la nariz. De lado («cuarto aserrado»), las vetas cruzan la cara en líneas casi
  verticales que la curvatura arquea. Además, el desplazamiento va en metros fijos y no en radios de la pieza: el
  sombreador no sabe el tamaño de la pieza, y con metros fijos las manos salen con vetas casi rectas, que es lo
  natural.
- Boj: espaciado 0,022 m y contraste 0,32 (el SPEC decía 0,015 y 0,2): con esos valores no se veía veta ni en el
  primer plano.
- `generar_texturas.gd` admite argumentos para generar solo algunas texturas (`-- tejido`). Así no se regeneran las
  demás y sus `.png` no cambian.
- `tejido.png` y `tejido_n.png` se importan **con mipmaps**, a diferencia de `poro.png`, que no los genera. Sin ellos,
  la trama haría moiré en la distancia.
- `Maderas` lleva `@tool`: la usa el script de importación, que corre en el editor.
- Guion nuevo `juguetes` (en la batería, ~5 s sin ventana): comprueba en la demo, con el material activo de cada
  superficie, la madera de cada personaje y el tejido de la ropa teñida. Con `--capturas` saca retratos en un plató
  despejado de la sala del trono: tres cuartos, frente, zoom normal y zoom lejos.
- Las roturas a propósito, validadas: quitar una entrada de la tabla; aplicar la madera solo por el nombre del
  material; quitar `ropa` de `TELAS`; un `tejido.png` de 500 px (con costura); la ropa del aldeano teñida sin tejido.
  Las cinco fallan.

## Problemas abiertos
- No hay Python en este PC: el GIF en movimiento (CA7) no se puede montar con `gif.py`. Se sustituye por una hoja de
  fotogramas seguidos.
- **Reimportar en `main`:** cambiar `importar_personaje.gd` o `Maderas` no reimporta los `.glb`. Comprobado: Godot
  sí reimporta si cambia el contenido del `.import`, pero luego lo reescribe y deja cambios sueltos en git. Después de
  fusionar, Álvaro tiene que reimportar una vez desde el editor (panel Sistema de archivos → buscar `glb` →
  seleccionarlos → clic derecho → Reimportar) o, con Godot cerrado, borrar `juego/.godot/imported/`.
- Tres capturas de «antes» (sacerdote, curandero, aldeana) salen tapadas por un muro: se sacaron antes de añadir el
  plató al guion.

## Última sesión
2026-12-09 — terminada. Faltan CA6–CA8, que valida Álvaro, y `/game-commit juguetes`.
