# Ficha: los esqueletos (espada, arquero, sin escudo y mago)

- Modelo: `arte/personajes/esqueleto/esqueleto_v1.py` (variantes `construir("espada")`, `"arco"`, `"sin_escudo"` y `"mago"`;
  vistas: `blender --background --python esqueleto_v1.py -- mago`)
- Exportados: `arte/exportados/esqueleto/esqueleto_v1_animado.glb` y `arte/exportados/arquero/arquero_v1_animado.glb`
- Animaciones: las del caballero, horneadas sobre cada modelo; el arquero añade el clip `disparar`:
  `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje esqueleto`
  `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje arquero`
  `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje esqueleto_sin_escudo`
  `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje esqueleto_mago` (añade `conjurar`)
- Holguras: `comprobar_choques.py -- personaje arquero disparar reposo caminar recibir_dano caer_bocabajo`
  (para el arquero mide arco y flecha frente a la calavera).
- Vistas previas: `arte/previews/esqueleto/` (`v1_*`, `arquero_v1_*`) y `arte/previews/arquero/` (clip `disparar`)
- En el juego: `escenas/esqueleto.tscn` + `scripts/personajes/esqueleto.gd`, `escenas/arquero.tscn` + `scripts/personajes/arquero.gd`,
  ambos heredan de `scripts/personajes/enemigo.gd`; la flecha es `escenas/flecha.tscn` + `scripts/combate/flecha.gd`.

## Diseño (petición de Álvaro)

«Una copia del caballero, pero con la armadura más gastada, sin yelmo y cabeza de muerto viviente.»

- Mismo muñeco articulado y mismas medidas que el caballero v3; la raíz se llama `Esqueleto`.
- Hierro sin brillo, óxido y bronce apagado (en vez de acero y oro). Le faltan la hombrera y el muslo derechos:
  asoman húmero, fémur y tibia. Boquete en el peto con tres costillas.
- Calavera grande (≈ tamaño del yelmo), cuencas negras y pupilas que brillan (`#9FF0DC`, emisivo).
- Capa raída y descolorida, sin penacho. Espada oxidada con la punta mellada; escudo sin emblema, desconchado y con grieta.
- 3.258 triángulos tras el suavizado (presupuesto de enemigo común: < 4.000).
- **Arquero:** capa verde musgo, arco corto de madera (0,6 m) en la izquierda, flecha en la derecha y carcaj a la
  espalda. 3.222 triángulos. Clip `disparar` (24 fotogramas): se pone de perfil, tensa a la altura del pecho
  (nada por encima del hombro) y suelta en el fotograma 15. Holgura mínima arco–calavera 8,6 cm.
  Ojo: en el clip `correr` el arco roza la calavera (−2,6 cm); el arquero no se desplaza y el juego nunca mezcla ese clip.

## Comportamiento en la demo

**Esqueleto de espada** (tres: dos en la entrada y uno tras el foso)
- **Perseguir:** si ve al caballero a menos de 7 m y a su altura, corre hacia él a 2,3 m/s con el escudo bajado
  (el caballero corre a 3,8: se le puede dejar atrás). No salta: se para en los bordes. Se separa de los otros.
- **Acecho:** a menos de ~2,3 m alza el escudo y rodea al caballero a 1,4 m con pasos laterales, cambiando de sentido
  de vez en cuando. Para de frente (±75°) cualquier golpe: chispas, el combo del caballero rebota (retrocede 0,4 m y
  no puede encadenar) y el esqueleto contraataca. Con el escudo alzado gira despacio (≈ 70°/s).
- **Ataque** (`atacar_2_tajo_izq_der`, uno por segundo como máximo y **solo un esqueleto a la vez**): cuando hay brecha.
  Brechas: acaba de parar un golpe; el caballero se recupera de un ataque, de una voltereta o de un golpe; le da la
  espalda; o se le acaba la paciencia (1,8–3,2 s), y entonces toca bloquear, rodar o hacer parry.
  Se acerca mientras prepara el tajo (×0,5, ≈ 0,4 s de aviso con los ojos encendidos, girando a 3 rad/s como máximo);
  al descargarlo ya no gira.
