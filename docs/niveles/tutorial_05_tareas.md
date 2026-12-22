# Tutorial 05, «El Descenso de los Caídos»: tareas

Reparto en tareas de `docs/niveles/tutorial_05_prompt.md` (la especificación). Cada tarea pasa por `/game-refine` → `/game-implement` → `/game-commit`. El bloque de código de cada tarea se pega tal cual detrás de `/game-refine`.

## Recursos

Todos en `docs/niveles/`: `tutorial_05_prompt.md`, `tutorial_05_nivel.json`, `tutorial_05_mapa.png` y sus tres ampliaciones (`_mapa_norte`, `_mapa_centro`, `_mapa_sur`).

**Paso 0, una sola vez:** copia los archivos y guárdalos en `main` con `/game-commit docs del tutorial 05`. Cada tarea sale de `main`.

## Orden y dependencias

| # | Tarea | Depende de | Tamaño | Al acabarla puedes… |
|---|---|---|---|---|
| 1 | `t5-greybox` | — | L | bajar del mirador al último recodo, en cajas |
| 2 | `t5-titulo-caido` | 1 | S | ver el título y formar el memorial |
| 3 | `t5-tabas-vigia` | 1 | M | caer sobre los de las tabas y perseguir al vigía |
| 4 | `troncos-rodantes` | 1 | M-L | saltar troncos, tomar el terraplén y soltar el tuyo |
| 5 | `t5-ejercito` | 1 | M | pelear contra los ocho y formar el segundo memorial |
| 6 | `t5-vado` | 1 | S-M | cruzar bajo el fuego |
| 7 | `t5-isla-arcana` | 1, 4 | S-M | encontrar la isla con la túnica |
| 8 | `t5-zarzal` | 1, 3 | M | quemar zarzas y romper los tablones |
| 9 | `t5-refugiado` | 8 | S-M | dar esperanza a alguien |
| 10 | `t5-muro-escudos` | 1, 4 | L | enfrentarte al muro |
| 11 | `clips-esqueleto-descenso` (arte) | — (en paralelo) | M | ver a los esqueletos jugar, soplar y golpear los escudos |
| 12 | `t5-atmosfera` | 2–11 | M-L | jugarlo entero de noche, con su luz y su sonido |

- **La 1 decide si el tramo funciona.** Juégala con calma antes de seguir: los saltos y la sensación de bajar se arreglan ahí o no se arreglan.
- **De la 2 a la 6** se pueden lanzar a la vez, cada una en su sesión.
- **La 10 va casi al final** porque usa el tronco de la 4, y es la que más ajuste va a pedir.

---

## 1. `t5-greybox`

```
t5-greybox Construye en greybox el tramo 5, «El Descenso de los Caídos», como tramo nuevo del mundo continuo. Lee docs/niveles/tutorial_05_prompt.md §1, §2, §3 y §8 (F1), y mira docs/niveles/tutorial_05_mapa.png y sus tres ampliaciones. Los datos están en docs/niveles/tutorial_05_nivel.json. Fichas: mundo_continuo, movimiento y escenario_tramos.

Alcance:
- TramoDescenso («Tramo5») en NivelTutorial, desplazado (184, 0, −295), con MapaDescenso (datos puros) y su prueba unitaria. Costura con la bajada del tramo 4; resuelve de quién son las celdas (§2).
- PRIMERO, un solo escalón de roca de 0,8 m como prueba: con el salto, con la rejilla del terreno y con un esqueleto parado en el borde. Enséñamelo antes de hacer los demás.
- Alturas de §2, cortes con cara vertical, rampas, rocas para saltar, piedras del vado, tronco de la zanja y hoyo destapado.
- El arroyo, con rescate sin daño (dano_caida = 0). La isla arcana, visible y sólida de momento, para poder medirla.
- Bosque más despejado que en los otros tramos: árboles sueltos, con la pared invisible en el límite (§2, «Límites»). Ninguno tapa lo pisable.
- Un Marker3D por beat (T5_B01…T5_B14) y las zonas de enemigos, vacías.
- FinProvisional pasa del tramo 4 a la línea z = 2,5. Adapta los guiones que hoy llegan al de la bajada (t4_recorrido, tutorial_avance…).
- Los cuatro puntos del menú «Avanzar», con túnica y bastón (§5.9).
- La panorámica del mirador también oculta este tramo.

Mide el arranque antes y después: si sube más de 1 s, pregúntame antes de optimizar.

Hecha cuando: bajo del mirador al último recodo sin carga ni costura; hago todos los saltos obligatorios con coraza y con túnica; puedo volver al principio desde cualquier sitio, sin quedarme encerrado; nada me tapa y noto que voy cuesta abajo. Guiones t5_recorrido y t5_limites, con fotos por beat en arte/previews/tutorial_05/greybox/.
```

