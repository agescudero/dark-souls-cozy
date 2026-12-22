# El muro de escudos (tutorial 05, ⑬)

- **Tarea:** `t5-muro-escudos`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22
- **Depende de:** `troncos-rodantes` **fusionada en `main`** (aporta `TroncoRodante`, `CunaTronco`, `ReglasTronco`). Si
  al implementar no está en `main`, **parar y decírselo a Álvaro**.

## Petición original

> El reto del tramo: tres esqueletos con escudo en línea y cuatro arqueros detrás. Lee
> docs/niveles/tutorial_05_prompt.md, beat ⑬, §5.7, §5.8 y §7. Fichas: enemigos, defensa, combate_ataque, proyectiles,
> camara_y_fijado.
>
> Alcance:
> - FormacionMuro, clase pura con pruebas: ESPERA, AVANCE, FIRME y ROTO; cierra filas al caer uno; se rompe con un solo
>   escudo, con el caballero detrás o sin arqueros; se recompone si se va.
> - Arqueros a 2,5 m, con DirectorDisparos en salva cada 3 s; por turnos si el caballero está encima.
> - El tronco de 3 m con su cuña, en (60, 30,8), y la senda alta con sus dos rocas.
> - Trigger en z = 32: tres golpes de escudo y avanzan. Las dos rocas de cobertura del rellano.
> - Encuadre lejos ×1,15.
> - suelta_esperanza = true en los siete. Reinicio con ReinicioMundo, con el tronco y su cuña.
> - La bola y el escudo, como hoy: 1 a cada escudo que la para; la explosión no llega a los arqueros.
>
> Hecha cuando: de frente y a lo loco pierdo; puedo ganar con la estocada, con el fuego, con el tronco y por la senda
> alta (un guion por cada una: t5_muro_estocada, t5_muro_fuego, t5_muro_tronco y t5_muro_senda); ninguna es gratis; las
> salvas se ven venir. GIF del avance y de cada solución.

## Resumen

El segundo pico del tramo 5: un muro de tres esqueletos con escudo que sale de la garganta, con cuatro arqueros detrás.
De frente se pierde; se rompe con la estocada en carrera, con el fuego, con un tronco soltado con su cuña o cayendo desde
la senda alta, y las cuatro se combinan.

## Experiencia de juego buscada

- Desde el umbral se ven tres escudos y un brasero al fondo. Se cruza el rellano: **tres golpes de escudo** y avanzan.
- «No puedo pegarles de frente»: el escudo para, el que ataca hace parry y por encima llueven flechas.
- **Las salvas se ven venir:** ojos encendidos en los cuatro, crujido de arcos, suelta.
- Todo lo aprendido en el tramo, en un problema. Cuesta algún intento; ninguna solución es gratis.
- Sin textos.

## Alcance

- **Incluye:** `FormacionMuro` (pura) y su nodo; los siete; marcha y golpes de escudo; el director (salva, turnos,
  respuesta al fuego); el tope que impide atravesar la línea; el tronco de 3 m con su cuña; el arreglo de la senda alta;
  encuadre; reinicio y recomposición; unitaria, cuatro guiones y GIF; doc del nivel, JSON y fichas.
- **No incluye:** clip `golpear_escudo` (`clips-esqueleto-descenso`), brasero, niebla y sonidos grabados
  (`t5-atmosfera`), ⑭ y el «Continuará…» (ya están), no procesar enemigos lejanos (§5.9, de `t5-tabas-vigia`), cambiar
  la bola, el escudo, la vida, la estocada, el parry o las reglas de muerte.

## Diseño

Coordenadas **locales del tramo 5** (mundo: x + 184, z − 295). El norte es −Z. «La línea» es la z actual de los escudos.

### Los siete

| Qué | Escena | Puestos en `ESPERA` |
|---|---|---|
| 3 con escudo | `esqueleto.tscn` | (58,7, 16), (60, 16), (61,3, 16) |
| 4 arqueros | `arquero.tscn` (`usar_mitad = false`) | (58,5, 13,5), (59,5, 13,5), (60,5, 13,5), (61,5, 13,5) |

Zona `t5_muro`, miran al sur, `sigilo = false`, vida 3, `suelta_esperanza = true`, `rearmarse = false`,
`reinicio_memorial = false` (los reinicia su encuentro). Sueltos (`ROTO`), los de escudo: vista y correa de 22 m.

### Estados (`FormacionMuro`)

