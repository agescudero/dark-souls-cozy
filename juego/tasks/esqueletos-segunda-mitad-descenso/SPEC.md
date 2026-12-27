# Más reto en la segunda mitad del descenso: ejército envolvente, mago en el muro y calzo delante

- **Tarea:** `esqueletos-segunda-mitad-descenso`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-27 · **Última revisión:** 2026-12-27

## Petición original

> En el segundo memorial del descenso, que te ataca el ejército, me parecen pocos. Se vencen rápido y no presentan un
> reto. Habría que poner el doble, que venga como una muralla ancha de dos posiciones, y que tengan una estrategia
> envolvente para rodearte. Si te despistas, te rodean.
> También vamos a añadir, cuando te hacen más adelante un muro de escudos, que en la parte superior, a donde puedes
> acceder saltando, haya un mago esqueleto que te ataque también.
> Por cierto, el tronco en esta zona, el que arrolla al muro de escudos, está orientado con el calzo al revés. Rompes el
> calzo y sale hacia atrás. El calzo debería estar al otro lado, para que de la sensación de que va cuesta abajo hacia
> los esqueletos.

## Resumen

Tres cambios en el tramo 5: el ejército de la explanada (⑨) pasa de 8 a 16, marcha en dos filas anchas, rodea al
caballero y atacan de dos en dos; el muro de escudos (⑬) gana un mago esqueleto arriba, al final de la senda alta; y la
cuña del tronco del muro pasa al lado de cuesta abajo.

## Experiencia de juego buscada

- **Ejército:** una muralla que impone. Si retrocedes en línea recta o te quedas pegando al centro, las puntas se cierran
  por detrás. Se evita corriendo, retrocediendo en diagonal, reventando una punta antes de que se cierre o usando el
  borde de la explanada como espalda. Sustituye al «momento de poder, no un muro» del SPEC `t5-ejercito`.
- **Muro:** entre salva y salva de flechas llega una bola de fuego desde arriba. La senda alta gana un motivo: subir a
  quitarse al mago.
- **Tronco:** se ve que el calzo lo frena cuesta abajo. Para soltarlo hay que ponerse delante, romperlo, oír el crujido
  y saltar o rodar antes de que te arrolle.

## Alcance

- **Incluye:** los tres cambios, sus pruebas, el doc del nivel (⑨ y ⑬) y las fichas.
- **No incluye:** cambiar vida o daño de ningún enemigo, el bastón, el escudo o la estocada; el tronco del campo de los
  troncos (⑦, su cuña ya va delante); terreno con pendiente real bajo el tronco del muro; memoriales nuevos; modelos,
  clips o sonidos nuevos; el ataque de dos en dos fuera del ejército.

## Diseño

Coordenadas **locales del tramo 5** (mundo: x + 184, z − 295). El norte es −Z.

### 1. El ejército (⑨)

**Formación.** 16 `esqueleto_sin_escudo` en dos filas de 8, puestos a 1,2 m (`FormacionMarcha.puestos(16)`: ≈ 9 m de
ancho). Rumbo, línea de activación, golpe de aviso, marcha y huida: como ahora. Nadie puede nacer fuera del suelo ni
dentro del caído ocre; si el centro (46, 87) no lo cumple, se mueve el centro (decide Claude).

**Envolvimiento** (al romper filas, `SUELTOS`):

- **Papeles**, por la posición lateral al romper: los 4 de cada extremo son **alas** (izquierda y derecha); los 8 del
  medio, **centro**.
- **Eje del cerco:** la dirección del centro del ejército al caballero al romper; después gira como mucho a 40°/s. Un
  quiebro lateral del caballero deja el cerco atrás.
- **Centro:** delante del caballero (±60° del eje), con los dos anillos de ahora (4 a 1,4 m y el resto a 2,8 m).
- **Alas:** cada una va a un punto a ±100°, ±125°, ±150° y ±175° del eje. Viajan **por fuera**, a 3 m de radio (no
  cruzan por encima del caballero), y al llegar a su ángulo se cierran a 1,8 m, desde donde ya alcanzan.
- Las bajas de un ala **no se reponen** con gente del centro: romper una punta abre una salida. Las bajas del anillo
  interior del centro se cubren como ahora.
- Si el punto cae fuera del suelo, se queda lo más cerca posible: el borde de la explanada protege la espalda.
- Con el caballero quieto, el cerco queda cerrado en 4–6 s desde la rotura de filas.

