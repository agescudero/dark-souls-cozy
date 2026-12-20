# Atmósfera, piedras y sonido de la cámara de la llama (tramo 3 del tutorial)

- **Tarea:** `t3-atmosfera`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-20 · **Última revisión:** 2026-12-20

## Petición original

> La atmósfera, las piedras y el sonido de la cámara de la llama. Lee docs/niveles/tutorial_03_prompt.md §1, §6 y §8 (F6), y docs/niveles/tutorial_03_audio.md; mira docs/niveles/tutorial_03_mapa.png y docs/niveles/tutorial_03_vistas.png. Ficha: acabado_visual. Parte de AtmosferaRuinas y VegetacionRuinas.
>
> Alcance: sustituir las cajas por los muros monumentales, los grabados, la pila y el círculo del suelo (kit-drazgo-camara ya está). Luz de §6: haces de luna, braseros (naranja, violeta en las fases 3 y 4, naranja bajo al final), antorcha del recodo, resplandor de la pila desde la escalinata; sombras solo en la luna y, como mucho, en un brasero. El paso del tiempo: raíces, hiedra, musgo, losas levantadas junto a los muros y el derrumbe del arco; el suelo de la pelea, limpio. Partículas: motas blancas en la pila, brasas de los sellos, luciérnagas tras el arco. Sonido: emisores con nombre y sin grabación para lo que falte; actualizar tutorial_03_audio.md; no descargar nada sin preguntar.
>
> Hecha cuando: al cruzar el umbral la cámara impone, los grabados se leen de noche y se sabe que esto fue la sala principal; el fuego y los avisos del jefe se siguen viendo bien con toda la luz puesta; la pelea entera, con los diez en pie, va a ≥ 60 fps a 1080p (amplía tutorial_rendimiento). Fotos por beat y de cada fase en arte/previews/tutorial_03/.

## Resumen

Se viste la cámara del jefe: los muros de cajas pasan a muros de 5 m del kit con los cinco grabados, la pila ritual y el círculo
inciso del suelo; se añade la luz de noche (haces de luna, braseros, antorcha, resplandor de la pila), el paso del tiempo
(raíces, hiedra, musgo, losas levantadas, derrumbe del arco), las partículas y los emisores de sonido (casi todos mudos). Se
crean `AtmosferaCamara` y `VegetacionCamara`, gemelas de las del tramo 2, con sus datos en `MapaCamaraAtmosfera`. Las colisiones y
las interfaces del combate no cambian.

## Experiencia de juego buscada

- **Del pasillo a la cámara.** Silencio y poca luz en el pasillo; la antorcha del recodo tira del jugador. Al pie de la
  escalinata, un resplandor blanco que late en lo alto. Al cruzar el umbral se ve la sala entera: piedra de cinco metros,
  grabados bajo la luna, la pila en el centro y los cuatro braseros en las esquinas. Se nota que fue la sala principal de un
  templo y que lleva siglos rota.
- **Luz.** Una sola luz fría (la luna sobre la pila) y cuatro cálidas. El blanco puro sigue siendo solo de la esperanza (pila
  encendida, farolillo, llamitas); el fuego del mago es naranja con halo violeta. En las fases 3 y 4 los braseros arden
  violetas; al caer el sombrero bajan a un naranja débil. Los avisos del jefe (aro naranja del suelo, llameo del brasero de
  destino, hilo violeta, ojos) se leen con toda la luz puesta.
- **Suelo.** El de la pelea está limpio (círculo inciso incluido: se pisa, no estorba). Lo viejo vive en los bordes.

## Alcance

