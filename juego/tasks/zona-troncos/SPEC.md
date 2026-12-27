# El campo de los troncos, más difícil

- **Tarea:** `zona-troncos`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-27 · **Última revisión:** 2026-12-27

## Petición original

> La zona de los troncos se me antoja demasiado fácil. Mejoraría: Más arqueros (2 más) y con un 30% más de alcance. Más
> frecuencia de troncos, da tiempo de sobra a verlos llegar y organizarse. Que el tronco de la derecha, el que podemos
> lanzar nosotros, sirva más, para eso que más adelante, en vez de un solo esqueleto caballero, haya 4, lo
> suficientemente juntos como para que el tronco los pille. Se moverán solo en esa franja, arriba y abajo, patrullando,
> para que el tronco siempre les pille.

Sobre el alcance, preguntado: «Pensaba que no llegaban hasta el final del campo. Si es así, no hacemos nada».

## Resumen

El encuentro del campo de los troncos (tramo 5, ⑥ ⑦) aprieta más: cuatro arqueros con el doble de flechas, troncos
más seguidos y, en lugar del esqueleto del escudo, cuatro que patrullan el carril de tu tronco. Tu tronco los mata, así
que subir a por la cuña pasa a ser la gran jugada de la zona.

## Experiencia de juego buscada

- Cruzar por abajo es exigente: troncos casi encadenados y una flecha cada 1,25 s. Hay que moverse, saltar y usar las
  rocas; no da tiempo a pararse a organizarse.
- Ante la salida hay un pelotón de cuatro escudos yendo y viniendo por una franja. Se ve el patrón y se entiende, desde
  la cuña de arriba, que el tronco va por esa franja.
- Sueltas el tronco y barre a los cuatro: la cámara lo enseña entero.
- Quien no quiera pelear puede rodearlos; quien se meta en la franja pelea con cuatro escudos.

## Alcance

- **Incluye:** dos arqueros más, cadencia de flechas, cadencia de troncos, cuatro esqueletos con escudo patrullando en
  lugar del de la salida, daño mortal de tu tronco, encuadre del atropello ajustado al grupo, pruebas, ficha y
  documento de nivel.
- **No incluye:** cambiar el alcance ni la velocidad de las flechas (Álvaro: ya llegan a todo el campo), la velocidad
  de los troncos ni su aviso, los leñeros, las rocas, la geometría del nivel, la cuña (sigue con tres tajos y se quema
  con fuego), el tronco del muro de escudos, arte, animaciones ni sonidos nuevos.

## Diseño

### 1. Arqueros

Cuatro en el terraplén. A1 (35,6, 127,3) y A2 (35,6, 118) siguen; se añaden **A3 (35,6, 122,5)** y **A4 (34,0, 113,8)**
(posiciones ajustables; A4 no puede estorbar el camino de `roca_pie_3` a la cuña, y los cuatro deben tener línea de tiro
al campo). Mismo arquero de siempre (`arquero.tscn`, `usar_mitad = false`, sin sigilo).

- Turnos, como hoy, **una flecha cada 1,25 s** con los cuatro vivos. Cada uno mantiene su ritmo actual (una cada 5 s),
  así que al caer arqueros llueve menos: `director.intervalos_por_vivos = [2,5, 2,5, 1,7, 1,25]` (1, 2, 3 y 4 vivos).
  El clip de disparo dura 1,0 s, cabe.
- Los cuatro caballeros van en `director.no_tapan`: las flechas atraviesan a los esqueletos y, sin esto, el pelotón haría
  perder turnos.
- **Alcance:** sin límite ya hoy (`Arquero.alcance = 0`): tiran a cualquier punto de la zona `t5_troncos` con línea de
  tiro. No se toca, pero **se comprueba** que llegan al extremo este del campo (CA2). Si no llegaran, parar y decírselo a
  Álvaro: su respuesta fue no hacer nada solo en caso de que sí lleguen.

### 2. Troncos de los leñeros

`intervalo`: 2,5 → **1,7 s** (de gesto a gesto). Aviso (0,8 s), velocidad (5 m/s), puntería, `primer_turno` y
`espera_primero` no cambian. El gesto entero del leñero dura ≈ 1,2 s, cabe. Puede haber tres troncos rodando a la vez.

### 3. Los cuatro caballeros de la franja

Sustituyen a E (`ESCUDO_TRONCOS`). Son `esqueleto.tscn` (escudo, 3 de vida, parry), sin sigilo, sortean esperanza.
«La franja» es el carril de tu tronco (z = 115,5, de oeste a este); «arriba y abajo» es recorrerlo a lo largo (en
pantalla, en diagonal).

