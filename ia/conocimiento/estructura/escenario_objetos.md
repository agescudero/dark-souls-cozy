# Estructura: escenario — objetos (`juego/scripts/escenario/`, parte de objetos)

> Objetos que se colocan en un nivel y reaccionan al caballero. **Palabras clave:** rompible, vasija, caja, trozos,
> moneda, oro, llamita, esperanza, montón, reinicio del mundo, interactuable, recoger, brillo, memorial, túmulo, cuerpo caído, cadáver, estatua, diosa, antorcha, drazgo, kit, arco, columna, monumental, grabado, círculo ritual, pila ritual, media columna.

Regla común: lo que se recoge o se activa se mide **por distancia, sin `Area3D`** (radio exacto).

## Archivos

### `destructible.gd` — `Destructible` (StaticBody3D)
Vasija o caja modelada por código en `_ready`; con golpes suficientes se sustituye por trozos con física. Campo `oro`:
monedas que suelta (0 en la demo). Al romperse se oculta (ya no se borra) y `reiniciar_mundo()` la devuelve entera (grupo `reiniciables`).
- **Entrada:** `recibir_golpe()`, `vestir(malla)`, `reiniciar_mundo()`. **Pruebas:** guiones `carrera`, `tutorial_combate1`, `memoria`.
- **Mecánicas:** [objetos_y_oro](../mecanicas/objetos_y_oro.md).

### `moneda_oro.gd` — `MonedaOro` (Node3D)
Salta en arco, rebota y queda tumbada con un destello; se recoge **pisándola** (sin imán) y suma a `EstadoJuego`.
- **Entrada:** `soltar(padre, pos, empuje, n)` (estática), `lanzar()`, `esta_en_suelo()`, `esta_recogida()`.
- **Señales:** `recogida(valor)`. **Pruebas:** guion `tutorial_combate1`.

### `llama_esperanza.gd` — `LlamaEsperanza` (Node3D; escena `escenas/llama_esperanza.tscn`)
Llamita blanca que flota; con el caballero cerca vuela hacia él y se recoge (suma esperanza, tintineo, luz, vibración).
El blanco puro es solo de la esperanza: estas llamitas y las antorchas de la diosa.
- **Entrada:** `punto_llama()`, `esta_recogida()`; `crear_llama(energia, alcance)` (estática): solo el aspecto de la
  llama blanca, que comparte con `EstatuaDiosa`; `soltar(padre, pos, valor, alcance, energia)` (estática): la deja en el
  suelo, hija de «padre»; `soltar_monton(padre, pos, valor)` (estática): el montón de la muerte (grande, `es_monton`, grupo `montones`: al recogerlo cobra del registro de `EstadoJuego`, suena `esperanza_recuperada` y sale el mensaje) (la usan `TutorialCombate`, `TramoRuinasCombates`, `SecuenciaFoso` y `AparicionEsperanza`); variante grande de los jefes: `escala_base` = `ESCALA_GRANDE` (1,7) con `ALCANCE_GRANDE` (5 m) y `ENERGIA_GRANDE` (1,8); `volar_a(objetivo, duracion, altura_arco)`: cruza en arco hasta el caballero y se recoge sola. **Señales:** `recogida(valor)`.
- **Mecánicas:** [curacion_y_esperanza](../mecanicas/curacion_y_esperanza.md).

### `estatua_diosa.gd` — `EstatuaDiosa` (StaticBody3D; escena `escenas/estatua_diosa.tscn`)
Estatua recurrente de la diosa (la esperanza). Sólida y decorativa: no se usa, no se rompe ni da esperanza. Frente: +Z;
mejor colocada de forma que la cámara la vea desde su derecha (desde la izquierda, el ala queda de canto). Su piedra (`piedra_tallada.gdshader`, que incluye `no_tapar.gdshaderinc`) se vuelve casi transparente cuando tapa al caballero.
- **Entrada:** `encendida` (exportada; se puede cambiar en marcha): llama blanca y luz en las dos antorchas.
- **Ajustes:** `escala_llama`, `alto_llama`, `energia_luz`, `alcance_luz`, `tono` (< 1, piedra más oscura) y
  `radio_hueco` (a qué distancia del caballero se desvanece; las del santuario usan 0,85 y 1,2 m, ver
  `DesviosRuinas`); piedra en `COLOR_OSCURO`, `COLOR_CLARO`, `SOMBRA`.
