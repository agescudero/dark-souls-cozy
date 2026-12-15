# Tutorial 02 · Arqueros y la lección de rodar (beats ⑧–⑬)

- **Tarea:** `t2-arqueros`
- **Estado:** implementada (con los cambios de la ronda 1 de pruebas de Álvaro)
- **Creada:** 2026-12-15 · **Última revisión:** 2026-12-15

## Cambios de la ronda 3 (tras jugarla Álvaro, 2026-12-15)

Mandan sobre lo que digan las secciones de abajo cuando se contradigan:
- **A0 desaparece.** En su lugar, en la repisa, **dos esqueletos con espada y sin escudo** (E1 (67,5, 9,5), E2 (65,5, 12,3)): esperan arriba de la rampa y pelean si subes. **E2 suelta una llamita de esperanza.**
- El presagio (⑧) sigue: la flecha sale de (66, 11) sin nadie a la vista (`_soltar_flecha_presagio`).
- **Tres vasijas de oro en la repisa** (8 monedas) compensan la cuesta; el total del santuario pasa a 20 monedas y 11 vasijas.
- **Seto que oculta el desnivel de la rampa** (ronda 3): `MapaRuinas.SETO_REPISA`, abetos que planta el bosque (`Tramo.arboles_forzados()`) entre la rampa y el patio en la esquina este de la repisa y en el hueco entre la terraza (+8,5) y la repisa (+5,5), para que tampoco se vea desde arriba. Desde el patio no se ve el muro de la rampa ni los esqueletos de arriba; la entrada de la rampa, en (69, 22), queda despejada. `prueba_mapa_ruinas · seto_de_la_repisa`.
- **A2** (de los tres emboscados) **suelta una llamita de esperanza** al caer.
- Los CA de A0 (cadencia, alcance, línea de tiro) quedan sin efecto; la línea de tiro libre sigue valiendo para A1–A3. · *`t2_presagio`, `t2_galeria`, `t2_exploracion`, `prueba_mapa_ruinas`*
- **G3 se alza más cerca de la línea:** a 9 m (antes 13 m), para que no dé tiempo a retroceder rodando; retroceder deja más rato de espaldas a las flechas. · *`t2_galeria`*

## Cambios de la ronda 2 (tras jugarla Álvaro, 2026-12-15)

- A0 solo dispara con **línea de tiro libre** (`Arquero._linea_libre()`, rayo contra el escenario): en la rampa el borde de la repisa le tapa al caballero y sus flechas se clavaban en el parapeto. · *`t2_presagio`*
- A1–A3 y G2 empiezan **dormidos** (bajo tierra) y se alzan al cruzar el umbral z = 47,5; la primera salva espera a que estén de pie. Desde el patio ya no se ve la galería. · *`t2_salvas`*

## Cambios de la ronda 1 (tras jugarla Álvaro, 2026-12-15)

Mandan sobre lo que digan las secciones de abajo cuando se contradigan:
1. **Sin cámara lenta** en la primera salva: tiempo normal. (Se quitaron `escala_lenta` y `tope_lenta`.)
2. **Arqueros «a tiro»:** `Arquero.alcance` (A0 14 m, A1–A3 26 m); antes A0 disparaba a cualquier distancia dentro de su zona.
3. **Zoom obligado a lejos** (`CamaraIso.forzar_lejos`) en la escalinata y la galería mientras quede un arquero (antes ×1,2).
4. **Escalinata al 75 %** (6 m: x 83,64–89,64, eje 86,64) y **muro al 66 %** (2,64 m: x 81–83,64). El arranque de la escalinata
   pasa a z = 51 (llano) y el pasaje acaba en (83,6, 52,6) → (86,64, 52,6) para empalmar sin cuestas.
5. **G1 pegado al suelo** al bajar (antes volaba: un guionizado no tiene gravedad) y **deja de perseguir** con el caballero en
   la galería o D3 (se quedaba empujando el muro). Se hace poniendo su `correa` a 0 mientras tanto.
6. **Línea de arqueros:** al entrar en la galería, A1–A3 se reagrupan (marcha guionizada) en z = 36 (x 80,2 · 78,75 · 77,3), y desde
   ahí turnos; a menos de 9 m de la línea, salvas.