- **Patrulla:** en fila, separados 2 m, los cuatro a la vez. El centro del grupo va de x = 47,5 a 50,5 y vuelve, a
  1,0 m/s, con 1 s de pausa en cada extremo (el más oeste nunca pasa de x = 44,5, ni el más este de 53,5). Empiezan con
  el centro en 49, andando al oeste. Miran hacia donde andan.
- **Pelea:** el que tiene al caballero a ≤ 4 m (y en la zona) deja la fila y combate como un esqueleto con escudo
  normal (acecho, parry, ataque), **sin salir de la franja**: |z − 115,5| ≤ 0,75 y x entre 43,5 y 54,5. Fuera de ahí
  solo gira y ataca si le alcanza (1,9 m). Con el caballero a > 5 m, vuelve a su hueco de la fila. Atacan de uno en uno.
- Un empujón (explosión, golpe) puede sacarlo un momento de la franja: vuelve andando.

### 4. Tu tronco

- **Mata:** daño a esqueletos = su vida entera (3) solo en el tronco de la cuña del campo. Los de los leñeros siguen en 2
  y el del muro no cambia.
- Sigue imbloqueable; al caballero, igual que antes.
- **Encuadre:** si al soltarlo queda algún caballero vivo y en el carril (|z − 115,5| ≤ 1,25), la cámara va a medio
  camino del **más lejano** de ellos y vuelve 0,8 s después de que el tronco pase su x (o antes si hieren al caballero).
  `apertura_atropello` 1,15; si en las capturas no se ven el caballero y los cuatro, subirla hasta 1,3.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Intervalo de troncos | 1,7 s (era 2,5) | sí | `TramoDescensoTroncos.intervalo` |
| Flechas: intervalo por vivos | 2,5 · 2,5 · 1,7 · 1,25 s | sí | `TramoDescensoTroncos` → `DirectorDisparos.intervalos_por_vivos` |
| Arqueros | 4 | sí | `MapaDescenso.ARQUEROS_TRONCOS` |
| Caballeros: franja, fila, recorrido | z 115,5; x 44,5–53,5; 2 m; ±1,5 m del centro 49 | sí | `MapaDescenso` (sustituye a `ESCUDO_TRONCOS`) |
| Velocidad y pausa de patrulla | 1,0 m/s, 1 s | sí | componente de patrulla (exportados) |
| Entrar y salir de la pelea | 4 m / 5 m | sí | componente de patrulla |
| Ancho de la franja en pelea | ±0,75 m | sí | componente de patrulla |
| Daño de tu tronco a esqueletos | 3 (era 2) | sí | `TramoDescensoTroncos._soltar_el_mio()` → `TroncoRodante.dano_esqueleto` |

### Casos límite

- **Cuña quemada con fuego:** se pierde el tronco; los cuatro hay que pelearlos (o rodearlos). Se acepta.
- **Soltar el tronco con alguno fuera de la franja:** ese se libra; los demás mueren.
- **Ninguno vivo o en la franja:** la cámara no se mueve.
- **Caballero en el terraplén:** está a > 4 m, así que siguen patrullando.
- **Morir o descansar:** `reiniciar_mundo()` repone nueve enemigos, la fila en su posición y sentido de salida, y la cuña.
- **Salir de la zona a mitad de pelea:** vuelven a la fila y siguen patrullando.
- **Antes de empezar el encuentro:** ya patrullan (se ven al asomarse).
- **Pausa:** la patrulla va por `_physics_process`, sin temporizadores del árbol.
- **Bola de fuego y ataque en caída sobre ellos:** como con cualquier esqueleto con escudo.
- **`apagar()`:** quita también a los cuatro.
- **Fijado, túnica, armas guardadas, mando y teclado:** sin cambios.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Tu tronco contra los cuatro | Los mata | Dejarlos a 1 vida: se recuperan antes de que bajes | Álvaro |
| Patrulla al acercarte | Pelean sin salir de la franja | Perseguir y volver: el tronco fallaría | Álvaro |
| Cadencia de flechas | Una cada 1,25 s | Salvas de dos; una cada 1,7 s | Álvaro |
| Alcance | No se toca | Alargarlo o acelerar las flechas: ya llegan a todo el campo | Álvaro |
| Cadencia de troncos | 1,7 s | Subir además la velocidad: cambiaría la puntería y tu tronco | Claude (pendiente de su visto bueno al aprobar) |
| Menos flechas al caer arqueros | Sí, cada uno a su ritmo | Fijo 1,25: el último arquero tiraría el cuádruple que hoy | Claude |
| Patrulla | Componente aparte | Dentro de `esqueleto.gd`: ya pasa de 600 líneas | Claude |
| Los cuatro | En fila, a la vez | Cada uno a su aire: se amontonan y se lee peor | Claude |
| Posición de la fila | x 44,5–53,5 | Más al este: el último no cabría en el encuadre del atropello y el tronco acaba en 57 | Claude |