- **Incluye:**
  - `DecoradoCamara`: muros norte y oeste con `muro_monumental_4/2`, contrafuertes y los cinco grabados; `pila_ritual`;
    `circulo_ritual`; `media_columna`. Se **conservan** las cajas de colisión actuales (`MapaCamara.MUROS`, piezas de 2 m) sin
    su malla en los muros de 5 m; las mallas de caja solo siguen en los muros bajos y del pasillo.
  - `AtmosferaCamara` (haces, luces, partículas, niebla local, sonido) y `MapaCamaraAtmosfera` (datos).
  - `VegetacionCamara`: raíces sobre los muros, hiedra en los bordes de G1 y G4, musgo en las juntas, losas levantadas junto a
    los muros, derrumbe junto al arco (por fuera).
  - `BraserosCamara.bajar()` (naranja bajo al final); luz y llama de los braseros pasan a la atmósfera sin cambiar
    `pintar()`, `llamear()` ni `reiniciar()`.
  - Emisores con nombre (los que no tengan grabación, mudos) y actualización de `tutorial_03_audio.md`.
  - Ampliar `tutorial_rendimiento` con los sitios del tramo 3 y la pelea con los diez en pie; guion `t3_atmosfera`.
  - Fotos por beat y por fase en `arte/previews/tutorial_03/`.
- **No incluye:**
  - **Pretiles de 1 m del sur y el este con pieza propia.** Álvaro eligió una **pieza nueva en el kit** (tarea aparte, p. ej.
    `kit-drazgo-pretil`, con Blender). Aquí siguen siendo las cajas actuales con la piedra del kit, y el código queda
    preparado (`DecoradoCamara._pretil()` aislado) para cambiarlas por la pieza.
  - Música, descargar grabaciones, nuevos clips del mago, cambios en el combate o en la cámara de duelo.
  - Reencender la pila al final (decidido: **sigue apagada**).

## Diseño

### Piedra (sustituye las cajas)

Posiciones tomadas de `muestra_drazgo.gd` (`CAMARA_PIEZAS`, relativas a la pila en (20, 16,5); aquí, locales del tramo):

| Pieza | Sitio (local) | Giro Y |
|---|---|---|
| `muro_monumental_4` + G3 (`grabado_g3_diosa_luna`) | (13,146, 11,146) | 45° |
| `muro_monumental_4` + G1 | (11,5, 21) | 90° |
| `muro_monumental_4` + G2 | (11,5, 15) | 90° |
| `muro_monumental_2` + `media_columna` | (11,5, 18) · (12,225, 18) | 90° |
| `contrafuerte_monumental` ×2 | (12, 12,6) y (14,5, 10,1) | 45° |
| `muro_monumental_2` + G4 | (16, 9,5) | 0° |
| `muro_monumental_2` + G5 | (24, 9,5) | 0° |
| Muro noreste (diagonal de (25,2, 9,5) a (28,5, 12,85)) | `muro_monumental_4` sin grabado + contrafuertes | 315° |
| `pila_ritual`, `circulo_ritual` | (20, 16,5), suelo de la cámara | 0° |

Los grabados se cuelgan del nodo `Hueco` de su muro. Las cifras finales las ajusta quien implemente contra
`MapaCamara.MUROS` y el JSON de grabados (`tutorial_03_grabados.json`). La media columna sustituye al prisma `MediaColumna`
actual (se conserva su colisión). La pila sustituye a `PilaMalla` (conserva `_cuerpo_prisma("Pila")`); la llama blanca
`LlamaPila` se coloca en el nodo `Fuego` de la pila. Los muros del pasillo (2,5 m) y los pretiles siguen en cajas.

### Luz (§6)

| Elemento | Valor inicial | Notas |
|---|---|---|
| Haz de luna sobre la pila | (20, 16,5), 3,4 m, **con sombra** | el techo se hundió: entra la luna entera. Mismo tipo de haz que `Atmosfera._haces` |
| Haz de la salida | (20, 5), 2,2 m, apagado hasta ⑩ | se enciende con `sello_salida.apagado` |
| Braseros P1–P4 | naranja, 1,8 a 7 m (actual); **P3 con sombra** | `LuzBrasero1…4` (mismos nombres); violeta en fases 3–4 con `pintar()`; `bajar()` → 35 % en 2 s al caer el sombrero |
| Antorcha del recodo | (18,3, 40,9), 1,2 a 5 m, sin sombra | `LuzAntorcha` |
| Resplandor de la pila desde la escalinata | `LuzPila` blanco azulado, latido lento (≈ 4 s) | visible desde el pie de la escalinata; **se apaga con la llama en ④** y no vuelve |
| Sombras | luna + 1 brasero (el menos visible) | resto sin sombra |
| Niebla | volumétrica baja y local, sobre copia del `Environment`; sube con la altura como en el tramo 2 | **lo primero que se recorta** si no se llega a 60 fps |

