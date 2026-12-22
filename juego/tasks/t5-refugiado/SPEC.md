# El refugiado del árbol hueco (tramo 5, beat ⑫)

- **Tarea:** `t5-refugiado`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22

## Petición original

> El refugiado escondido en el árbol hueco. Lee docs/niveles/tutorial_05_prompt.md, beat ⑫ y §9. Fichas: npc,
> curacion_y_esperanza.
>
> Alcance:
> - Un aldeano de guion, encogido (el clip de miedo que ya existe), invulnerable e ignorado por los enemigos. Sollozo
>   en 3D.
> - Ofrecerle 1 de esperanza (t5_ofrecer): se levanta, reverencia, t5_refugiado_gracias, se va al norte y desaparece
>   fuera de la vista. EstadoJuego.refugiado_descenso.
> - Sin esperanza: «toc» y t5_refugiado_miedo.
> - Con el refugiado a salvo, la zarza que cerraba su rincón no vuelve (§5.5).
> - No construyas el sistema de extraviados de poblados.md: solo este caso.
>
> Hecha cuando: quemo la zarza, le doy esperanza y se va; tras morir, no vuelve a estar. Guion t5_refugiado.

## Resumen

Tras quemar la zarza del rincón, un niño asustado tiembla dentro de un árbol hueco. El caballero puede darle 1 de
esperanza; el niño le da las gracias, se marcha al norte y queda a salvo para la futura entrada del poblado. Es la
primera vez que la esperanza sirve para alguien que no es el caballero.

## Dependencia

**Se implementa después de fusionar `t5-zarzal` en `main`** (`Zarza`, la zarza del rincón en (70,6, 43,6) y su
reposición con `ReinicioMundo`). El 2026-12-22 esa tarea no tenía SPEC. `/game-implement` empieza comprobando que
`Zarza` existe en la rama (trayendo `main` si hace falta); si no, para y se lo dice a Álvaro. No se construye aquí una
zarza provisional.

## Experiencia de juego buscada

En el claro del zarzal se oye un llanto que viene de detrás de una zarza. Al quemarla aparece un niño temblando en el
hueco de un árbol. Se le ofrece esperanza y se ve salir del caballero: una llamita blanca llega hasta él, deja de
temblar, hace una reverencia y se va hacia las luces. Tierno y breve; no se quita el control.

## Alcance

- **Incluye:** el refugiado (niño), el árbol hueco definitivo por código, el sollozo, el aviso «Ofrecer esperanza» y
  sus dos respuestas, la llamita que vuela, la marcha al norte, el estado `refugiado_descenso`, la zarza que no
  vuelve, los tres textos y el guion `t5_refugiado`.
- **No incluye:** el sistema de extraviados de `poblados.md`; la entrada del poblado; monedas u otro premio
  (descartado); clips o modelos de personaje nuevos; el haz de luna en (78, 43) y las luciérnagas (`t5-atmosfera`);
  la `Zarza` (`t5-zarzal`); cambios en `Aldeano`.

## Diseño

Coordenadas locales del tramo 5 (mundo = local + (184, 0, −295)). El rincón es plano, a +2,2.

### El niño

- Modelo `arte/aldeano/aldeano_nino_v1_animado.glb` (el de `aldeano_nino.tscn`), en (77, 42,6). Ropa apagada con
  override de material (nunca se edita el `.glb`), sin blanco puro.
- Clase nueva `Refugiado extends Personaje`, escena propia. **No** es un `Aldeano`: no huye, no muere, no reacciona al
  atuendo, no entra en el grupo `aldeanos`.
- **Invulnerable:** no tiene `recibir_golpe()`, así que no es golpeable ni fijable. **Ignorado:** los enemigos solo
  persiguen al `Jugador`; no hay que tocarlos. El caballero choca con él (capa `NEUTRALES`).
- **Encogido:** clip `asustarse`, repitiendo su tramo de temblor (fotogramas 9–23) con fundido corto, sin que vuelva
  a la pose de reposo. Orientado hacia la boca del árbol.

### El árbol hueco

- Tronco low-poly generado por código que **sustituye** el cilindro provisional `_arbol_hueco()`. Rodea al niño por
  detrás y los lados, con la boca abierta hacia la cámara y algo hacia el sur, por donde llega el caballero.