7. **G3** (esqueleto con escudo) se alza 6 m detrás del caballero cuando llega a 9 m de la línea (ronda 3: antes 13 m) (decisión tomada por Álvaro).
8. Pendiente de ver jugando: el «bosque que tape a los arqueros desde abajo». Desde el pie de la escalinata ya no se ven
   (comprobado con capturas), así que no se ha tocado el bosque.

## Petición original

> Los arqueros del tramo 2 del tutorial y la lección de rodar. Lee `docs/niveles/tutorial_02_prompt.md`, beats ⑧ a ⑬,
> §5.3 (director de disparos), §5.5 (arqueros), §5.8 (muerte) y §7, y las fichas de enemigos, proyectiles y movimiento.
>
> - ⑧ Presagio: trigger en la línea x = 46, de z = 12,5 a z = 16,5; A0 dispara una sola flecha de guion, de (66, 11) a
>   (50,5, 16,6), que se queda clavada en el poste. Una sola vez (indicador en EstadoJuego).
> - ⑨ A0 en la repisa (66, 11) a +5,5, con cadencia de 2,5 s, solo con el jugador en t2_arquero; S1 sin escudo en (62, 25,5).
> - DirectorDisparos nuevo (§5.3), con modo salva y modo turnos, y señales tiro_soltado y grupo_derrotado. Los arqueros de
>   su grupo no disparan por su cuenta, pero conservan el aviso.
> - ⑪ Trigger en la línea z = 47,5, de x = 85 a x = 93: A1–A3 tensan a la vez; la primera salva, sin adelanto y en cámara
>   lenta (0,35× durante 1,2 s, con Efectos); aviso t2_rodar hasta la primera voltereta o 8 s. Una sola vez.
> - ⑫ Salvas cada 3 s mientras el jugador está en la escalinata; G1 con escudo baja de (89, 21,5) a (89, 29) al cruzar la
>   línea z = 34; cámara a ×1,2. Las flechas solo chocan con el caballero y el escenario.
> - ⑬ En la galería, modo turnos (uno cada 2 s, girándose hacia el jugador; si otro esqueleto le tapa la línea, espera);
>   G2 sin escudo en (78,5, 27,2).
> - CP4 con orden 5. Texto t2_rodar en textos.csv.
>
> Hecha cuando: la flecha del presagio se clava a mi lado y veo al arquero; aprendo a rodar con la primera salva; subo la
> escalinata rodando mientras G1 me ataca de frente; limpio la galería y llego al balcón. Guiones t2_presagio, t2_salvas
> (una voltereta a tiempo esquiva la salva), t2_galeria y una unitaria del director.

## Resumen

Se añaden los arqueros del santuario: A0 en la repisa (presagio y tiro suelto), y A1–A3 en la galería, que disparan en
salvas contra quien sube la escalinata o por turnos contra quien entra en la galería. Un `DirectorDisparos` nuevo reparte
los tiros de un grupo de tiradores. La primera salva se da en cámara lenta con el aviso «Pulsa {rodar} para rodar y
esquivar.»: la escalinata enseña a rodar mientras G1 ataca de frente.

## Experiencia de juego buscada

- ⑧: una flecha silba y se clava en el poste a unos 4 m del caballero; al mirar arriba a la derecha se ve al arquero
  contra el brasero. Nadie sale herido.
- ⑪: crujido de arcos, ojos encendidos; el tiempo se frena y se ven venir tres flechas. El aviso dice qué hacer. Rodar de
  lado siempre la esquiva.
- ⑫: el ritmo de 3 s entre salvas es legible; con G1 de frente, cubrirse es lento y rodar es la respuesta fiable.
- ⑬: en la galería, el tiro es más espaciado (uno cada 2 s) y se puede cortar peleando con los arqueros. Un arquero
  tapado por un esqueleto espera, nunca dispara «a través» de él con mala pinta.

## Alcance

- **Incluye:** beats ⑧–⑬ (menos los decorados que ya existen: poste, braseros, galería, D3, relieve, CP4); `DirectorDisparos`
  y su lógica pura; cambios en `Arquero` y `Flecha`; nodo `TramoRuinasArqueros`; indicadores en `EstadoJuego`; texto
  `t2_rodar`; guiones `t2_presagio`, `t2_salvas`, `t2_galeria`; unitaria del director.