- **Variante con musgo (Elanda):** `escenas/estatua_elanda_musgo.tscn`, con `tono`, `musgo_pintado`, `grietas_extra`.
- **Material:** `vestir(raiz, tono, musgo, grietas, hueco)` (estática; piedra, sombra o hiedra según el nombre de la
  malla).
- **Pruebas:** unitaria `prueba_modelos`; guion . **Mecánicas:** [acabado_visual](../mecanicas/acabado_visual.md).

### `estatua_rota.gd` — `EstatuaRota` (StaticBody3D; escena `escenas/estatua_elanda_rota.tscn`)
Elanda partida por la cintura, con los trozos caídos. Decorativa. Son E2 y E3 del santuario (`DesviosRuinas.ROTAS`).
- **Entradas:** `con_trozos`; `trozo(nombre) -> Node3D` (copia suelta de `TROZOS`, con material y choque si es `SOLIDOS`).
- **Pruebas:** unitaria `prueba_modelos`.

### `interactuable.gd` — `Interactuable` (Node3D)
Algo que se activa con Y / E cuando está cerca y delante; muestra su aviso flotante. Qué pasa lo decide quien escucha.
- **Entrada:** `activar(quien)`, `elegir()` y `indice_elegido()` (estáticas). **Señales:** `interactuado(quien)`.
- **Mecánicas:** [objetos_y_oro](../mecanicas/objetos_y_oro.md).

### `brillo_usable.gd` — `BrilloUsable` (Node)
«Lo que brilla se puede usar»: destello periódico sobre las mallas del padre. **Entrada:** `brillo()`.

### `reinicio_mundo.gd` — `ReinicioMundo` (RefCounted; estático), `reglas_reinicio.gd` — `ReglasReinicio` (pura) y `monton_esperanza.gd` — `MontonEsperanza` (estático)
Tarea `muerte-souls`. `ReinicioMundo.ejecutar(arbol)`: con la pantalla en negro (al morir y al descansar), devuelve los enemigos que dicta
`ReglasReinicio.se_reinicia(jefe, reinicio_memorial, zona, zonas_con_memorial)` a su puesto, borra proyectiles, llamitas
soltadas por enemigos y monedas sin recoger, y llama `reiniciar_mundo()` a todo el grupo `reiniciables` (`Destructible` y
cada encuentro del tutorial y del jefe). `MontonEsperanza.sincronizar(arbol)` pone o quita el nodo del montón según el
registro de `EstadoJuego.monton`.
- **Entrada:** `ReinicioMundo.ejecutar()`, `se_reinicia()`, `zona_protegida()`, `zonas_con_memorial()`, `toca_soltar_fija()`
  (llamitas fijas: una vez por partida), constantes `GRUPO` y `META_SUELTA`; `ReglasReinicio.se_reinicia()`,
  `monton_al_morir()`, `ESPERANZA_AL_REAPARECER`; `MontonEsperanza.sincronizar()`, `escena_actual()`.
- **Pruebas:** unitarias `prueba_estado`; guiones `muerte_souls`, `tutorial_muerte`.
- **Mecánicas:** [vida_muerte_reaparicion](../mecanicas/vida_muerte_reaparicion.md).

### `memorial.gd` — `Memorial` (Node3D) y `reglas_memorial.gd` — `ReglasMemorial` (RefCounted; pura)
`Memorial`: el ritual sobre un caído y el túmulo (formar, descansar, fijar el punto de reaparición y reiniciar el mundo).
`ReglasMemorial`: cuándo se puede usar, dónde se arrodilla y reaparece, hacia dónde mira el túmulo.
- **Entrada:** `Memorial.transform_sobre()`, `esta_formado()`, `vivos_en_zona()`, `punto_reaparicion()`, `usar()`
  (sección «Ritual»), `zona()`; `ReglasMemorial.puede_usarse()`,
  `puesto()`, `puesto_formar()`, `frente_tumulo()`, `punto_reaparicion()`.
- **Señales:** `formado`, `descansado`, `ritual_terminado`.
- **Pruebas:** unitaria `prueba_estado`; guiones `tutorial_memorial`.
- **Mecánicas:** [memorial](../mecanicas/memorial.md).

### `cuerpo_caido.gd` — `CuerpoCaido` (Node3D)
Un caballero de la compañía caída: tendido (fotograma 39 de `caer_bocabajo`) o sentado (`pose`), con materiales
apagados (instancia `caido`) y armas rotas al lado. Gira huesos para sentarse y mide la caja por la meta `cajas`. Sólido (caja de silueta en `Capas.ESCENARIO`).
- **Entrada:** `caja_silueta()`, `crear_colision()`, `apagado(material)`, `armas_enteras()` (estáticas), `color_capa()`.
  `tinte_capa` (exportado): color propio de capa y penacho, sin apagar (el verde del tramo 5).
