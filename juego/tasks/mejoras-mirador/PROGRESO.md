# Progreso — mejoras-mirador

## Pasos
- [x] 1. Medir antes — `tutorial_rendimiento --solo_t4`: vista libre 86 fps medios (peor fotograma 36 ms); mirador 87 fps.
- [x] 2. Órbita y cámara nueva — `guion_panoramica.gd` (`orbita()`), `panoramica.gd` — unitarias `orbita_*`.
- [x] 3. Caballero orientado y con su luz, sin transparencias — `panoramica.gd`, `camara_iso.gd` — guion `t4_recorrido`.
- [x] 4. Bosque — `mapa_panoramica.gd` (`copas()`), `bosque_panoramica.gd` (nuevo) — unitaria `copas_de_c1`.
- [x] 5. Capturas y ajustes — `recursos/despues_*.png`.
- [x] 6. Conocimiento.
- [x] Verificación final — `cambios t4 tutorial_avance rendimiento`: 0 fallos; tope `panoramica` a 200 (Álvaro). p99 14,8 ms ya con el editor cerrado.

Pruebas validadas rompiendo el código (órbita sin cabeceo, cimas a −8°, caballero sin girar): fallaron las tres.

## Conocimiento
- Fichas leídas: `mecanicas/camara_y_fijado`, `estructura/escenario_tramos` (panorámica), `estructura/pruebas`.
- Fichas actualizadas: esas tres, `mecanicas/acabado_visual` y `juego/pruebas/LEEME.md`.

## Decisiones técnicas tomadas al implementar
- Cimas lejanas a −14° (el SPEC partía de −15°): con −15° quedaban rayas en los huecos.
- Copas redondas: icosaedro mellado, 0,85 × el ancho del pino, alto 1,6–2,1 × ancho y cima 0,8° más baja. Más achatadas
  parecían rocas flotando.
- Volumen pintado en el color de los vértices (también los pinos): planos se veían como hexágonos.
- La transparencia se apaga con `CamaraIso.sin_transparencias`.

## Problemas abiertos
- Las copas redondas se distinguen poco: el perfil del bosque lo dibujan sobre todo los pinos.
- Tope de dibujo: medido en una copia: luz del caballero con sombra +30, caballero (antes fuera de plano) +28, bosque +2. Sin la sombra de esa luz: 107. p99 14,6 ms con 137; 16,6 ms en una tirada de 101 (ventana de 3 s, ruidoso).

## Última sesión
2027-01-02 — implementada y fusionada en `main`; CA7 validado. Quedan sin marcar CA1 y CA6 (a ojo, Álvaro).