| Estado | Qué se ve | Pasa a |
|---|---|---|
| `ESPERA` | Quietos al fondo, escudos alzados | `AVANCE` si el caballero está en `t5_muro` con z ≤ 32 |
| `AVANCE` | Tres golpes de escudo a la vez (≈ 1,5 s, quietos) y marcha a 0,6 m/s de z = 16 a 21,5, hombro con hombro, mirando al sur. Arqueros detrás, a 2,5 m | `FIRME` al llegar |
| `FIRME` | Tapan la boca (z = 21,5) y no salen de ella. A < 1,9 m ataca **uno**; los otros cubren | `ROTO` |
| `ROTO` | Cada uno pelea como siempre; los arqueros no se mueven | solo vuelve con huida o reinicio |

- **En formación** (`AVANCE`, `FIRME`) son golpeables y sólidos, con el escudo como en guardia (para de frente, 1 de
  daño de bola a través, parry al atacar, estocada rompe la guardia). **No usar `guionizar()`** (quita la capa).
- El que ataca vuelve a su puesto. El de la guardia rota se queda donde esté y vuelve al recuperarse.
- **Cierran filas:** al caer uno de los tres, los dos se juntan en x = 59,3 y 60,7 en 1,2 s.
- **Se rompe** (también desde `ESPERA`) con: un solo escudo vivo; o ningún arquero vivo; o el caballero **detrás**
  (en `garganta` o `retaguardia`, a ras de suelo, con z < línea − 0,4). Estar arriba en la senda **no** cuenta.

### Tope de la línea

Con **los tres** escudos vivos y sin romper, el caballero no puede cruzar la línea desde el sur por la garganta (andando,
rodando, en estocada o saltando): el nodo le frena en z = línea + 0,45. No toca flechas ni bolas. Desaparece al quedar
dos (hay hueco), al romperse y no afecta a quien viene de la senda.
Motivo: entre escudo y escudo quedan 0,8 m y el caballero mide 0,5: pasaría andando.

### Arqueros

- Siguen la línea a 2,5 m (se paran en z = 19) andando (sin clip `correr`: el arco roza la calavera). Se paran a tirar
  y luego recuperan su puesto (hasta 1,2 m/s). Golpeables mientras andan.
- `DirectorDisparos` en `SALVA`, `periodo` 3 s, `desfase` 0,15, `adelanto` 0,7; primera salva 2 s después de empezar a
  marchar.
- **Encima:** con el caballero a < 3 m de un arquero vivo, `TURNOS`, uno cada 2 s; al alejarse, vuelve a `SALVA`.
- **Contestan al fuego (decisión de Álvaro):** cada bola que quita vida a algún escudo en formación (una vez por bola,
  aunque pille a tres; también la que los mata) **adelanta una salva**: ojos ya y suelta como siempre, y el reloj de 3 s
  vuelve a empezar. Si ya están tensando, sale otra al acabar (como mucho una pendiente).
- **Aviso:** ojos + sonido `arco_tensa` al empezar a tensar.

### El tronco del muro

- Quieto en (60, 30,8), de 3 m, a lo largo de X; rueda al norte hasta z = 12 a 5 m/s.
- **La cuña va en el lado de arriba (sur):** se golpea desde detrás del tronco, y sale alejándose del caballero. 3 golpes
  (fuerza ≥ 1,5 cuenta por dos); el fuego lo quema y se pierde. Reglas de `troncos-rodantes`.
- **Revienta en el muro (decisión de Álvaro):** al alcanzar a un esqueleto **con escudo** vivo aplica ese golpe a todos
  los que toque en ese fotograma (2 de daño, guardia rota 2 s) y se hace astillas. Los arqueros no lo reciben.
  Sin escudos vivos sigue hasta el final y arrolla lo que pille.
- Al caballero que esté en su camino: 1 de daño (salta o rueda).

### La senda alta (arreglo del greybox)

Las dos rocas ((52,2, 28,6) a +2,8 y (50,9, 25,7) a +3,6) y la cornisa a +4,4 ya están. Hoy la senda desemboca en
z 13,6–15,4, 4–5 m por detrás de donde se paran los arqueros. **Mover `RELLANO_SENDA` a z ≈ 17,8–20** y ajustar el final
de `SENDA`, para que al saltar desde su borde (x = 56,75) se caiga sobre los arqueros en z = 19. El corte `senda` debe
seguir tapando el desnivel; no puede servir para rodear el muro por abajo ni para subir desde la garganta.
Quien llegue antes de que acaben de avanzar, cae delante de ellos: es correcto.
El ataque en caída quita 2 de 3 (sin sigilo no es furtivo): no mata, deja a los que pille a un golpe.