- **Parry al atacar** (tarea `mejora-esqueletos`; solo con escudo, `parry_al_atacar`): al empezar el tajo brilla el canto
  del escudo (`escudo_borde`, blanco azulado), sin sonido (el «tin» se quitó en la tarea `parry-esqueleto`: marcaba
  el momento exacto del ataque y hacía su parry demasiado fácil). Desde ahí hasta su fotograma de impacto
  (el 9, ≈ 0,58 s), un espadazo del caballero que le llegue de frente (±75°) **no le hiere**: lo desvía
  (`parry_esqueleto`, chispas, parada de 0,12 s), el caballero queda **aturdido 1 s** (estrellas, sin control; ver
  `docs/caballero.md`) y el esqueleto, tras un gesto de 0,25 s (`bloquear` a ritmo 2), repite el tajo a ritmo normal
  (impacto ≈ 0,63 s después del parry): le quita 1. Por la espalda le hiere y le corta el ataque como siempre; la
  estocada en carrera le rompe la guardia; el ataque en caída (imbloqueable) le entra; una bola de fuego de frente la
  para sin dejar de atacar. Machacar atacar de frente ya no sirve: hay que parar, hacer parry, rodar o rodearle.
- **Recuperación:** tras el tajo pasa 0,5 s quieto, sin girar y sin escudo. Es la ventana para castigarle: de frente si
  se ha parado el golpe, o por la espalda si se ha esquivado rodando en diagonal justo antes del impacto.
- 3 golpes de vida. Cada golpe que entra lo interrumpe (`recibir_dano`) y lo empuja.
- Parry del caballero: pierde 2 vidas y da un traspié de 1,1 m en 0,7 s. Defensa perfecta: traspié de 0,7 m y queda
  aturdido 2 s (estrellas, ojos casi apagados); aturdido no se cubre y los golpes no le despiertan.
- **Estocada en carrera** del caballero (`Golpe.rompe_guardia`): si le da de frente con la guardia alzada, no le hace daño
  pero le rompe la guardia: chispas y choque de metal, aturdido `T_GUARDIA_ROTA` (1 s) y empujado 1,5 m en 0,5 s; el
  caballero no rebota. Devuelve `Golpe.GUARDIA_ROTA`.
- Al caer (`caer_bocabajo`) se queda tendido, se hunde en el suelo y a los 3,5 s se levanta de nuevo en su puesto.

**Arquero** (en lo alto del pilar del fondo, junto a las dos vasijas)
- No se mueve. Dispara si el caballero está en la mitad del fondo del escenario (pasado el foso, z < −3,6):
  una flecha cada 2 s, que compensa la caída por gravedad al apuntar.
- Las flechas que hieren se quedan clavadas en el caballero 10 s (se mueven con su torso). Las paradas con el escudo
  se clavan en él o caen partidas al suelo (50 % cada cosa) y desaparecen también a los 10 s.
- Las flechas no admiten parry ni defensa perfecta: solo se bloquean o se esquivan rodando.

## Esqueleto sin escudo (arena)

- El mismo esqueleto de espada sin escudo (la mano izquierda, desnuda). 3.182 triángulos.
- Escena `escenas/esqueleto_sin_escudo.tscn`: el mismo `Esqueleto` con `con_escudo = false`. **Nunca se cubre**: no
  alza guardia en el acecho y todo golpe le entra, venga de donde venga. A cambio es más impaciente (paciencia
  0,9–1,8 s) y gira más rápido (3 rad/s): ataca antes y más a menudo.
- Cinco en el nivel inferior de la arena.

## Esqueleto mago (arena)

- Diseño: esqueleto bajo una túnica morada oscura con capucha, capelina (capa corta con muelles), cordón y manos
  huesudas desnudas; ojos violeta encendidos. No lleva nada en las manos. 3.976 triángulos (la capucha lleva 10 filas de 17 puntos para que su silueta no se vea facetada).
- Clip propio `conjurar` (24 fotogramas): junta las manos ante el pecho (6–10, ojos encendidos: es el aviso) y las
  empuja al frente a la altura del hombro; la bola sale en el fotograma 12, entre las manos.
