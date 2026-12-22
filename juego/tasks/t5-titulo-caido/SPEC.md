# El título del Descenso y el memorial del caído de la entrada

- **Tarea:** `t5-titulo-caido`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

> **⚠ Depende de `t5-greybox`.** El tramo 5 (`TramoDescenso`, `MapaDescenso`) no existía al escribir este SPEC. **No
> empezar `/game-implement` hasta que `t5-greybox` esté fusionada en `main`** y esta rama la haya traído
> (`git merge main`). Comprobar entonces los nombres reales de clases, funciones, marcadores (`T5_B01`…`T5_B03`),
> altura del claro, si `t5_` está en `Arranque.PREFIJOS_TUTORIAL` y adaptar este SPEC si difieren.

## Petición original

> El título de zona y el memorial del caído de la entrada. Lee docs/niveles/tutorial_05_prompt.md, beats ①, ② y ③,
> §5.1 y §9. Fichas: memorial, vida_muerte_reaparicion, interfaz_y_controles.
>
> Alcance:
> - RotuloZona, componente de Interfaz para todo el juego: mostrar(clave), sin pausar ni quitar el control. Hueso
>   cálido, nunca blanco puro.
> - Trigger en x = 17, de z = 184 a z = 187, una vez por partida (EstadoJuego.titulo_descenso_visto): t5_titulo.
> - El caído en (8,5, 172), con capa y penacho verde musgo #4F5D33 por override, y su Memorial (id descenso) con la
>   cinta del mismo color.
> - La vasija del bancal C.
>
> Hecha cuando: al salir de las ruinas sale el título una sola vez; formo el memorial; si muero más abajo, reaparezco
> en él. Guion t5_memorial.

## Resumen

Al empezar la bajada aparece el nombre del tramo; poco después, el caballero de la capa verde da el primer punto de
reaparición del tramo 5, y en los bancales hay una vasija con oro. El rótulo de zona pasa a ser un componente propio
que usan todas las zonas, incluida «Ruinas Drazgas».

## Experiencia de juego buscada

- **Título:** «empieza otro capítulo». Se sigue andando; golpe grave (`zona_nueva`), nombre grande en hueso cálido con
  un filete fino a cada lado. Nunca se pisa con un mensaje, un panel ni una cinemática.
- **Caído:** se reconoce a distancia como *otro* caballero (verde, no el rojo de los demás) y la cinta del túmulo lo
  recuerda. Formarlo es la regla de siempre (Y / E).
- **Vasija:** premio pequeño por haber aprendido a bajar los bancales.

## Alcance

- **Incluye:** `RotuloZona` y la migración de «Ruinas Drazgas» a él; el trigger del título; el caído, sus armas, su
  `Memorial`; la zona `t5_caido`; la vasija del bancal C; guion `t5_memorial`.
- **No incluye:** terreno, bancales, zanja, tronco caído, marcadores, mover el `FinProvisional` ni el menú «Avanzar»
  (todo eso es `t5-greybox`); haces de luna, luciérnagas, viento, luces del poblado y decorado (`t5-atmosfera`, aunque
  el beat ② los mencione); enemigos; grabar o descargar audio; textos de otras tareas.

## Diseño

Coordenadas **locales del tramo 5** (mundo = local + (184, 0, −295)).

### Rótulo (`RotuloZona`)

- `mostrar(clave: StringName)`: traduce él la clave (`tr`). Centrado, a 0,3 de la altura de pantalla (donde hoy), en
  `Color(0.98, 0.95, 0.88)`, 84 px, con la sombra de siempre. Dos filetes horizontales finos del mismo color, uno a
  cada lado del texto; se acortan si no caben. No pausa ni quita el control ni atrapa el ratón.
- **Espera** (no se pierde; sale cuando deje de cumplirse) si hay: mensaje narrativo en marcha, panel abierto, barras
  de cine, fundido a negro o pausa/menú. Si llegan dos peticiones esperando, vale la última.