**Dos atacantes** (solo el grupo `ejercito`):

- Hasta 2 tajos a la vez. El segundo solo lo empieza uno cuyo ángulo respecto al caballero esté a **≥ 90°** del que ya
  ataca, y **≥ 0,5 s** después. Desde el mismo lado sigue habiendo uno.
- El resto de enemigos del juego conserva el turno único.

**Lo que no cambia:** vida 3; morir o descansar devuelve **los 16** (con alguno en pie); vencidos todos, no vuelven
nunca; el memorial se forma al caer el último; `suelta_esperanza` en los 16; huida y recompactado.

### 2. El mago del muro (⑬)

- Un `esqueleto_mago` (vida 2) quieto al final de la senda alta, a +4,4, en ≈ (56,1, 18,6): a la vista desde el rellano,
  alcanzable andando por la senda y sin taponar el salto sobre los arqueros. El sitio exacto lo ajusta Claude.
- Zona `t5_muro`, mira hacia el rellano, `sigilo = false`, `suelta_esperanza = true`, `rearmarse = false`,
  `reinicio_memorial = false` (lo reinicia `MuroEscudos`).
- **Entre salvas:** no dispara por su cadencia (`bajo_director = true`) ni se registra en el director de los arqueros
  (saldría dentro de la salva). `MuroEscudos` le pide `tirar()` a mitad del periodo (≈ 1,5 s después de cada salva).
- Sin arqueros vivos o con los arqueros por turnos (muro roto), tira cada 3 s por su cuenta.
- Empieza cuando empiezan los arqueros; calla al salir de la zona o morir el caballero. Sus bolas no adelantan salvas.
- **Fuego amigo como en el resto del juego** (quita 2 a los esqueletos): provocarle para dañar el muro es un premio.
- **No cuenta** para romper el muro. Huida: se cura si vive; muerto sigue muerto. Reinicio del mundo: vuelve.

### 3. El calzo del tronco del muro

- `cuna.lado = 1` en `MuroEscudos` (cuña al norte, cuesta abajo, centrada). Golpes, fuego y reposición, como ahora.
- Se golpea **desde delante** (decisión de Álvaro). El fuego lo sigue quemando lanzado desde el sur.
- **Arranque con aviso:** al soltarse, el tronco cruje (sonido existente, `cuna_golpe` o `tronco_astillas`), se
  balancea y echa a rodar **0,6 s** después. Sin esto arrollaría al caballero antes de acabar su propio tajo. Solo el
  tronco del muro. Huir o morir durante el aviso lo repone.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Soldados | 16 | sí | `Ejercito.cuantos` |
| Encuadre del ejército | ×1,35 (hoy ×1,2; ajustar con captura) | sí | `Ejercito.zoom` |
| Ángulos de las alas | ±100 / 125 / 150 / 175° | sí | `Ejercito` (exportado) |
| Radio de viaje / de cierre de las alas | 3,0 / 1,8 m | sí | `Ejercito` (exportado) |
| Velocidad envolviendo | 2,5 m/s (caballero 3,8) | sí | `Ejercito` (exportado) |
| Giro del eje del cerco | 40°/s | sí | `Ejercito` (exportado) |
| Atacantes a la vez / separación angular / desfase | 2 / 90° / 0,5 s | sí | `Ejercito` (exportado) |
| Bola del mago tras la salva | 1,5 s | sí | `MuroEscudos` (exportado) |
| Arranque del tronco | 0,6 s | sí | `MuroEscudos` (exportado) |

### Casos límite

- Pausa o menú abierto: nada avanza (cerco, aviso del tronco, bola).
- El caballero muere con dos tajos en el aire: el segundo no reaplica muerte ni rompe la secuencia.
- Quedan pocos soldados (< 9): los que queden conservan su papel; con solo centro o solo un ala, atacan igual.
- Huida y vuelta: al recompactar se reparten los papeles de nuevo en la siguiente rotura.
- Bola de fuego desde lejos antes de la línea: rompen filas y envuelven desde donde están.
- El mago muere con una bola en vuelo: la bola sigue.
- Caballero arriba en la senda junto al mago: la bola le apunta allí; no cuenta como «detrás» del muro.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Agresividad del ejército | Dos a la vez, el segundo desde flanco o espalda | Uno (doblar solo alargaba); tres (muerte casi segura) | Álvaro |
| Cuña del tronco | Delante, centrada, con riesgo | Asomando por un lado; una en cada extremo | Álvaro |
| Mago | Uno, entre salvas | A su ritmo (coincidiría con las flechas); dos | Álvaro |
| Al morir contra el ejército | Vuelven los 16 | Que sigan muertos; que vuelvan 8 | Álvaro |
| Tope de órdenes de dibujo | Se puede subir si abaratar no basta (ver abajo) | No subirlo | Álvaro |
| Arranque del tronco con aviso | 0,6 s | Salida inmediata (golpe inevitable) | Claude |
| Fuego amigo del mago | Se mantiene | Excepción para el muro: regla distinta sin motivo | Claude |