- Holguras manos–cuerpo/capucha (mallas reales): conjurar 0,4 cm; el resto de clips ≥ 0,6 cm.
- Juego: `escenas/esqueleto_mago.tscn` + `scripts/personajes/esqueleto_mago.gd` (hereda de `Enemigo`). No se mueve de
  su puesto (cada uno en lo alto de un pilar de 1,5 m, con un escalón de 0,75 m para subir). Si el caballero entra en
  la arena se encara con él y conjura cada 3 s (el segundo mago, con 1,5 s de desfase para que no coincidan).
- **Bola de fuego hostil** (`BolaFuego.lanzar_hostil()`): 6 m/s, explota en radio 1 (0,75 m, alcanza los pies) y
  quita **2**. El escudo de frente la para sin daño y rodar la esquiva. Es **rebotable** (tarea `bloqueo-fuego`): si
  el escudo la para con parry o defensa perfecta, sale devuelta (fijado → el enemigo más cercano en ±60° y a ≤ 12 m →
  rebote a 45°) y es ya una bola del caballero: 9 m/s, blanco dorada, quita 2. Devuelta a su mago, lo mata.
- 2 golpes de vida. Rearma como los demás (`Enemigo`).

## Zonas: los enemigos no salen de la suya

Cada enemigo pertenece a la zona del nivel donde empieza (`Nivel.zona_en()`, ver `juego/README.md`). Solo persigue,
dispara o conjura si el caballero está en esa misma zona, y no da un paso que le saque de ella: los pasillos no son
de ninguna zona, así que **nadie le sigue por un pasillo**.

## Sigilo: desprevenidos y golpe furtivo (tarea `sigilo`)

Todos los esqueletos de la demo (espada, sin escudo, arquero y mago) empiezan **desprevenidos**: en su puesto, sin
perseguir ni atacar, con los ojos casi apagados (25 %). Lo lleva el componente `Vigilancia` de `Enemigo`; las reglas
puras, `Percepcion` y `ConductaVistazos` (prueba `prueba_combate.gd`, guion `sigilo`).

- **Se alertan** si **ven** al caballero (cono de ±60°, 7 m los de espada —su `vista`— y 12 m el arquero y el mago,
  con línea de visión: columnas y muros tapan), si lo **oyen** (`Jugador.ruido_radio()`: andar despacio, con la guardia
  alzada o curándose no suena; trotar, rodar y aterrizar se oyen a radio 8 —4,25 m—, correr a radio 12 —6,25 m— y la
  explosión de su bola de fuego, a radio 8 de donde estalla), si reciben un golpe o si se alerta otro de su zona.
  Solo con el caballero dentro de su zona: en los pasillos no se le detecta. La detección es instantánea.
- **Al alertarse:** ojos encendidos, «!» ámbar sobre la cabeza, chasquido (`esqueleto_alerta`, uno por grupo) y, 0,3 s
  después, el resto de su zona se alerta también. Alertados, pelean como siempre.
- **Golpe furtivo:** el primer golpe del caballero a un desprevenido (espada, ataque en caída, estocada o bola, también
  la devuelta) hace **el doble**, con parada de impacto, sacudida fuerte, destello cálido, **halo de crítico** (anillo
  dorado con rayos, chispas y fogonazo; `Efectos.halo_critico`), **retroceso de una posición** (0,5 m) en la dirección
  del golpe y un sonido propio contundente (`golpe_furtivo`).
  Siempre alerta a la víctima y a su grupo, muera o no (decisión de Álvaro).
- **Calma:** el de espada, de vuelta en su puesto sin el caballero en su zona; el arquero y el mago, tras 1 s sin él.
  Vuelven a su orientación de la escena y a su conducta. Al rearmarse vuelven alerta si su zona sigue en pelea.
- **Conducta** de desprevenido, por enemigo (grupo «Sigilo» del inspector): `ESTATICO` (mira siempre igual) o
  `VISTAZOS` (alterna su orientación con `mirada_alterna_grados`: 4 s · aviso de 0,6 s con un giro corto y un crujido,
  `esqueleto_vigia` · giro · 2,5 s · vuelta). Deambular, más adelante.
- `sigilo = false`: siempre alerta (el tutorial; y los guiones de pruebas que colocan enemigos a mano, con
  `_quitar_sigilo()` del piloto).
- Para probarlo, la **cripta** de la demo (ver `juego/README.md`): el `Quieto`, de espaldas a la entrada, y el `Vigia`.

## En el tutorial (tarea `tutorial-v1`)