- **No incluye:** los magos y la sala del foso (`t2-sala-foso`, el director queda listo para usarlos, pero con arqueros);
  sonidos nuevos (nombres de reproductor sin audio: «arco que se tensa», «salva», «flecha clavada en madera», según §6);
  el aviso de devolver.

## Diseño

### ⑧ Presagio
- Trigger de un solo uso en la línea x = 46, de z = 12,5 a z = 16,5 (banda de 1,5 m hacia el este, como el de la plaza). Al
  cruzarlo, A0 (en su repisa) lanza **una flecha de guion** a `MapaRuinas.POSTE` (50,5, 16,6) con `Arquero.disparar_a(punto)`.
- Esa flecha es **inofensiva** (solo choca con `ESCENARIO`: el caballero la puede cruzar sin daño) y **permanente**: se
  queda clavada en el poste y no se desvanece ni la borra el memorial (no entra en el grupo `proyectiles`).
- Indicador `EstadoJuego.presagio_t2_visto`: el trigger no se repite aunque se muera. `reiniciar_partida()` lo borra.
- Si A0 está muerto al cruzar el trigger (no puede: ⑧ va antes que ⑨) no ocurre nada.

### ⑨ A0 y S1
- A0 en (66, 11), altura de la repisa, mirando a (55, 18), junto al brasero (69,5, 9). Cadencia 2,5 s, no usa director.
  Dispara solo con el caballero en la zona `t2_arquero` (patio, rampa y repisa; **no** el paso).
- S1, esqueleto sin escudo en (62, 25,5), mirando al paso. Misma construcción que P1/P2 (sin sigilo, sin rearme, sin
  recuperar vida, sin reinicio de memorial), `vista` 10 m y `correa` 14 m desde el centro del patio.
- Pilares ya existentes (57,2, 20,6) y (68,6, 29,4): el arquero no necesita nada nuevo para que sirvan de cobertura.
- A0 muerto sigue muerto (§5.8).

### Cambios en `Arquero` (§5.5)
- **Zona por grupo:** nuevo export `usar_mitad := true`. En el tutorial se pone a `false`: `a_tiro()` ignora `zona_z_max`
  (valor de la demo) y manda solo `en_mi_zona()`. La demo no cambia.
- `disparar_a(punto: Vector3)`: dispara una vez, con el aviso de siempre, a un punto de guion (sin objetivo).
- `director: DirectorDisparos`: si está asignado, `_comportamiento()` no dispara por su cuenta pero **conserva el aviso**:
  se encara con el objetivo (`girar_hacia`) y tensa cuando el director lo manda. Entrada del director:
  `tirar(adelanto: float)` (empieza el clip y fija el factor de adelanto de ese tiro).
- `_soltar_flecha()` usa el adelanto: blanco = posición + `velocity` del caballero × tiempo de vuelo × adelanto. Con 0 es
  el comportamiento de hoy. El adelanto lo calcula una función pura (ver `PlanDisparos`).
- Cada arquero lleva **cadencia exportada** (A0 2,5 s; los de la demo, 2 s como hasta ahora).
- Un tirador del director cuya zona no incluye al caballero no dispara (el director comprueba `en_mi_zona`).

### `Flecha`
- Modo `inofensiva` (máscara solo `ESCENARIO`) y `permanente` (sin `_desaparecer_tras`, fuera del grupo `proyectiles`),
  por parámetros opcionales de `lanzar()`.

### `DirectorDisparos` (§5.3), nodo en `scripts/personajes/` + lógica pura `PlanDisparos`
- Reparte los tiros de un grupo de tiradores (`Arquero` hoy; `EsqueletoMago` cuando llegue `t2-sala-foso`).
  Un tirador necesita `tirar(adelanto)` y `esta_vivo()`; el director los trata por esa interfaz.
- **Modo salva:** cada ciclo, todos los vivos encienden los ojos a la vez; el clip de cada uno empieza escalonado
  0,15 s (así las flechas salen separadas 0,15 s y todos sueltan a los 0,6 s de su propio tensado, fotograma 15 de 24 fps).
  Una salva cada 3,0 s (de principio a principio). La primera salva no lleva adelanto; las siguientes, `adelanto` 0,7.