## Impacto en lo existente

- Sustituye las decisiones de `troncos-rodantes` / `troncos-ajustes` sobre E y la cadencia de 2,5 s.
- `troncos-ajustes` CA3 (cruzando sin reaccionar, el primer tronco alcanza con coraza y con túnica) sigue valiendo.
- El encuadre lejos del campo dura mientras quede alguien en pie: ahora son más.
- Cinco enemigos más = cinco sorteos de esperanza más (≈ 1 llamita más de media). Se acepta.
- Las pruebas usan `campo.escudo` y `ESCUDO_TRONCOS`: hay que adaptarlas.
- No hay otra spec abierta que toque el campo (`arranque-suelo` está en borrador y no lo toca).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/tramo_descenso_troncos.gd` | `_ready()` (4 arqueros, 4 caballeros, `no_tapan`, `intervalos_por_vivos`), `enemigos()`, `intervalo`, `_soltar_el_mio()`, `_vigilar_atropello()`, `reiniciar_mundo()`, cabecera |
| `juego/scripts/escenario/mapa_descenso.gd` | sección «El campo de los troncos»: puestos de arqueros y franja |
| `juego/scripts/personajes/patrulla_carril.gd` (nuevo) | componente: reglas puras de la fila y de la franja |
| `juego/scripts/personajes/esqueleto.gd` | enganche del componente en `_moverse()` / `reiniciar()` / `_al_revivir()` (sin cambiar a los demás esqueletos) |
| `juego/pruebas/unitarias/prueba_mapas_descenso.gd` | la zona de los cuatro puestos (hoy, línea ≈ 170) |
| `juego/pruebas/unitarias/prueba_combate.gd` | reglas de la patrulla |
| `juego/pruebas/guiones/t5_troncos.gd`, `t5_terraplen.gd` | composición, turnos, flechas, patrulla, atropello |
| `docs/niveles/tutorial_05_prompt.md` | §⑥, §⑦ y tabla de números (líneas ≈ 155–170 y 336–337) |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/troncos_rodantes.md`, `mecanicas/enemigos.md`,
  `estructura/escenario_tramos.md`, `estructura/personajes.md`, `estructura/pruebas.md`.
- **Actualizar al terminar:** `mecanicas/troncos_rodantes.md` (números, puestos, patrulla, tronco mortal);
  `mecanicas/enemigos.md` (patrulla en franja, palabra clave «patrulla», historia); `mecanicas/INDICE.md` (palabra
  clave); `estructura/personajes.md` (`patrulla_carril.gd`).
- **Corregido durante el refinado:** nada erróneo.

## Arte y sonido

No aplica: se reutilizan modelos, clips y sonidos.

## Coste de rendimiento

- **Qué se añade:** 2 arqueros y 3 esqueletos con escudo (de 5 a 10 enemigos en total: 2 leñeros, 4 arqueros, 4
  caballeros), sus flechas y hasta un tronco más rodando. Sin modelos, luces ni partículas nuevas.
- **Ahorro:** personajes ya fundidos; los lejanos se duermen como hasta ahora.
- **Punto de referencia:** ninguno mide el campo. Referencia cercana: «ejército» (8 esqueletos, tope 450). No es zona
  nueva y no se añade punto.
- **Medido (campo con todos en pie, 1080p):** órdenes de dibujo 365 → 479; p99 8,1 → 8,6–9,2 ms (dos tiradas cada vez).
  Puntos de referencia, dentro de sus topes (`rendimiento`: p99 máximo 13,1 ms en la cámara de la llama).
- **Pedido al refinar:** órdenes de dibujo y p99 en el campo con todos en pie, antes → después, con una medida
  temporal; anotarlo aquí. Si p99 ≥ 16,7 ms o pasa de 1.500 órdenes, parar y preguntar.

## Plan de implementación