- **Pruebas:** guiones `tutorial_combate1`, `tutorial_decorado`. **Mecánicas:** [tutorial](../mecanicas/tutorial.md), [memorial](../mecanicas/memorial.md).

### `ejercito.gd` — `Ejercito` (Node3D, grupo `reiniciables`; hijo de `TramoDescenso`, `t5-ejercito`)
Los dieciséis espadachines de la explanada, el caído ocre, sus dos `MontonHuesos`, el haz de luna y el memorial `ejercito`. Aplica `FormacionMarcha` y, sueltos, el cerco (`TacticaCerco`: `_repartir()`, `_envolver()`); vencidos (`EstadoJuego.ejercito_vencido`) no se crean ni reviven. **Entrada:** `reiniciar_mundo()`, `_entrar()`, `_marchar()`, `_romper()`, `_recompactar()`, `apagar()`. **Pruebas:** guiones `t5_ejercito_*`.
### `monton_huesos.gd` — `MontonHuesos` (Node3D)
Trozos del esqueleto tirados por el suelo (decorado, sin colisión), recortados por hueso de sus mallas fundidas.

### `kit_drazgo.gd` — `KitDrazgo` (RefCounted)
El kit de arquitectura drazga (`docs/drazgos.md`): 39 piezas en rejilla de 1 m, con el acabado y un choque simple. Siete
  son las del **sello** del tutorial 04 (`kit-drazgo-sello`): `cristal_drazgo` (0,75 m, origen en su centro: `"centrado"`;
  sin choque, lo pondrá `CristalDrazgo`), `pedestal_alto` (plinto de 2,4 × 2,4 × 1,3 m + columna de radio 0,35 hasta
  3 m; nodo `Cristal` a 3,6 m), `puerta_losa_grande` (7,6 × 5,4 m en total; nodos `Marco`, `Losa`, `SelloIzq`,
  `SelloDer` y `CentroSello`; dos cuerpos de choque: `Choque` el marco y `ChoqueLosa` la losa de 6 × 4,5 × 0,8),
  `relieve_baston` (panel que se cuelga de un muro, sin choque) y `balaustrada_entera_2`, `_huecos_2` (hueco de 0,8 m
  por donde se pasa) y `_caida_2` (planta 2 × 0,7, sin choque). Once son las **monumentales** de la cámara del jefe (`kit-drazgo-camara`): `muro_monumental_4/2` (5 m, campo liso
  rehundido con la base a 0,95 m y nodo `Hueco` en el centro de su base), cinco grabados `grabado_g1_ofrenda`,
  `g2_vigilia`, `g3_diosa_luna`, `g4_sombra`, `g5_ultima_llama` (sin choque; origen en el centro de la base del campo:
  se cuelgan del `Hueco`), `contrafuerte_monumental` (5,4 m), `media_columna` (origen en el centro de su planta de
  0,9 × 0,45: la espalda, a ras de muro) y `pila_ritual` (nodo `Fuego`); y `circulo_ritual`, el suelo (pisable, sin
  choque, 2 cm).
- **Entrada:** `crear(id)` (estática: modelo + `Choque` y, si lleva `cajas_losa`, `ChoqueLosa`), `material(nombre,
  pisable)`, `PIEZAS` (planta, alto, triángulos y choque), `PIEDRAS` (colores), `CRISTALES` (cobalto del cristal y del
  sello: `liso.gdshader` con color y emisión; nada blanco; ojo, `material()` cachea por nombre: quien apague una mitad
  del sello debe duplicar el material). **Pruebas:** unitaria `prueba_kit_drazgo`; guion `muestra_drazgo`.

### `muestra_drazgo.gd` (escena `escenas/muestra_drazgo.tscn`)
Rincón de santuario con todas las piezas, de noche, jugable con F6. No es un nivel: solo para ver el kit. Al este, andando,
  el **rincón de la cámara**: la esquina noroeste del jefe a escala real (muros de 5 m con los cinco grabados, media
  columna, contrafuertes, pila, círculo y un brasero delante) y, más al este, el **rincón del sello** (`kit-drazgo-sello`):
  un muro de 4 m a 45° con el relieve del bastón (sin luz propia), dos pedestales con su cristal, la puerta grande y
  cuatro tramos de balaustrada, con luces cobalto provisionales.