- **Modo turnos:** uno cada vez, por rotación entre los vivos; el intervalo es un valor del director (2,0 s para los
  arqueros: **un disparo cada 2 s en total**, no uno por arquero). Si la línea al caballero (rayo sobre `Capas.ENEMIGOS`
  desde el pecho del tirador, ignorándole a él) la tapa otro esqueleto (incluidos los demás arqueros), ese turno pasa
  al siguiente que tenga línea; si nadie la tiene, espera.
- **Señales:** `tiro_soltado(tirador)` al soltar cada flecha y `grupo_derrotado` cuando muere el último.
- **Estado:** `activo` (lo ponen quien lo gobierna), `modo`, `intervalo`, `adelanto`, temporizador. Sin estado `static`.
- Pausa y reanudación limpias (el caballero muerto o fuera de la zona): al reanudar, el temporizador reempieza.
- Lógica pura (`PlanDisparos`, RefCounted, funciones estáticas): `punto_de_mira(caballero, velocidad, t_vuelo, adelanto)`,
  `siguiente_turno(vivos_con_linea, ultimo)`, `instantes_de_salva(n, desfase)` y `toca_salva(t, periodo)`.

### ⑪ Umbral: aprender a rodar
- Trigger de un solo uso en la línea z = 47,5, de x = 85 a x = 93 (banda de 1,5 m hacia el norte). Indicador
  `EstadoJuego.salva_t2_vista`: no se repite.
- Al cruzarlo, el director de A1–A3 (modo salva) se activa con su primera salva **sin adelanto**: ojos encendidos y
  crujido (nombre de sonido sin audio), a los 0,6 s empiezan a soltar. Al soltar la primera flecha, cámara lenta a 0,35×
  **hasta que esa flecha llega o pasa a la altura del caballero** (decidido por Álvaro: ≈ 1 s de juego, ≈ 2,9 s reales)
  con un tope de seguridad de 4 s reales. Solo `Efectos` toca la escala de tiempo (`poner_escala`; no se añade otra
  función si `camara_lenta` basta).
- Aviso `t2_rodar` desde el trigger hasta la primera voltereta o 8 s, lo que antes ocurra (estado `Jugador.Estado.RODAR`),
  con `mostrar_aviso(…, AVISO_SIN_FIN)` y `ocultar_aviso()`, igual que «{atacar} Atacar».
- Tras la primera voltereta no vuelve a salir. Si se muere antes de haber rodado, el aviso vuelve a salir (8 s) al entrar
  de nuevo en la zona `t2_escalinata`, sin cámara lenta. Indicador `EstadoJuego.rodar_visto`.

### ⑫ Subir bajo las salvas
- Con el trigger ⑪ usado, salvas cada 3 s **mientras el caballero esté en la forma `escalinata`** (no en la galería ni en
  D3, y no en la terraza). Con el trigger usado y el caballero entrando de nuevo (tras morir), la primera salva sale 1 s
  después de entrar (`retardo_entrada`, ajustable) y lleva adelanto.
- A1–A3 en `MapaRuinas.PUESTOS_ARQUEROS` (x = 80,6; z = 37 / 30,5 / 24), mirando al este, a la altura de la galería.
- **G1** (esqueleto con escudo) espera en (89, 21,5), mirando al sur. Trigger en la línea z = 34, de x = 85 a x = 93: al
  cruzarlo G1 baja de (89, 21,5) a (89, 29) **guionizado** (como F1 en la plaza) y a 2,5 m del caballero o al llegar deja
  el guion y pelea. `vista` 10 m y `correa` 14 m desde el centro de la escalinata.
- La cámara abre a ×1,2 (0,6 s de transición) mientras el caballero esté en la forma `escalinata`, se haya disparado ⑪ y
  quede algún arquero o G1 vivo.
- Las flechas atraviesan a los esqueletos (ya ocurre: `Flecha` solo consulta `ESCENARIO | JUGADOR`).

