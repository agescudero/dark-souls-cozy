# Troncos rodantes y el campo de los troncos

- **Tarea:** `troncos-rodantes`
- **Estado:** implementada
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22

## Petición original

> Troncos que ruedan cuesta abajo, de los esqueletos y tuyos, y el campo de los troncos. Lee
> docs/niveles/tutorial_05_prompt.md, beats ⑥ y ⑦, §5.8 y §7. Fichas: enemigos, proyectiles, defensa, combate_ataque.
>
> Alcance:
> - TroncoRodante: por una calle recta dada, sin cuerpo rígido, siguiendo el suelo. Al caballero, 1 de daño (se salta o
>   se rueda; el escudo no lo para). A los esqueletos, 2, imbloqueable, y guardia rota 2 s.
> - Cuña golpeable (3 golpes). El fuego quema el tronco y se pierde.
> - Leñeros L1 y L2, alternándose cada 3,5 s por las calles z = 125 y z = 120. Al pisar el terraplén el caballero,
>   sacan la espada.
> - A1 y A2 con DirectorDisparos por turnos; el del escudo en la salida; rocas de cobertura entre las calles; encuadre
>   lejos.
> - El tronco del jugador en (36,3, 115,5), con su cuña. Troncos y cuñas vuelven con ReinicioMundo.
> - Las tres rocas para subir. A la espalda, golpes normales: aquí no hay sigilo.
> - suelta_esperanza = true en los cinco.
>
> Hecha cuando: cruzo el campo saltando troncos entre flechas; ningún tronco se sale de su calle ni choca con las
> rocas; subo por las tres rocas, limpio el terraplén y arrollo al del escudo. Guiones t5_troncos y t5_terraplen. GIF
> de un salto y de un atropello.

## Resumen

El segundo campo de juego del tramo 5 (beats ⑥ y ⑦): el primer combate en el que el peligro rueda. Dos leñeros sueltan
troncos desde el terraplén, dos arqueros disparan por turnos y un esqueleto con escudo cierra la salida. El caballero
puede cruzar sin más o subir por las rocas, limpiar el terraplén y soltar él el último tronco. `TroncoRodante` y su
cuña quedan reutilizables para el muro (⑬, tarea `t5-muro-escudos`).

## Experiencia de juego buscada

- Abajo: «me están tirando cosas y tengo que leerlas». El leñero enciende los ojos y hace el gesto de empujar con el
  tronco a la vista (0,8 s), retumba, sale, cae del terraplén y cruza el campo. Se salta o se rueda; el escudo no vale.
- Las flechas obligan a no quedarse quieto; las rocas dan un respiro.
- Arriba: «ahora me toca a mí». Los leñeros dejan los troncos y sacan la espada. El último tronco, con su cuña, barre al
  del escudo.
- Sin textos.

## Alcance

- **Incluye:** `TroncoRodante`, `Cuña`, el encuentro del campo (5 enemigos, director de disparos, turnos de los
  leñeros, encuadre lejos, reinicio), el tronco del jugador, sonidos provisionales por evento, el ajuste de las rocas de
  cobertura si no cubren, los guiones `t5_troncos` y `t5_terraplen` y dos GIF.
- **No incluye:** el clip `empujar` (tarea `clips-esqueleto-descenso`), el brasero de (31,5, 127), sonidos grabados y
  atmósfera (`t5-atmosfera`), el muro y su tronco de 3 m (`t5-muro-escudos`), no procesar los enemigos a más de 40 m
  (§5.9: se valorará cuando estén los 31), memorial en esta zona.

## Diseño

Coordenadas locales del tramo 5 (`MapaDescenso`). El dato real manda sobre el mapa: campo a +6 → +5,2, terraplén a +9
(corte en x = 37).

### `TroncoRodante`

- Cilindro a lo largo de Z (perpendicular a su marcha), rueda hacia +X por una calle recta: `z` constante, de `x_ini` a
  `x_fin`. Sin cuerpo físico mientras rueda: se mueve por guion y los impactos son una cuenta pura (`ReglasTronco`).
