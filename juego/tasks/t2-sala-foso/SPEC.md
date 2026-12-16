# La sala del foso (clímax del tutorial 02, beats ⑮–⑳)

- **Tarea:** `t2-sala-foso`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-15 · **Última revisión:** 2026-12-16

## Petición original

> El clímax del tramo 2 del tutorial: la sala del foso. Lee docs/niveles/tutorial_02_prompt.md, beats ⑭ a ⑳, §5.2, §5.3
> (modo turnos), §5.5 (magos, devolución y aliado), §5.7 (puerta y llamita), §5.8 (muerte), §7 y §9, y las fichas de
> proyectiles, defensa, memorial y tutorial (SecuenciaRuinas te sirve de modelo).
>
> - K: el Aliado con capa y penacho burdeos #7A2E2E (color exportable en Aliado), en (111, 21,5), al borde del foso.
> - M1–M4, esqueletos magos, en la galería de enfrente a +9: (106,5, 11,5), (110, 11), (113,5, 11) y (117, 11,5). La bola
>   del tutorial quita 1; reinicio_memorial = false.
> - SecuenciaFoso: trigger en la línea x = 105,5, de z = 21 a z = 33,5; encuadre de (104, 6) a (119,5, 25); el guion de la
>   tabla de ⑰, con todos los tiempos exportados (defensa perfecta de K con la bola devuelta a M3; triple conjuro; K cae).
>   Una sola vez (cinematica_foso_vista).
> - ⑱ El director de disparos en modo turnos con los magos vivos (2,4 / 2,0 / 1,8 s; pausa de 1,0 s tras cada devolución).
>   Aviso t2_devolver hasta la primera devolución o 10 s; recordatorio t2_devolver_recordatorio tras 4 bolas paradas sin
>   devolver o 3 impactos. Devolucion.ALCANCE_BUSQUEDA a 15 m: comprueba que la arena de la demo sigue bien y, si no, hazlo
>   exportable por mago.
> - ⑲ Cuando cae el último: silencio de 2,5 s; la llamita vuela del último mago al jugador cruzando el foso
>   (LlamaEsperanza.volar_a); la PuertaDrazga de (119,5, 25,5) a (119,5, 29,5) se hunde en 3 s; el memorial sobre K, con
>   cinta burdeos y orden 7, queda disponible.
> - ⑳ El «Continuará…» provisional, solo con la puerta abierta.
> - Muerte: CP5 con orden 6; tras morir, sin cinemática; los magos muertos siguen muertos.
> - Caer al foso (decidido): el rescate de siempre al último suelo seguro y, al reaparecer en el borde, 1 rombo de daño
>   con el destello rojo y sin empujón; si era el último, muerte normal. El daño de la caída al vacío, exportable: 1 en
>   este tramo y 0 en el resto del juego. El director de los magos espera 1,5 s tras el rescate.
> - Textos t2_devolver y t2_devolver_recordatorio en textos.csv.
>
> Hecha cuando: entiendo sin texto por qué murió K; devuelvo las tres bolas desde la franja junto al borde y me curo tras
> las columnas; la llamita cruza el foso, se abre la puerta y formo el memorial; si muero a mitad, vuelvo a CP5 sin
> cinemática y con los magos muertos todavía muertos. Guiones t2_foso_cinematica, t2_foso_devolver, t2_foso_muerte y
> t2_foso_caida (caer al foso me devuelve al borde con un rombo menos; con un solo rombo, muero y reaparezco en CP5).

**Cambios sobre la petición, decididos por Álvaro en el refinado** (mandan sobre la cita): los magos van a 1 m del filo
(z = 15,7), no en z ≈ 11; con ello no hay «franja junto al borde» (se devuelve desde casi toda la plataforma); y K lleva
un destello en el canto del escudo al alzarlo.

## Resumen

Se construye el final del tramo 2 sobre el greybox existente: la cinemática en la que K devuelve una bola y cae ante tres,
el combate contra los tres magos que quedan (solo mueren con su bola devuelta) y el cierre (llamita, puerta, memorial de K
y «Continuará…»). Entra además el daño por caer a un vacío, configurable por tramo.