### ⑬ Galería
- Con el caballero en la forma `galeria` o `d3`: el director pasa a **modo turnos**, un disparo cada 2 s en total,
  girándose el tirador hacia el caballero (el aviso de tensado es el de siempre).
- G2, esqueleto sin escudo, en (78,5, 27,2), mirando al norte, con `vista` 10 m. Pelea como un esqueleto normal; en la
  galería se puede pelear también contra los arqueros (3 de vida, cuerpo a cuerpo).
- Cuando mueren los tres arqueros: `grupo_derrotado`, cámara a ×1,0 si estaba abierta, y ya no hay salvas.
- La terraza no es de ninguna zona: no dispara nadie.

### Muerte (§5.8)
- Reaparecer en CP4 (orden 5, ya existe). `NivelTutorial._al_reaparecer` reinicia por zona a los vivos de `t2_escalinata` y
  `t2_arquero`; los muertos siguen muertos.
- G1 que estaba guionizado vuelve de pie a su puesto (cancelación del recorrido, como F1) y se activa de nuevo con el
  trigger z = 34 (el trigger de G1 **sí se repite**; no se guarda en `EstadoJuego`).
- No se repiten el presagio ni la cámara lenta (indicadores). El director se pausa al morir y reempieza al volver.

### Valores

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| A0: cadencia | 2,5 s | sí | `Arquero.cadencia` (exportado, A0 en `TramoRuinasArqueros`) |
| Salva: tensado / desfase entre flechas / entre salvas | 0,6 s / 0,15 s / 3,0 s | sí | `DirectorDisparos` (exportados) |
| Adelanto de las salvas (la primera, 0) | 0,7 | sí | `DirectorDisparos.adelanto` |
| Turnos: intervalo | 2,0 s en total | sí | `DirectorDisparos.intervalo` |
| Primera salva tras reaparecer | 1,0 s | sí | `TramoRuinasArqueros.retardo_entrada` |
| Cámara lenta: escala / tope | 0,35× / 4 s reales | sí | `TramoRuinasArqueros.escala_lenta`, `tope_lenta` |
| Aviso de rodar | hasta la primera voltereta o 8 s | sí | `TramoRuinasArqueros.t_aviso_rodar` |
| Zoom de la escalinata | ×1,2 en 0,6 s | sí | `zoom_escalinata`, `t_zoom` |
| G1: recorrido / traspaso | (89, 21,5) → (89, 29) / 2,5 m | sí | `MapaRuinas` (puntos), `distancia_traspaso` |
| Daño de la flecha | 1 (una salva quita como mucho 1: gracia de 0,9 s del caballero) | no | `Golpe` |

### Casos límite
- Morir con flechas en el aire: las flechas siguen su camino y se clavan; el memorial las borra (grupo `proyectiles`).
- Pausa o menú abierto: los temporizadores del director corren con `_physics_process` y se paran con el árbol en pausa.
- Reiniciar (partida nueva): los indicadores de `EstadoJuego` se borran con `reiniciar_partida()`.
- Mando y teclado: el aviso usa `{rodar}` (se resuelve con `IconosEntrada`, como `{atacar}`).
- Con las armas guardadas: no cambia nada; el caballero puede rodar igualmente.
- Un arquero vivo sin línea (tapado) o con el caballero fuera de su zona: no dispara y no gasta turno.
- Caballero en la galería y arqueros muertos pero G2 vivo: sin tiros, sin zoom.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Duración de la cámara lenta | Hasta que la primera flecha llega, ≈ 2,9 s reales | 1,2 s reales (fogonazo: las flechas llegan a velocidad normal); 1,2 s de juego (≈ 3,4 s reales, sin criterio claro de final) | Álvaro |
| Turnos de la galería | Un disparo cada 2 s **en total** (rotación entre vivos) | Cada arquero cada 2 s por su cuenta (§⑬ del prompt): con tres vivos serían 1,5 disparos/s con aviso; contradice §5.3 y §7 | Álvaro (mensaje) |
| A1–A3 en x = 80,6 | El del greybox (`PUESTOS_ARQUEROS`) | x = 79 del prompt: desde más atrás las flechas se clavan en el suelo de la galería | Claude |
| Flecha del presagio | Inofensiva y permanente | Hiriente (podría tocar al caballero en el paso); con desvanecimiento a los 10 s (no «se queda») | Claude |
| Dónde viven ⑧–⑬ | Nodo nuevo `TramoRuinasArqueros` | Dentro de `TramoRuinasCombates` (iría a ≈ 500 líneas y dos temas) | Claude |
| Adelanto de las salvas | 0,7 (la primera, 0) | 1,0 (correr recto siempre acierta) | Claude |
| Zoom ×1,2 | Mientras esté en la forma `escalinata`, tras ⑪ y con algo vivo | Solo en el trigger; también en la galería (los arqueros están pegados, ya se ven) | Claude |
| Aviso tras morir sin rodar | Vuelve a salir al entrar en la zona, 8 s | Perderlo (quien muere antes de rodar nunca lo aprendería) | Claude |

