# Progreso — fundir-personajes

## Pasos
- [x] 1. Medida base (`recursos/antes/`, capturas `recursos/fotos_antes/`; arranque: demo 3795 ms, tutorial 11580 ms)
- [x] 2. Material compartido y granjero
- [x] 3. Grupos, anclas, Animador y código del esqueleto (`esqueleto_v1`)
- [x] 4. **Parada:** visto bueno (dado el 2026-12-25, con el margen de 3,7 mm) de Álvaro (`recursos/hoja_granjero.png`, `recursos/hoja_esqueleto.png`)
- [x] 5. Demás vecinos (incluido `Refugiado._apagar_ropa()` con `apagar_tela`), esqueletos y arquero (`MontonHuesos`)
- [x] 6. Caballero (`recursos/hoja_caballero.png`)
- [x] 7. Realeza, capitán, sacerdote, curandero, hechicero oscuro, mago negro y Rumes
- [x] 8. Quitar la unión antigua, medir, arranque, capturas, batería
- [x] 9. Conocimiento

Piloto: granjero 20 superficies → 5; `esqueleto_v1` 128 → 7 (sin contar las mallas de solo sombra).
`pruebas.bat cambios mec.combate demo t5.vigia` en verde.

## Conocimiento
- Hecho: `arte.md`, `arte_reglas.md`, `personajes.md`, `jugador.md`, `escenario_objetos.md`, `pruebas.md`, `cobertura.txt`.

## Decisiones técnicas tomadas al implementar
- La raíz del muñeco sigue siendo un nodo y «Huesos» cuelga de ella: un hueso aplica la escala en sus ejes y un nodo
  animado, en los de su padre; en «rodar» (muy girado y aplastado) se veía otra pose.
- Por lo mismo, la mano izquierda del esqueleto se separa 3,7 mm en «tocar_cuerno»: la prueba admite 5 mm en esqueletos
  (`HOLGURA_FUNDIDOS`), por encima del mm de CA2. Aprobado por Álvaro.
- `importar_personaje.gd` funde los 29 modelos de `PresupuestoTriangulos.ASIGNACION`; la unión antigua ya no existe.
- En la espada del capitán la hoja y el filo comparten cara: cuál se ve encima cambia con el orden de dibujo (el canto
  sale algo más oscuro que antes). Es del modelo.
- `flecha_mano` (`OCULTABLES`) no es hueso: una malla que se llama así, con el hueso de la mano y su propia sombra.
- `MontonHuesos` recorta por hueso las mallas fundidas; como antes, la madera no se envejece.
- La comparación fiel es la de escenas importadas antes y después, clip a clip (0 mm salvo la capa en «empujar» de
  dos esqueletos, 3,3 mm). La prueba usa el `.glb` sin importar y repone la posición de las partes sin pista.
- Caballero: `fundas` sigue siendo un nodo (se muestra y se mueve); `escudo_borde` y `baston_cristal`, sueltas (se les
  cuelgan la flecha y la luz); cada pieza de equipo, su malla y su sombra (meta `categoria`). Los cuerpos caídos giran
  huesos, se atenúan con la instancia `caido` y miden su caja por la meta `cajas`.
- Un `Color` por instancia llega al sombreador ya en lineal (se veía el doble de oscuro, también la ropa de los
  vecinos del piloto). No lo cazan las pruebas sin pantalla: se ve en `recursos/fotos_caballero.gd`, caso «sentado».

## Problemas abiertos
- Un fallo de segmentación al final de una pasada de bloques (con 0 fallos); no se repitió, ni en la batería completa.
- No se ha mirado en una partida a ojo (parry, armas dejadas, silueta y cambios de atuendo, solo por pruebas).
- CA6 (que Álvaro no note diferencia en las capturas) queda para su validación.
- Cerrar el editor de Godot antes de fusionar: si no, puede reimportar con el script antiguo.

## Última sesión
2026-12-25: implementada. Batería completa en verde (372 s), unitarias en verde y medición en `recursos/tabla.md`.
Los `.import` llevan `nodes/root_name="Personaje"` para que la carpeta principal reimporte.
