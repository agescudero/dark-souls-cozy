# Progreso — sombras-y-luces

## Pasos
- [x] 1. Base nueva (recursos/base/informe.md) e inventario (recursos/inventario/) — archivos: medidor.gd, lanzar.gd
- [x] 2 y 3. Variantes medidas y fotografiadas (recursos/catalogo.md, hojas/, videos/)
- [x] 4. Álvaro: «Dale» a E1 + E2 suave y a probar el bosque en el resto de zonas
- [x] 5. Aplicado en project.godot (mapas 2048, filtro SOFT_VERY_LOW)
- [x] 6. Conjunto medido y fotografiado (recursos/tabla.md, hojas/antes.png, hojas/conjunto_bordes.png, videos/*_conjunto_*)
- [x] 7. Conocimiento
- [x] 8. Verificación final (pruebas en verde: 0 fallos) y visto bueno de las capturas del conjunto (CA4)

## Conocimiento
- Fichas leídas: mecanicas/acabado_visual
- Fichas actualizadas o creadas: mecanicas/acabado_visual, estructura/pruebas

## Decisiones técnicas tomadas al implementar
- Las variantes se miden alternadas en rondas sobre el punto ya montado (lanzar.gd --ciclo): 5 rondas de 2 s, con el
  juego en marcha. Relanzar el juego por variante eran ~5 h y repartía peor el ruido de la pelea.
- Fotos con la escena congelada: la base repetida («control») da diferencia 0, salvo parpadeo mínimo (RMS ≤ 0,12).
- B2 (alcance): con cámara ortográfica no cambia nada jugando (b2_10 = base).
- A2: se mide antes su techo (a_personajes, personajes sin sombra) para saber si merece la reimportación.

- Sombra del bosque (fuera del catálogo): descartada. Ahorra hasta 7 ms en la integrada, pero por el resto de zonas
  cambia hasta el 46 % de la pantalla y se pierde el bosque cerrado (hojas/x_bosque_zonas.png).
- E1 + E2 juntos: a zoom cerca el borde queda granulado; pendiente del visto bueno.

- Álvaro: «Apruebo, pero prefiero sin grano» → fuera E2; queda solo E1. Con 2048 + SOFT_MEDIUM no hay grano, pero
  cuesta más que antes. E1 conserva un grano muy leve: preguntado si lo quiere o se revierte.

## Problemas abiertos
- En la primera tanda de fotos el caballero murió en la cámara de la llama (fallo de la herramienta, corregido); al
  reiniciarse salieron dos SCRIPT ERROR en CombateMagoNegro._reiniciar_todo / FasesVueloMago.parar (referencias ya
  liberadas). No reproducido aparte: avisar a Álvaro.

## Última sesión
2026-12-26 — Álvaro: «deja E1 puesto». Tarea implementada; falta /game-commit.
