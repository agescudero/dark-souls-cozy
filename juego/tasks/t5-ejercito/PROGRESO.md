# Progreso — t5-ejercito

## Pasos
- [x] 1. `FormacionMarcha` + `prueba_formacion_marcha`
- [x] 2. `ejercito_vencido`, caído ocre, huesos, haz y memorial
- [x] 3. Nodo `Ejercito`: espera, aviso y marcha
- [x] 4. Rotura, anillos, ataques, encuadre, vencido y reinicio
- [x] 5. Huida y recomposición
- [x] 6. Guiones `t5_ejercito_*`, GIF y capturas, arranque y fps
- [x] 7. Documento del nivel, fichas y batería completa en verde

## Conocimiento
Fichas de mecánicas `enemigos` (e índice), `memorial`, `camara_y_fijado`, `vida_muerte_reaparicion`; estructura
`personajes`, `escenario_objetos`, `escenario_tramos`, `nucleo`, `pruebas`; `juego/pruebas/LEEME.md`.

## Decisiones técnicas
- `Esqueleto.desnivel_max` (0,8 m; el ejército 2): la explanada baja 1 m y desde lejos no le perseguían.
- `marcha_huesos` es un `AudioStreamPlayer3D` mudo dentro de `Ejercito`; no se ha tocado `sonidos.gd`.
- Al volver a formar solo chocan con el escenario, para no atascarse unos con otros.
- `Ejercito._separar()` aparta a los sueltos que estén a menos de 0,65 m.
- `tutorial_decorado` no cuenta el caído ocre entre los cuerpos apagados.
- Huesos con su color al 60 % (no apagados como el caído: en gris no se leían como huesos).
- El guion de fuego fija antes de lanzar: sin fijar, en esta ladera la bola pasa por encima a más de unos 8 m.
- Las capturas y el GIF se codifican con un script de usar y tirar (no hay Pillow).

## Problemas abiertos
- Desde la línea z = 101 el bloque queda fuera de cuadro (a ~15 m): el encendido de ojos y el golpe se oyen, no se ven;
  se les ve entrar unos 2 s después. Decisión de Álvaro.
- Los fps dependen de la carga del equipo: 122–130 en calma, 30–77 con otras sesiones probando a la vez.
- Sin fijar, la bola del bastón pasa por encima del bloque en la ladera a más de unos 8 m (no se ha tocado la bola).

## Última sesión
2026-12-22: implementado; batería completa en verde. Sin commit.