## Impacto en lo existente

- `Arquero.a_tiro()` depende de `zona_z_max` (demo): se conserva con `usar_mitad = true` por defecto; guion `arquero` intacto.
- `Flecha.lanzar()` gana parámetros opcionales: los llamantes actuales no cambian.
- `TramoRuinas` crea el nodo nuevo; los guiones `t2_recorrido`, `t2_limites` y `t2_exploracion` llaman a
  `combates.apagar()` y tendrán que apagar también los arqueros (o el nodo nuevo).
- `TramoRuinasCombates._crear()` se extrae a una función compartida para no duplicarla (o se llama desde el nodo nuevo).
- `NivelTutorial._al_reaparecer` reinicia por zona: comprobar que cubre `t2_arquero` y `t2_escalinata`.
- CP4 con orden 5 **ya está** en `MapaRuinas.CHECKPOINTS`: solo se comprueba en el guion.
- El presagio y la escalinata comparten el aviso: usar `Interfaz.mostrar_aviso` / `ocultar_aviso`.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/personajes/arquero.gd` | `usar_mitad`, `disparar_a()`, `director`, `tirar()`, adelanto, cadencia por grupo |
| `juego/scripts/personajes/director_disparos.gd` (nuevo) | `DirectorDisparos` |
| `juego/scripts/personajes/plan_disparos.gd` (nuevo) | `PlanDisparos` (puro) |
| `juego/scripts/combate/flecha.gd` | `inofensiva`, `permanente` |
| `juego/scripts/escenario/tramo_ruinas_arqueros.gd` (nuevo) | A0, S1, A1–A3, G1, G2, triggers, zoom, aviso, cámara lenta |
| `juego/scripts/escenario/tramo_ruinas.gd` | crea `Arqueros` |
| `juego/scripts/escenario/tramo_ruinas_combates.gd` | extrae la creación de esqueletos |
| `juego/scripts/escenario/mapa_ruinas.gd` | puestos de A0, S1, G1, G2, rutas y triggers |
| `juego/scripts/nucleo/estado_juego.gd` | `presagio_t2_visto`, `salva_t2_vista`, `rodar_visto` y su reinicio |
| `juego/datos/textos.csv` | `t2_rodar` |
| `juego/pruebas/guiones/t2_presagio.gd`, `t2_salvas.gd`, `t2_galeria.gd` (nuevos) | guiones del piloto |
| `juego/pruebas/guiones/t2_recorrido.gd`, `t2_limites.gd`, `t2_exploracion.gd` | apagar los arqueros |
| `juego/pruebas/unitarias/prueba_plan_disparos.gd` (nuevo) | unitaria del director |
| `juego/pruebas/cobertura.txt` | cobertura de los archivos nuevos |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/enemigos.md`, `proyectiles.md`, `movimiento.md`, `tutorial.md`;
  `ia/conocimiento/estructura/personajes.md`, `combate.md`, `escenario_tramos.md`, `pruebas.md`, `nucleo.md`;
  `docs/niveles/tutorial_02_prompt.md` §5.3, §5.5, §5.8, §7 y beats ⑧–⑬. Modelo de código: `tramo_ruinas_combates.gd`
  (`_crear`, `_mover_ruta`, `_vigilar_zoom`, `_al_reaparecer`).
