# Estructura: personajes (`juego/scripts/personajes/`, salvo el jugador)

> La base `Personaje`, los enemigos, los NPC y el `Animador` común. El jugador y sus componentes están en
> [jugador](jugador.md). **Palabras clave:** personaje, enemigo, esqueleto, arquero, mago, vigilancia, sigilo, aldeano,
> deambulante, aliado, animador, AnimationTree, pisada, luz.

Jerarquía (máx. 3 niveles): `Personaje` → `Jugador` | `Enemigo` → `Esqueleto` | `Arquero` | `EsqueletoMago`;
`Personaje` → `Aldeano` | `Deambulante` | `Aliado`.

## Archivos

### `personaje.gd` — `Personaje` (CharacterBody3D)
Base de todo lo que anda con el muñeco articulado: modelo y `Animador`, orientación suave (`mirada`), empujes,
utilidades de dirección y esperas seguras al recargar la escena. Choca con **cápsula** (nunca cilindro).
- **Entrada:** `zona_en(p)` (pregunta al nivel activo, grupo `mapa`), `orientar()`, `girar_hacia()`, `direccion_hacia()`,
  `cubre(p, grados)`, `empujar()`, `empujar_a()`, `esperar(segundos)`, `paso_libre()`, `punto_de_paseo()`, `andar()`, `mover_sin_atascarse()`.

### `piezas.gd` — `Piezas` (RefCounted; funciones estáticas, sin dependencias)
Las piezas de un modelo fundido (`fundir-personajes`): `de_parte(modelo, "mano_R")`, `huesos()`, `armas_de()` (copias
sueltas para el suelo), `es_comun()`, `ruta_por_partes()` (filtros de `Animador`), `sin_hueso()` (lo que la silueta
esconde). En un modelo fundido las partes
son huesos y cada una deja un `BoneAttachment3D` con su nombre; escribir en él no mueve el hueso.

### `enemigo.gd` — `Enemigo` (extends `Personaje`; 728 l.)
Base de los esqueletos: vida, marcador, ojos que brillan, aturdimiento, muerte, rearme y revivir. Estados `REPOSO,
PERSEGUIR, ACECHO, ATAQUE, BLOQUEO, HERIDO, ATURDIDO, MUERTO, DORMIDO, GUION`; conducta desprevenida `ESTATICO` o
`VISTAZOS`. Las subclases sobrescriben `_clips_accion()`, `_vel_animacion()`, `_usa_guardia()`, `_comportamiento()`.
- **Exports clave:** `vida_maxima`, `rearmarse` (false desde el memorial), `jefe`, `reinicio_memorial`, `sigilo`,
  `conducta`, `semiangulo_vista`, `alcance_vista`, tiempos de vistazos.
- **Esperanza al morir (grupo «Esperanza»):** `suelta_esperanza` (false por defecto; la demo lo enciende por instancia),
  `prob_esperanza` (la fija cada escena de tipo), `cantidad_esperanza` (1), `cantidad_esperanza_jefe` (3). `_morir(sortea := true)`
  sortea en el acto con `EstadoJuego.sortear_esperanza()` y, con premio, crea `AparicionEsperanza`; `morir_ya()` llama a
  `_morir(false)`. `ultimo_suelo` (último punto con suelo bajo su centro) y `ha_parado()` los usa la aparición.
- **Señales:** `murio`, `alzado`, `alertado(motivo)`, `golpe_furtivo`.
- **Secciones:** «Para sobrescribir», «Sigilo» (`alertar()`, `ruido_en()`), «Bucle común», «Contrato golpeable»
  (`recibir_golpe()`, `aturdir()`), «Dormido, alzarse y guion» (`dormir()`, `alzarse()`, `morir_asomando()`, `guionizar()`,
  `reiniciar()`, `morir_ya()`, `revivir()`, `en_mi_zona()`).
- **Mecánicas:** [enemigos](../mecanicas/enemigos.md), [sigilo](../mecanicas/sigilo.md).