- El sonido `zona_nueva` suena **cuando el rótulo aparece de verdad**, no al pedirlo.
- Si se pausa o abre un menú con él en pantalla: se oculta y se congela; al volver, sigue. (Hoy sigue corriendo porque
  `Interfaz` es `PROCESS_MODE_ALWAYS`.)
- Un mensaje narrativo que llegue con el rótulo ya visible sale con normalidad (no se retiene información de juego).
- Se dibuja por debajo del fundido a negro: al morir, queda tapado.

### Título del tramo (①)

- Zona de disparo: x de 16 a 17, z de 184 a 187. Dispara si el caballero está dentro, tiene el control, **va hacia el
  oeste** (velocidad x < 0) y `not EstadoJuego.titulo_descenso_visto`. Pone el indicador y llama
  `mostrar_rotulo_zona(&"t5_titulo")`.
- El indicador se pone a `false` en `reiniciar_partida()`. No se repite al morir ni al descansar.
- Texto `t5_titulo` = «El Descenso de los Caídos» en `datos/textos.csv`.

### El caído (②)

- `CuerpoCaido` tendido bocabajo en (8,5, 172), sobre el suelo del claro (+11), con `armas_rotas = false` y
  `armas_enteras()` al lado, como `Nivel._caido_de_inicio()` (el modelo a seguir).
- **Verde tal cual:** `capa_tela` y `penacho` en `#4F5D33` **sin** el apagado; el resto del cuerpo, apagado como los
  demás. Nuevo exportado en `CuerpoCaido` (p. ej. `tinte_capa`, transparente = no tocar). Copiar el material antes de
  teñirlo (los apagados se comparten en `Recursos`); la clave de caché incluye el color. No tocar el `.glb`.
- `Memorial` con `id = &"descenso"`, `color_cinta` = el mismo verde (constante única, no `color_capa()` apagado),
  `cuerpos = [cuerpo]`, colocado con `Memorial.transform_sobre()` **antes** de entrar en el árbol (al recargar, el
  túmulo nace en su sitio). `hacia` = el lado por el que se llega (sureste).
- **Zona propia `t5_caido`:** círculo de 6 m con centro en (11, 173) en `MapaDescenso.zona_en()`. Sin enemigos.

### La vasija (③)

- `Destructible` tipo `VASIJA` en (33,6, 166,3), sobre el bancal C (+9), `oro = 3`. Vuelve con `ReinicioMundo` (ya lo
  hace `Destructible`).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Rótulo: espera inicial / entra / queda / sale | 0,35 / 0,8 / 2,4 / 1,0 s | sí | `RotuloZona` (exportados o constantes) |
| Filete: grosor / largo máx. / separación del texto | 2 px / 160 px / 32 px | sí | `RotuloZona` |
| Color de capa y cinta | `#4F5D33` | sí | constante del nodo de la entrada |
| Giro del cuerpo | 60° (a ojo en la captura) | sí | ídem |
| Oro de la vasija | 3 | sí | ídem o `MapaDescenso` |
| Zona del título | x 16–17, z 184–187 | sí | ídem o `MapaDescenso` |

### Casos límite

- **Volver hacia las ruinas** (hacia el este) sin haberlo visto: no sale.
- **«Avanzar → descenso»** (aparece en (11, 176), ya pasado el disparador): no sale el título. Es lo esperado.
- **Morir antes de formar el memorial:** se reaparece en el último memorial activo anterior (o el inicio), como siempre.
- **Morir con el memorial formado:** se reaparece en él, con 1 de esperanza, montón donde se cayó y mundo reiniciado.
- **Recargar la escena con el memorial formado:** túmulo en su sitio, sin cuerpo ni armas, cinta verde.
- **«Reiniciar»:** vuelve el cuerpo, vuelve a poder salir el título.
- **Armas guardadas, túnica o coraza, mando o teclado:** nada nuevo; lo resuelve `Memorial`.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Rótulo | Un solo componente con el aspecto nuevo para todas las zonas, cada una con su nombre | Dejar «Ruinas Drazgas» como estaba: dos rótulos distintos | Álvaro |
| Sonido | Reutilizar `zona_nueva` (ya es grave y largo) | Evento `rotulo_zona` nuevo: dos sonidos para lo mismo | Álvaro |
| Color del caído | Verde sin apagar en capa, penacho y cinta | Verde apagado: casi gris | Álvaro |
| Zona del claro | `t5_caido` | «Sin zona» (doc §3): `Memorial.vivos()` contaría los enemigos sin zona de todo el mundo y podrían bloquearlo | Claude |
| Sentido del título | Solo hacia el oeste | Cualquier cruce: saldría «El Descenso» al marcharse de él | Claude |
| Rótulo y pausa | Se oculta y se congela | Seguir corriendo tras el menú (hoy) | Claude |
| Haz de luna y luciérnagas | A `t5-atmosfera` | Adelantarlos: fuera del alcance pedido | Claude |
| Oro de la vasija | 3 (el doc no lo fija; en el resto, 2–4) | — | Claude |
| Nodo de la entrada | Componente aparte colgado del tramo (p. ej. `EntradaDescenso`) | Meterlo en `TramoDescenso`: mezcla terreno y encuentros | Claude |