- **Actualizar o crear al terminar:** `enemigos.md` y `proyectiles.md` (director, salva, turnos, adelanto, flecha
  permanente), `tutorial.md` (presagio, arqueros, escalinata, galería), `personajes.md` (`DirectorDisparos`, `PlanDisparos`,
  `Arquero`), `combate.md` (`Flecha`), `escenario_tramos.md` (`TramoRuinasArqueros`), `nucleo.md` (indicadores de
  `EstadoJuego`), `pruebas.md` y `cobertura.txt` (guiones nuevos), `docs/niveles/tutorial_02_prompt.md` (§5.3: turnos
  «uno cada 2 s en total»; ⑬; ⑪: duración de la cámara lenta) y palabras clave de los índices (director, salva, presagio).
- **Corregido durante el refinado:** nada en las fichas; solo los puntos del prompt que se contradicen (arriba, en Decisiones).

## Arte y sonido

- Sin arte nuevo (el modelo y el clip `disparar` existen). Los reproductores `AudioStreamPlayer3D` de «arco que se
  tensa», «salva de flechas» y «flecha clavada en madera» van con nombre y sin sonido; se anotan en
  `docs/niveles/tutorial_02_audio.md` si no estuvieran.

## Plan de implementación

1. `PlanDisparos` y su unitaria (adelanto, turnos, instantes de la salva). Romper cada función a propósito.
2. `Flecha`: `inofensiva` y `permanente`. `Arquero`: `usar_mitad`, `disparar_a()`, `tirar()`, adelanto, `director`.
   `pruebas.bat arquero` en verde.
3. `DirectorDisparos` (salva, turnos, línea tapada, señales). Guion mínimo de salva con dos arqueros.
4. `EstadoJuego` (indicadores) y texto `t2_rodar`.
5. `TramoRuinasArqueros`: ⑧ presagio + A0 + S1 (guion `t2_presagio`).
6. ⑪ trigger, cámara lenta y aviso; ⑫ salvas, G1 y zoom (guion `t2_salvas`).
7. ⑬ galería: turnos y G2 (guion `t2_galeria`). Apagar los arqueros en los guiones sin enemigos.
8. Muerte: reaparición en CP4, G1 y director (en `t2_salvas`).
9. Actualizar el conocimiento y `cobertura.txt`; `pruebas.bat cambios`.

## Criterios de aceptación