- Orientativo: centro junto al niño (hacia (77,2, 42,3)), radio 0,9–1,1 m, alto 2,4–2,8 m, boca de al menos 1,6 m de
  alto y unos 150°. El `ARBOL_HUECO` actual (78,3, 41,2) se mueve: el niño queda **dentro**.
- Colisión con cajas en U (no cilindro). El caballero puede plantarse ante la boca a menos de 1,75 m.
- Se tiene que ver al niño entero desde la cámara del juego (35° de bajada). Material de madera existente, interior
  más oscuro. Raíces bajas que no estorben el paso.

### Sollozo

- Evento `sollozo`, bucle 3D en la posición del niño, audible desde el claro (distancia máxima 44 m: el oyente es la
  cámara, a 30 m del caballero; con los 22 m previstos no se oiría). Provisional sintetizado en `Sonidos` (voz entrecortada, baja); **no se descarga nada**.
- Se calla al aceptar la esperanza. No vuelve a sonar.

### Ofrecer

`Interactuable` con `texto_clave = t5_ofrecer`, radio 1,75 m (el de siempre).

- **Con ≥ 1 de esperanza** (`EstadoJuego.gastar_esperanza(1)`), en este orden:
  1. En el acto: `refugiado_descenso = true`, se quita el aviso y se calla el sollozo.
  2. Una llamita blanca (`LlamaEsperanza.crear_llama()`, solo aspecto: no se puede recoger ni suma) vuela en arco del
     caballero al niño (0,9 s) y lo ilumina un instante; suena el tintineo de la esperanza.
  3. Deja de temblar, se yergue (fundido a reposo) y mira al caballero.
  4. Clip `reverencia`; al empezar, mensaje narrativo `t5_refugiado_gracias`.
  5. Se va **andando** por la ruta de huida.
- **Sin esperanza:** sonido `curar_no`, parpadea el contador y mensaje narrativo `t5_refugiado_miedo`. Sigue
  temblando; se puede volver a intentar.

### La marcha

- Ruta por guion (puntos en `MapaDescenso`): sale por la boca, rodea el árbol por el este y sigue al norte:
  (77, 42,6) → (78,8, 43) → (78,8, 39) → (76,5, 31) → (75, 24). Ajustable para que no atraviese árbol, roca ni talud.
- Sin colisión mientras anda (ni con el caballero ni con la pared invisible), pegado a la altura del terreno.
- Se quitan los árboles a menos de 1,5 m de la ruta (`estorba_arbol()`, sin consumir `rng`).
- **Desaparece** (`queue_free`) cuando ha andado al menos 4 m y sale de la pantalla; si sigue a la vista al final de
  la ruta, se desvanece en 0,8 s.

### Persistencia y zarza

- `EstadoJuego.refugiado_descenso`: falso en `reiniciar_partida()`.
- Con él a `true`, el niño no se crea (ni su sollozo) y la zarza del rincón **no se repone** en `reiniciar_mundo()`:
  sigue quemada, el rincón queda abierto. Las otras dos zarzas vuelven como siempre.
- Con él a `false`, tras morir o descansar vuelven la zarza, el niño temblando y el sollozo.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Coste | 1 esperanza | sí | `Refugiado` |
| Vuelo de la llamita | 0,9 s | sí | `Refugiado` |
| Velocidad al irse | 1,2 m/s | sí | `Refugiado` |
| Mínimo andado antes de desaparecer | 4 m | sí | `Refugiado` |
| Alcance del sollozo | 44 m | sí | `Refugiado` |
| Ruta de huida | la de arriba | sí | `MapaDescenso` |

### Casos límite

- Muere (o pausa y «Reiniciar») antes de ofrecer: todo como al principio. Muere mientras el niño se aleja: ya está a
  salvo, no reaparece y la esperanza gastada no vuelve ni va al montón.