## Impacto en lo existente

- `Mensajes` pierde el rótulo (`mostrar_rotulo_zona`, `rotulo_zona_visible`, `_zona`, `_t_zona`), que pasa a
  `RotuloZona`. `Interfaz.mostrar_rotulo_zona()` pasa a recibir **la clave**, no el texto.
- `SecuenciaRuinas` (≈ l. 204) pasa `&"zona_ruinas_drazgas"`. `tutorial_ruinas.gd` (≈ l. 320–335) consulta el nuevo
  componente; sigue comprobando que `zona_nueva` suena una vez.
- «Ruinas Drazgas» cambia de aspecto y tiempos (decidido).
- Documento del nivel (§0.5): §3, añadir `t5_caido`; §5.1 y §6, el sonido es `zona_nueva`; el JSON, si recoge las zonas.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/interfaz/rotulo_zona.gd` (nuevo) | `RotuloZona` |
| `juego/scripts/interfaz/interfaz.gd` | Crearlo (por debajo de `_negro`); `mostrar_rotulo_zona(clave)`, acceso para pruebas |
| `juego/scripts/interfaz/mensajes.gd` | Quitar el rótulo; consulta «narrativo en marcha» (el alfa de `narrativo_visible()` es 0 al empezar) |
| `juego/scripts/escenario/secuencia_ruinas.gd` | Llamada con clave |
| `juego/scripts/escenario/cuerpo_caido.gd` | Tinte de capa y penacho |
| `juego/scripts/escenario/` (nuevo, p. ej. `entrada_descenso.gd`) | Trigger, caído, memorial, vasija |
| `TramoDescenso` y `MapaDescenso` (de `t5-greybox`) | Colgar el nodo; zona `t5_caido` |
| `juego/scripts/nucleo/estado_juego.gd` | `titulo_descenso_visto` y su puesta a cero |
| `juego/datos/textos.csv` | `t5_titulo` |
| `juego/pruebas/unitarias/` (`prueba_interfaz`, `prueba_estado`, la de `MapaDescenso`) | Ver «Pruebas» |
| `juego/pruebas/guiones/t5_memorial.gd` (nuevo), `tutorial_ruinas.gd`, `cobertura.txt` | Ver «Pruebas» |
| `docs/niveles/tutorial_05_prompt.md` (y `.json`) | §3, §5.1, §6 |

## Conocimiento

- **Leer para implementar:** `mecanicas/memorial.md`, `mecanicas/vida_muerte_reaparicion.md`,
  `mecanicas/interfaz_y_controles.md`; `estructura/interfaz.md`, `estructura/escenario_objetos.md`,
  `estructura/escenario_tramos.md`, `estructura/nucleo.md`, `estructura/pruebas.md`.
- **Actualizar al terminar:** `memorial` (cuarto memorial, id `descenso`, cinta verde, zona `t5_caido`);
  `interfaz_y_controles` y `estructura/interfaz` (`RotuloZona`); `escenario_objetos` (tinte de `CuerpoCaido`);
  `escenario_tramos` (el nodo de la entrada); `nucleo` (`titulo_descenso_visto`); `pruebas` (guion `t5_memorial`).
- **Corregido durante el refinado:** `estructura/interfaz.md` (el rótulo de zona estaba descrito bajo `menu_inicio`);
  `mecanicas/interfaz_y_controles.md` (no mencionaba el rótulo de zona).

## Arte y sonido

Sin modelos ni animaciones: el caído es el `.glb` del caballero con override de material; vasija y túmulo ya existen.
Sonido: `zona_nueva` (provisional ya sintetizado). Referencia de sitio: `docs/niveles/tutorial_05_mapa_sur.png`.

## Plan de implementación

0. Comprobar que `t5-greybox` está en `main` y traerla; revisar nombres (aviso de arriba).
1. `RotuloZona`, migrar «Ruinas Drazgas», adaptar `tutorial_ruinas` y unitarias. Verde con lo de siempre.
2. `titulo_descenso_visto`, texto, nodo de la entrada con el trigger.
3. Tinte en `CuerpoCaido`, caído, zona `t5_caido` y memorial.
4. Vasija.
5. Guion `t5_memorial`, `cobertura.txt`, capturas.
6. Documento del nivel y conocimiento.
7. `pruebas.bat cambios`.

## Criterios de aceptación

- [x] **CA1** — Al cruzar hacia el oeste sale «El Descenso de los Caídos» una vez, con filetes y sonido, sin perder el
  control; no sale al volver a cruzar, tras morir ni yendo al este. · guion `t5_memorial`
- [x] **CA2** — El rótulo espera a un mensaje narrativo o panel, se oculta en pausa y no es blanco puro. · unitaria
  `prueba_interfaz` y guion
- [x] **CA3** — «Ruinas Drazgas» sale como antes, con el aspecto nuevo. · guion `tutorial_ruinas`
- [x] **CA4** — El caído tiene capa y penacho verdes; formo el memorial nada más llegar; la cinta es verde. · guion y
  captura
- [x] **CA5** — Muerto más abajo, reaparezco en él, sin que vuelva a salir el título. · guion `t5_memorial`
- [x] **CA6** — La vasija del bancal C se rompe, suelta 3 monedas y vuelve tras descansar. · guion
- [ ] **CA7** — Título y caído se ven bien desde la cámara del juego. · capturas en
  `arte/previews/tutorial_05/entrada/` (título, caído, túmulo); lo valida Álvaro

## Pruebas

- `prueba_interfaz`: existe `t5_titulo`; color distinto de blanco puro; la regla de espera (función pura).
- `prueba_estado`: `titulo_descenso_visto` vuelve a `false` en `reiniciar_partida()`.
- Unitaria de `MapaDescenso`: el claro es `t5_caido`.
- Guion `t5_memorial` (**nuevo**, pedido: forma un memorial y muere, así que necesita la escena recién cargada): salida
  de la bajada → título → segundo cruce → caído → formar → bajar a los bancales → vasija → dejarse matar (golpes por
  código, aún no hay enemigos) → reaparecer en `descenso`.
- **Romper a propósito:** no poner el indicador (CA1); quitar la espera (CA2); quitar el tinte (CA4); no fijar el
  memorial como activo (CA5); `oro = 0` (CA6).

## Riesgos

- `t5-greybox` puede decidir nombres, alturas o posiciones distintos: manda lo que haya en `main`.
- El verde sin apagar puede quedar demasiado vivo junto al cuerpo apagado: se ajusta a ojo en la captura.
- De noche y sin haz de luna (llega con `t5-atmosfera`), el caído puede verse poco.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-21 — creada y aprobada por Álvaro.
- 2026-12-22 — implementada. Evidencia: CA1, CA2, CA4, CA5 y CA6 en `t5_memorial` (22/22) y, CA2, además en
  `prueba_interfaz`; CA3 en `tutorial_ruinas` (47/47). CA7: capturas en `arte/previews/tutorial_05/entrada/`,
  pendiente de Álvaro. Desviaciones: `t5_recorrido` rodea el cuerpo; `tutorial_decorado` cuenta un cuerpo más.