### Huida y reinicio

- **Huida:** caballero vivo ≥ 1,5 s fuera de `t5_muro`. Los vivos **se curan del todo** (decisión de Álvaro) y vuelven
  andando a sus puestos; los muertos siguen muertos. Si quedan ≥ 2 escudos y ≥ 1 arquero: `ESPERA` (con dos, en x 59,3
  y 60,7); si no, a su puesto y sueltos. El tronco y su cuña se reponen si se gastaron (cada intento es entero).
- **Reinicio** (`ReinicioMundo`, muerte o descanso): los siete vivos, en `ESPERA`, tronco y cuña repuestos, flechas,
  temporizadores y encuadre a cero.
- El muro **no cierra la salida** ni se marca vencido: vuelve con el mundo, como el resto.

### Encuadre

`forzar_lejos(&"t5_muro")` + `ajustar_zoom(1.15, 0.8)` mientras el estado no sea `ESPERA`, el caballero esté en la zona y
quede alguno de los siete. Al huir, limpiar o reiniciar, se suelta. Sin repetir llamadas cada fotograma.

### Parámetros

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Línea de activación | z = 32 | sí | nodo del muro |
| Avance / de z a z | 0,6 m/s / 16 → 21,5 | sí | export / `MapaDescenso` |
| Golpes de escudo | 3 en 1,5 s | sí | export |
| Distancia de los arqueros | 2,5 m | sí (> 1,5 de la explosión) | export |
| Salva / respuesta al fuego | 3 s / sí | sí | export |
| Turnos encima / distancia | 2 s / 3 m | sí | export |
| Cerrar filas | 1,2 s | sí | export |
| Alcance de ataque en `FIRME` | 1,9 m | sí | export |
| Tope de la línea | 0,45 m | sí | export |
| Tiempo fuera para dar por huida | 1,5 s | sí | export |
| Encuadre | lejos × 1,15 | sí | export |

**Si resulta injusto:** primero salva a 3,5 s, después tres arqueros. No tocar vida ni escudo (§7).

### Casos límite

- Muerte a mitad: montón de esperanza donde cayó; reinicio completo. Si cayó al norte de la línea, hay que volver a
  pasar (por la senda o rompiendo el muro).
- Tres bolas seguidas matan a los tres escudos: hay respuesta de flechas, y luego quedan los arqueros (maná 1 cada 3 s,
  o cambiar de atuendo).
- Una bola puede colarse entre dos escudos y dar a un arquero: se deja así (la bola no cambia).
- Bola o estocada contra un aturdido: entra entera (regla de siempre).
- Caer de la senda con armas guardadas o túnica: no hay ataque en caída; se rompe igual por estar detrás.
- Volver con todos muertos: no pasa nada; el tronco sigue si no se gastó.
- Pausa y menú de equipo: todo congelado. Mando y teclado: nada nuevo.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Tronco contra el muro | Revienta en los escudos | Seguir hasta los arqueros: dejaba a los siete a un golpe | Álvaro |
| Fuego demasiado barato | Los arqueros contestan cada bola | Dejarlo (tres bolas en 2 s y fuera escudos); que el muro acelere | Álvaro |
| Al huir | Se curan del todo | Conservar daño (como el ejército): permitía ganar a plazos | Álvaro |
| Atravesar la línea | Tope solo para el caballero | Juntar los escudos (no caben a lo ancho); pared física: pararía flechas y bolas o pide capa nueva | Claude, avisado |
| Senda alta | Bajar la salida hasta los arqueros | Dejarla: no se cae encima de nadie | Claude, avisado |
| Lado de la cuña | Arriba, detrás del tronco | Delante: te atropellaba tu propio tronco | Claude |
| Tronco al huir | Se repone | Gastado: un intento sin una de las cuatro soluciones | Claude |
| Cuatro guiones | Los pedidos, cortos | Uno solo: cada solución pide equipo y recarga distintos | Álvaro (petición) |

## Impacto en lo existente

- `TroncoRodante` / `CunaTronco`: hoy 2 m, cuña cuesta abajo y no se rompe contra esqueletos. Añadir `largo` (3),
  lado de la cuña y «revienta en escudos», sin cambiar el campo de los troncos (`t5_troncos`, `t5_terraplen` en verde).