- Estados de guion de `Enemigo`: `DORMIDO` (enterrado hasta `alzarse()`, esqueleto del claro) y `GUION` (actor sin IA:
  `guionizar(atravesar)`, `guion_atacar(t_impacto)`, `guion_aturdir()`, `morir_ya()`, `desguionizar()` para volver a
  pelear). Los usan el presagio (⑥) y los esqueletos A y B de la cinemática de las ruinas (⑬).
- Señales de `Esqueleto` para la lección de bloqueo (⑭): `ataque_empezado` y `golpe_resuelto(resultado)`;
  `en_recuperacion()` es la ventana tras su tajo (la de la demo, 0,5 s) en la que se le contraataca.
- La «brecha legible» del SPEC (0,8 s, escudo bajado, «clonc») se **descartó**: el ataque es el de la demo. El
  esqueleto del claro también ataca a ese ritmo (`ritmo_aviso` 0,5).

## En el juego: marioneta de boj (tarea `juguetes`)

- Los huesos son de **boj**, una madera muy pálida de veta finísima: parecen marionetas talladas. `hueso` es boj y
  `hueso_oscuro`, boj sombreado. Las cuencas y los ojos que brillan no cambian.
- El montón de huesos del tutorial (`nivel_tutorial.gd`, `"hueso"`) tiene el mismo tono.
- Colores: `docs/biblia_arte.md`, «Maderas».

## Presupuesto (tarea `mejora-modelos-comunes`)
Los cuatro esqueletos suben a la categoría común (10.200–12.000): espada y escudo 10.888, arquero 11.134, sin escudo 10.888, mago 11.080. `DETALLE = 3.5` (wrapper `construir` → `_construir`; opción `detalle` para el desglose). Los recuentos antiguos de arriba son históricos. Capa: `FILAS = 11`, y cerca del cuerpo para no cruzar el escudo en `atacar_4`.

## Clips del descenso (tarea `clips-esqueleto-descenso`)

En `esqueleto_v1_animado.glb` y en el sin escudo (el de las tabas y el vigía). Fuente:
`arte/personajes/esqueleto/clips_esqueleto.py`. El juego usa los de las tabas y `tocar_cuerno`. A 24 fps; cada script del juego copia como constante el fotograma que necesite.

| Clip | Fotogramas | Bucle | Fotograma marcado |
|---|---|---|---|
| `jugar_tabas` (sentado) | 48 | sí | — |
| `jugar_tabas_lanzar` | 30 | no | `F_LANZAR_TABAS` = 14 |
| `jugar_tabas_protestar` (tuerce el torso a su izquierda) | 30 | no | `F_PROTESTA` = 8 |
| `tocar_cuerno` | 20 (0,79 s) | no | `F_SOPLIDO` = 9 |
| `empujar` | 24 | no | `F_SOLTAR_TRONCO` = 14 |
| `golpear_escudo` (empieza y acaba en `guardia`) | 12 (0,5 s) | sí, ×3 seguidos | `F_GOLPE_ESCUDO` = 7 |
| `golpear_suelo` | 13 (0,5 s) | no | `F_GOLPE_SUELO` = 8 |

- **Manos vacías** en `jugar_tabas*`, `tocar_cuerno` y `empujar`: el juego oculta las mallas de `mano_R`/`mano_L` y muestra
  `espada_clavada` y `escudo_apoyado` de `atrezo_esqueleto_v1.glb`, instanciados con la transformación del esqueleto.
- **Cuerno:** nodo `cuerno` del mismo `.glb`, como hijo de `mano_R` con transformación identidad. El vigía sopla vuelto
  hacia el corrillo.
- **Tronco** (0,5 m de diámetro, eje a 0,25 m): el eje, **0,45 m** por delante del origen del esqueleto, quieto hasta
  `F_SOLTAR_TRONCO`. `troncos-rodantes` ya está hecha con el leñero a 1,9 m de la salida (`MapaDescenso.LENEROS` y
  `X_CALLES`): al enchufar el clip hay que acercarlos.
- **Cruces conocidos, aceptados:** ≤ 5 mm con el ribete de la gola; sentado, faldón y bolsas bajan hasta 15 cm del suelo y
  la capa hasta 5,4 cm (no se ven).