## 2. `t5-titulo-caido`

```
t5-titulo-caido El título de zona y el memorial del caído de la entrada. Lee docs/niveles/tutorial_05_prompt.md, beats ①, ② y ③, §5.1 y §9. Fichas: memorial, vida_muerte_reaparicion, interfaz_y_controles.

Alcance:
- RotuloZona, componente de Interfaz para todo el juego: mostrar(clave), sin pausar ni quitar el control. Hueso cálido, nunca blanco puro.
- Trigger en x = 17, de z = 184 a z = 187, una vez por partida (EstadoJuego.titulo_descenso_visto): t5_titulo.
- El caído en (8,5, 172), con capa y penacho verde musgo #4F5D33 por override, y su Memorial (id descenso) con la cinta del mismo color.
- La vasija del bancal C.

Hecha cuando: al salir de las ruinas sale el título una sola vez; formo el memorial; si muero más abajo, reaparezco en él. Guion t5_memorial.
```

## 3. `t5-tabas-vigia`

```
t5-tabas-vigia Los dos primeros encuentros del descenso: los que juegan a las tabas y el vigía del cuerno. Lee docs/niveles/tutorial_05_prompt.md, beats ④ y ⑤, §5.2, §5.3 y §7. Fichas: sigilo, enemigos, combate_ataque, vista_arcana.

Alcance:
- Sigilo encendido en t5_corrillo y en el vigía. Dos espadachines jugando a las tabas (con sustitutos hasta que esté clips-esqueleto-descenso), con «distraido» (§5.2): si no, oyen trotar al caballero por la cornisa.
- Comprueba que el ataque en caída entra como furtivo (2 × 2) aunque aterrizar haga ruido.
- El cuerno, su poste y la antorcha. Si al vigía le hieren y no muere, sigue corriendo.
- Los enemigos a más de 40 m, sin proceso ni animación (§5.9): lo usan las tareas siguientes.
- suelta_esperanza = true en los seis.
- Vigia y Cuerno, reutilizables: corre a 2,6 m/s, toca en 0,8 s y alza a sus dormidos. Si muere antes, siguen dormidos.
- Dormidos delatables: con la túnica, sus huesos se ven en turquesa a 12 m o menos. Los dormidos de otros tramos no cambian. Actualiza la ficha vista_arcana.
- Reinicio de los dos encuentros con ReinicioMundo.

Hecha cuando: salto de la cornisa y mato a uno del golpe; alcanzo al vigía corriendo y no pasa nada; si llego tarde, los tres se alzan y me rodean; con la túnica los veo antes. Guiones t5_cornisa y t5_vigia (las dos ramas).
```

## 4. `troncos-rodantes`

```
troncos-rodantes Troncos que ruedan cuesta abajo, de los esqueletos y tuyos, y el campo de los troncos. Lee docs/niveles/tutorial_05_prompt.md, beats ⑥ y ⑦, §5.8 y §7. Fichas: enemigos, proyectiles, defensa, combate_ataque.

Alcance:
- TroncoRodante: por una calle recta dada, sin cuerpo rígido, siguiendo el suelo. Al caballero, 1 de daño (se salta o se rueda; el escudo no lo para). A los esqueletos, 2, imbloqueable, y guardia rota 2 s.
- Cuña golpeable (3 golpes). El fuego quema el tronco y se pierde.
- Leñeros L1 y L2, alternándose cada 3,5 s por las calles z = 125 y z = 120. Al pisar el terraplén el caballero, sacan la espada.
- A1 y A2 con DirectorDisparos por turnos; el del escudo en la salida; rocas de cobertura entre las calles; encuadre lejos.
- El tronco del jugador en (36,3, 115,5), con su cuña. Troncos y cuñas vuelven con ReinicioMundo.
- Las tres rocas para subir. A la espalda, golpes normales: aquí no hay sigilo.
- suelta_esperanza = true en los cinco.

Hecha cuando: cruzo el campo saltando troncos entre flechas; ningún tronco se sale de su calle ni choca con las rocas; subo por las tres rocas, limpio el terraplén y arrollo al del escudo. Guiones t5_troncos y t5_terraplen. GIF de un salto y de un atropello.
```

## 5. `t5-ejercito`