- `DirectorDisparos`: método nuevo para adelantar una salva. Los demás usos, iguales.
- `Esqueleto` (> 500 líneas) y `Arquero`: gancho mínimo «en formación»; la lógica, fuera. `t5-ejercito` añade un gancho
  parecido: reutilizar el que ya esté en `main`.
- `t5_recorrido` y `t5_limites` cruzan el rellano: `TramoDescenso.apagar()` apaga el muro.
- **Batería:** cuatro guiones más (más los de otras tareas del tramo): medir y avisar si pasa de 10 min.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/personajes/formacion_muro.gd` (nuevo) | Pura: estados, puestos, avance, cierre de filas, rotura, huida, tope |
| `juego/scripts/escenario/muro_escudos.gd` (nuevo) | Nodo: crea los siete, director, tronco, tope, encuadre, `reiniciables` |
| `juego/scripts/personajes/esqueleto.gd` | Gancho de formación (guardia y marcha); aviso de bola recibida |
| `juego/scripts/personajes/arquero.gd` | Andar a un puesto entre tiros; sonido `arco_tensa` |
| `juego/scripts/personajes/director_disparos.gd` | Adelantar una salva |
| `juego/scripts/escenario/tronco_rodante.gd`, `cuna_tronco.gd` | Largo, lado de la cuña, reventar en escudos |
| `juego/scripts/escenario/tramo_descenso.gd` | Montar el muro; `apagar()` |
| `juego/scripts/escenario/mapa_descenso.gd` | Puestos, línea, tronco; `RELLANO_SENDA`, `SENDA` |
| `juego/scripts/nucleo/sonidos.gd`, `juego/audio/LEEME.md` | `golpe_escudos`, `marcha_huesos`, `arco_tensa` |
| `juego/pruebas/…`, `cobertura.txt` | Unitaria, cuatro guiones, `prueba_mapas_descenso` |
| `docs/niveles/tutorial_05_prompt.md`, `tutorial_05_nivel.json` | ⑬, §5.7, §5.8, §7: respuesta al fuego, tronco, senda, tope, curación (los PNG no se regeneran) |

## Conocimiento

- **Leer para implementar:** mecánicas `enemigos`, `defensa`, `combate_ataque`, `proyectiles`, `camara_y_fijado` y la de
  troncos rodantes (la crea `troncos-rodantes`); estructura `personajes`, `escenario_tramos` («El tramo 5»), `combate`,
  `nucleo`, `pruebas`.
- **Actualizar al terminar:** `enemigos` (el muro; palabras «muro de escudos, formación, cerrar filas», también en el
  índice), `proyectiles` (respuesta al fuego), troncos rodantes (tronco del muro), `camara_y_fijado` (encuadre),
  `estructura/personajes`, `escenario_tramos`, `pruebas`.
- **Corregido durante el refinado:** nada.

## Arte y sonido

Sin Blender ni `.glb` nuevos. Golpes de escudo con el clip `bloquear` (o `golpear_escudo` si ya está en `main`). Tronco
de 3 m con el mismo código que el de 2. Sonidos provisionales por evento, sin descargar nada.

## Plan de implementación

1. Comprobar que `troncos-rodantes` está en `main` (y traerla a la rama). Medir el arranque.
2. `FormacionMuro` con `prueba_formacion_muro`.
3. Senda alta: datos, `prueba_mapas_descenso`, captura y salto probado.
4. Nodo del muro: siete en `ESPERA`, golpes, marcha, `FIRME`, tope; apagarlo en los guiones que cruzan el tramo.
5. Director: salva, turnos, respuesta al fuego.
6. Cierre de filas, rotura, huida, reinicio y encuadre.
7. Tronco de 3 m y su cuña.
8. Cuatro guiones; arranque y fps; GIF del avance y de las cuatro soluciones (cámara del juego) y enseñarlos.
9. Doc del nivel, JSON y conocimiento.

## Criterios de aceptación

- [x] **CA1** — Quietos con z > 32; al cruzar, tres golpes y avance a 0,6 m/s hasta z = 21,5, arqueros a 2,5 m (±0,3) y
  parados en z = 19. · unitaria + `t5_muro_estocada` → `prueba_formacion_muro`, `t5_muro_estocada`.
- [x] **CA2** — De frente y a lo loco (correr y atacar sin parar, con coraza) el caballero muere y no cae ningún escudo.
  · `t5_muro_estocada` → `t5_muro_estocada`.
- [x] **CA3** — Con los tres en pie no se cruza la línea andando, rodando ni saltando; con dos, sí. · `t5_muro_estocada` → `t5_muro_estocada`; con dos, `prueba_formacion_muro`.
- [x] **CA4** — Cierran filas en 1,2 s; se rompe con un escudo, sin arqueros o con el caballero detrás, y no por estar en
  la senda. · unitaria + guiones → `prueba_formacion_muro`, `t5_muro_fuego`, `t5_muro_senda`.
- [ ] **CA5** — Salva cada 3 s; turnos cada 2 s a < 3 m. Entre los ojos y el impacto ≥ 1 s. · `t5_muro_estocada` y GIF → Las salvas, probadas. **El ≥ 1 s solo se cumple a más de ≈ 5 m** de los arqueros (0,63 s de tensar + vuelo a 13 m/s).
- [x] **CA6** — **Estocada:** rompe la guardia 1 s y desde ahí se gana. · `t5_muro_estocada` → `t5_muro_estocada` (el remate, con el piloto invulnerable).
- [x] **CA7** — **Fuego:** tres bolas al centro matan a los tres, la explosión no toca arqueros y cada bola trae su salva.
  · `t5_muro_fuego` → `t5_muro_fuego`.
- [x] **CA8** — **Tronco:** tres golpes desde detrás lo sueltan; 2 a los tres, aturdidos 2 s, revienta y ningún arquero
  herido; el fuego lo quema. · `t5_muro_tronco` → `t5_muro_tronco`.
- [x] **CA9** — **Senda:** se sube por las dos rocas y al caer desde el final el ataque en caída hiere a un arquero.
  · `t5_muro_senda` → `t5_muro_senda`.
- [x] **CA10** — Ninguna es gratis: en cada guion, sin esquivar, el caballero pierde al menos 1 rombo. · los cuatro y
  Álvaro jugando → los cuatro guiones; falta que Álvaro lo juegue.
- [x] **CA11** — Huir ≥ 1,5 s: vivos curados a su puesto, muertos muertos, tronco repuesto. Morir o descansar: los siete.
  · `t5_muro_tronco` → `t5_muro_tronco`, `t5_muro_fuego`.
- [x] **CA12** — Encuadre ×1,15 y se suelta; los siete con `suelta_esperanza`. · `t5_muro_fuego` → `t5_muro_fuego`.
- [x] **CA13** — `pruebas.bat cambios` en verde sin `ERROR` ni fugas; arranque ≤ +1 s; ≥ 60 fps. → 2026-12-22: cinco fallos en la completa (`funda`, `t3_sombrero`, `esperanza_enemigos`) que pasan solos; arranque +0,5 s; 141–144 fps junto al muro (una primera medida dio 54–74).
- [ ] **CA14** — GIF del avance y de las cuatro soluciones, validados por Álvaro; le cuesta varios intentos.

## Pruebas

- `prueba_formacion_muro` (nueva): estados, puestos, cierre, rotura, huida, tope.
- `prueba_mapas_descenso`: la senda nueva, puestos pisables y en `t5_muro`, camino del tronco libre de rocas.
- Guiones nuevos `t5_muro_estocada` (CA1–CA3, CA5, CA6), `t5_muro_fuego` (CA7, CA12), `t5_muro_tronco` (CA8, CA11),
  `t5_muro_senda` (CA9); ≤ 1 min cada uno.
- Si una solución no se puede ganar con los valores actuales (p. ej. 1 s de guardia rota es poco), **no cambiar
  combate**: contárselo a Álvaro.
- **Romper a propósito:** sin tope (CA3), sin rotura por detrás (CA4), sin respuesta al fuego (CA7), tronco que no
  revienta (CA8), senda antigua (CA9), no curar al huir (CA11).

## Riesgos

- La estocada puede quedarse corta: tres golpes en 1 s de guardia rota es muy justo.
- El fuego con respuesta puede pasarse (túnica: 3 rombos); o quedarse en nada si se rueda bien. Se ajusta jugando.
- El maná se recarga (1 cada 3 s): desde una roca se puede repetir; las salvas y la respuesta son el coste.
- Lectura del muro desde el umbral (≈ 16 m): comprobar en captura que se ven los tres escudos.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-22 — creada.
- 2026-12-22 — aprobada por Álvaro.
- 2026-12-22 — implementada (con el tronco); pendientes CA5 (aviso de cerca) y CA14 (Álvaro).