### `sorteo_esperanza.gd` — `SorteoEsperanza` (RefCounted, clase pura)
La regla del sorteo de esperanza al morir un enemigo: `hay_premio(sin_premio, probabilidad, tirada, jefe)` (premio si la
tirada < probabilidad, si es jefe o si ya van `MAX_SIN_PREMIO` = 4 muertes sin premio) y `contador_tras(sin_premio, premio)`.
- **Pruebas:** unitaria `prueba_estado`. **Mecánicas:** [curacion_y_esperanza](../mecanicas/curacion_y_esperanza.md).

### `aparicion_esperanza.gd` — `AparicionEsperanza` (Node3D; componente efímero de un enemigo con premio)
Espera a que el cuerpo pare (≥ 0,8 s, como mucho 2,5 s), busca dónde pisar y suelta la `LlamaEsperanza` (grande si vale > 1).
Cuelga del padre del enemigo, nunca del enemigo. Busca el suelo con rayos (no `is_on_floor()`); en foso o vacío, el punto
pisable más cercano (suelo debajo, ≥ 0,3 m del borde, sin veto de `suelo_seguro()` del nivel).
- **Entrada:** `iniciar(enemigo, valor)`; estáticas `punto_de_aparicion()`, `es_pisable()`, `suelo_bajo()`.
- **Pruebas:** guion `esperanza_enemigos`. **Mecánicas:** [curacion_y_esperanza](../mecanicas/curacion_y_esperanza.md).

### `esqueleto.gd` — `Esqueleto` (extends `Enemigo`; escenas `esqueleto.tscn`, `esqueleto_sin_escudo.tscn`)
Esqueleto de espada: persigue, acecha con el escudo alzado rodeando al caballero y ataca cuando hay brecha (solo uno a
la vez). Con escudo para de frente y hace parry al empezar a atacar. No salta ni sale de su zona.
- **Exports clave:** `con_escudo`, `parry_al_atacar`, `vista`, `correa`, `vel_persecucion`, `dist_acecho`,
  `alcance_ataque`, `cadencia`, `paciencia`, `angulo_escudo`, `avisa_con_sonido`.
- **Entrada:** `fotograma_ataque()`, `en_ventana_parry()`, `en_recuperacion()`, `guion_atacar()`, `reiniciar()`;
  «# --- Defensa»: `recibir_golpe()`.
- **Señales:** `ataque_empezado`, `golpe_resuelto(resultado)`, `parry_hecho`.
- **Flanqueo y grupo** (grupo de exports «Flanqueo y grupo»): `tactica` (`Esqueleto.Tactica`: `NINGUNA`, `FLANQUEAR`, `ACORRALAR`),
  `frontal`, `lado`, `dist_flanqueo`, `angulo_flanqueo`, `radio_llegada`, `vel_acorralar`, `radio_cerco`, `grupo_ataque`, `cadencia_grupo`; entrada en
  `_moverse()` (rama `_flanqueando()` → `_moverse_a_flanco()`; `ACORRALAR` cambia la velocidad de la rama de perseguir con `_avance_cerco()`) y `_puede_atacar()` (`_grupo_permite()`). Apagados por
  defecto: sin ellos, igual que antes.
- **Pruebas:** guiones `combate`, `contraparry`, `arena`; unitaria `prueba_combate`;
  guiones `t2_emboscada`, `t2_muerte_plaza`.
- **Mecánicas:** [enemigos](../mecanicas/enemigos.md), [defensa](../mecanicas/defensa.md).


### `vigia.gd` — `Vigia` (Node; componente de un `Esqueleto`), `partida_tabas.gd` — `PartidaTabas` (Node3D)
`Vigia`: al alertarse, el esqueleto corre por `ruta` a su `Cuerno` y lo toca en vez de pelear (`Esqueleto.vigia`,
`desplazar()`). **Entrada:** `disparar()`, `manda()`, `reiniciar()`, `avanzar()`; toca con `tocar_cuerno`, el cuerno en la
mano. `PartidaTabas`: dos jugadores sentados (`jugar_tabas*`), huesecillos que saltan; `jugando()`, `lanzamientos`.
**Pruebas:** guiones `t5_vigia`, `t5_cornisa`.