### El paso del tiempo (§6), siempre fuera del suelo de la pelea

- **Raíces** sobre los muros norte y oeste y en el exterior del octógono, hacia fuera. Ninguna dentro del octógono.
- **Hiedra** en las jambas y los bordes de G1 y G4. **Nunca sobre el campo grabado**: los grabados tienen que leerse de noche.
- **Musgo** en juntas de muros y pretiles; el material de la piedra ya admite `musgo` (`piedra_ruina.gdshader`).
- **Losas levantadas** junto a los muros (≥ 1 m del borde de la zona de pelea: radio de la sala de 6,4 m alrededor de la pila
  más el pasillo central entre las columnas quedan limpios).
- **Derrumbe pequeño junto al arco**, por fuera (al norte de z = 9,5): sillares caídos sin colisión, como `MuroRetenRuinas`.
- Sin colisión en nada de esto. Mallas por código en `MultiMesh`, como `VegetacionRuinas`.

### Partículas

| Qué | Dónde | Valor |
|---|---|---|
| Motas blancas | sobre la pila | 20, vida 4 s; se paran cuando se apaga la llama en ④ y vuelven al reaparecer |
| Brasas de los sellos | las pone `SelloBrasas` | ya existen: solo se comprueba que se leen |
| Luciérnagas | tras el arco, (20, 4) | 12, grupo propio `luciernagas_camara` |

### Sonido (`docs/niveles/tutorial_03_audio.md`)

- **Suenan ya (eventos existentes):** `brasas` en cada brasero y en la antorcha (en bucle, 2 dB / 16 m y −4 dB / 10 m, como
  en el tramo 2) y `viento` tras el arco, (20, 4). Se pasan de «Ya existen y se reutilizan» a «Suena ya».
- **Mudos, con nombre (`AudioStreamPlayer3D` sin stream):** `CantoRitual` en la pila (20, 16,5), a 1,5 m de alto; los demás
  eventos del documento son de actores (mago, esqueletos, sombrero, farolillo) y los reproducirán sus tareas cuando haya
  grabación: aquí no se crean emisores para ellos. El documento se actualiza con la lista de qué suena y qué falta.
- **Silencios que importan** (ya documentados): no suena nada entre la puerta del foso y la escalinata salvo pasos; el
  cántico entra al pie de la escalinata. `callar_ambiente()` calla brasas y viento a la vez; se llama al caer el sombrero y
  las brasas vuelven 1,5 s después, más bajas.
- **No se descarga nada.**

### Casos límite

- **Morir y reaparecer.** `_reiniciar_todo` del combate devuelve braseros a naranja (ya llama a `BraserosCamara.reiniciar()`)
  y la pila a «encendida» con el cántico. La entrada corta de 1,0 s no cambia la luz.
- **Cinemática de ④.** La llama de la pila se apaga en el segundo 1,4 de la cinemática y el cántico se corta en seco.
  El haz de luna no se toca.
- **Derrota.** Tras `_al_derrotar`: braseros `bajar()`, `callar_ambiente()`; el haz de la salida se enciende al apagarse
  el sello de salida.
