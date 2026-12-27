# Enemigos — mecánica

> Los esqueletos: de espada (con y sin escudo), arquero y mago. Cómo persiguen, acechan, atacan, mueren y vuelven.
> **Palabras clave:** esqueleto, enemigo, arquero, mago, sin escudo, IA, perseguir, acecho, rodear, brecha, paciencia,
> correa, zona, muerte, desmoronarse, rearme, revivir, reiniciar, dormido, alzarse, jefe, flanquear, flanco, emboscada, cerco, envolver, rodearte,
> cadencia de grupo, director de disparos, salva, turnos, adelanto, vigía, cuerno, alarma, tabas, delatable, lejanos,
> ejército, formación, marcha, patrulla, franja, carril.

## Qué hace (para el jugador)
- **Esqueleto de espada:** lejos, persigue con el escudo bajado (más lento que el caballero corriendo); cerca, **acecha**
  con el escudo alzado rodeándole y espera una brecha: acaba de parar un golpe, el caballero se recupera de un ataque o
  una voltereta, le da la espalda o se le acaba la paciencia. Solo ataca uno a la vez. Gira despacio en guardia: rodar
  a su espalda funciona. No salta (se para en los bordes). Con escudo, hace parry al empezar a atacar ([defensa](defensa.md)).
- **Sin escudo:** igual, pero nunca se cubre; tras atacar queda quieto un momento (la ventana para castigarle).
- **Acorralar (`pulido-tutorial`, plaza):** `tactica = ACORRALAR`: perseguir a `vel_acorralar` (0,8 m/s) y, a ≤ `radio_cerco` (3 m) de su `ancla_correa`, no avanzar hacia dentro; así tres esqueletos en las salidas cierran el cerco despacio.
- **Flanqueo y grupo (tutorial, plaza):** un esqueleto con `tactica = FLANQUEAR` y un compañero `frontal` va a un punto a
  2,2 m del caballero y ±90° del eje caballero–frontal (uno a cada lado) y acecha desde ahí; el punto se recalcula cada
  fotograma y sale de él a 2,3 m/s, así que si el caballero retrocede se quedan atrás y acaban delante. Los del mismo
  `grupo_ataque` esperan 0,9 s entre el inicio de sus ataques; sigue atacando solo uno a la vez.
- **El ejército (tramo 5, `t5-ejercito`):** dieciséis sin escudo en dos filas (≈ 9 m) en la explanada, quietos y con los ojos casi
  apagados. Al cruzar z = 101 encienden los ojos, golpean el suelo (1,2 s) y marchan a 1,6 m/s girando a ≤ 25°/s; rompen
  filas a 6 m, o si hieren a uno, y **le rodean** (`TacticaCerco`): 4 por cada extremo van por fuera a sus costados y espalda (se cierran a 1,8 m; sus bajas no se reponen) y 8 le encaran (4 a 1,4 m, el resto a 2,8). **Hasta dos tajos a la vez**, el segundo desde ≥ 90° y 0,5 s después (con la gracia de 0,9 s del caballero, solo hiere si el primero se paró o se esquivó). Si el
  caballero sale de la zona 1,5 s, vuelven a formar (con su daño). Morir los devuelve; vencidos todos, no vuelven
  nunca. `Ejercito`, `FormacionMarcha`.