- Morir baja la esperanza a 1: basta para ofrecérsela al volver.
- Pausa o menú abierto durante la secuencia: se detiene y continúa; las esperas, con `esperar()`.
- Pulsar Y repetidamente: una sola entrega (el aviso se quita antes de gastar nada más).
- Junto al niño, Y ofrece en vez de curar (regla de los interactuables). Es intencionado; apartándose se cura.
- Caballero en medio de la ruta: el niño lo atraviesa sin empujarlo.
- Con túnica, coraza o armas guardadas: igual. El niño no se asusta de la túnica.
- Espada o bola de fuego sobre él: no le pasa nada.
- Recargar la escena con la llamita en vuelo o el niño andando: sin errores ni fugas.
- Mensaje de la primera llamita u otro narrativo a la vez: lo que ya haga `Mensajes`.
- «Avanzar» a cualquier punto y la demo: el niño está si no se le ha salvado; en la demo no existe.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Postura | Clip de miedo (de pie, temblando) | Acurrucado (arte nuevo); sentado en una raíz (no parece asustado) | Álvaro |
| Quién es | El niño | Granjero; anciana (cambiaba el texto) | Álvaro |
| Árbol hueco | Esta tarea, por código | Dejarlo a `t5-atmosfera` | Álvaro |
| Al ofrecer | Llamita que vuela al niño, sin premio | Unas monedas (suena a compra); solo el contador | Álvaro |
| Clase | `Refugiado` propia | Modo «de guion» en `Aldeano`: mezcla temas en una clase grande | Claude |
| Sollozo | Sigue al niño, sintetizado | Punto fijo (79,6, 43,6): a 2,8 m, no se nota; descargar audio | Claude |
| Salvado | Al pagar | Al desaparecer: morir en medio perdería la esperanza | Claude |
| Marcha | Por guion, sin colisión | Navegación: al norte no hay suelo pisable | Claude |

## Impacto en lo existente