- **Pausa y menú.** Las luces siguen su ritmo normal (`LuzParpadeo` ya respeta la pausa); los tweens de braseros mueren con su nodo.
- **Sin ventana (batería).** Solo se comprueba que el guion llega al final; los fps se miden con ventana (ver pruebas).
- **Mando y teclado.** No aplica.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Piedra de los pretiles de 1 m | Pieza nueva en el kit, en otra tarea; aquí solo se deja preparado | Remate de ruina por código: más rápido, pero Álvaro prefiere la pieza propia | Álvaro |
| Pila al final | Sigue apagada | Reencenderla débil: compite con las llamitas, lo único blanco | Álvaro |
| Si no se llega a 60 fps | Se recorta primero niebla y partículas, luego el brasero con sombra | Recortar la luna: es lo que da volumen a grabados y muros | Álvaro |
| Colisiones | Se conservan las cajas actuales; solo cambia la malla | Usar el `Choque` del kit: obligaría a revalidar `t3_limites`, `t3_recorrido` y el combate | Claude |
| Reparto del código | `AtmosferaCamara` + `VegetacionCamara` + `MapaCamaraAtmosfera`, como en el tramo 2 | Todo en `DecoradoCamara`: pasaría de 600 líneas y mezclaría colisión y atmósfera | Claude |
| Hiedra | En bordes y jambas, nunca sobre el grabado | Sobre G1 y G4 como dice §6: tapa lo que debe leerse | Claude |
| Emisores mudos | Solo `CantoRitual`; los de actores, en su tarea | Crear todos: emisores sin dueño | Claude |
| Braseros violeta al final | `bajar()` a 35 % en naranja | Apagarlos: la sala queda ilegible justo al inspeccionar el sombrero | Claude |

## Impacto en lo existente

- **`BraserosCamara`** busca `LuzBrasero1…4` y su hijo `Llama` con `find_child`: se conservan nombres y estructura.
  `t3_fase2` (llameo), `t3_fase3` (violeta) y `t3_muerte_jefe` (vuelta a naranja) siguen valiendo.
- **`DecoradoCamara.solidos`** alimenta el esparcido y los guiones `t3_limites` y `t3_recorrido`: no cambia (misma colisión).
- **`tapa_lo_pisable()`** y los árboles de `TramoCamara`: ningún árbol sobre el pretil (§2); la vegetación nueva no cuenta como árbol.
- **Presupuesto de triángulos:** los muros y grabados del kit ya pasaron `prueba_presupuesto_triangulos`; se mide además el coste
  total de la sala con ventana (CA6).
- **Mundo continuo:** sin cargas ni fundidos. La atmósfera crea todo en `_ready` del tramo; si el arranque sube más de 1 s,
  se para y se pregunta (norma del proyecto).