- **Patrulla en franja** (tramo 5, campo de los troncos): cuatro con escudo en fila van y vienen; si uno te ve (≤ 4 m) acuden los cuatro, sin salir de su franja ([troncos_rodantes](troncos_rodantes.md), `PatrullaCarril`).
- **Arquero:** no se mueve (salvo la marcha guionizada de A1–A3 a su línea); dispara con aviso si el caballero entra en su mitad del escenario o dentro de su `alcance`, y solo con **línea de tiro libre** (sin escenario entre su mano y el caballero: el borde de la repisa le tapa a quien sube por la rampa y entonces espera, en vez de clavar flechas en el parapeto) ([proyectiles](proyectiles.md)). En el tutorial 02 manda su zona y los arqueros son A1–A3 (la repisa de arriba de la rampa no tiene ninguno: son dos esqueletos con espada), bajo un **director de disparos**: **salva** (los tres encienden los ojos a la vez y sueltan con 0,15 s de desfase, una salva cada 3 s, con adelanto 0,7 de la velocidad del caballero; la primera, sin adelanto) o **turnos** (uno cada 2 s en total, rotando; si otro esqueleto tapa la línea, ese turno pasa o espera; en la galería, salvas si el caballero está a menos de 9 m de la línea). Una salva hiere con un solo rombo como mucho (gracia de 0,9 s del caballero). Las flechas atraviesan a los esqueletos.
- **Muro de escudos (tramo 5, `t5-muro-escudos`):** tres escudos en línea y cuatro arqueros detrás. Al acercarse (z = 32) golpean los escudos tres veces y avanzan hasta tapar la garganta; no se cruza mientras los tres sigan en pie y en guardia. Salva cada 3 s (cada bola que les da adelanta otra); al caer uno cierran filas; el muro se rompe con un solo escudo, sin arqueros o con el caballero detrás, y entonces pelean como siempre (arqueros por turnos si está a < 3 m). Se gana con la estocada, con el fuego, con el tronco de 3 m o por la senda alta. Si el caballero huye ≥ 1,5 s, los vivos se curan y vuelven. Regla en `FormacionMuro`, nodo `MuroEscudos`; números: `FormacionMuro.z_ini/z_fin/z_activar/vel_avance/t_golpes/t_huida/distancia_arqueros`, `MuroEscudos.dist_encima/zoom/t_cerrar/tope_holgura`.
- **Mago del muro** (`esqueletos-segunda-mitad-descenso`): al final de la senda alta, su bola cae a mitad de cada salva (sin salvas, cada 3 s). No cuenta para romper el muro; muerto sigue muerto al huir. Se sube a por él. Desde la cornisa, si la línea recta se queda en su borde, la bola sale llana hasta pasarlo y entonces baja (`EsqueletoMago.salva_el_borde`, `BolaFuego.doblar_en()`); sigue yendo a donde estabas al soltarla.
- **Vigía y cuerno** (tramo 5): al alertarse, o al cruzar la boca de la barranquera, no pelea: respingo de 0,3 s, corre a
  2,6 m/s al cuerno, deja las armas en el suelo y lo toca en 0,8 s (girado hacia el corrillo); entonces se alzan a la vez sus tres dormidos y él pelea como los demás. Si le
  hieren tropieza y sigue; un golpe mientras toca corta el toque. Muerto antes, los dormidos siguen dormidos.
  Corriendo se le alcanza; trotando, no.
- **Las tabas** (tramo 5): dos sin escudo, distraídos ([sigilo](sigilo.md)), lanzan huesecillos cada 3–5 s.
- **Dormidos delatables:** con la túnica, a 12 m o menos, se ve su silueta tumbada bajo tierra (solo los marcados; los
  de otros tramos, no). Ver [vista_arcana](vista_arcana.md).
- **Lejanos en reposo** (tramo 5): a más de 40 m, sin física ni animación; vuelven a menos de 38 m.
- **Mago:** sobre un pilar; conjura bolas de fuego con aviso. 2 de vida.
- **El vado (tramo 5):** dos magos en la orilla norte, por turnos (una bola cada 2,6 s en total), y uno con escudo al final de las piedras que no cruza. Empiezan al pasar z = 76 y callan al salir de la zona; cámara de lejos y desplazada hacia los magos. Tiran aunque el del escudo esté en medio (otro mago sí tapa) y su fuego les hiere. Los tres sortean esperanza.
- **Al agua:** el enemigo que cae por debajo de la cota de rescate del nivel (en el vado, +1,5; en el resto, −6) se desmorona; su llamita sale en la orilla.
- **Zonas:** solo actúan dentro de la suya; **nadie sigue al caballero por un pasillo** (vuelve a su puesto).
- **Vida y muerte:** 3 golpes (el mago, 2). Al morir caen bocabajo, se desmoronan y quedan bajo tierra; **no se rearman
  solos**: vuelven con el reinicio del mundo (al descansar en un memorial o al morir el caballero; salvo jefes, lacayos y los de la zona de un memorial formado).
- Empiezan **desprevenidos** en la demo ([sigilo](sigilo.md)). En el tutorial pueden estar **dormidos** (enterrados
  hasta alzarse) o bajo **guion**.
