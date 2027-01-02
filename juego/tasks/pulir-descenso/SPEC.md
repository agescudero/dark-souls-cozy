# Pulir el descenso: piedrecillas, cuerno, ceniza y silueta de los dormidos

- **Tarea:** `pulir-descenso`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2027-01-02 · **Última revisión:** 2027-01-02

## Petición original

> - Piedras pequeñas cayendo todo el rato, por todas partes. No entiendo bien por qué están.
> - EL sonido del cuerno cuando el centinela llama a los demás esqueletos no me gusta nada. No suena a cuerno.
> - Ceniza tras quemar las zarzas no me gusta, no parecen cenizas, sino un disco de piedra, deberían parecer cenizas.
>   Además se ve el cuerpo traslucido del esqueleto en verde.

## Resumen

Cuatro arreglos del tramo 5: se quitan las piedrecillas que ruedan solas; el cuerno del vigía pasa a sonar como un
cuerno de guerra; la ceniza de una zarza quemada deja de ser un disco y pasa a ser un montón de ceniza con brasas y
humo; y se quita la silueta turquesa con la que la túnica delataba a los esqueletos dormidos.

## Experiencia de juego buscada

- La bajada está quieta: nada se mueve sin motivo.
- El toque del vigía se reconoce al instante como un cuerno y suena a alarma.
- Quemar una zarza deja algo que se lee como recién quemado: brasas que se apagan y un hilo de humo.
- Los dormidos son una sorpresa: no se les ve hasta que se alzan.

Referencias del estado actual: `recursos/antes_ceniza_y_silueta.png`, `recursos/antes_monton_y_silueta.png`
(en las dos se ven el disco gris de la zarza quemada y la silueta turquesa bajo la zarza sin quemar).

## Alcance

- **Incluye:** los cuatro puntos del resumen y sus pruebas y fichas.
- **No incluye:** cambiar la animación `tocar_cuerno`, el momento en que suena o a quién alza; cambiar la zarza seca,
  su fuego o su daño; el disco de `ConjuntoArcano` y el resto de la vista arcana; los otros sonidos provisionales; los
  guijarros fijos del suelo (esparcido y grava de los regueros); grabaciones descargadas de internet.

## Diseño

### 1. Piedrecillas: se eliminan

Fuera la clase `Piedrecillas`, su nodo en `TramoDescenso`, las constantes `PIEDRECILLAS*` de `MapaDescensoAtmosfera`,
su comprobación en `t5_recorrido` y su fila de `cobertura.txt`. **`ladera_abajo()` se queda** (la usa
`VegetacionDescenso`). No se sustituyen por nada.

### 2. Cuerno: tres variantes sintetizadas para elegir

Un guion de Godot nuevo, `juego/utilidades/generar_cuerno.gd` (determinista, sin dependencias), escribe tres WAV mono
de 16 bits en `juego/tasks/pulir-descenso/recursos/cuerno_{a,b,c}.wav`:

- **A — llamada larga:** una sola nota, ≈ 2,2 s.
- **B — dos notas:** corta grave y larga una quinta arriba, ≈ 2,4 s.
- **C — ronco y lejano:** más grave y áspero, con eco largo de barranco, ≈ 2,6 s.

Lo que las hace sonar a cuerno (y que el zumbido actual no tiene): muchos armónicos (onda tipo sierra) con un filtro
que **se abre durante el ataque**; el tono **sube** hasta la nota en los primeros ≈ 150 ms; vibrato leve y algo de
soplo; caída suave y eco. Fundamental entre 120 y 200 Hz. Sin recortes (pico ≤ −1 dBFS).

**Parada obligatoria:** al implementar se le dan a Álvaro las tres rutas y **elige de oído** antes de integrar (puede
pedir ajustes; si ninguna convence, se para y se habla de usar una grabación). La elegida se copia a
`juego/audio/cuerno_vigia/cuerno.wav` (LFS); `Sonidos` ya usa el archivo en lugar del provisional. Se mantienen los
+3 dB de `Cuerno.sonar()` y el tono aleatorio ±7 % de `Sonidos.reproducir()`.

### 3. Ceniza: montón con brasas

Sustituye el `CylinderMesh` de `Zarza` (nodo `Ceniza`):

- **Resto permanente:** una sola malla (una superficie, colores por vértice) generada por código: mancha de suelo
  chamuscado de **borde irregular y dentado** (no un polígono regular), varios montoncillos bajos de distinto tamaño
  en gris claro, gris y casi negro, y 4–7 tocones y ramitas carbonizadas asomando. Radio ≈ el de la zarza × 0,85.
- **Brasas:** puntos naranja que brillan y se apagan en ≈ 5 s (ajustable), nodo aparte que se borra solo. Sin luz
  nueva.
- **Humo:** un hilo de partículas gris que dura ≈ 6 s y se borra solo.
- Brasas y humo **solo al consumirse ardiendo**. La zarza del rincón que ya nace quemada (refugiado a salvo,
  `Zarza.no_vuelve`) sale fría: solo el resto.