### `patrulla_carril.gd` — `PatrullaCarril` (Node; componente de un `Esqueleto`; `zona-troncos`)
Patrulla en una franja a lo largo de X: en fila (`hueco` sobre un centro que va y viene, compartido por quien
la lleva: `Fila`, reloj y alerta) y, si alguno de la fila ve al caballero, pelea sin salir de la franja (`Esqueleto.carril`, `Esqueleto._en_carril()`).
**Entrada:** puras `centro_en()`, `recortar()`, `pelea()`; `sitio()`, `recortar_velocidad()`; valores exportados.
**Pruebas:** unitaria `prueba_combate`, guiones `t5_troncos`, `t5_terraplen`.

### `armas_dejadas.gd` — `ArmasDejadas` (Node3D; hijo de un `Esqueleto`)
Manos libres para los gestos sin armas: `dejar()` esconde las de las manos y las pone en el suelo (`atrezo_esqueleto_v1`),
`tomar()` las devuelve; `cuerno()` da la pieza del atrezo. Lo usan `PartidaTabas`, `Vigia` y `Cuerno`.

### `marca_delatora.gd` — `MarcaDelatora` (Node3D; la crea un `Enemigo` con `delatable`)
La silueta de huesos de un dormido vista con la túnica (copia del modelo en la pose final de `caer_bocabajo`, sin armas ni
armadura, sombreador `arte/shaders/silueta_arcana.gdshader`). **Pruebas:** guion `t5_vigia`.

### `formacion_marcha.gd` — `FormacionMarcha` (RefCounted; funciones estáticas puras, `t5-ejercito`)
Reglas del bloque que marcha: `puestos()`, `en_mundo()`, `girar()`, `siguiente()` (ESPERA → AVISO → MARCHA → SUELTOS → REGRESO) e `interiores()` (los dos anillos). Lo aplica `Ejercito` (escenario). **Pruebas:** `prueba_formacion_marcha`.
- **Esqueleto en formación:** `en_formacion`, `paso_formacion`, `mirada_formacion` (`_en_formacion()`: se mueve como le dicen, sin decidir ni atacar) y `desnivel_max` (0,8 m; el ejército, 2).

### `formacion_muro.gd` — `FormacionMuro` (RefCounted, regla pura)
El muro de escudos del tramo 5 (`t5-muro-escudos`): `Estado` `ESPERA/AVANCE/FIRME/ROTO`, `activar()`, `avanzar()`, `golpes_dados()`, `revisar()` (rotura), `detras()`, `tope()`, `puestos_x()` (cerrar filas), `z_arqueros()`, `huida()`, `recomponer()`. La aplica `MuroEscudos` ([escenario_tramos](escenario_tramos.md)). Ganchos en los enemigos: `Esqueleto.puesto_formacion` (`_en_puesto_del_muro()`) y señal `quemado`, `Arquero.puesto_marcha`/`vel_marcha`/`sonido_tensar`, `DirectorDisparos.adelantar_salva()`, `Enemigo.curar_del_todo()`. **Pruebas:** `prueba_formacion_muro`, guiones `t5_muro_*`.

### `tactica_cerco.gd` — `TacticaCerco` (RefCounted; funciones estáticas puras, `esqueletos-segunda-mitad-descenso`)
El cerco del ejército sin motor: `angulo()` (respecto al eje caballero → ejército), `papeles()` (puntas y sus destinos),
`punto()` (a dónde va cada uno rodeando por fuera) y `puede_sumarse()` (segundo atacante). Lo aplican `Ejercito` (`_repartir()`,
`_envolver()`) y `Esqueleto` (`punto_cerco`, `_ir_al_cerco()`; `plazas_ataque`, `_hay_plaza()`). **Pruebas:**
`prueba_formacion_marcha`, guion `t5_ejercito_espada`.

### `tactica_flanqueo.gd` — `TacticaFlanqueo` (RefCounted; funciones estáticas puras)
Las reglas del flanqueo sin motor: dónde espera un flanqueador y si el grupo deja atacar.
- **Entrada:** `punto_de_flanco(caballero, frontal, lado, dist, angulo)` (en el plano x–z) y
  `grupo_permite(desde_ataque_de_companeros, cadencia)`. **Pruebas:** unitaria `prueba_combate`.