- Ojos que brillan más al preparar un ataque; marcador de vida.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Vida | 3 (mago 2) | `Enemigo.vida_maxima` |
| Vista para perseguir / correa desde su puesto | 7 m / 10 m | `Esqueleto.vista`, `correa` |
| Velocidad de persecución | 2,3 m/s (el caballero corre a 3,8) | `Esqueleto.vel_persecucion` |
| Acecho: distancia, velocidad, giro en guardia | 1,4 m, 0,8 m/s, 1,2 rad/s (≈ 70°/s) | `Esqueleto.dist_acecho`, `vel_acecho`, `giro_guardia` |
| Alcance y cadencia de ataque | 1,9 m, ≥ 1 s entre ataques | `Esqueleto.alcance_ataque`, `cadencia` |
| Paciencia antes de atacar igualmente | 1,8–3,2 s | `Esqueleto.paciencia` |
| Recuperación tras atacar (sin escudo) | 0,5 s | `Esqueleto.t_recuperacion` |
| Arco del escudo | ±75° | `Esqueleto.angulo_escudo` |
| Rearmarse solo | no (por defecto) | `Enemigo.rearmarse` |
| Alzarse (dormido) | 1,5 s | `Enemigo.t_alzarse` |
| Flanqueo: distancia, ángulo, llegada, tiempo máximo buscándolo | 2,2 m, 90°, 0,4 m, 5 s | `Esqueleto.dist_flanqueo`, `angulo_flanqueo`, `radio_llegada`, `T_FLANCO_MAX` |
| Cadencia de grupo | 0,9 s (sin grupo: nada). Se mide entre inicios; como el turno es único y un tajo dura ≈ 1 s, un valor menor no tiene efecto | `Esqueleto.cadencia_grupo`, `grupo_ataque`, `_turno` |
| Ejército | 16, vida 3, vista y correa 22 m, `grupo_ataque = ejercito`, cadencia 0,5, paciencia 0–0,3, encuadre lejos ×1,35, giro 25°/s, hueco mínimo 0,8 m | `Ejercito` (`@export`: `cuantos`, `zoom`, `vel_giro`, `hueco_minimo`) |
| Cerco | 4 por punta a 100/123/147/170°, viaje a 3 m, cierre a 1,8 m, 2,5 m/s, eje ≤ 40°/s; 2 plazas a ≥ 90° | `Ejercito` (`por_ala`, `angulos_ala`, `radio_viaje`, `radio_cierre`, `vel_envolver`, `giro_eje`, `plazas_ataque`, `separacion_ataque`) |
| Mago del muro | 2 de vida; 1,5 s tras la salva; sin salvas, cada 3 s | `MuroEscudos.t_bola_tras_salva`, `periodo_mago` |
| Vado: cadencia total, primera bola, tras un rescate | 2,6 s, 1,0 s, 1,5 s | `EncuentroVado.cadencia`, `t_primera_bola`, `t_espera_rescate` |
| Salva: periodo, desfase, adelanto | 3,0 s, 0,15 s, 0,7 | `DirectorDisparos.periodo`, `desfase`, `adelanto` |
| Vigía: velocidad / respingo / toque | 2,6 m/s / 0,3 s / 0,8 s | `Vigia.velocidad`, `t_respingo`, `t_tocar` |
| Vista y correa de los alzados por el cuerno | 12 m | `EncuentrosDescenso.VISTA_ALZADOS` |
| Tabas: intervalo | 3–5 s | `PartidaTabas.intervalo` |
| Lejanos: se paran / vuelven | > 40 m / < 38 m | `ReglasActivacion.DORMIR_PERSONAJE`, `DESPERTAR_PERSONAJE` (solo desprevenidos o dormidos) |
| Turnos: intervalo en total | 2,0 s, o por tiradores vivos (magos del foso: 1,8 / 2,0 / 2,4 s con 1 / 2 / 3) | `DirectorDisparos.intervalo`, `intervalos_por_vivos` |

## Cómo está hecho
- `Enemigo` (base, estados `REPOSO, PERSEGUIR, ACECHO, ATAQUE, BLOQUEO, HERIDO, ATURDIDO, MUERTO, DORMIDO, GUION`) y
  subclases que sobrescriben `_comportamiento()` y compañía. `Vigilancia` es su componente de sigilo.
- Zona: `Enemigo.en_mi_zona()` con `Personaje.zona_en()` (nivel activo, grupo `mapa`).
- Muerte: todas pasan por `Enemigo._morir()` (golpe, daño a través del escudo, `morir_ya()` de los guiones y caer por
  debajo de y = −6 m), que emite `murio` en ese instante: el cuerpo aún puede resbalar por el empuje, y en una caída
  ya está en el vacío.
- Esperanza: al morir sortean si `suelta_esperanza` (13 de la demo; `morir_ya()` no): [curacion_y_esperanza](curacion_y_esperanza.md).
- Reinicio: `Enemigo.reiniciar()` (vivos a su puesto con vida llena), `revivir()` (los muertos vuelven) y `volver_a_dormir()` (los que empiezan bajo tierra); los llama `ReinicioMundo` y los encuentros del tutorial (`reiniciar_mundo()`).
  `reinicio_memorial = false` = «lo reinicia su encuentro» (tutorial) o lacayo de jefe.
- Escenas: `esqueleto.tscn`, `esqueleto_sin_escudo.tscn` (`con_escudo = false`), `arquero.tscn`, `esqueleto_mago.tscn`.
- Archivos: [personajes](../estructura/personajes.md), [escenas](../estructura/escenas.md).