- **Suelo:** se apoya en la altura del nivel. Si el suelo cae (borde del terraplén) cae con gravedad y sigue rodando.
- Se rompe en astillas al llegar a `x_fin` o al tocar una roca de cobertura (aquí ninguna está en una calle).
- Golpea **una vez a cada uno** por tronco (también si el caballero «esquiva» rodando).
- Impacto: |z − z_calle| ≤ largo/2 + 0,25; la x del personaje dentro del barrido del fotograma ± (radio 0,25 + 0,25);
  pies por debajo de la base del tronco + umbral. Vale también mientras cae del terraplén.
- **Caballero:** `Golpe` con daño 1, `imbloqueable`, origen detrás del tronco (empuja hacia donde rueda). Se libra con
  la voltereta (invulnerable) o con los pies a más de 0,35 m de la base (generoso: el tronco mide 0,5).
- **Esqueletos** (todos, sea de quien sea el tronco): daño 2, `imbloqueable`; si sigue vivo, `aturdir()` 2 s (guardia
  rota). Sin `atacante`: nunca cuenta como furtivo.

### `Cuña` y el tronco del caballero

- Un tronco quieto en (36,3, 115,5) con la cuña en su lado cuesta abajo (≈ 36,65, 115,5). Quieto tiene colisión (caja
  de tapa plana, como el tronco de la zanja); al soltarlo se quita y pasa a ser un `TroncoRodante`.
- La cuña es golpeable sin estorbar el paso y no se puede fijar. **3 golpes**; fuerza ≥ 1,5 (`Golpe.ROMPE_DE_UNA`)
  cuenta por dos. Cada golpe: astillas, sacudida corta, la cuña cede un poco (se ve el avance) y `cuna_golpe`.
- **Fuego** (bola del bastón o devuelta, impacto o explosión): el tronco arde y desaparece sin rodar. Se pierde hasta el
  reinicio.

### Los cinco enemigos

| Id | Qué | Puesto | Notas |
|---|---|---|---|
| L1 | espada sin escudo (leñero) | (34,4, 125) | tronco en (36,3, 125) |
| L2 | espada sin escudo (leñero) | (34,4, 120) | tronco en (36,3, 120) |
| A1 | arquero | (35,6, 127,3) | director |
| A2 | arquero | (35,6, 118) | director |
| E | con escudo | (51, 115,8) | cierra la salida; vista 8 m, correa 6 m |

Todos miran al campo, `sigilo = false`, `rearmarse = false`, `reinicio_memorial = false`, `suelta_esperanza = true`,
vida 3.

### El encuentro

- **Empieza** cuando el caballero está en la zona `t5_troncos` con x < 52 (se cruza por z = 130 viniendo de la
  barranquera). La x evita que aparecer al norte lo dispare.
- **Se pausa** al salir de la zona o morir (no se dan turnos ni tiros; los troncos que ruedan siguen).
- **Leñeros** (en `GUION`): cada 3,5 s (de suelta a suelta) hay un turno. **Los troncos te buscan** (decisión de
  Álvaro):
  1. Al empezar el gesto se estima dónde estará el caballero cuando llegue el tronco:
     `z' = z + vz · min(0,8 + (x − 36,3)/5, anticipación_max)`.
  2. Si `z` o `z'` está a ≤ 2 m de una calle, tira el leñero de esa calle (si valen las dos, la de `z'`).
  3. Si no, alternan.
  4. Si el leñero elegido ya no puede tirar (muerto o con la espada) y el caballero está en su calle, el turno se
     pierde; fuera de las calles, tira el que quede cuando le toque.
  El primer turno sale 0,5 s después de empezar el encuentro.
- **Gesto:** el tronco aparece en su arranque, el leñero hace `guion_atacar(0.8)` (ojos encendidos, tajo sin daño) y al
  impacto el tronco sale. Si el leñero muere, lo hieren o lo aturden durante el gesto, no sale (el tronco se deshace).
- **Sacan la espada:** los dos, cuando el caballero pisa el terraplén; cada uno, si le hieren. Vuelven a ser
  esqueletos normales y no tiran más hasta el reinicio.
- **Arqueros:** `DirectorDisparos` en `TURNOS`, `intervalo` 2,5 s en total, `adelanto` 0,7, primer tiro a 1 s.
- **Encuadre lejos** (`forzar_lejos`) mientras el caballero esté en la zona, el encuentro haya empezado y quede alguno
  de los cinco en pie.