- **Mecánicas:** [enemigos](../mecanicas/enemigos.md).

### `arquero.gd` — `Arquero` (extends `Enemigo`; escena `arquero.tscn`)
No se mueve; si el caballero entra en su mitad (o, con `usar_mitad = false`, en su zona y dentro de su `alcance` si lo tiene, y con línea de tiro libre contra el escenario: `_linea_libre()`), se encara y dispara (`Flecha`) con
aviso (de perfil, ojos encendidos, suelta en el fotograma 15 de `disparar`). **Entrada:** `a_tiro()`, `disparar_a(punto)`
(el tiro de guion del presagio: flecha inofensiva y permanente), `tirar(adelanto, retardo)` (lo pide un
`DirectorDisparos`), `cancelar_tiro()` (también deshace el tiro que se está tensando y aún no ha soltado la flecha), `tirando()`. **Exports:** `usar_mitad`, `cadencia`, `alcance`, `vel_flecha`. **Estado:**
`bajo_director` (no dispara por su cuenta), `ultimo_t_vuelo`. **Señal:** `flecha_soltada(t_vuelo)`.
**Pruebas:** guiones `arquero`, `t2_salvas`, `t2_galeria`.

### `director_disparos.gd` — `DirectorDisparos` (Node)
Reparte los tiros de un grupo de tiradores (arqueros o magos: contrato `a_tiro()`, `tirar()`, `tirando()`, `cancelar_tiro()` de `Enemigo`). `registrar(a)`, `retrasar(s)`, `intervalo_actual()`, `activar(modo, espera, primera_sin_adelanto)`,
`pausar()`, `vivos()`. Modo `SALVA` (ojos a la vez, 0,15 s de desfase, una salva cada 3 s, adelanto 0,7) y modo `TURNOS` (uno
cada 2 s en total, rotando entre los vivos con la línea libre: rayo sobre `Capas.ENEMIGOS` a 0,5 m del suelo). Señales
`tiro_soltado(tirador)` y `grupo_derrotado`. **Exports:** `periodo`, `desfase`, `intervalo`, `intervalos_por_vivos`, `adelanto`.
**Pruebas:** guiones `t2_salvas`, `t2_galeria`, `t2_foso_devolver`, `t2_foso_muerte`. **Mecánicas:** [enemigos](../mecanicas/enemigos.md), [proyectiles](../mecanicas/proyectiles.md).

### `plan_disparos.gd` — `PlanDisparos` (RefCounted; funciones estáticas puras)
Las reglas del director sin motor. **Entrada:** `punto_de_mira(caballero, velocidad, t_vuelo, adelanto)`,
`instantes_de_salva(n, desfase)`, `toca_salva(desde_ultima, periodo)`, `siguiente_turno(vivos, con_linea, ultimo)`, `intervalo_por_vivos(vivos, tabla, defecto)`.
**Pruebas:** unitaria `prueba_planes`.

### `esqueleto_mago.gd` — `EsqueletoMago` (extends `Enemigo`; escena `esqueleto_mago.tscn`)
Sobre un pilar; con el caballero en su zona y alerta, conjura una bola (`BolaFuego.lanzar_hostil()`, fotograma 12 de
`conjurar`). 2 de vida. Bajo un `DirectorDisparos` conjura cuando se lo piden. **Exports:** `dano_bola`, `vel_bola`, `salva_el_borde` (desde una cornisa, la bola sale llana hasta pasar el canto: `_paso_sobre_el_borde()`; el mago del muro). **Entrada:** `a_tiro()`, `tirar()`, `cancelar_tiro()`, `guion_conjurar()` (gesto de cinemática, sin bola), `conjurando()` (está cargando y no ha soltado), `punto_conjuro()`. **Señales:** `bola_lanzada(bola)`. **Pruebas:** guiones `arena`, `bloqueo_fuego`, `t2_foso_devolver`.