- [x] **CA1** — La flecha del presagio sale de A0 a (50,5, 16,6), se clava en el poste, no hiere y no se desvanece; solo una vez, también tras morir. · *Guion `t2_presagio`*
- [x] **CA2** — A0 solo dispara con el caballero en `t2_arquero`, cada 2,5 s; no dispara en el paso. · *`t2_presagio`*
- [x] **CA3** — S1 está en (62, 25,5) sin escudo y se comporta como un esqueleto sin escudo. · *`t2_presagio`*
- [x] **CA4** — Cruzar z = 47,5 dispara una sola vez la primera salva: tres flechas sin adelanto, ojos encendidos, en tiempo normal (sin cámara lenta, ronda 1), aviso `t2_rodar`. · *`t2_salvas`*
- [x] **CA5** — Una voltereta a tiempo esquiva la primera salva (sin daño) y quita el aviso; sin voltereta, el aviso se va a los 8 s. · *`t2_salvas`*
- [x] **CA6** — Las salvas siguientes salen cada 3,0 s (±0,1) con 0,15 s de desfase y con adelanto, solo con el caballero en la forma `escalinata`. · *`t2_salvas` + unitaria*
- [x] **CA7** — G1 baja pegado al suelo de (86,64, 21,5) a (86,64, 29) al cruzar z = 34, y pelea de frente; las flechas atraviesan a G1. · *`t2_salvas`*
- [x] **CA8** — El zoom queda obligado a lejos en la escalinata (tras el umbral) y en la galería mientras quede algún arquero, y se libera al salir o al abatirlos (ronda 1). · *`t2_salvas`*
- [x] **CA9** — En la galería, tras reagruparse en línea, hay un disparo cada 2,0 s en total (rotación entre vivos), cada tirador se gira hacia el caballero, y si G2 u otro arquero tapa la línea, ese turno pasa a otro o espera. · *`t2_galeria`*
- [x] **CA10** — `tiro_soltado` y `grupo_derrotado` se emiten; al morir los tres no hay más tiros. · *unitaria + `t2_galeria`*
- [x] **CA11** — Al morir, reaparece en CP4 (orden 5): G1 y los arqueros vivos vuelven a su puesto con vida llena, los muertos siguen muertos, el presagio y la cámara lenta no se repiten, y el aviso vuelve a salir si no se había rodado. · *`t2_salvas`*
- [x] **CA12** — `Arquero` en la demo no cambia (guion `arquero`, `zonas`, `sigilo`). · *guiones existentes*
- [x] **CA13** — La flecha de arquero que se pasa por una voltereta sigue volando y se clava en el escenario. · *`t2_salvas`*
- [x] **CA15** — A0 solo dispara con el caballero a menos de 14 m y A1–A3 a menos de 26 m (ronda 1). · *`t2_presagio`*
- [x] **CA16** — La escalinata mide 6 m y el muro 2,64 m (ronda 1); el recorrido, los límites y las unitarias del mapa siguen en verde. · *unitarias + `t2_recorrido`, `t2_limites`*
- [x] **CA17** — Con el caballero en la galería, G1 deja de perseguir y vuelve a su puesto (ronda 1). · *`t2_galeria`*
- [x] **CA18** — Al entrar en la galería, A1–A3 se reagrupan en línea sin tirar; con el caballero a menos de 9 m de la línea pasan de turnos a salvas (ronda 1). · *`t2_galeria`*
- [x] **CA19** — Al acercarse a 9 m de la línea se alza G3 (con escudo) 6 m detrás del caballero; al morir, todo vuelve a su sitio y se repite (ronda 1). · *`t2_galeria`*
- [x] **CA20** — A0 no dispara sin línea de tiro; A1–A3 y G2 están bajo tierra hasta el umbral y no se ven desde el patio (ronda 2). · *`t2_presagio`, `t2_salvas`*
- [x] **CA14** — Se ve bien y se entiende la lección: flecha en el poste, primera salva, escalinata con G1 y galería hasta el balcón. · *Álvaro jugando; capturas del piloto*

## Pruebas

- **Unitaria `prueba_plan_disparos`:** `punto_de_mira` (adelanto 0 = posición; con velocidad y adelanto 0,7), `siguiente_turno`
  (rotación, saltar a los sin línea, nadie → espera), `instantes_de_salva` y `toca_salva`. Se valida rompiendo cada función.
- **Guion `t2_presagio`:** trigger, flecha clavada permanente e inofensiva, una sola vez, A0 por zona, S1.
- **Guion `t2_salvas`:** ⑪ (cámara lenta, aviso, voltereta que esquiva), ⑫ (salvas, G1, zoom), muerte y CP4. Romper: quitar
  el adelanto 0 de la primera salva, saltarse el indicador, hacer que la flecha golpee a los esqueletos.
- **Guion `t2_galeria`:** turnos, línea tapada, `grupo_derrotado`.
- Los guiones sin enemigos (`t2_recorrido`, `t2_limites`, `t2_exploracion`) apagan también a los arqueros.

## Riesgos

- Las flechas que bajan desde la galería (+8,5) pueden chocar con el muro de contención (remate a +0,6 m sobre la
  escalinata): el guion mide que llegan al caballero y, si no, se ajustan alturas o el puesto.
- La cámara lenta cambia `Engine.time_scale`: comprobar que no se pisa con el fogonazo de la cinemática (no coinciden).
- Rendimiento: tres arqueros más y flechas; correr `tutorial_rendimiento`.
- Lectura de las salvas con el zoom ×1,2: lo valida Álvaro jugando.

## Preguntas abiertas

- Ninguna. Valores por defecto ajustables en el juego: adelanto 0,7 y `retardo_entrada` 1 s.

## Historial

- 2026-12-15 — creada.
- 2026-12-15 — aprobada por Álvaro.
- 2026-12-15 — implementada (CA1–CA13 verdes con `pruebas.bat cambios`; CA14 lo valida Álvaro jugando). Desviaciones menores: la línea de tiro del modo turnos se traza a 0,5 m del suelo (la cápsula de un esqueleto no llega a 1 m); `salvas` se reinicia en cada `activar()`.