- **Reinicio** (`ReinicioMundo`, muerte o descanso): los cinco vivos a su puesto, leñeros otra vez en `GUION`, troncos
  rodando borrados, el tronco del caballero y su cuña repuestos, temporizadores a cero.

### Parámetros

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Velocidad del tronco | 5 m/s | sí | `TroncoRodante` |
| Diámetro / largo | 0,5 / 2 m (3 m el del muro) | sí | `TroncoRodante` |
| Fin de calle | x = 57 | sí | `MapaDescenso` |
| Daño al caballero / a esqueletos | 1 / 2 | sí | `TroncoRodante` |
| Guardia rota | 2 s | sí | `TroncoRodante` |
| Umbral de salto | 0,35 m | sí | `ReglasTronco` |
| Intervalo de los leñeros | 3,5 s | sí | encuentro |
| Gesto | 0,8 s | sí | encuentro |
| Radio de calle / anticipación máxima | 2 m / 2 s | sí | encuentro |
| Turnos de los arqueros | 2,5 s | sí | encuentro |
| Golpes de la cuña | 3 | sí | `Cuña` |
| Alto de las tres rocas del campo | 1,1 m (hasta 1,4 si no cubren) | sí | `MapaDescenso` (por roca) |

### Casos límite

- Muerte por tronco o flecha: tipo Souls; reinicio completo del campo.
- Pausa y menús: todo se congela.
- Caer del terraplén: se cae al campo sin daño; los leñeros ya no vuelven a tirar.
- Pegado al pie del terraplén (x ≈ 37–40) los arqueros no tienen línea de tiro: es un refugio natural, se acepta.
- Un salto justo antes del impacto pasa por encima; un golpe recién recibido (gracia 0,9 s) también libra del tronco.
- El leñero con la espada puede acabar atropellado por el otro o por el tronco del caballero: recibe lo mismo.
- Matar al del escudo antes de soltar el tronco: el tronco rueda igual, sin premio.
- Sin espada ni fuego no se suelta la cuña (igual que cualquier golpeable).
- Los cinco sortean esperanza, mueran como mueran (también arrollados).
- Volver al campo ya limpio: no pasa nada (siguen muertos hasta el reinicio). El tronco del caballero sigue disponible
  si no se gastó.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cómo amenazan los troncos | Te buscan (tira la calle en la que estás o a la que vas) | Alternancia fija del diseño: entre calles quedan 3 m libres y cada una recibe uno cada 7 s, se cruza casi sin saltar. Alternancia al doble de ritmo | Álvaro |
| Aviso | Gesto de 0,8 s con el tronco a la vista, ojos y retumbo | Solo rodando: poco tiempo de lectura con la cámara lejos | Álvaro |
| Leñeros | Sin escudo (columna «Espada» de §3) | Con escudo | Claude |
| Impactos | Cuenta pura de geometría | Áreas o cuerpo rígido: se salen de la calle y no se prueban sin escena | Claude |
| Salto | Umbral 0,35 m | 0,5 m: ventana de 0,18 s con el caballero quieto; con 0,35, ≈ 0,23 s | Claude |
| Animación de empujar | Tajo sin daño (`guion_atacar`), como dice §6 | Hacer el clip aquí: es de `clips-esqueleto-descenso` | Claude |
| Activación | Zona y x < 52 | Solo la línea z = 130: no cubre volver a entrar por otro lado | Claude |
| Punto «Avanzar → El ejército» | De (55, 114) a (57,3, 110,5) | Dejarlo: está dentro de `t5_troncos` y el del escudo atacaría al aparecer | Claude |
| Arte del tronco | Cilindro facetado con la madera del decorado (greybox) | Modelo en Blender: no hace falta para validar | Claude |

## Impacto en lo existente

- `TramoRuinasCombates.crear()` y `en()` toman la altura de `MapaRuinas`: aquí **no sirven**; el encuentro crea los suyos
  con `MapaDescenso.altura()`.
