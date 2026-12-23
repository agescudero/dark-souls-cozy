# Troncos rodantes y el campo de los troncos

> Troncos que ruedan por calles rectas, la cuña que suelta el tuyo y el encuentro ⑥ ⑦ del tramo 5.
> Palabras clave: tronco, cuña, leñero, atropello, campo de los troncos, terraplén, calle, rocas.

## Cómo funciona
- **Tronco:** rueda a 5 m/s hacia el este siguiendo el suelo (cae por el corte del terraplén) y se rompe en x = 57 o contra una roca. Sin física: nunca se sale de su calle.
- **Al caballero:** 1 de daño y empujón; se salta o se rueda; el escudo no lo para. **A un esqueleto:** 2, imbloqueable, y guardia rota 2 s. Cada tronco golpea una vez a cada uno.
- **Leñeros** (L1 calle z = 125, L2 z = 120): un tronco cada 2,5 s, con 0,8 s de aviso (tronco a la vista, ojos encendidos, gesto). **Te buscan:** eligen la calle en la que estás o a la que vas (se adelantan hasta 4 s); si ninguna, alternan. El **primero** aguarda (≤ 1,5 s) a que, a su paso, vayas a coincidir con él: quieto, sale enseguida. Sacan la espada si pisas el terraplén (los dos) o si les hieres (ese), y no tiran más.
- **Arqueros** A1 y A2 por turnos (una flecha cada 2,5 s); tres rocas de cobertura de 1,4 m; el del escudo en la salida. Encuadre lejos mientras dura.
- **Tu tronco** (36,3, 115,5): tres tajos a la cuña (uno de fuerza ≥ 1,5 vale dos) lo sueltan; una bola de fuego lo quema y se pierde. Al soltarlo, si el del escudo está vivo y en su calle, la cámara se va a medio camino de él y se abre un 15 %; vuelve 0,8 s después de que pase el tronco, o antes si te hieren.
- Sin sigilo (a la espalda, golpe normal). Los cinco sortean esperanza. Muerte o descanso lo reponen todo.
- **Límite conocido:** entrando muy al este (x ≈ 50), con túnica aún se puede pasar antes del primer tronco.

## Números (local del Tramo5)
| Qué | Valor | Dónde |
|---|---|---|
| Calles y fin | X = 36,3 → 57; z = 125, 120, 115,5 | `MapaDescenso.LENEROS`, `X_CALLES`, `FIN_CALLE`, `TRONCO_CABALLERO` |
| Puestos | arqueros y escudo; el encuentro empieza con x < 52 | `MapaDescenso.ARQUEROS_TRONCOS`, `ESCUDO_TRONCOS`, `TRONCOS_X_INICIO` |
| Cadencia, aviso, puntería | 2,5 · 0,15 (primero, + espera ≤ 1,5) · 0,8 · radio 2 · anticipación 4 s | `TramoDescensoTroncos` (exportados) |
| Tronco | velocidad 5, largo 2, daño 1 / 2, guardia rota 2 s | `TroncoRodante` (exportados) |
| Cuña | 3 golpes | `CunaTronco.golpes` |
| Encuadre del atropello | peso 0,5 · ×1,15 · 0,6 s (0,3 si te hieren) · pausa 0,8 s | `TramoDescensoTroncos` (grupo «Atropello») |
| Salto | pies a 0,35 m de la base | `ReglasTronco.UMBRAL_SALTO` |

## Dónde está
`scripts/escenario/`: `reglas_tronco.gd`, `tronco_rodante.gd`, `cuna_tronco.gd`, `tramo_descenso_troncos.gd` (ver [escenario_tramos](../estructura/escenario_tramos.md)). Un tronco en otra parte: `desde`, `hasta`, `suelo`, `rocas`, `add_child()` y `rodar()`.

## El tronco del muro de escudos (`t5-muro-escudos`)
En (60, 30,8), de 3 m (`MuroEscudos.largo_tronco`), rueda al norte hasta z = 12. La cuña va detrás (`CunaTronco.lado` = -1). Con `TroncoRodante.revienta_en_escudos`, al dar en un escudo golpea a los de su línea (hasta `FILA` = 0,8 m por delante) y se rompe: los arqueros no lo reciben. Huir o morir lo reponen.

## Pruebas
Unitarias en `prueba_combate` y `prueba_mapas_descenso`; guiones `t5_troncos` (tronco, turnos, flechas, rocas, cruce con las dos vestimentas) y `t5_terraplen` (subir, leñeros, cuña, encuadre del atropello, fuego, reinicio).

## Historia
- `troncos-rodantes`: creado. `troncos-ajustes`: cadencia 2,5 s, el primero apunta, encuadre del atropello.
- `t5-atmosfera`: los leñeros empujan con su clip (el tronco sale en el fotograma 14) y dejan la espada a los pies; están en x = 35,85. Un tronco no alcanza lo que queda a más de 0,25 m por detrás de él (`ReglasTronco.toca`). El terraplén tiene curvas las esquinas del norte.