## Impacto en lo existente

- `Esqueleto._turno` es un turno **global** (`static`): hay que permitir 2 plazas al grupo `ejercito` sin cambiar a los
  demás grupos (plaza, emboscada, muro). La regla de «quién puede empezar» va en una clase pura.
- El SPEC `t5-ejercito` dice 8, un solo atacante y «no un muro»: esta tarea lo sustituye en eso.
- El SPEC `t5-muro-escudos` puso la cuña detrás a propósito: se cambia por decisión de Álvaro.
- Más soldados refuerzan la bola de fuego (hasta 5 por bola): se acepta, el bastón no cambia.
- Morir contra el ejército devuelve al primer memorial, lejos: se acepta.
- `ejercito.gd` tiene 411 líneas: la lógica del cerco va en clase pura, no engordando el nodo.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/ejercito.gd` | `cuantos`, `zoom`, papeles y eje en `_romper()`, puntos del cerco en `_rodear()`, exportados |
| `juego/scripts/personajes/formacion_marcha.gd` (o `tactica_cerco.gd` nueva) | Reglas puras: papeles, puntos del cerco, ruta por fuera, quién puede atacar segundo |
| `juego/scripts/personajes/esqueleto.gd` | Ir a un punto de cerco (como `_moverse_a_flanco`), `_puede_atacar()` / `_empezar_ataque()` con 2 plazas |
| `juego/scripts/escenario/muro_escudos.gd` | Mago (crear, pedir tiro, reiniciar, `apagar()`, `_todos()`), `cuna.lado`, arranque con aviso en `_soltar_tronco()` |
| `juego/scripts/escenario/mapa_descenso.gd` | Puesto del mago; centro del ejército si hace falta |
| `juego/pruebas/unitarias/prueba_formacion_marcha.gd`, `prueba_formacion_muro.gd` | 16 puestos, cerco, segundo atacante |
| `juego/pruebas/piloto/piloto_ejercito.gd`, `piloto_muro.gd` y guiones `t5_ejercito_*`, `t5_muro_*` | 16, cerco, mago, cuña delante |
| `juego/pruebas/rendimiento/presupuesto.gd` | `DRAWS["ejercito"]`, solo si hace falta |
| `juego/pruebas/cobertura.txt` | Solo si hay archivo nuevo |
| `docs/niveles/` (tutorial 05, ⑨ y ⑬) | Texto y números |

## Conocimiento

- **Leer para implementar:** `mecanicas/enemigos.md`, `mecanicas/troncos_rodantes.md`, `estructura/personajes.md`,
  `estructura/escenario_tramos.md`, `estructura/pruebas.md`, `estructura/arte_reglas.md` («Coste y ahorro»).
- **Actualizar al terminar:** `enemigos.md` (16, cerco, dos atacantes, mago del muro), `troncos_rodantes.md` (cuña
  delante y aviso), fichas de estructura si hay archivo nuevo.
- **Corregido durante el refinado:** nada.

## Arte y sonido

Sin modelos, clips ni sonidos nuevos (`esqueleto_sin_escudo`, `esqueleto_mago`, `cuna_golpe` / `tronco_astillas`).

## Coste de rendimiento

- **Qué se añade:** 8 esqueletos sin escudo y 1 mago (modelos ya fundidos); sin luces nuevas fijas (la de su conjuro y
  la bola, las de siempre).
- **Ahorro, por orden:** apagar la sombra de lo pequeño, comprobar que los 16 comparten material y malla.
- **Punto de referencia:** `ejercito` (tope 450). Se espera pasarlo. Si tras abaratar no cabe, se sube a lo medido
  × 1,25, **como mucho 800** (autorizado por Álvaro), con p99 < 16,7 ms.
- **Medido al implementar** (RTX 4060): `ejercito` 421 (8 soldados) → **512** órdenes de dibujo (16), p99 12,2 ms. Quitar la sombra de la capa solo ahorraba 32 (523 → 491 en pasada corta), sin llegar a 450: se deja la sombra y el tope pasa a **650**. Resto de puntos, dentro de tope.

## Plan de implementación

1. Cuña delante y arranque con aviso; ajustar `t5_muro_tronco`.
2. Mago del muro y sus tiros entre salvas; ajustar `t5_muro_senda`.
3. Ejército a 16 (formación, sitio, encuadre); unitaria y guiones.
4. Cerco: reglas puras con pruebas, luego el movimiento en `Esqueleto` y `Ejercito`.
5. Dos atacantes, con su unitaria.
6. Medir rendimiento y abaratar.
7. Doc del nivel y fichas; capturas y GIF para Álvaro.

## Criterios de aceptación

- [x] **CA1** — 16 en dos filas de 8, todos sobre el suelo y sin meterse en el caído. · `prueba_formacion_marcha`, captura
- [x] **CA2** — Con el caballero quieto, en ≤ 6 s hay soldados a ambos lados y detrás. · guion `t5_ejercito_espada`
- [ ] **CA3** — Corriendo se sale del cerco antes de que cierre; las alas no cruzan por encima del caballero. · guion,
  Álvaro jugando
- [x] **CA4** — Nunca más de 2 atacando; el segundo a ≥ 90° y ≥ 0,5 s; en el resto de grupos, 1. · unitaria y guion
- [x] **CA5** — Morir devuelve los 16; vencidos, no vuelven y el memorial se forma. · `t5_ejercito_memorial`
- [x] **CA6** — Los 16 se pueden vencer con espada y con fuego. · `t5_ejercito_espada`, `t5_ejercito_fuego`
- [x] **CA7** — El mago tira entre salvas, nunca a la vez que sueltan las flechas (mientras haya salvas); se le mata
  desde la senda y muerto no tira; reinicia bien. · `t5_muro_senda`
- [x] **CA8** — La cuña se ve delante, se rompe desde el norte, el tronco sale a los 0,6 s, saltando o rodando no hiere,
  quedándose quieto sí, y llega al muro. El fuego desde el sur lo quema. · `t5_muro_tronco`
- [x] **CA9** — El muro sigue teniendo sus cuatro soluciones. · los cuatro `t5_muro_*`
- [x] **CA10** — Rendimiento dentro de lo declarado. · `pruebas.bat rendimiento`
- [ ] **CA11** — Capturas o GIF del ejército envolviendo, del mago y del tronco, y Álvaro valida la dificultad jugando.

## Pruebas

**Bloques:** `pruebas.bat cambios t5.explanada t5.muro t5.terraplen` (los guiones de `esqueleto.gd` entran solos por
`cobertura.txt`), y `pruebas.bat rendimiento`.

**Romper a propósito:** plazas de ataque a 3 (falla CA4); alas sin ángulo (CA2); `cuna.lado = -1` y arranque a 0 (CA8);
mago registrado en el director (CA7).

## Riesgos

- El cerco puede atascarse o verse robótico (16 cápsulas); el ajuste final es a ojo.
- Dos atacantes con 3 de vida del caballero puede ser demasiado: los números son exportados.
- El mago cabe justo arriba (la parte alta mide poco más de 2 m): puede haber que ensanchar `RELLANO_SENDA`.
- Los guiones del ejército y del muro tardarán más; vigilar el presupuesto de la batería (≤ 10 min).

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-27 — creada.
- 2026-12-27 — implementada. `pruebas.bat cambios t5.explanada t5.muro t5.terraplen`: 29 guiones y pasada con ventana, 0 fallos.
  Sin marcar: CA3 (comprobado que las alas no le pasan por encima; escapar corriendo, a mano) y CA11 (lo valida Álvaro).
  Desviaciones: alas a ±100/123/147/170°; giro de marcha 25°/s; hueco mínimo 0,8 m; centro en (46, 88); la espada solo
  alcanza la cuña desde delante; cuña más alta y con brillo propio; mago en (56,2, 18,1) sin ensanchar la senda.
- 2026-12-27 — Álvaro, jugando: las bolas del mago morían en su propia cornisa (8 de 9 sitios). Arreglado con `salva_el_borde`;
  comprobación nueva en `t5_muro_senda`.