## Experiencia de juego buscada

- **Cinemática, sin texto:** de una en una se devuelven; tres a la vez te arrollan. El instante que hay que aprender (alzar
  el escudo desde abajo, justo antes del impacto) se ve y se marca con un destello en el canto del escudo.
- **Combate:** ritmo de duelo, una bola cada vez. Cubrirse tras las columnas, salir, devolver, volver. Cada devolución
  regala 1 s de calma.
- **Caer** castiga (un rombo) sin frustrar (se vuelve al borde).
- **Cierre:** silencio, la esperanza cruza el vacío, la piedra se abre. El memorial es opcional.

## Alcance

- **Incluye:** K y M1–M4; cinemática ⑯–⑰; director de magos, avisos y recordatorio ⑱; daño por caída al vacío; llamita
  que vuela, `PuertaDrazga` y memorial de K ⑲; puerta como condición del «Continuará…» ⑳; textos; cuatro guiones nuevos y
  la adaptación de los existentes que cruzan la sala.
- **No incluye:**
  - El presagio de ⑭ (explosiones lejanas, destellos sobre el muro), audio nuevo, luces violetas de los magos, haz de luna
    sobre K, braseros, niebla del foso, brasas y polvo ambiental: son de `t2-atmosfera`. Aquí se deja el gancho (señal
    `magos_derrotados`) para que esa tarea apague su emisor de explosiones en ⑲. El polvo de la propia puerta sí es de aquí.
  - La zona del jefe. El arte definitivo (la puerta es greybox). Cambios en `.glb`.
  - Arreglos del PNG del mapa.

## Diseño

Todas las coordenadas son **locales del tramo 2** (mundo = local + (74, −55,5) en x, z). Suelo de la plataforma +8,5;
galería de los magos +9.

### Actores
- **K:** `Aliado` con color de capa y penacho exportable (por defecto, el azul de hoy; K, `#7A2E2E`), en (111, 21,5),
  mirando al norte, escudo alzado.
- **M1–M4:** `EsqueletoMago` en (106,5, 15,7), (109,5, 15,7), (112,5, 15,7) y (115,5, 15,7), mirando a K. Zona `t2_foso`,
  `rearmarse = false`, `reinicio_memorial = false`, `sigilo = false`, `dano_bola = 1`. Puestos en `MapaRuinas`.
- Antes del trigger y durante la cinemática, todos en guion, sin IA.

### ⑯–⑰ Cinemática
Trigger: línea x = 105,5, de z = 21 a z = 33,5, con el caballero vivo y con control, y `cinematica_foso_vista` en false
(se pone a true al empezar, como `cinematica_ruinas_vista`). Control bloqueado, menú bloqueado, caballero invulnerable y
andando a (107, 27,5); barras de cine; la cámara enmarca el rectángulo (104, 6)–(119,5, 25) en 1,2 s con el ángulo
isométrico de siempre (centro y factor de zoom exportados; se ajustan con capturas).

Después, la tabla de ⑰ del prompt tal cual (t = 0 cuando la cámara ha llegado). Resumen de instantes:

| t (s) | Qué pasa |
|---|---|
| 0,0 / 0,8 / ≈ 1,8 | M2 conjura / suelta / K bloquea (chispa, empujón 0,2 m) |
| 2,8 | M3 conjura; K baja el escudo **del todo** |
| 3,2 / ≈ 4,2 | M3 suelta / K alza justo antes: **destello en el canto del escudo al empezar a alzarlo**, defensa perfecta, 0,3× durante 0,5 s, la bola sale blanco dorada hacia M3 |
| ≈ 5,4 | La bola alcanza a M3, que se desmorona; sus huesos caen al foso |
| 6,6 / 7,0 | M1, M2 y M4 conjuran a la vez / sueltan (M4, 0,1 s después) |
| ≈ 8,0 / 8,2 / 8,3 | K para la primera / la segunda le estalla a los pies por el flanco (`recibir_dano`) / la tercera le derriba (`caer_bocabajo`) |
| 10,2 | Los tres magos se giran hacia el jugador; la cámara vuelve en 1,0 s y salen las barras |
| 11,2 | Vuelve el control. Aviso `t2_devolver`. Director activo, primera bola a los 1,5 s |