### `luz_conjuro.gd` — `LuzConjuro` (OmniLight3D; componente de `EsqueletoMago`)
Luz violeta que sube mientras el mago carga y se apaga al soltar, cortarse o morir. Solo la llevan M1–M4 del foso (la pone
`SecuenciaFoso`). **Pruebas:** guion `t2_atmosfera`.

### `vigilancia.gd` — `Vigilancia` (RefCounted; componente de `Enemigo`)
Sigilo de un enemigo: qué ve y oye estando desprevenido, cuándo se alerta (y alerta a su zona) y cuándo se calma.
- **Entrada:** `vigilar(delta)`, `alertar(motivo)`, `zona_alerta()`, `calmar()`, `desactivar()`.
- **Pruebas:** guion `sigilo`. **Mecánicas:** [sigilo](../mecanicas/sigilo.md).

### `conducta_vistazos.gd` — `ConductaVistazos` (RefCounted; pura)
Reloj del vigía: BASE → AVISO → IDA → ALTERNA → VUELTA. **Entrada:** `avanzar()`, `mirada()`, `reiniciar()`.
**Pruebas:** unitaria `prueba_combate`.

### `aldeano.gd` — `Aldeano` (extends `Personaje`; doce escenas `aldeano_<tipo>.tscn`)
Estados `RUTINA, REVERENCIA, SUSTO, HUIDA, HERIDO, MUERTO, IR_A_PUESTO, TRABAJANDO, CHARLANDO, SALUDANDO`. Reverencia con coraza y susto con túnica (radio 3), huye al
primer golpe con los vecinos, muere con 2. Capa `NEUTRALES`.
- **Modelo:** no cuelga de huesos: es un árbol de partes (`torso` → `cabeza` → `sombrero`, `hombro_L` → `mano_L`…) con
  100–129 mallas sueltas de una superficie, animadas por parte; el esqueleto solo mueve la tela (4–6 mallas con piel).
  **Al importar se funden** (`arte/fundir_personaje.gd`, ver [arte](arte.md)): en el juego no hay nodos `torso`,
  `cabeza`…, sino huesos de `Huesos`. Se tiñe por instancia (`tinte_ropa`).
- **Fuera de pantalla** y en su rutina se anima a saltos, y lejos se queda quieto (`RitmoPersonajes`, `puede_abaratarse()`).
  Reaccionando, huyendo, herido o muerto, a ritmo completo.
- **Entrada:** «# --- Rutina y reacciones», «# --- Contrato golpeable» (`recibir_golpe()`).
- **Pruebas:** guion `poblado`. **Mecánicas:** [npc](../mecanicas/npc.md).

### `refugiado.gd` — `Refugiado` (extends `Personaje`; escena `refugiado.tscn`)
El niño del árbol hueco del tramo 5 (`t5-refugiado`): `ESCONDIDO → RECIBIENDO → AGRADECIENDO → HUYENDO`. No golpeable.
Anda por `ruta` sin colisión y desaparece fuera de cuadro (señal `se_fue`). **Entrada:** `_ofrecer()`, `_volar_llamita()`,
`_andar_ruta()`, `a_la_vista()`. **Pruebas:** guion `t5_refugiado`. **Mecánicas:** [npc](../mecanicas/npc.md).

### `deambulante.gd` — `Deambulante` (extends `Personaje`)
Personaje de exhibición que pasea por su zona (`PARADO`, `CAMINANDO`, `CORRIENDO`) y, si tiene `gestos`, hace alguno al pararse (`GESTO`); no recibe golpes ni se puede
fijar. Lo usan la realeza, la corte, el capitán (sala del trono) y el anciano Rume (poblado Rume).
- **Entrada:** `hacer_gesto(clip)`, `_parar()`, `_echar_a_andar()`.
- **Pruebas:** guion `poblado`. **Mecánicas:** [npc](../mecanicas/npc.md).

### `figurante.gd` — `Figurante` (extends `StaticBody3D`)
Personaje quieto que respira (`reposo` en bucle, con desfase al azar), para modelos sin clips de marcha: la mujer y el
artesano Rumes. **Pruebas:** guion `poblado_rume`. **Mecánicas:** [npc](../mecanicas/npc.md).

