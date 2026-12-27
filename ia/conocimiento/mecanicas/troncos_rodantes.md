# Troncos rodantes y el campo de los troncos

> Troncos que ruedan por calles rectas, la cuña que suelta el tuyo y el encuentro ⑥ ⑦ del tramo 5.
> Palabras clave: tronco, cuña, leñero, atropello, campo de los troncos, terraplén, calle, rocas.

## Cómo funciona
- **Tronco:** rueda a 5 m/s hacia el este siguiendo el suelo (cae por el corte del terraplén) y se rompe en x = 57 o contra una roca. Sin física: nunca se sale de su calle.
- **Al caballero:** 1 de daño y empujón; se salta o se rueda; el escudo no lo para. **A un esqueleto:** 2, imbloqueable, y guardia rota 2 s. Cada tronco golpea una vez a cada uno.
- **Leñeros** (L1 calle z = 125, L2 z = 120): **cada uno** un tronco cada 1,7 s por su calle, a contratiempo (uno cada 0,85 s entre los dos), con 0,8 s de aviso (tronco a la vista, ojos encendidos, gesto). **El primero te busca:** lo tira el de la calle en la que estás o a la que vas (se adelanta hasta 4 s) y aguarda (≤ 1,5 s) a que, a su paso, vayas a coincidir; quieto, sale enseguida. Sacan la espada si pisas el terraplén (los dos) o si les hieres (ese), y no tiran más.
- **Arqueros** A1–A4 por turnos: una flecha cada 1,25 s con los cuatro (2,5 · 2,5 · 1,7 · 1,25 con 1–4 vivos). Sin límite de alcance: llegan a todo el campo, salvo a quien tape una roca. Tres rocas de cobertura de 1,4 m. Encuadre lejos mientras dura.
- **La franja:** cuatro con escudo (E1–E4) patrullan en fila el carril de tu tronco, delante de la salida. A ≤ 4 m dejan la fila y pelean **sin salir de la franja**; **si uno te ve, van los cuatro** (vuelven cuando ninguno te tiene a ≤ 5 m; atacan de uno en uno). Se les puede rodear.
- **Tu tronco** (36,3, 115,5): tres tajos a la cuña (uno de fuerza ≥ 1,5 vale dos) lo sueltan; una bola de fuego lo quema y se pierde. **Mata** a los de la franja. Al soltarlo, si alguno está en pie y en ella, la cámara se va a medio camino del más lejano y se abre un 30 %; vuelve 0,8 s después de que pase el tronco, o antes si te hieren.
- Sin sigilo (a la espalda, golpe normal). Los diez sortean esperanza. Muerte o descanso lo reponen todo.
- **Límite conocido:** entrando muy al este (x ≈ 50), con túnica aún se puede pasar antes del primer tronco.

## Números (local del Tramo5)
| Qué | Valor | Dónde |
|---|---|---|
| Calles y fin | X = 36,3 → 57; z = 125, 120, 115,5 | `MapaDescenso.LENEROS`, `X_CALLES`, `FIN_CALLE`, `TRONCO_CABALLERO` |
| Puestos | arqueros y franja; el encuentro empieza con x < 52 | `MapaDescenso.ARQUEROS_TRONCOS`, `FRANJA_CENTRO`, `FRANJA_HUECOS`, `TRONCOS_X_INICIO` |
| Franja | z = 115,5 ± 0,75; x 43,5–54,5 (la fila, 44,5–53,5) | `MapaDescenso.FRANJA_X`, `PatrullaCarril.semiancho` |
| Patrulla | 1,0 m/s, ± 1,5 m, pausa 1 s; pelea a ≤ 4 m, vuelve a > 5 m | `PatrullaCarril` (exportados) |
| Flechas | 2,5 · 2,5 · 1,7 · 1,25 s | `TramoDescensoTroncos.flechas_por_vivos` |
| Cadencia, aviso, puntería | 1,7 · 0,15 (primero, + espera ≤ 1,5) · 0,8 · radio 2 · anticipación 4 s | `TramoDescensoTroncos` (exportados) |
| Tronco | velocidad 5, largo 2, daño 1 / 2 (el tuyo del campo: 3, a esqueletos), guardia rota 2 s | `TroncoRodante` (exportados) |
| Cuña | 3 golpes | `CunaTronco.golpes` |
| Encuadre del atropello | peso 0,5 · ×1,3 · 0,6 s (0,3 si te hieren) · pausa 0,8 s | `TramoDescensoTroncos` (grupo «Atropello») |
| Salto | pies a 0,35 m de la base | `ReglasTronco.UMBRAL_SALTO` |

## Dónde está
`scripts/escenario/`: `reglas_tronco.gd`, `tronco_rodante.gd`, `cuna_tronco.gd`, `tramo_descenso_troncos.gd` (ver [escenario_tramos](../estructura/escenario_tramos.md)). Un tronco en otra parte: `desde`, `hasta`, `suelo`, `rocas`, `add_child()` y `rodar()`.

## El tronco del muro de escudos (`t5-muro-escudos`)
En (60, 30,8), de 3 m (`MuroEscudos.largo_tronco`), rueda al norte hasta z = 12. **La cuña va delante**, cuesta abajo (`CunaTronco.lado` = 1): la espada solo la alcanza desde su lado (`solo_de_frente`), el fuego desde cualquiera. Al soltarse **cruje 0,6 s** (`MuroEscudos.t_aviso_tronco`, `TroncoRodante.avisar()`) y luego rueda: hay que saltar o rodar. Con `TroncoRodante.revienta_en_escudos`, al dar en un escudo golpea a los de su línea (hasta `FILA` = 0,8 m por delante) y se rompe: los arqueros no lo reciben. Huir o morir lo reponen.

## Pruebas
Unitarias en `prueba_combate` y `prueba_mapas_descenso`; guiones `t5_troncos` (tronco, turnos, flechas, rocas, cruce con las dos vestimentas, patrulla) y `t5_terraplen` (subir, leñeros, cuña, encuadre del atropello, fuego, reinicio).

## Historia
- `troncos-rodantes`: creado. `troncos-ajustes`: cadencia 2,5 s, el primero apunta, encuadre del atropello.
- `zona-troncos`: más difícil (troncos cada 1,7 s, cuatro arqueros, cuatro en la franja en vez de uno, tu tronco los mata). Tras jugarlo: cada leñero con su ritmo y la franja acude entera.
- `t5-atmosfera`: los leñeros empujan con su clip (el tronco sale en el fotograma 14) y dejan la espada a los pies; están en x = 35,85. Un tronco no alcanza lo que queda a más de 0,25 m por detrás de él (`ReglasTronco.toca`). El terraplén tiene curvas las esquinas del norte.
- `esqueletos-segunda-mitad-descenso`: la cuña del muro, delante y con aviso.