Todos los instantes, duraciones y el destello van en `@export`. Las bolas de guion llegan a su punto en el instante de la
tabla (tiempo de vuelo dado, no dependen de colisionar con K, que no tiene capa de colisión).

### ⑱ Combate
- `DirectorDisparos` en modo `TURNOS` con los magos vivos. Intervalo según vivos: 2,4 s (3), 2,0 s (2), 1,8 s (1). Cada
  bola devuelta por el caballero retrasa el siguiente turno 1,0 s.
- Corre con la cinemática vista, el caballero vivo y en `t2_foso`, y después de haber cruzado la línea x = 105,5 en esta
  vida. Se pausa si muere o sale de la zona. Tras un rescate del foso, no suelta nada hasta 1,5 s después.
- `EncuadreZona.sostener(true)` desde que empieza el combate y mientras quede algún mago vivo; se suelta al morir el
  caballero y se vuelve a sostener cuando el combate se reanuda.
- **Aviso** `t2_devolver`: desde que vuelve el control hasta la primera devolución o 10 s.
- **Recordatorio** `t2_devolver_recordatorio`, 4 s: cuando se acumulan 4 bolas de mago paradas (`BLOQUEADO`) o 3 impactos
  (`HERIDO`). Los dos contadores vuelven a 0 con cada devolución y con cada recordatorio mostrado. No pisa a
  `t2_devolver`: espera a que ese se haya ido.

### ⑲ Cierre
Al caer el último mago (señal `grupo_derrotado`; si el caballero está muerto o en rescate, espera a que tenga control):
1. 2,5 s de silencio.
2. Sale una llamita (valor 1) del sitio del último mago y vuela al caballero en 2,5 s con un arco de 1,5 m
   (`LlamaEsperanza.volar_a(objetivo, duracion, altura_arco)`; sigue al objetivo si se mueve) y se recoge sola.
3. `PuertaDrazga.abrir()`: la losa se hunde en 3 s, con polvo, temblor leve y retumbo (si no hay sonido adecuado ya en
   `Sonidos`, emisor con nombre y sin audio, para `t2-atmosfera`). La colisión deja de cerrar al terminar.
4. El memorial sobre K (`id` `foso`, `orden` 7, `color_cinta` burdeos) queda disponible por la regla de siempre
   (`ReglasMemorial.puede_usarse()`).

Los pasos 2 y 3 empiezan a la vez, al acabar el silencio.

### ⑳ Salida
`FinProvisional` no hace nada hasta que la puerta está abierta del todo. Línea y comportamiento, sin cambios.

### Caída al vacío
- El daño lo decide el tramo (contrato de `Tramo`, por defecto 0; `TramoRuinas`, exportado, 1). Un nivel sin tramos
  (la demo) da 0.
- En `Jugador._reaparecer(false)`, ya colocado en `punto_seguro`: si el caballero **estaba vivo al caer**, quita el daño,
  emite `vida_cambiada` y pone el destello rojo. **Sin empujón** (no pasa por `recibir_golpe()`), y sin que la gracia de
  reaparición lo anule. Si la vida llega a 0, `_morir()` en el borde → CP5 con las reglas de siempre.

### Parámetros

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Daño de la bola del mago | 1 (demo: 2) | sí | `EsqueletoMago.dano_bola` (por defecto 2) → `BolaFuego` |
| Velocidad de la bola del mago | 6 m/s | sí | `EsqueletoMago` (por defecto `BolaFuego.VEL_HOSTIL`); ver Riesgos |
| Alcance de la devolución | 15 m (antes 12) | sí | `Devolucion.ALCANCE_BUSQUEDA` |
| Turnos con 3 / 2 / 1 vivos | 2,4 / 2,0 / 1,8 s | sí | `DirectorDisparos` |
| Pausa tras devolución | 1,0 s | sí | `DirectorDisparos` |
| Primera bola tras el control | 1,5 s | sí | secuencia del foso |
| Espera tras rescate | 1,5 s | sí | secuencia del foso |
| Daño de caída al vacío | 1 en tramo 2, 0 en el resto | sí | `Tramo` / `TramoRuinas` |
| Aviso / recordatorio | 10 s / 4 s; umbrales 4 paradas, 3 impactos | sí | secuencia del foso |
| Silencio, llamita, arco, puerta | 2,5 s / 2,5 s / 1,5 m / 3 s | sí | secuencia del foso, `PuertaDrazga` |