```
t5-ejercito (clip del golpe en el suelo: golpear_suelo) Ocho espadachines que marchan en formación y cargan, y el caballero al que mataron, que será el segundo memorial. Lee docs/niveles/tutorial_05_prompt.md, beat ⑨, §5.4, §5.9 y §7. Fichas: enemigos, proyectiles, camara_y_fijado, memorial, vida_muerte_reaparicion.

Alcance:
- FormacionMarcha, clase pura con pruebas (puestos, giro, cuándo rompe filas), y el nodo que la aplica.
- Trigger en z = 98; ojos, golpe de espada y marcha a 1,6 m/s. Rompen filas a 6 m, si una bola da a alguno o si les hieren.
- Dos anillos (1,4 y 2,8 m); uno ataca a la vez, cada 0,5 s.
- Vida 3, decidido: no la bajes. La bola del bastón, sin cambios.
- Vista y correa de 22 m. Encuadre lejos ×1,2. Reinicio con ReinicioMundo.
- suelta_esperanza = true en los ocho.
- El segundo caído en (46,5, 83,8), con capa y penacho ocre #8A6A2A por override, sus dos montones de huesos y su Memorial (id ejercito, cinta ocre), disponible al caer el último.
- EstadoJuego.ejercito_vencido: vencidos, no vuelven nunca, ni al morir ni al descansar, con el memorial formado o sin formar. Con alguno en pie, vuelven los ocho.

Hecha cuando: los veo venir en bloque; con la espada los mermo retrocediendo y rodando; con la túnica, dos bolas al grupo tumban a varios; no se amontonan ni se quedan parados; formo el memorial y, si muero más adelante, reaparezco en él y los ocho no están; ≥ 60 fps. Guiones t5_ejercito_espada, t5_ejercito_fuego y t5_ejercito_memorial (también sin formarlo). GIF de la marcha.
```

## 6. `t5-vado`

```
t5-vado El vado bajo el fuego de dos magos. Lee docs/niveles/tutorial_05_prompt.md, beat ⑩ y §7. Fichas: proyectiles, vida_muerte_reaparicion, enemigos.

Alcance:
- M1 y M2 por turnos (una bola cada 2,6 s en total) y el del escudo en la orilla norte, que no cruza.
- Caer al agua: rescate a la orilla sin daño; los magos esperan 1,5 s; las piedras no cuentan como suelo firme.
- Trigger en z = 76, sin sigilo.
- El fuego de los magos hiere al del escudo, como hoy.
- suelta_esperanza = true en los tres. Reinicio con ReinicioMundo.

Hecha cuando: cruzo saltando y devolviendo bolas; una bola suya puede dar al del escudo; caer al agua me devuelve a la orilla sin daño; puedo pasar corriendo sin matarlos. Guion t5_vado.
```

## 7. `t5-isla-arcana`

```
t5-isla-arcana El puente y la isla que solo existen con la túnica. Lee docs/niveles/tutorial_05_prompt.md, beat ⑧. Ficha: vista_arcana («Montar otra vista en otra zona»).

Alcance:
- ConjuntoArcano con el puente, la isla, sus límites, siete vasijas con oro y el altar. Zumbido en (30,8, 118,4). Tapón en el borde del terraplén y sin árboles debajo.
- El altar, vacío, con un Marker3D «ObjetoPendiente»: sin Interactuable ni brillo.
- Activo desde el principio del tramo. La deriva de cámara de la primera vez ya se usó en la cámara del mago: aquí, no.

Hecha cuando: arriba del terraplén oigo el zumbido; con la túnica cruzo y rompo las vasijas; sin ella no hay nada; no me caigo ni me quedo empotrado. Guion t5_isla.
```

## 8. `t5-zarzal`

```
t5-zarzal Zarzas que arden y tablones que ceden. Lee docs/niveles/tutorial_05_prompt.md, beat ⑪, §5.5, §5.6 y §7. Fichas: proyectiles, combate_ataque, objetos_y_oro.

Alcance:
- Zarza: solo le afecta el fuego; arde 1,5 s, quita 1 a quien la toque y mata a sus dormidos. La del rincón cierra el paso.
- Dos dormidos, que se alzan a 3 m, delatables con la túnica.
- TablonesPodridos: solo ceden a la onda del ataque en caída. Debajo, el hoyo con tres vasijas y una llamita fija, y una piedra para salir.
- EstadoJuego.tablones_descenso. La llamita del hoyo, una vez por partida (llamitas_fijas).
- Las zarzas y los dormidos vuelven con ReinicioMundo. suelta_esperanza = true en los dos.
- El camino al norte queda siempre libre: nada de esto es obligatorio.

Hecha cuando: quemo una zarza con su dormido dentro; la espada no les hace nada; los tablones aguantan si ando y ceden si caigo atacando; veo lo que hay en el hoyo y salgo de él. Guiones t5_zarzas y t5_tablones.
```

## 9. `t5-refugiado`