- **Regla de memoria:** todo con `Recursos.obtener()` o `queue_free`; sin `static var` mutable; esperas con `await esperar(s)`.
- **`prueba_conocimiento`** exige que cada archivo nuevo esté en su ficha.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/decorado_camara.gd` | `_muro`/`_pieza_muro` (sin malla en los de 5 m), nuevo `_monumental()` (muros, contrafuertes, grabados, pila, círculo, media columna) y `_pretil()` aislado; `_fuegos()` deja las luces a la atmósfera sin cambiar sus nombres |
| `juego/scripts/escenario/atmosfera_camara.gd` (nuevo) | `AtmosferaCamara` (hereda `Atmosfera`): «Luz», «Partículas y niebla», «Sonido» |
| `juego/scripts/escenario/vegetacion_camara.gd` (nuevo) | `VegetacionCamara` |
| `juego/scripts/escenario/mapa_camara_atmosfera.gd` (nuevo) | Datos puros: haces, fuegos, partículas, raíces, hiedra, losas, derrumbe, emisores |
| `juego/scripts/escenario/braseros_camara.gd` | `bajar(segundos)` y su reinicio |
| `juego/scripts/escenario/tramo_camara.gd` | Crea `AtmosferaCamara` y `VegetacionCamara` en `_ready` |
| `juego/scripts/escenario/combate_mago_negro.gd` | Llamar a `braseros.bajar()` y `atmosfera.callar_ambiente()` en `_al_derrotar`; apagar/encender la pila en la cinemática y en `_reiniciar_todo` (por una función de la atmósfera, no tocando nodos) |
| `juego/pruebas/guiones/t3_atmosfera.gd` (nuevo), `tutorial_rendimiento.gd` | Ver «Pruebas» |
| `juego/pruebas/cobertura.txt` | Líneas de los archivos nuevos |
| `docs/niveles/tutorial_03_audio.md` | Qué suena ya, qué falta, emisor `CantoRitual` |
| `arte/previews/tutorial_03/` | Fotos |

## Conocimiento

- **Leer para implementar:** `mecanicas/acabado_visual.md`, `mecanicas/jefe_mago_negro.md` (en lo que toca a luces y sellos),
  `mecanicas/sonido.md`; `estructura/escenario_tramos.md` («La noche del santuario», `tramo_camara`, `braseros_camara`,
  `decorado_camara`, `mapa_camara`), `estructura/escenario_objetos.md` (`KitDrazgo`, `SelloBrasas`), `estructura/escenario_niveles.md`
  (`Atmosfera`, `LuzParpadeo`), `estructura/pruebas.md`, `estructura/herramientas.md` (audio). Código de referencia:
  `atmosfera_ruinas.gd`, `vegetacion_ruinas.gd`, `mapa_ruinas_atmosfera.gd`, `muestra_drazgo.gd` (`CAMARA_PIEZAS`).
- **Actualizar o crear al terminar:** `acabado_visual` (la cámara de la llama de noche: tabla de números y «Historia»);
  `escenario_tramos` (fichas de `AtmosferaCamara`, `VegetacionCamara`, `MapaCamaraAtmosfera`; `DecoradoCamara` ya no es greybox;
  `BraserosCamara.bajar`); `pruebas` (`t3_atmosfera`); `sonido` (emisores de la cámara); `mundo_continuo` si cambia su descripción;
  índices y palabras clave si hace falta. `docs/niveles/tutorial_03_prompt.md` §6 si algo cambia (hiedra).
- **Corregido durante el refinado:** nada hasta ahora (las fichas coinciden con el código leído).

## Arte y sonido

- **Piedra:** piezas del kit ya hechas; ninguna nueva en esta tarea (el pretil, en otra).
- **Sonido:** `brasas` y `viento` ya existen; `canto_ritual` y el resto, sin grabación (lista en `tutorial_03_audio.md`).
- **Referencias:** `docs/niveles/tutorial_03_vistas.png` (colores: piedra verdosa, naranja cálido, violeta en las fases 3–4,
  luna fría sobre la pila) y `tutorial_03_mapa.png`. Se enlazan desde `docs/`, no se copian a `recursos/`.

## Plan de implementación

1. **Datos.** `MapaCamaraAtmosfera` con todas las posiciones y valores; prueba unitaria de que cada punto cae dentro de la
   zona esperada (raíces e hiedra fuera del octógono de pelea; losas a ≥ 1 m de ella).
2. **Piedra.** `DecoradoCamara._monumental()`: muros, contrafuertes, grabados, media columna, pila y círculo. Misma colisión.
   Pasan `t3_recorrido` y `t3_limites`. Foto de la sala de día (luz plana) para ver huecos.
3. **Luz.** `AtmosferaCamara`: haces, braseros (con los mismos nombres), antorcha, resplandor de la pila. Pasa `t3_fase2/3`.
4. **Paso del tiempo.** `VegetacionCamara`.
5. **Partículas y sonido.** Motas, luciérnagas, emisores, `CantoRitual`; `callar_ambiente` y `bajar()` en la derrota; pila apagada
   en ④ y encendida al reaparecer.
6. **Medir.** Ampliar `tutorial_rendimiento` (ver abajo) con ventana; recortar según lo decidido si no llega a 60 fps.
7. **Fotos.** Una por beat (①–⑩) y una de cada fase con los diez en pie, en `arte/previews/tutorial_03/`; se enseñan a Álvaro.
8. **Actualizar el conocimiento** y `docs/niveles/tutorial_03_audio.md`.
9. `pruebas.bat cambios` en verde.

## Criterios de aceptación

- [x] **CA1** — En la cámara no queda ninguna malla de caja en los muros de 5 m: hay muros del kit y los cinco grabados, y la
  colisión no ha cambiado. · *Guion `t3_atmosfera` (cuenta piezas y grabados por nombre; compara `solidos`) y `t3_limites`/`t3_recorrido`.*
- [ ] **CA2** — Los grabados se leen de noche y la hiedra no los cubre. · *Fotos de G1–G5 con la luz de juego; Álvaro las valida.*
- [x] **CA3** — La luz cumple §6: luna con sombra sobre la pila, como mucho un brasero con sombra, antorcha, resplandor de la pila
  desde la escalinata, braseros violetas en 3–4 y naranja bajo al final. · *Guion: cuenta luces con sombra (≤ 2), color de braseros por fase, energía tras la derrota.*
- [x] **CA4** — La pila se apaga en ④ y no se reenciende al ganar; reaparece encendida. · *Guion `t3_atmosfera` + fotos.*
- [x] **CA5** — El suelo de la pelea está limpio: ningún elemento de `VegetacionCamara` dentro de radio 6,4 m de la pila ni del pasillo central. ·
  *Prueba unitaria sobre `MapaCamaraAtmosfera`.*
- [x] **CA6** — La pelea entera, con los diez en pie, va a ≥ 60 fps a 1080p (media y fotograma más lento) en cada fase. ·
  *`tutorial_rendimiento` con ventana: nuevos sitios del tramo 3 y fases 1–4.*
- [ ] **CA7** — El fuego y los avisos (aro naranja, llameo, hilo, ojos) se ven con toda la luz puesta. · *Fotos de las fases 2–4; Álvaro las valida.*
- [x] **CA8** — Los emisores con nombre existen, los de `brasas` y `viento` suenan y `CantoRitual` está mudo; `callar_ambiente()` los calla. ·
  *Guion `t3_atmosfera`.*
- [x] **CA9** — Sin cargas ni fundidos y el arranque no sube de 1 s. · *Línea de arranque de `tutorial_rendimiento`.*
- [x] **CA10** — Fotos por beat y por fase en `arte/previews/tutorial_03/`. · *Existencia y Álvaro.*
- [x] **CA11** — `pruebas.bat cambios` en verde y sin fugas ni `ERROR`. · *Resultado de la batería.*
- [ ] **CA12** — «Al cruzar el umbral la cámara impone». · *Lo valida Álvaro jugando.*

## Pruebas

- **Guion nuevo `t3_atmosfera`** (piloto): nombres de piezas, número de grabados, luces con sombra, color de braseros por fase
  (con `pintar`), `bajar`, pila apagada y encendida, emisores y `callar_ambiente`.
- **Unitaria** `prueba_mapa_camara_atmosfera`: datos dentro de las zonas (CA5).
- **`tutorial_rendimiento`:** nuevos sitios del tramo 3 y fases 1–4 con los diez en pie.
- **Validación rompiendo el código:** quitar un grabado, dejar una raíz en el suelo de la pelea, poner una segunda sombra o no
  restaurar la pila al reaparecer, y ver fallar cada comprobación.

## Riesgos

- **Rendimiento** (el mayor): 4 braseros con luz, 1 haz con sombra, niebla y 10 actores. Se mide pronto (paso 3) y se recorta en el orden decidido.
- **Grabados poco legibles** de noche con el color del kit: puede pedir subir la emisión del campo o un haz de luna más cercano; se ve en las fotos del paso 2.
- **Encajar los muros** del kit con las líneas de `MapaCamara.MUROS` (grosor 1 m): puede haber huecos en las diagonales; se ve en la foto de día.
- **Pretiles con caja** al lado de muros del kit: contraste visible hasta que llegue la pieza nueva.
- **`combate_mago_negro.gd` ya es grande:** las llamadas nuevas son de una línea y delegan en la atmósfera.

## Preguntas abiertas

- Ninguna que cambie lo que se construye. Valor por defecto aceptado: nombre de la futura tarea del pretil, `kit-drazgo-pretil` (sin crear).

## Historial

- 2026-12-20 — creada.
- 2026-12-20 — aprobada por Álvaro.
- 2026-12-20 — implementada. Desviaciones: el brasero con sombra (P3) se recortó por rendimiento (la primera medida dio 54 fps en el umbral y 48 en la sala); queda solo la luna con sombra. Sin niebla local nueva (la volumétrica ya baja a esa altura). Mediciones finales con ventana a 1080p: pasillo 86, escalinata 84, umbral 82, sala 70, salida 76; pelea fase 1 66, fase 2 77, fase 3 98, fase 4 95 fps. CA2, CA7 y CA12 los valida Álvaro jugando (CA2 y CA7 con las fotos de `arte/previews/tutorial_03/`).