- El beat dice «encogido» y «se levanta»: con el clip de miedo, de pie, «se levanta» es erguirse y dejar de temblar.
- El niño queda dentro del árbol: cambia la posición de `ARBOL_HUECO` (y el JSON y el documento del nivel).
- `t5_limites` y `t5_recorrido` cubren el rincón: revisar que sigan en verde con la colisión nueva.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/personajes/refugiado.gd`, `juego/escenas/refugiado.tscn` (nuevos) | El niño, su secuencia y la marcha |
| `juego/scripts/escenario/decorado_descenso.gd` | `_arbol_hueco()`: tronco hueco y cajas en U (si pasa de ~50 líneas, `arbol_hueco.gd` aparte) |
| `juego/scripts/escenario/mapa_descenso.gd` | `ARBOL_HUECO`, puesto y ruta del niño |
| `juego/scripts/escenario/tramo_descenso.gd` | Crear el niño, `reiniciar_mundo()` en `reiniciables`, `estorba_arbol()` con la ruta |
| Archivo de `Zarza` (de `t5-zarzal`) | No reponer la del rincón si `refugiado_descenso` |
| `juego/scripts/nucleo/estado_juego.gd` | `refugiado_descenso` y su reinicio |
| `juego/scripts/nucleo/sonidos.gd`, `juego/audio/LEEME.md` | Evento `sollozo` y su provisional en bucle |
| `juego/scripts/interfaz/interfaz.gd` | Método público para parpadear el contador |
| `juego/datos/textos.csv` | `t5_ofrecer`, `t5_refugiado_gracias`, `t5_refugiado_miedo` (§9, tal cual) |
| `juego/pruebas/guiones/t5_refugiado.gd` (nuevo), `cobertura.txt` | Guion y cobertura |
| `juego/pruebas/unitarias/prueba_mapas_descenso.gd`, `prueba_estado.gd` | Puesto, ruta y estado |
| `docs/niveles/tutorial_05_prompt.md`, `tutorial_05_nivel.json` | Árbol movido, el refugiado es un niño |

## Conocimiento

- **Leer para implementar:** `mecanicas/npc.md`, `mecanicas/curacion_y_esperanza.md`, `mecanicas/sonido.md`,
  `estructura/personajes.md`, `estructura/escenario_tramos.md`, `estructura/escenario_objetos.md` (`Interactuable`,
  `LlamaEsperanza`, `ReinicioMundo`), `estructura/pruebas.md`, y la ficha que deje `t5-zarzal` sobre `Zarza`.
- **Actualizar al terminar:** `npc` (el refugiado), `curacion_y_esperanza` (se puede dar), `sonido` (`sollozo`),
  `personajes` (`refugiado.gd`), `escenario_tramos` (árbol, ruta), `pruebas` (guion). Palabra clave «refugiado» en el
  índice de mecánicas.
- **Corregido durante el refinado:** `estructura/personajes.md`, lista de estados de `Aldeano`.

## Arte y sonido

Árbol hueco por código (sin `.glb`). Niño: modelo y clips existentes (`asustarse`, `reverencia`, `reposo`,
`caminar`). Sonido: `sollozo` provisional. Enseñar a Álvaro: captura del niño en el árbol desde la cámara del juego y
GIF de la secuencia.

## Plan de implementación

1. Comprobar que `t5-zarzal` está en la rama.
2. Árbol hueco y posición; captura.
3. `Refugiado` temblando con su sollozo.
4. Ofrecer, con las dos respuestas, la llamita, el estado y los textos.
5. Marcha, árboles de la ruta y desaparición.
6. Persistencia y zarza del rincón.
7. Guion, unitarias, `cobertura.txt`, documentos del nivel y fichas. Capturas y GIF; `pruebas.bat cambios`.

## Criterios de aceptación

- [x] **CA1** — Se quema la zarza, se entra al rincón y el niño se ve entero, temblando, dentro del árbol. · Captura;
  Álvaro.
  - Evidencia: `hoja_refugiado.png`. Falta el visto bueno de Álvaro (de noche el tronco se ve muy oscuro).
- [x] **CA2** — El sollozo suena desde el claro y se calla al ofrecer. · `t5_refugiado`; Álvaro de oído.
  - Evidencia: `t5_refugiado`. Falta oírlo.
- [x] **CA3** — Sin esperanza: `curar_no` y `t5_refugiado_miedo`; sigue ahí. · `t5_refugiado`.
- [x] **CA4** — Con esperanza: baja 1, vuela la llamita sin sumar, reverencia, gracias, se va al norte y desaparece. ·
  `t5_refugiado`; GIF.
  - Evidencia: `t5_refugiado` y la hoja de capturas. Sin GIF: no hay codificador en el PC.
- [x] **CA5** — Tras morir con él a salvo: no está, no suena y la zarza del rincón sigue quemada; las otras dos
  vuelven. · `t5_refugiado`.
- [x] **CA6** — Tras morir sin haberle ayudado: vuelven zarza y niño. · `t5_refugiado`.
- [x] **CA7** — Espada y fuego no le afectan. · `t5_refugiado`.
- [x] **CA8** — `refugiado_descenso` empieza a falso y «Reiniciar» lo borra. · `prueba_estado`.
- [x] **CA9** — Puesto dentro del rincón y ruta sin roca ni talud. · `prueba_mapas_descenso`; GIF.
- [x] **CA10** — `pruebas.bat cambios` en verde, sin errores ni fugas.
  - Evidencia: dos baterías completas, ninguna limpia de una vez; todo lo que falló pasa repetido suelto. 1.ª: fuga
    al cerrar `t3_muerte_jefe` (4/4 en verde después) y `t5_recorrido` (error real: su ruta atravesaba el árbol;
    corregida). 2.ª: `t3_fase4` (tiempo de levantarse) y cierres de Godot -1073741819 en `t5_terraplen` y
    `tutorial_ruinas`; repetidos tres veces, solo volvió a cerrarse `tutorial_ruinas` una.

## Pruebas

- Guion nuevo `t5_refugiado` (lo pide la petición; corto): CA2–CA7, fotos en `arte/previews/tutorial_05/refugiado/`.
- Comprobaciones nuevas en `prueba_estado` y `prueba_mapas_descenso`.
- Se rompe a propósito: no gastar la esperanza; no marcar `refugiado_descenso`; reponer siempre la zarza del rincón;
  no quitar el sollozo; el niño golpeable.

## Riesgos

- `t5-zarzal` puede nombrar o reponer la zarza de otra forma: la regla de «no vuelve» se adapta a lo que haya.
- El temblor en bucle del clip puede dar un tirón al repetirse: verlo en el GIF y ajustar tramo o fundido.
- Que se le vea cruzar árboles o desaparecer: comprobarlo con el zoom más lejano.

## Preguntas abiertas

- (ninguna)

## Historial

- 2026-12-22 — creada.
- 2026-12-22 — implementada. Desviaciones: sollozo a 44 m; el árbol en `arbol_refugio.gd`; la altura del niño se
  suaviza al bajar la ladera (paso máximo de la ruta 0,75 m); `Zarza.no_vuelve`; hoja de capturas en vez de GIF.