### Vida del poblado (tarea `mejorar-aldeanos`, en curso)
- `actividad_aldeano.gd` — `ActividadAldeano` (Resource): una cosa que se puede hacer (clip, fase, puesto que pide, duración, peso, fotograma del golpe).
- `perfil_aldeano.gd` — `PerfilAldeano` (Resource): un tipo de aldeano como dato (actividades, paseo, zancadas, rasgos de reacción); `de_fase()`.
- `plan_rutina.gd` — `PlanRutina` (RefCounted, puro): fases `TRABAJO → DESCANSO → COMIDA → CHARLA`, `elegir()` por peso, `reservar()`/`liberar()`/`libres_de()`, `buscar_pareja()`, `quien_habla()`. **Pruebas:** unitaria `prueba_planes`.
- `puesto.gd` — `Puesto` (Node3D, grupo `puestos`): marcador de escenario con `tipo` y `aforo`.
- `vida_aldea.gd` — `VidaAldea` (Node, grupo `vida_aldea`): reparte los puestos y empareja charlas. **Mecánicas:** [npc](../mecanicas/npc.md).

### `aliado.gd` — `Aliado` (extends `Personaje`; escena `aliado.tscn`)
El caballero aliado del tutorial (capa y penacho de `color_capa`, por override: azul noche en las ruinas, burdeos en K). Actor sin IA que mueven `SecuenciaRuinas` y `SecuenciaFoso`.
- **Entrada:** `guardia()`, `bloquear()`, `contraatacar()`, `morir()`, `enterrar()`, `centro_tendido()`; en el foso, `bajar_escudo()`, `alzar_escudo()`, `devolver()`, `herir()`, `derribar()`, `yacer()`.
- **Señales:** `tendido`. **Mecánicas:** [tutorial](../mecanicas/tutorial.md), [memorial](../mecanicas/memorial.md).

### `ritmo_personajes.gd` — `RitmoPersonajes` (Node; hijo interno de `Nivel` y `NivelPorTramos`; `solo-lo-que-se-ve`)
Recorre el grupo `personajes` y, a quien se deja (`Personaje.puede_abaratarse()`: enemigos fuera de combate, aldeanos en su rutina, deambulantes), lo anima a 8 Hz fuera de pantalla y lo deja quieto (sin física ni animación) a más de 40 m. `Personaje.ritmo` dice cómo va; `Enemigo.en_combate()`, quién está peleando. **Pruebas:** `prueba_planes`, guiones `poblado`, `t5_vigia`.

### `animador.gd` — `Animador` (RefCounted)
Monta y conduce el `AnimationTree` de cualquier personaje del muñeco: locomoción con mezcla continua (y lateral con
fijado; `zancadas`, metros por ciclo), marcha libre, capa de guardia, capa de brazos y clips de acción. Lee la fase de la marcha para los pasos.
- **Entrada:** `poner(clip, desde, fundido)`, `buscar()`, `soltar()`, `fotograma()`, `poner_brazos()`,
  `soltar_brazos()`, `cambiar_velocidades()`, `actualizar()`, `fase_marcha()`, `de_lado()`, `apoyos_cruzados()`.
- **A saltos:** con `intervalo` > 0 el árbol avanza cada tanto; capas y `fotograma()` siguen al día en cada `actualizar()`.
- **Señales:** `pisada(fuerte)`.
- **Pruebas:** unitaria `prueba_modelos`. **Mecánicas:** [movimiento](../mecanicas/movimiento.md), [sonido](../mecanicas/sonido.md).

### `luz_llama.gd` — `LuzLlama` (OmniLight3D)
Luz violeta que sigue al nodo `llama` del bastón del hechicero oscuro y oscila. **Mecánicas:** [npc](../mecanicas/npc.md).