- No choca ni hace daño, como ahora.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Radio del resto | radio × 0,85 | sí | `MallasDescenso` (función nueva de ceniza) |
| Alto máximo de los montones | 0,18 m | sí | ídem |
| Tocones | hasta 0,25 m, 4–7 | sí | ídem |
| Brasas | 5 s | sí | `Zarza` |
| Humo | 6 s | sí | `Zarza` |

### 4. Silueta de los dormidos: se quita

Se elimina `MarcaDelatora`, el sombreador `silueta_arcana` y `Enemigo.delatable` (afecta a los **dos** dormidos del
zarzal y a los **tres** del cuerno). Los dormidos siguen igual en todo lo demás: se alzan a su distancia, arden
asomando, se reinician. `Piezas.sin_hueso()` **se queda**: la usa `fundir_personaje.gd`.

### Casos límite

- Reinicio del mundo (morir o descansar) con brasas o humo activos: se borran y la zarza vuelve seca.
- Reinicio con la zarza del rincón y el refugiado a salvo: queda el resto frío.
- Pausa: brasas y humo se congelan.
- Dormido quemado: su `MontonHuesos` queda **sobre** la ceniza y se tiene que seguir viendo (los montones de ceniza no
  pueden enterrar los huesos ni la llamita).
- Bola lanzada desde dentro y explosión de un mago: mismo resultado (pasan por `prender()`).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Piedrecillas | Quitarlas del todo | Solo al pie de la roca | Álvaro |
| Origen del cuerno | 3 variantes sintetizadas, elige de oído | Grabación real que descargue Álvaro (queda de plan B) | Álvaro |
| Silueta turquesa | Quitarla | Redibujarla como esqueleto reconocible | Álvaro |
| Ceniza | Montón irregular con brasas y humo | Solo mancha de hollín; ceniza que se lleva el viento | Álvaro |
| Generador del cuerno | Guion GDScript en `utilidades/` y WAV en `audio/` | Sintetizarlo al arrancar en `Sonidos` (no se puede escuchar suelto para elegir) | Claude |

## Impacto en lo existente

- La túnica **deja de servir para localizar dormidos**: cambia `vista_arcana.md` y `enemigos.md`. El resto de la vista
  arcana no cambia.
- Las comprobaciones de siluetas de `t5_vigia` (`_siluetas`, `_marca`, `_marcas`) y de `t5_zarzas` («la túnica los
  delata») desaparecen o se invierten (con túnica no se dibuja nada bajo tierra).
- `prueba_modelos` usa `Piezas.sin_hueso` en «la silueta esconde lo mismo»: la comprobación sigue valiendo para el
  fundido; ajustar solo el texto.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/piedrecillas.gd` (+ `.uid`) | Se borra |
| `juego/scripts/escenario/tramo_descenso.gd` | Fuera `piedrecillas` (≈ líneas 23 y 69–71) |
| `juego/scripts/escenario/mapa_descenso_atmosfera.gd` | Fuera `PIEDRECILLAS*` (≈ 52–55) |
| `juego/scripts/escenario/zarza.gd` | `_ready` (nodo `Ceniza`), `_consumir`, `_poner_seca`; brasas y humo |
| `juego/scripts/escenario/mallas_descenso.gd` | Función nueva de la malla de ceniza y su material |
| `juego/scripts/personajes/marca_delatora.gd` (+ `.uid`) | Se borra |
| `juego/arte/shaders/silueta_arcana.gdshader` (+ `.uid`) | Se borra |
| `juego/scripts/personajes/enemigo.gd` | Fuera `delatable` (≈ 33 y 100–101) |
| `juego/scripts/escenario/zarzal_descenso.gd`, `encuentros_descenso.gd` | Fuera `e.delatable = true` |
| `juego/scripts/personajes/piezas.gd` | Solo comentario |
| `juego/utilidades/generar_cuerno.gd` | Nuevo |
| `juego/audio/cuerno_vigia/cuerno.wav` | Nuevo (la variante elegida) |
| `juego/audio/LEEME.md`, `docs/niveles/tutorial_05_audio.md` | Fila de `cuerno_vigia` |
| `juego/pruebas/` | `t5_recorrido`, `t5_vigia`, `t5_zarzas`, `prueba_modelos`, `cobertura.txt`, `LEEME.md` |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/zarzas_y_tablones.md`, `sonido.md`, `vista_arcana.md` (solo lo
  de los dormidos), `enemigos.md` (dormidos delatables y vigía); `ia/conocimiento/estructura/arte_reglas.md` («Coste y
  ahorro»), `escenario_tramos.md` (zarzal, encuentros, vegetación y piedrecillas), `personajes.md` (`MarcaDelatora`,
  `Piezas`), `pruebas.md`.
- **Actualizar al terminar:** `zarzas_y_tablones` (la ceniza; sin silueta), `vista_arcana` y `enemigos` (sin delatados;
  quitar «delatable»/«silueta» de sus palabras clave y de los índices), `acabado_visual` (sin piedrecillas), `sonido`
  (el cuerno es un WAV generado), `escenario_tramos`, `personajes`, `arte` (fuera `silueta_arcana`), `herramientas`
  (`generar_cuerno.gd`), `juego/pruebas/LEEME.md`.