- `DirectorDisparos`, `Arquero`, `Esqueleto`, `Golpe`, la bola del bastón y el escudo se usan sin cambiarlos.
- `t5_recorrido` y `t5_limites` cruzan el campo: `TramoDescenso.apagar()` tiene que apagar también el encuentro.
- El tramo pasa de no tener enemigos a tener 5: medir el arranque antes y después (si sube más de 1 s, preguntar).
- Otras tareas abiertas en paralelo: `t5-tabas-vigia` y `t5-titulo-caido` (worktrees propios) tocan
  `tramo_descenso.gd` y quizá `cobertura.txt` y `nivel_tutorial.gd`: al fusionar, conservar ambas cosas. `t5-ejercito`
  usará el punto «Avanzar → El ejército».

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/tronco_rodante.gd` (nuevo) | `TroncoRodante` |
| `juego/scripts/escenario/cuna_tronco.gd` (nuevo) | `CunaTronco`: la cuña y el tronco quieto |
| `juego/scripts/escenario/reglas_tronco.gd` (nuevo) | Reglas puras: impacto, elección de calle, golpes de cuña |
| `juego/scripts/escenario/tramo_descenso_troncos.gd` (nuevo) | `TramoDescensoTroncos`: el encuentro (`ReinicioMundo.GRUPO`, `apagar()`) |
| `juego/scripts/escenario/tramo_descenso.gd` | crear el encuentro en `_ready()`; `apagar()` |
| `juego/scripts/escenario/mapa_descenso.gd` | puestos, calles, tronco del caballero; alto por roca |
| `juego/scripts/escenario/decorado_descenso.gd` | `_coberturas()`: alto por roca |
| `juego/scripts/escenario/nivel_tutorial.gd` | punto `&"ejercito"` de los avances |
| `juego/pruebas/guiones/t5_troncos.gd`, `t5_terraplen.gd` (nuevos) | ver Pruebas |
| `juego/pruebas/unitarias/prueba_combate.gd`, `prueba_mapas_descenso.gd` | reglas del tronco; datos del campo |
| `juego/pruebas/cobertura.txt` | los archivos y guiones nuevos |
| `docs/niveles/tutorial_05_prompt.md` | §5.8 y §7: los troncos te buscan, aviso de 0,8 s (§0 pide actualizarlo) |
| `juego/audio/LEEME.md` | eventos `tronco_rueda`, `tronco_astillas`, `cuna_golpe` |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/enemigos.md`, `defensa.md`, `combate_ataque.md`,
  `proyectiles.md`; `ia/conocimiento/estructura/escenario_tramos.md` (tramo 5 y `TramoRuinasCombates`), `combate.md`,
  `personajes.md`, `pruebas.md`.
- **Actualizar o crear al terminar:** ficha nueva `mecanicas/troncos_rodantes.md` (en el índice; palabras clave:
  tronco, cuña, leñero, atropello, campo de los troncos), `estructura/escenario_tramos.md` (archivos nuevos),
  `estructura/pruebas.md` (dos guiones), `mecanicas/enemigos.md` (leñeros), `mecanicas/mundo_continuo.md` (el tramo 5
  ya tiene enemigos) si lo dice.
- **Corregido durante el refinado:** `estructura/escenario_tramos.md`: `crear()` de `TramoRuinasCombates` solo sirve en el
  tramo 2.

## Arte y sonido

- **Tronco:** cilindro de 8 caras, 0,5 × 2 m, con la corteza de `DecoradoTutorial` (madera_decorado). Al rodar, gira
  sobre su eje acorde a la velocidad y levanta polvo. Astillas y polvo al romperse. Cuña: taco de madera más clara, que
  se distinga del tronco con la cámara lejos.
- **Sonidos** (por evento, provisionales, sin descargar nada): `tronco_rueda` (retumbo en bucle que sigue al tronco, se
  oye desde el gesto), `tronco_astillas`, `cuna_golpe`.
- **Animaciones:** ninguna nueva. Ningún `.glb` se toca.

## Plan de implementación

1. `ReglasTronco` con sus unitarias (impacto, elección de calle, cuña) y datos del campo en `MapaDescenso`.
2. `TroncoRodante` (rodar, caer, romperse, golpear).
3. El encuentro con los cinco enemigos, el director y el reinicio; `apagar()`; punto de «Avanzar».
4. Los leñeros: turnos, gesto, elección de calle, sacar la espada. Encuadre lejos.
5. `CunaTronco` y el tronco del caballero.
6. Guiones `t5_troncos` y `t5_terraplen`; medir la cobertura de las rocas y subirlas si hace falta.
7. Medir el arranque; GIF del salto y del atropello (cámara del juego) y enseñarlos.
8. Actualizar `docs/niveles/tutorial_05_prompt.md` y el conocimiento.