### `mago_negro.gd` — `MagoNegro` (extiende `Enemigo`; escena `escenas/mago_negro.tscn`)
El jefe. Vuelo propio (`volar_a`, `despegar`, `posarse`, `retirarse_a`; `PlanVuelo`), bolas (`lanzar_bola`, `lanzar_rafaga`), `conjurar_grande`,
aturdimiento de la fase 1 (`aturdir_jefe`, `aturdido`), `derrotar(punto)`, `cancelar`, `reiniciar_jefe`. Su `recibir_golpe` reparte el daño con `FasesJefe`.
Aro naranja en el suelo (`AroSuelo`). **Entrar por:** `recibir_golpe`, `derrotar`, `_physics_process`. **Señales:** `herido`, `recuperado`, `ha_llegado`,
`bola_lanzada`, `rafaga_terminada`, `derrotado`, `vida_cambiada`, `fase_cambiada`, `sombrero_caido`. **Pruebas:** guiones `t3_fase1`, `t3_fase2`, `t3_fase4`.
**Herido flotando** (`pulido-tutorial`): `recibir_golpe` llama a `_encajar()` (clip `recibir_dano`, 18 fotogramas; solo con `_bucle_libre`, no aturdido ni derrotado). **Mecánicas:** [jefe_mago_negro](../mecanicas/jefe_mago_negro.md). Añadidos (`t3-ritual-fase1`): `reposar`, `manotazo`, `punto_baston` (mano derecha + 0,7 m: de ahí sale el hilo de resurrección); (`t3-fases-vuelo`): `quitar_bolas()` (las suyas, al cambiar de fase).

### `fases_jefe.gd` — `FasesJefe` (RefCounted, pura)
Vida de un jefe repartida en fases de 10 y daño por tipo de golpe (`golpear(tipo, id_rafaga, dano_otro)`), tope de 5 por aturdimiento, `restaurar`, `reiniciar`.
**Pruebas:** unitaria `prueba_jefe` (el archivo `juego/pruebas/unitarias/prueba_jefe.gd`).

### `cuentas_resurreccion.gd` — `CuentasResurreccion` (RefCounted, pura)
Las cuentas de los esqueletos caídos del jefe: `alta`, `avanzar(delta)` (devuelve quién saca el hilo y quién se pone en pie), `herir_jefe()` (todo a 0), `pausar`, `vaciar`. `alta(id, total, hilo_antes)` (duración propia por id), `alta_sorteada(id, rng, min, max, factor, hilo_antes)` (sorteo con separación mínima de 1 s), `total_de`; `t_en_pie` 10 s, `t_hilo` 8,5 s.
**Pruebas:** unitaria `prueba_estado`.

### `plan_escolta.gd` — `PlanEscolta` (pura, estática)
`punto(mago, caballero, lado)` (dónde se pone cada escolta) y `pelea(mago, caballero)` (¿a menos de 4,5 m?). **Pruebas:** unitaria `prueba_planes`.

### `escolta_mago.gd` — `EscoltaMago` (Node)
Componente de un `Esqueleto` escolta del jefe: cada fotograma le cambia el puesto al de `PlanEscolta` y le ancla la correa al mago (`vel_regreso`, `correa` 4,5 m). **Pruebas:** `t3_fase1`.

### `plan_vuelo.gd` — `PlanVuelo` (pura, estática)
`suavizado(s)`, `posicion(desde, hasta, s, lado)` (arco lateral y subida) y `clip_para(dir, vel, actual)` (qué clip `flotar_*` toca, con histéresis).
**Pruebas:** unitaria `prueba_planes`.

### `plan_esquinas.gd` — `PlanEsquinas` (RefCounted, sin motor)
Qué esquina toca al jefe en las fases de vuelo: `siguiente(en_orden, caballero, azar)` (en orden —la primera, la más alejada— o al
azar sin repetir; se salta la que tenga al caballero a menos de `salto` = 4 m), `mas_lejana()`, `es_diagonal(a, b)`.
**Pruebas:** unitaria `prueba_planes`; la usan `MuestraMagoNegro` y `FasesVueloMago`.

El campo `Enemigo.alcance_fijado` (0 = el del caballero) lo usa `Fijador.alcance_de(e)`.