- **Corregido durante el refinado:** nada.

## Arte y sonido

Arte por código (ceniza), sin Blender ni `.glb`. Sonido: `cuerno_vigia` (sección 2). Brasas y humo, sin sonido nuevo.

## Coste de rendimiento

- **Qué se añade:** por zarza quemada, 1 malla de 1 superficie (≤ 600 triángulos), la misma cuenta de órdenes de
  dibujo que el disco actual; durante ≤ 6 s, brasas y humo (≤ 2 órdenes más, ≤ 40 partículas en total). Sin luces.
- **Qué se quita:** el `MultiMesh` de piedrecillas y las cinco siluetas de dormidos (que duplicaban el modelo entero).
- **Directrices:** malla y materiales en `Recursos.obtener()`; las partículas se borran solas; sin sombras en brasas
  ni humo.
- **Punto de referencia:** no hay ninguno propio del zarzal (el refinado lo daba por hecho); se pasan los seis que hay.
- **Medido al implementar** (solo después; `pruebas.bat rendimiento`, RTX 4060): aldea 660 / p99 7,1 ms · poblado_rume
  251 / 7,4 · campamento 799 / 6,3 · camara_llama 858 / 12,4 · ejercito 511 / 12,8 · panoramica 132 / 9,0. Todo bajo tope.
  Ninguno encuadra el zarzal: su coste queda fijado por `t5_zarzas` (1 superficie, ≤ 600 triángulos).

## Plan de implementación

1. Quitar las piedrecillas (código, constantes, prueba, cobertura).
2. Quitar la silueta (componente, sombreador, `delatable`, pruebas).
3. Ceniza: malla, brasas y humo; capturas con `t5_zarzas` y enseñárselas a Álvaro.
4. Cuerno: generador y tres WAV; **Álvaro elige**; integrar la elegida.
5. Actualizar el conocimiento.
6. Verificación.

## Criterios de aceptación

- [x] **CA1** — En la bajada no rueda nada solo; no queda ninguna referencia a `Piedrecillas`. · *Cómo:* `grep` y · *Evidencia:* `t5_recorrido` (vista fallar antes de borrar); `grep` sin referencias.
  `t5_recorrido` (no existe el nodo `Piedrecillas`).
- [x] **CA2** — Con la túnica, junto a las zarzas y en la barranquera, no se dibuja ningún dormido. · *Cómo:* · *Evidencia:* `t5_zarzas` y `t5_vigia` (vistas fallar antes); captura del piloto.
  `t5_zarzas` y `t5_vigia` (ningún nodo visible bajo los dormidos); captura.
- [x] **CA3** — Los dormidos se siguen alzando, quemando y reiniciando como antes. · *Cómo:* `t5_zarzas`, `t5_vigia`. · *Evidencia:* `t5_zarzas` 34/34 y `t5_vigia` 25/25.
- [x] **CA4** — Tras arder, la zarza deja un resto irregular de una sola superficie, con brasas y humo que desaparecen · *Evidencia:* `t5_zarzas` (roto quitando el apagado: falla).
  solos; la que nace quemada sale sin ellos; el reinicio los quita. · *Cómo:* `t5_zarzas`.
- [x] **CA5** — El resto se lee como ceniza y no tapa el montón de huesos ni la llamita. · *Cómo:* capturas; Álvaro. · *Evidencia:* `recursos/despues_*.png`; Álvaro: «La ceniza está perfecta».
- [x] **CA6** — El toque del vigía suena a cuerno, con la variante elegida. · *Cómo:* Álvaro de oído; unitaria · *Evidencia:* `prueba_modelos · cuerno_del_vigia` (vista fallar sin el archivo); Álvaro eligió de oído la variante C.
  (`prueba_modelos`: `res://audio/cuerno_vigia/` tiene un audio de ≥ 1,8 s).

## Pruebas

**Bloques:** `pruebas.bat cambios t5.mapa t5.zarzal t5.vigia t5.explanada` (toca `enemigo.gd`: entra además el
humo).

Para validar, romper a propósito: dejar los humos sin borrar (cae CA4), volver a crear un hijo visible en un dormido
(cae CA2), quitar el WAV (cae CA6) y añadir un nodo `Piedrecillas` (cae CA1).

## Riesgos

- Un cuerno sintetizado puede quedarse en «sintetizador»: por eso se elige de oído antes de integrar, con la grabación
  real como plan B.
- La ceniza se ve a distancia de cámara isométrica y de noche: el gris claro tiene que contrastar con el suelo sin
  parecer piedra (sin caras grandes y planas).

## Preguntas abiertas

- (ninguna)

## Historial

- 2027-01-02 — creada. Reproducido con `t5_zarzas --capturas`: la silueta verde era la del dormido de la zarza sin
  quemar (`MarcaDelatora`), no un fallo sobre la quemada.
- 2027-01-02 — implementada. Cuerno C elegido por Álvaro. La ceniza es un lecho continuo (cuadrícula descolocada), no montoncillos sueltos, que se leían como piedras; Álvaro la aprueba.
