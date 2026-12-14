# Progreso de t2-greybox

## Hecho
- Santuario en greybox: `MapaRuinas`, `CampoRuinas`, `DecoradoRuinas`, `TramoRuinas`; límites en su capa (`LIMITES`);
  foso con punto seguro; «Continuará…» en ⑳.
- Pruebas: `prueba_mapa_ruinas`, `t2_recorrido`, `t2_limites`; `tutorial_costura`, `tutorial_memorial`,
  `tutorial_ruinas` y `tutorial_rendimiento` adaptados. Batería completa: 0 fallos (420 s).
  Validadas rompiendo el código (rampa antigua, pilar en el paso, sin `LIMITES`, `suelo_seguro` siempre cierto, muro
  enrasado). Al romper la máscara salió que el chequeo de bordes pasaba siempre (lambda que copiaba la variable): corregido.
- Fotos en `arte/previews/tutorial_02/greybox/`. Fichas, `pruebas/LEEME.md` y `docs/niveles` al día.

## Desviaciones del SPEC
- Rampa en zigzag de 2,4 m y esquina suroeste de la repisa recortada (la del JSON no cumplía CA2/CA3).
- Muro de contención en x 81–85 (no 81,2–84,8). El camino de entrada suena y pinta como piedra.
- Arqueros de referencia al canto de la galería (x 80,6): desde x 79 las flechas se clavan en el suelo.

## Cambio pedido por Álvaro al revisar
- Foso un 33 % más estrecho (de 5 a 3,35 m): la galería de los magos, con su muro norte, E5 y ⑱, se acerca 1,65 m a la
  plataforma, que no cambia. JSON y prompt actualizados. `t2_limites` salta además desde el mismo filo.
- En la sala del foso la cámara se ve de lejos sin poder acercar (`EncuadreZona`), fuera del SPEC original.
  `t2-sala-foso` debe llamar a `encuadre_foso.sostener(true/false)` mientras queden magos vivos (y decidir qué pasa al
  morir y reaparecer en CP5).
- Magos adelantados en el diseño a 1 m del filo: (106,5 / 109,5 / 112,5 / 115,5; 15,7); ⑱ pasa a (112,5, 15,7).
  `t2-sala-foso`: la bola tarda ≈ 1 s en cruzar (antes ≈ 1,7); probar si da tiempo a devolverla.
- Arranque (+1,0 s): aceptado; no se hace la carga en segundo plano.

## Pendiente para otras tareas
- `t2-arqueros`: `vigilancia.gd` corta la vista en los límites invisibles; revisarlo.

## Arranque (CA9)
Emparejado contra una copia limpia de `HEAD`: +1,03 / +0,98 / +1,02 s (5,56 → 6,57 s). En el filo del límite; no se ha
montado la construcción en segundo plano: lo decide Álvaro. El equipo da tiempos absolutos muy distintos según el rato
(2,1 s o 5,6 s para el mismo código): comparar siempre las dos versiones seguidas.