## Pruebas
- Guiones `combate`, `contraparry`, `arena`, `arquero`, `zonas`, `sigilo`, `tutorial_memorial`, `t5_vado`.
- Muro de escudos: unitaria `prueba_formacion_muro`, guiones `t5_muro_estocada`, `t5_muro_fuego`, `t5_muro_tronco`, `t5_muro_senda`.
- Unitarias `prueba_combate`, `prueba_planes`; guiones del santuario `t2_emboscada`, `t2_muerte_plaza`, `t2_salvas`, `t2_galeria`; del tramo 5, `t5_cornisa` y `t5_vigia`.

## Relacionadas
- [defensa](defensa.md), [sigilo](sigilo.md), [proyectiles](proyectiles.md), [niveles_demo](niveles_demo.md) (dónde está cada uno),
  [memorial](memorial.md), [vida_muerte_reaparicion](vida_muerte_reaparicion.md).
- [jefe_mago_negro](jefe_mago_negro.md): el primer jefe (extiende `Enemigo` pero vuela); fijado a 20 m con `Enemigo.alcance_fijado`.

## Historia
- Tarea `mejora-esqueletos`: parry al atacar y entradas por la espalda. Tarea `sigilo`: desprevenidos.
  Tarea `mecanica-memorial`: no se rearman solos.
- Tarea `t2-emboscada`: táctica `FLANQUEAR` y cadencia de grupo (los combates del santuario: [tutorial](tutorial.md)).
- Tarea `t2-arqueros`: `DirectorDisparos` (salva y turnos), E1/E2 (repisa), S1, G1, G2 y G3 (se alza detrás del caballero en la galería) del santuario ([tutorial](tutorial.md)).
- Tarea `t2-sala-foso`: el director sirve a arqueros y magos (contrato de tirador en `Enemigo`); los magos de la sala del foso.
- Tarea `esperanza-enemigos`: sorteo de esperanza al morir (`suelta_esperanza`, `prob_esperanza`; `morir_ya()` no sortea).
- Tarea `t3-fases-vuelo`: en la fase 4 del jefe los nueve se alzan a la vez en el corro (`LacayosMago.alzar_en_corro`) y L4 y L5 acosan; L6–L9 tiran solo en el hueco entre ráfagas del jefe (el director se bloquea fuera de él; intervalo `intervalo_tiro_f4`).
- Tarea `t3-ritual-fase1`: `Enemigo.alzarse_de_huesos()` / `cancelar_alzarse()` / `restablecer()` (resurrección del jefe, cancelable; un cancelado queda DORMIDO bajo tierra), `Esqueleto.vel_regreso`, `DirectorDisparos.bloqueado`; los nueve del jefe: [jefe_mago_negro](jefe_mago_negro.md).
- Tarea `troncos-rodantes`: el campo de los troncos del tramo 5 (dos leñeros que no persiguen hasta sacar la espada, dos arqueros por turnos, uno con escudo): [troncos_rodantes](troncos_rodantes.md).
- Tarea `muerte-souls`: `volver_a_dormir()`; el reinicio es del mundo entero (`ReinicioMundo`), no de la zona de la muerte.
- Tarea `t5-tabas-vigia`: los seis primeros del tramo 5, `Vigia` + `Cuerno`, dormidos delatables y reposo de lejanos.
- Tarea `t5-zarzal`: dos dormidos bajo las zarzas, que mueren asomando si se quema la suya antes de estar de pie
  ([zarzas_y_tablones](zarzas_y_tablones.md)). Un empujón puede tirar a un esqueleto al hoyo; allí se queda.

- Tarea `zona-troncos`: patrulla en franja (`PatrullaCarril`).
- Tarea `t5-vado`: el vado (`EncuentroVado`), `DirectorDisparos.no_tapan` y la muerte al agua.
- Tarea `t5-muro-escudos`: el muro de escudos del tramo 5 con su tronco.
- Tarea `esqueletos-segunda-mitad-descenso`: ejército de 16 que rodea con dos atacantes y mago en el muro.

## Más detalle
- `docs/esqueleto.md`, «Comportamiento en la demo», «Esqueleto sin escudo», «Esqueleto mago», «Zonas».
- Tarea `t3-fases-vuelo` (ajuste): en la cámara de la llama ya no hay arqueros (L6 y L7 son magos esqueleto: la flecha no se veía venir a esa distancia). Las bolas de los magos esqueleto y del jefe tienen fuego amigo: quitan 2 de vida a los esqueletos que rozan o que pilla su explosión.