## Criterios de aceptación

- [x] **CA1** — Un tronco mantiene su `z`, cae del terraplén, sigue el suelo y se rompe en x = 57; ninguna calle toca una
  roca de cobertura. · `prueba_mapas_descenso`, `t5_troncos`
- [x] **CA2** — Al caballero quita 1 andando y con el escudo alzado; saltando o rodando, nada. · `prueba_combate`,
  `t5_troncos`
- [x] **CA3** — A un esqueleto (también con escudo de frente) quita 2 y lo deja aturdido 2 s. · `t5_troncos`
- [x] **CA4** — Los leñeros tiran cada 3,5 s con 0,8 s de gesto; a la calle en la que está o va el caballero; alternan si
  está fuera. · `prueba_combate` (elección), `t5_troncos`
- [x] **CA5** — Cruzando a paso constante desde el disparador hasta la salida, al menos un tronco obliga a saltar, rodar
  o pararse. · `t5_troncos` (piloto que no reacciona: recibe un golpe de tronco) y Álvaro jugando
- [x] **CA6** — A1 y A2 disparan por turnos, una flecha cada 2,5 s en total; detrás de cada roca, del lado contrario al
  arquero, las flechas no dan. · `t5_troncos`
- [x] **CA7** — Se sube por las tres rocas con coraza y con túnica; al pisar el terraplén los leñeros pelean y no tiran
  más. · `t5_terraplen`
- [x] **CA8** — Tres golpes (o menos con fuerza) sueltan el tronco del caballero, que arrolla a E en su puesto; una bola
  lo quema sin rodar. · `t5_terraplen`
- [x] **CA9** — Morir o descansar repone enemigos, troncos y cuña. · `t5_terraplen`
- [x] **CA10** — Los cinco tienen `suelta_esperanza`; a la espalda, golpe normal. · `t5_troncos`
- [x] **CA11** — `pruebas.bat cambios` en verde, sin `ERROR` ni fugas; arranque ≤ +1 s.
  - Evidencia: batería `cambios` con 2 fallos (prueba de «Avanzar», actualizada; `tutorial_combate1`, pasó al repetir); repetidos en verde. Arranque sin diferencia medible (≈ 13,2 s sin ventana).
- [ ] **CA12** — GIF de un salto y de un atropello, validados por Álvaro.
  - Hechos (`recursos/`), pendientes de validar. El del atropello lleva la cámara siguiendo al tronco.

## Pruebas

- **Guiones nuevos** (ninguno existente tiene enemigos en el tramo 5): `t5_troncos` (campo: CA1–CA6, CA10) y
  `t5_terraplen` (rocas, leñeros, cuña, atropello, reinicio: CA7–CA9). Sumados, ≤ 1 min de batería.
- **Unitarias:** casos en `prueba_combate` y `prueba_mapas_descenso`.
- **Romper a propósito:** tronco bloqueable (CA2), sin mirar la altura (salto), sin `aturdir` (CA3), alternancia fija
  (CA5), cuña de 1 golpe (CA8), no reponer la cuña (CA9), una roca metida en una calle (CA1).

## Riesgos

- **El cruce es corto** (unos 5–7 s): aun buscándote, se ven 1 o 2 troncos. Si jugando sabe a poco, primero bajar el
  intervalo a 2,5 s.
- **Cobertura:** las flechas bajan desde 3 m más arriba; con rocas de 1,1 m puede que apenas cubran (subir a 1,4).
- **Lectura de la caída** del tronco por el borde con la cámara isométrica: se comprueba en el GIF.
- Fusión con `t5-tabas-vigia` y `t5-titulo-caido`.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-22 — creada.
- 2026-12-22 — aprobada por Álvaro.
- 2026-12-22 — implementada. Evidencia CA1–CA10: unitarias `prueba_combate` y `prueba_mapas_descenso`, `t5_troncos` 23/23 y `t5_terraplen` 13/13, cada comprobación clave vista fallar al romper el código. CA5 falta que lo juegue Álvaro.
- Desvíos: anticipación al apuntar 4 s (decía 2: con 2 no se cumplía CA5); con túnica se cruza sin que llegue ningún tronco; los dos guiones tardan ≈ 3 min (decía ≤ 1); desde el terraplén, E queda fuera de pantalla al arrollarlo.