1. Medir el campo antes de tocar nada.
2. Intervalo de troncos 1,7 s y su comprobación en `t5_troncos`.
3. A3 y A4, cadencia por vivos; comprobaciones de flechas, incluido el extremo este.
4. `PatrullaCarril` con sus unitarias; cambiar E por los cuatro; adaptar pruebas.
5. Tronco mortal y encuadre del grupo, con su comprobación en `t5_terraplen`.
6. GIF de la patrulla y del atropello, captura del campo completo y medida de después.
7. Documento de nivel y conocimiento.
8. `pruebas.bat cambios t5.terraplen`.

## Criterios de aceptación

- [x] **CA1** — Hay 4 arqueros y, con los cuatro vivos, sale una flecha cada 1,25 s; con dos, cada 2,5 s. · `t5_troncos`
- [x] **CA2** — Con el caballero quieto en el extremo este del campo (x ≈ 56) le llegan flechas, y cada arquero tiene
  línea de tiro a algún punto del campo. · `t5_troncos`
- [x] **CA3** — Parado en una calle cae un tronco cada 1,7 s; cruzando sin reaccionar, alguno alcanza con coraza y con
  túnica. · `t5_troncos`
- [x] **CA4** — Los cuatro patrullan: en 20 s sin caballero cerca se mueven y no salen de x 44,5–53,5 ni de la franja. ·
  `t5_troncos` y unitaria
- [x] **CA5** — Con el caballero al lado pelean y no salen de la franja; al alejarse vuelven a la fila. · `t5_troncos`
- [x] **CA6** — Al soltar tu tronco con los cuatro en su franja, mueren los cuatro; un tronco de leñero sigue quitando 2.
  · `t5_terraplen`
- [x] **CA7** — En el atropello se ven en pantalla el caballero y los cuatro en el momento en que les llega; después la
  cámara vuelve. · `t5_terraplen` (frustum) y GIF
- [x] **CA8** — Morir o descansar repone los diez, la fila y la cuña. · `t5_terraplen`
- [x] **CA9** — `pruebas.bat cambios t5.terraplen` en verde, sin `ERROR` ni fugas. · batería
- [x] **CA10** — La zona ya no se siente fácil, y tampoco injusta. · Álvaro jugando (validado: «Lo veo bien», 2026-12-27)

Evidencia (2026-12-27): `pruebas.bat cambios t5.terraplen`, 32 guiones y 0 fallos; `pruebas.bat rendimiento t5_troncos
t5_terraplen`, 0 fallos (`t5_troncos` 32/32, `t5_terraplen` 19/19); cada criterio visto fallar rompiendo el código
(CA1–CA8). GIF en `recursos/patrulla.gif` y `recursos/atropello.gif`.

## Desvíos al implementar

- `apertura_atropello` 1,3 (no 1,15): con ventana, el caballero quedaba 0,15 m fuera y el más lejano al borde.
- CA2: las rocas tapan a algún arquero según el punto del extremo este; se comprueba que cada uno llega a alguno de tres.
- Dentro de la franja se acercan y atacan, pero no rodean al caballero como los demás esqueletos: no hay sitio.

## Pruebas

**Bloques:** `t5.terraplen`. Sin guiones nuevos.

**Romper a propósito:** `intervalo` 2,5 (CA3); sin `intervalos_por_vivos` (CA1); `alcance = 15` (CA2); patrulla parada
(CA4); sin el recorte de la franja en pelea (CA5); daño 2 en tu tronco (CA6); enfocar al más cercano (CA7); no reponer
la fila (CA8).

## Riesgos

- Flechas cada 1,25 s más troncos cada 1,7 s puede pasarse. Primer ajuste: flechas a 1,7 s.
- Cuatro escudos con parry en una franja estrecha son duros de frente; es opcional pelearlos.
- Las rutas de los guiones que cruzan el campo pueden toparse ahora con la patrulla.
- Si desde el terraplén el borde tapa a quien está pegado a su pie, los arqueros esperan (ya pasa hoy).

## Preguntas abiertas

- (Ninguna. Al aprobar, confirmar el intervalo de troncos de 1,7 s.)

## Historial

- 2026-12-27 — creada.
- 2026-12-27 — aprobada (lanzando `/game-implement`) e implementada.
- 2026-12-27 — ronda 1 de pruebas de Álvaro (sustituye a lo dicho arriba en §2 y §3): «el segundo leñero sigue teniendo
  una frecuencia muy baja» → cada leñero tira cada 1,7 s por su calle, a contratiempo; solo el primero apunta. «Si uno me
  detecta, que vengan los cuatro» → la alerta es de la fila; siguen sin salir de la franja.