### Casos límite
- **Morir antes de acabar con los magos:** CP5; vivos a su puesto con la vida llena, muertos siguen muertos (incluido M3);
  K sigue en el suelo; sin cinemática; el director arranca al volver a cruzar x = 105,5. Las bolas en vuelo se borran.
- **Ya muerto y el cuerpo cae al foso** (o muere durante el fundido): no se aplica daño de caída ni se encadena una segunda
  muerte; reaparece una sola vez, en CP5.
- **Caer con 1 rombo:** muerte normal. **Caer con el combate ya ganado:** pierde el rombo igual; no hay director.
- **Matar al último mago y morir o caer a la vez:** el cierre espera a que el caballero tenga control; la puerta se abre
  igual y la llamita no se pierde.
- **Salir a la antesala vivo, a mitad:** el director se pausa; al volver sigue con los que quedan.
- **Pausa o menú:** todo se congela (tweens y temporizadores de nodo, `esperar()`); en la cinemática, menú bloqueado.
- **Reiniciar:** `EstadoJuego.reiniciar_partida()` pone `cinematica_foso_vista` a false; todo vuelve al principio.
- **Recargar la escena con la cinemática ya vista:** K tendido, sin M3, M1/M2/M4 vivos, puerta cerrada.
- **Sin escudo equipado o armas guardadas:** no se puede devolver; se arregla desde el menú de equipo o sacándolas. No
  se fuerza nada. El bastón no se obtiene en el tutorial.
- **Parry (guardia + atacar) en vez de defensa perfecta:** también devuelve, con teclado y con mando.
- **Voltereta:** esquiva la bola; no cuenta ni como parada ni como impacto.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Puesto de los magos | A 1 m del filo, z = 15,7 | z ≈ 11 (la petición): era la posición anterior al cambio del 14-12 en `t2-greybox`; no entran bien en pantalla y no cuadran con los tiempos de ⑰ | Álvaro |
| Alcance con los magos al filo | 15 m, sin franja junto al borde | 11 m para conservar la franja hasta las columnas: un parry perfecto desde atrás rebotaría sin matar y parecería un fallo | Álvaro |
| Lectura de la defensa de K | Destello en el canto del escudo al alzarlo (`Efectos.brillo`, como el parry de los esqueletos) | Girar además a K (puede parecer que no mira a los magos); no añadir nada (su cuerpo tapa el escudo desde la cámara) | Álvaro |
| Director para magos | Generalizar `DirectorDisparos` para aceptar arqueros y magos | Un director nuevo: duplicaría rotación, pausa y señales | Claude |
| Reparto en código | Componentes hijos de `Tramo2`: cinemática (`SecuenciaFoso`), combate (`TramoRuinasMagos`) y `PuertaDrazga`; reglas puras (intervalo por vivos, contadores del recordatorio) en clases sin motor | Un único script: dos o tres temas y más de 600 líneas | Claude |
| Dónde vive el daño de caída | En el contrato de `Tramo` | Un export en `Jugador`: el jugador tendría que saber en qué tramo está | Claude |
| Presagio de ⑭ | En `t2-atmosfera` | Hacerlo aquí: es audio y luz, y esa tarea ya lo incluye | Claude |

## Impacto en lo existente

- `tutorial_02_tareas.md` (petición 8) conserva las posiciones viejas de los magos: se corrige al implementar. El prompt y
  el JSON ya están bien; en el prompt, ⑱ «la franja útil» describe la geometría antigua y se reescribe.
- `Devolucion.ALCANCE_BUSQUEDA` es global: afecta a la demo. Se comprueba con `arena` y `bloqueo_fuego`; **si la arena
  cambia a peor, se hace exportable por mago** (15 aquí, 12 por defecto). `prueba_devolucion` fija hoy el borde en 12 m
  (11,9 / 12,1): se actualiza.