- **Entrada:** `PIEZAS` (dónde va cada una), `CAMARA_PIEZAS` / `CAMARA_GRABADOS` (el rincón; `CAMARA_C` = centro de la pila),
  `SELLO_PIEZAS` / `SELLO_C` / `RELIEVE_MURO` (el del sello), `_rincon_camara()`, `_rincon_sello()`, `_luz_cobalto()`, `_rampa()`, `_fuego()` (luz provisional del brasero y de la pila), `_luces()`.

### `muestra_mago_negro.gd` — `MuestraMagoNegro` (escena `escenas/muestra_mago_negro.tscn`)
Muestra del mago negro (F6): sala de 16 × 16 m con 4 braseros recoloreables, luz y zoom «lejos» forzado (`forzar_lejos`). `@export ciclo` (`FASE_1`…`FASE_4`) elige el ciclo que
repite (`_ciclo_1`, `_ciclo_2`, `_ciclo_34`); gobierna los cambios de fase (`_al_cambiar_fase`), la retirada (`_al_recuperarse`) y la derrota (`_al_derrotar`). La barra se vincula con `BarraJefe.vincular`.
La escena de muestra ya no la juega ningún guion (los `muestra_mago_*` se borraron en `limpieza-test`: el jefe se prueba en `t3_fase1`, `t3_fase2` y `t3_fase4`). Se abre suelta (F6).

### `cristal_drazgo.gd` — `CristalDrazgo` (StaticBody3D; escena `escenas/cristal_drazgo.tscn`)
Cristal drazgo flotante (tarea `fijar-blancos`; tutorial 04). Golpeable (capa `Capas.CRISTALES`) y **fijable**. Solo lo
rompe la bola del bastón (`Golpe.TIPO_BOLA` o `TIPO_BOLA_DEVUELTA`, por impacto o explosión); el acero devuelve
`BLOQUEADO` (el caballero rebota), con chispas cobalto y la señal `golpeado_con_acero`. El nodo va en el suelo y el
modelo flota a `altura_centro`. Modelo: la pieza `cristal_drazgo` del kit (0,75 m; `t4-atmosfera`), con el material del núcleo copiado para cada cristal (su emisión late con `set_shader_parameter(&"emision", …)`), aro y luz cobalto (`alcance_luz`, 5 m; 4 m en la sala); las esquirlas siguen siendo bipirámides (`FORMA_ALTO`, `FORMA_ANCHO`).
- **Entrada:** `@export` `escala`, `altura_centro`, `alcance_fijado`, `interactuable` + `texto_clave`, `periodo_pulso`, `alcance_luz`;
  `recibir_golpe()`, `romper()`, `marcar_fijado(bool)` (aro, pulso 0,8 s, zumbido +3 dB), `intensificar()` (pulso 1,0 s,
  brillo ×1,6, `hilo_intensidad` 1,5), `parpadear()` / `eco_explosion()`, `punto_fijado()`, `se_puede_fijar()`;
  señales `roto`, `examinado`, `golpeado_con_acero`; lecturas para pruebas: `periodo_actual()`, `zumbido_db()`,
  `aro_visible()`, `parpadeando()`, `esta_roto()`.
- **Surgir y latir fuerte (`t3-cristal-pila`):** `surgir(segundos, hundimiento)` lo sube desde dentro de la pila (escala ×0,2 → la suya) y, mientras tanto, `lista` es falso (golpe `ESQUIVADO`, no fijable, no examinable; señal `listo` al acabar); `latir_fuerte(veces)` (brillo ×2 y zumbido +3 dB, el bloqueo suave con el cristal pendiente) y `late_fuerte()`.
- **Al romperse:** fogonazo, `Efectos.parada` (0,1 s; sin temblor de cámara), 9 esquirlas con física que se deshacen, sonido `cristal_rompe`,
  y se borra solo. **Pruebas:** guion `fijar_cristal`. **Mecánicas:** [cristal_drazgo](../mecanicas/cristal_drazgo.md).

### `muestra_cristal.gd` — `MuestraCristal` (escena `escenas/muestra_cristal.tscn`; F6)
Sala llana de 26 × 26 m con los dos cristales del tutorial 04 (§5.4): el bajo (×1,25, centro 1,3 m) sobre una pila y el alto
(×1,0, centro 3,6 m) sobre un plinto de 2,4 × 2,4 × 1,3 m con columna, rodeado de un **anillo vedado** de 0,9 m (muro
invisible de capa `LIMITES`: más cerca, la bola nace dentro del plinto). Expone `cristal_bajo` y `cristal_alto`.
**Pruebas:** guion `fijar_cristal`.