```
t5-refugiado El refugiado escondido en el árbol hueco. Lee docs/niveles/tutorial_05_prompt.md, beat ⑫ y §9. Fichas: npc, curacion_y_esperanza.

Alcance:
- Un aldeano de guion, encogido (el clip de miedo que ya existe), invulnerable e ignorado por los enemigos. Sollozo en 3D.
- Ofrecerle 1 de esperanza (t5_ofrecer): se levanta, reverencia, t5_refugiado_gracias, se va al norte y desaparece fuera de la vista. EstadoJuego.refugiado_descenso.
- Sin esperanza: «toc» y t5_refugiado_miedo.
- Con el refugiado a salvo, la zarza que cerraba su rincón no vuelve (§5.5).
- No construyas el sistema de extraviados de poblados.md: solo este caso.

Hecha cuando: quemo la zarza, le doy esperanza y se va; tras morir, no vuelve a estar. Guion t5_refugiado.
```

## 10. `t5-muro-escudos`

```
t5-muro-escudos El reto del tramo: tres esqueletos con escudo en línea y cuatro arqueros detrás. Lee docs/niveles/tutorial_05_prompt.md, beat ⑬, §5.7, §5.8 y §7. Fichas: enemigos, defensa, combate_ataque, proyectiles, camara_y_fijado.

Alcance:
- FormacionMuro, clase pura con pruebas: ESPERA, AVANCE, FIRME y ROTO; cierra filas al caer uno; se rompe con un solo escudo, con el caballero detrás o sin arqueros; se recompone si se va.
- Arqueros a 2,5 m, con DirectorDisparos en salva cada 3 s; por turnos si el caballero está encima.
- El tronco de 3 m con su cuña, en (60, 30,8), y la senda alta con sus dos rocas.
- Trigger en z = 32: tres golpes de escudo y avanzan. Las dos rocas de cobertura del rellano.
- Encuadre lejos ×1,15.
- suelta_esperanza = true en los siete. Reinicio con ReinicioMundo, con el tronco y su cuña.
- La bola y el escudo, como hoy: 1 a cada escudo que la para; la explosión no llega a los arqueros.

Hecha cuando: de frente y a lo loco pierdo; puedo ganar con la estocada, con el fuego, con el tronco y por la senda alta (un guion por cada una: t5_muro_estocada, t5_muro_fuego, t5_muro_tronco y t5_muro_senda); ninguna es gratis; las salvas se ven venir. GIF del avance y de cada solución.
```

## 11. `clips-esqueleto-descenso` (arte)

```
clips-esqueleto-descenso Cuatro clips nuevos del esqueleto. Lee la ficha arte_reglas (obligatoria antes de animar), docs/esqueleto.md y docs/niveles/tutorial_05_prompt.md, beats ④, ⑤, ⑥ y ⑬.

- jugar_tabas: en cuclillas, bucle con dos variantes (lanzar y protestar).
- tocar_cuerno: se lleva el cuerno a la mandíbula y sopla, 0,8 s, con el fotograma del soplido marcado.
- empujar: empuja un tronco con las dos manos, con el fotograma de soltar marcado.
- golpear_escudo: golpea el escudo con la espada, 0,5 s, encadenable tres veces.

Se añaden desde el script de Python, nunca editando el .glb. Comprueba holguras: la cabeza es enorme. Primero, enséñame una hoja con las poses clave y un GIF de cada uno desde la cámara del juego, y espera mi visto bueno.

Hecha cuando: los cuatro están en el .glb regenerado, con su hoja y su GIF en arte/previews/, y doy el visto bueno.
```

## 12. `t5-atmosfera`

```
t5-atmosfera La atmósfera, el decorado y el sonido del descenso. Lee docs/niveles/tutorial_05_prompt.md §1, §6, §8 (F9) y el beat ⑭; mira los mapas. Ficha: acabado_visual. Parte de la Atmosfera y la Vegetacion de los otros tramos.

Alcance:
- Luz de §6: cinco haces de luna (sombra solo en el del ejército), antorcha y tres braseros.
- Las luces del poblado, en cuatro sitios y cada vez más grandes: 5, 9, 15 y unas 40 con tejados. Ninguna blanca.
- La cuesta: árboles sueltos inclinados ladera abajo, piedrecillas que ruedan y espuma en el arroyo.
- Roca de los cortes, orilla, zarzas y tablones con su aspecto definitivo (por código, como el resto).
- El remate de ⑭: silencio, grillos, voces y tejados en silueta antes del «Continuará…».
- Niebla del vado y partículas de §6.
- Sonido: emisores con nombre, sin grabación si no la hay. Escribe docs/niveles/tutorial_05_audio.md con lo que falta. No descargues nada sin preguntarme.
- Sustituye los clips provisionales por los de clips-esqueleto-descenso.

Hecha cuando: se nota que es una cuesta abajo en cualquier foto; el poblado se acerca en cada recodo; ≥ 60 fps a 1080p en todo el tramo, también con el ejército en marcha (amplía tutorial_rendimiento). Fotos por beat en arte/previews/tutorial_05/.
```