- `t2_limites` afirma «la caída no quita vida»: pasa a comprobar que quita 1, sin que las tres caídas seguidas lo maten
  (reponer vida entre caídas).
- `t2_recorrido`, `t2_limites`, `t2_exploracion`, `tutorial_ruinas`, `tutorial_memorial` y `tutorial_costura` pasan por la
  sala o esperan llegar a ⑳: con magos, cinemática y puerta cerrada dejarían de valer. La secuencia ofrece `apagar()`
  (sin actores ni cinemática, puerta abierta), como `combates.apagar()` y `arqueros.apagar()`; revisar cada guion.
- `DirectorDisparos` está tipado a `Arquero`: generalizarlo no debe cambiar nada en `t2_salvas` ni `t2_galeria`.
- `Aliado` gana color exportable: el aliado del tramo 1 no cambia.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/secuencia_foso.gd` (nuevo) | Actores, trigger, cinemática ⑯–⑰, cierre ⑲, memorial de K, `apagar()`. Modelo: `secuencia_ruinas.gd` |
| `juego/scripts/escenario/tramo_ruinas_magos.gd` (nuevo) | Combate ⑱: director, avisos, recordatorio, rescate, encuadre. Modelo: `tramo_ruinas_arqueros.gd` |
| `juego/scripts/escenario/puerta_drazga.gd` (nuevo) | Losa con colisión, `abrir()`, señal `abierta` |
| `juego/scripts/escenario/tramo_ruinas.gd` | Crea lo anterior, conecta la puerta con `fin`, daño de caída = 1 |
| `juego/scripts/escenario/tramo.gd`, `nivel_por_tramos.gd` | Contrato y consulta del daño de caída (por defecto 0) |
| `juego/scripts/escenario/mapa_ruinas.gd` | Puestos de K y M1–M4, trigger, rectángulo del encuadre |
| `juego/scripts/escenario/decorado_ruinas.gd` | `_objetos()`: la `PuertaLosa` enrasada deja paso a `PuertaDrazga`; las jambas se quedan |
| `juego/scripts/escenario/fin_provisional.gd` | Condición de puerta abierta |
| `juego/scripts/escenario/llama_esperanza.gd` | `volar_a()` |
| `juego/scripts/personajes/esqueleto_mago.gd` | `dano_bola`, velocidad, modo guion (conjurar hacia un punto), `bajo_director`, `tirar()` y compañía |
| `juego/scripts/personajes/director_disparos.gd`, `plan_disparos.gd` | Tiradores de los dos tipos, intervalo por vivos, pausa tras devolución |
| `juego/scripts/personajes/aliado.gd` | Color exportable (`_pintar_de_azul()`), bajar/alzar escudo, destello, recibir y caer por separado |
| `juego/scripts/personajes/jugador.gd` | `_reaparecer()`: daño de caída solo si estaba vivo |
| `juego/scripts/combate/bola_fuego.gd` | Daño y velocidad hostiles por instancia; bola de guion con tiempo de vuelo dado |
| `juego/scripts/combate/devolucion.gd` | 15 m |
| `juego/scripts/nucleo/estado_juego.gd` | `cinematica_foso_vista`, también en `reiniciar_partida()` |
| `juego/datos/textos.csv` | `t2_devolver`, `t2_devolver_recordatorio` (textos exactos de §9) |
| `juego/pruebas/guiones/t2_foso_*.gd` (4 nuevos) y los existentes citados arriba | Ver «Pruebas» |
| `juego/pruebas/unitarias/*`, `juego/pruebas/cobertura.txt` | Unitarias y filas de cobertura de guiones y archivos nuevos |
| `docs/niveles/tutorial_02_prompt.md`, `docs/niveles/tutorial_02_tareas.md` | ⑱ sin franja, destello de K en ⑰, posiciones de la petición 8 |

## Conocimiento

- **Leer para implementar:**
  - `ia/conocimiento/mecanicas/`: `tutorial.md`, `proyectiles.md`, `defensa.md`, `memorial.md`, `vida_muerte_reaparicion.md`
  - `ia/conocimiento/estructura/`: `escenario_tramos.md`, `personajes.md`, `combate.md`, `pruebas.md`
- **Actualizar o crear al terminar:**
  - mecánicas: `tutorial` (sección nueva ⑭–⑳), `proyectiles` (15 m, daño por mago, director de magos), `memorial` (el de K),
    `vida_muerte_reaparicion` (daño de caída; orden 7 deja de estar reservado), `enemigos` (mago bajo director),
    `mundo_continuo` (el santuario ya no es solo greybox de paso; la puerta). Palabras clave: K, puerta drazga, magos.
  - estructura: `escenario_tramos` (tres archivos nuevos, contrato de `Tramo`), `personajes`, `combate`, `pruebas`.
- **Corregido durante el refinado:** nada.

## Arte y sonido

Sin modelos ni clips nuevos previstos; sin tocar `.glb`. Se reutilizan `conjurar`, `bloquear`, `recibir_dano`,
`caer_bocabajo` y la capa de guardia. La puerta es greybox con primitivas; está en el lado de la cámara, así que cerrada
no debe tapar al caballero (material que se desvanece o altura que no tape; se comprueba con captura). Sonidos: los que ya
existen (`fuego_lanzar`, `fuego_explota`, `fuego_devuelto`, `bloqueo_espada`, `impacto`); el conjuro triple grave puede ser
uno existente con el tono bajado. No se descarga nada.

## Plan de implementación

1. **Caída al vacío:** contrato en `Tramo`, daño en `_reaparecer()`, guion `t2_foso_caida`, ajuste de `t2_limites`.
2. **Magos y director:** exports del mago, bola por instancia, `DirectorDisparos` generalizado (con `t2_salvas` y
   `t2_galeria` en verde sin cambios), 15 m con `arena` y `bloqueo_fuego`.
3. **Combate ⑱ sin cinemática:** puestos, `TramoRuinasMagos`, avisos y textos, muerte y encuadre. Medir si da tiempo a
   devolver desde el borde. Guiones `t2_foso_devolver` y `t2_foso_muerte`.
4. **Cierre ⑲–⑳:** `volar_a()`, `PuertaDrazga`, condición en `FinProvisional`, `apagar()` y adaptación de los guiones que
   llegan a ⑳.
5. **Cinemática ⑯–⑰ y memorial de K:** `Aliado`, bolas de guion, `SecuenciaFoso`, destello. Guion `t2_foso_cinematica`.
   Comprobar que el cuerpo de K, el túmulo y el puesto de rodillas quedan enteros sobre la plataforma (K cae hacia el
   foso, que está a 1,5 m); si no, retrasar a K lo justo y anotarlo en el prompt.
6. **Lo visual:** hoja de capturas o GIF de la cinemática (incluido el fotograma del destello), del combate, de la puerta
   abriéndose y del memorial, para Álvaro. Ajustar encuadre.
7. Actualizar el conocimiento (fichas e índices) y los dos docs.
8. Verificación: `pruebas.bat cambios` en verde.

## Criterios de aceptación

- [x] **CA1** — Cruzar x = 105,5 lanza la cinemática una sola vez; al volver el control, M3 está muerto, K tendido y
  M1/M2/M4 vivos en z = 15,7. · *Guion `t2_foso_cinematica`.*
- [x] **CA2** — Se entiende sin texto por qué murió K, y se ve cuándo alza el escudo. · *GIF o capturas; lo valida Álvaro.*
- [x] **CA3** — Devolver la bola de un mago lo mata; devolviendo las tres caen los tres, desde el borde y desde la altura
  de las columnas (z ≈ 26), con defensa perfecta. · *Guion `t2_foso_devolver`; unitaria `prueba_devolucion` (15 m).*
- [x] **CA4** — Un solo mago conjura cada vez, con 2,4 / 2,0 / 1,8 s según los vivos y 1,0 s más tras una devolución.
  · *Unitaria del plan de disparos + guion `t2_foso_devolver`.*
- [x] **CA5** — La bola del tutorial quita 1 y la de la demo sigue quitando 2; la arena de la demo sigue bien.
  · *Guiones `t2_foso_devolver`, `arena`, `bloqueo_fuego`.*
- [x] **CA6** — `t2_devolver` se va con la primera devolución o a los 10 s; el recordatorio sale tras 4 paradas o 3
  impactos y no antes. · *Unitaria de los contadores + guion `t2_foso_devolver`.*
- [x] **CA7** — Tras una columna, las bolas no le hieren y puede curarse. · *Guion `t2_foso_devolver`; Álvaro jugando.*
- [x] **CA8** — Con el último mago muerto: silencio 2,5 s, llamita que cruza y se recoge (+1 esperanza), puerta hundida en
  3 s. · *Guion `t2_foso_devolver` + GIF.*
- [x] **CA9** — Con la puerta cerrada no se pasa ni sale «Continuará…»; abierta, sí. · *Guion `t2_foso_devolver`.*
- [x] **CA10** — El memorial de K no se ofrece con magos vivos; después se forma, con cinta burdeos, y fija la
  reaparición con orden 7. · *Guion `t2_foso_devolver` + captura.*
- [x] **CA11** — Morir con uno o dos magos muertos: CP5, sin cinemática, esos siguen muertos, los vivos con vida llena y el
  director arranca al cruzar otra vez. · *Guion `t2_foso_muerte`.*
- [x] **CA12** — Caer al foso: de vuelta al borde con 1 rombo menos, sin empujón; el director calla 1,5 s. Con 1 rombo,
  muere y reaparece en CP5. Un cadáver que cae no muere dos veces. En la demo, caer no quita vida.
  · *Guion `t2_foso_caida` + guion de la demo que cae al foso (`foso` o `recorrido`).*
- [x] **CA13** — El recorrido completo del tutorial hasta ⑳ sigue sin atascos ni cargas. · *Guiones `t2_recorrido`,
  `tutorial_ruinas`, `tutorial_memorial`, `tutorial_costura` en verde.*
- [x] **CA14** — El arranque del tutorial no sube más de 1 s (si sube, se pregunta) y la sala va a ≥ 60 fps a 1080p.
  · *Medida antes/después + `tutorial_rendimiento` con ventana.*

## Pruebas

| Prueba nueva | Se valida rompiendo |
|---|---|
| `t2_foso_cinematica` | No poner `cinematica_foso_vista` → se repite |
| `t2_foso_devolver` | `dano_bola` a 2; puerta abierta desde el principio; alcance a 8 m |
| `t2_foso_muerte` | Revivir también a los magos muertos al reaparecer |
| `t2_foso_caida` | Daño del tramo a 0; quitar la condición «estaba vivo al caer» |
| Unitarias (intervalo por vivos, contadores del recordatorio) | Cambiar un umbral en ±1 |

## Riesgos

- **Tiempo de reacción en el borde.** Con los magos al filo, la bola tarda ≈ 0,7–1 s en llegar. Si no da tiempo a
  devolverla, se baja a ≈ 4,5 m/s solo para estos magos (§7 del prompt), con la medida en `PROGRESO.md`.
- **Lectura del escudo de K** desde la cámara del sureste: enseñar el GIF pronto.
- **K cae hacia el foso:** cuerpo o túmulo podrían asomar fuera del borde (paso 5).
- **La puerta está en el lado de la cámara:** puede tapar al caballero (se comprueba con captura).
- **Tarea grande (L):** el orden del plan deja el juego jugable tras cada paso.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-15 — creada. Decidido con Álvaro: magos al filo (z = 15,7), 15 m sin franja y destello en el escudo de K.
- 2026-12-16 — aprobada por Álvaro.
- 2026-12-16 — implementada. Pendientes de Álvaro: CA2 (se entiende la muerte de K y se ve cuándo alza el escudo) y CA7
  jugando (su parte de guion pasa). Evidencia del resto, en `PROGRESO.md`.
- 2026-12-16 — Álvaro lo juega: valida CA2 y pide que no se vean los magos desde la llegada. Añadida `SombraFoso`
  (oscuridad hasta la cinemática). Se probó subir el muro oeste y se descartó: tapa al caballero y no a los magos.
- 2026-12-16 — Álvaro valida todo, incluidos CA7 jugando y la oscuridad de la llegada. Sin criterios pendientes.
