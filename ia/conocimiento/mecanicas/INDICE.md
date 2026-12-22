# Mecánicas implementadas — índice

**Cómo usarlo.** Busca en «Palabras clave» los términos de la petición y abre **solo** las fichas que encajen
(normalmente de 1 a 3). Cada ficha enlaza a su estructura en `../estructura/` para llegar al código. Si ninguna
encaja, busca lo que haga falta y, al terminar, añade la ficha o la palabra clave que faltaba.

Aquí solo está lo **implementado en `main`**. Lo diseñado pero no hecho: `juego/tareas_pendientes.txt` y los SPEC de
`juego/tasks/` que no estén en estado `implementada`.

| Ficha | Qué cubre | Palabras clave |
|---|---|---|
| [acabado_visual](acabado_visual.md) | Sombreadores, texturas de ruido, maderas, iluminación y viñeta | madera, shader, textura, luz, niebla, atmósfera, santuario, escaleras, peldaños, ruina, vegetación, hiedra, luciérnagas, fogonazo, paleta, agua, hierba, atardecer, piedra tallada, estatua, Elanda, ala, penumbra, raíces, setas, savia, venas, latido, copos, cámara de la llama, grabados, braseros, telón, telones, luces lejanas, Aullido, luna, Lordania |
| [armas_guardadas](armas_guardadas.md) | Guardar y sacar espada y escudo a la espalda; zonas pobladas | funda, guardar, sacar, cruz baja, zona poblada, brazos sueltos, `*_libre` |
| [camara_y_fijado](camara_y_fijado.md) | Cámara isométrica, zoom, fijar y cambiar de enemigo o de cristal, cinemáticas | cámara, zoom, fijar, fijable, blanco, objetivo, stick derecho, rueda del ratón, cine, enfocar, sacudir, panorámica, plano de cine, Contemplar, vista libre, mirar, cámara de vista |
| [combate_ataque](combate_ataque.md) | Combo de 5, ataque en caída, estocada en carrera, daño y contrato golpeable | atacar, combo, tajo, caída, estocada, daño, golpe, golpeable, empuje |
| [cristal_drazgo](cristal_drazgo.md) | El cristal drazgo (solo fuego, hay que fijarlo) y el contrato «fijable»; los dos de la sala del sello con sus hilos | cristal, drazgo, fijable, blanco, fijar cristal, plinto, sello, hilo, puerta sellada, sala del sello, intensificar |
| [curacion_y_esperanza](curacion_y_esperanza.md) | Curarse gastando esperanza; llamitas, contador y sorteo al morir un enemigo | curar, esperanza, llamita, rombos, Y, F, contador, sorteo, drop, soltar esperanza, seguro |
| [defensa](defensa.md) | Guardia, bloqueo, parry, defensa perfecta y parry de los esqueletos | escudo, guardia, bloquear, parry, defensa perfecta, aturdido, contraparry, rompe guardia |
| [enemigos](enemigos.md) | Esqueletos de espada, sin escudo, arquero y mago: conducta, zonas, muerte y rearme | esqueleto, arquero, mago, IA, acecho, perseguir, correa, revivir, dormido, flanquear, flanco, emboscada, cadencia de grupo, director de disparos, salva, turnos, adelanto, vado, al agua, ejército, formación, marcha, vigía, cuerno, tabas, delatable |
| [equipo](equipo.md) | Piezas, menú de equipo, velocidad por equipo, vida extra y maná | equipo, coraza, túnica, espada, bastón, escudo, maná, velocidad, menú, atuendo, ruleta, cruceta, cambio rápido, primer fuego, mirar bastón |
| [jefe_mago_negro](jefe_mago_negro.md) | El mago negro como jefe: ritual y fase 1 en la cámara de la llama (corro, cinemática, resurrecciones), fases, vuelo, bolas devueltas, aturdimiento, derrota, barra del jefe y «Avanzar» | jefe, mago negro, fases, barra de jefe, vuelo, ráfaga, aturdir, derrota, sombrero, avanzar, cristal de la pila, onda, bloqueo suave, tras el mago |
| [troncos_rodantes](troncos_rodantes.md) | Troncos que ruedan, la cuña del tuyo, los leñeros y el campo de los troncos (tramo 5) | tronco, cuña, leñero, atropello, campo de los troncos, terraplén, rocas, rodar cuesta abajo |
| [interfaz_y_controles](interfaz_y_controles.md) | Mapa de botones, HUD, menús de inicio, pausa y equipo, mensajes y textos | botón, mando, teclado, cruceta, atuendo, HUD, menú, pausa, mensaje, panel, texto, icono |
| [memorial](memorial.md) | La «hoguera»: ritual sobre un caído, túmulo, descanso y reinicio de enemigos | memorial, hoguera, túmulo, respetos, descansar, punto de reaparición |
| [movimiento](movimiento.md) | Andar, correr, salto variable, voltereta | andar, correr, esprintar, saltar, coyote, voltereta, rodar, esquivar |
| [mundo_continuo](mundo_continuo.md) | Un único escenario sin pantallas de carga: tramos, costura, derrumbe del tutorial, el santuario, la cámara de la llama y el sello drazgo (tramo 4) | mundo, tramo, continuo, costura, pantalla de carga, zona nueva, desplazamiento, ampliar el nivel, santuario, foso, rampa, ladera, cámara de la llama, tramo 3, tramo 4, sello, sala del sello, mirador, bajada, avanzar, jefe, panorámica, Continuará |
| [niveles_demo](niveles_demo.md) | Las zonas de la demo, pasillos, cripta, sala del trono y poblado Rume | zona, pasillo, inicio, ruinas, aldea, kit de poblado, decorado, composición, arena, cripta, trono, foso, pilares, estatua, diosa, poblado, rume, túnel, pasarela, subterráneo |
| [npc](npc.md) | Aldeanos, personajes que pasean (realeza, corte, capitán), los Rumes y el aliado | aldeano, reverencia, susto, huir, rey, reina, capitán, corte, aliado, pasear, rume, raza, anciano, artesano, gesto |
| [objetos_y_oro](objetos_y_oro.md) | Objetos rompibles, oro y monedas, interactuables | vasija, caja, romper, oro, moneda, interactuar, recoger, observar, Elanda |
| [proyectiles](proyectiles.md) | Flechas, bolas de fuego (bastón y mago), explosión y devolución | flecha, bola de fuego, explosión, proyectil, devolver, rebote, clavar, adelanto, presagio |
| [sigilo](sigilo.md) | Enemigos desprevenidos, vista, oído, alerta y golpe furtivo | sigilo, desprevenido, distraído, alerta, ruido, cono de visión, furtivo, vistazos |
| [sonido](sonido.md) | Sonidos por evento, ambientes en bucle, pasos con los pies | sonido, audio, WAV, ambiente, emisor, explosiones, bucle, pasos, pisada, aterrizaje |
| [tutorial](tutorial.md) | Nivel «El campamento caído»: fases, cinemática, checkpoints y decorado | despertar, cojear, caballero sentado, foco, haz de luna, tutorial, campamento, despertar, presagio, ruinas, cinemática, aliado, CP1, CP2, santuario, patio, plaza, emboscada, CP3, presagio, salva, rodar, escalinata, galería, CP4, sala del foso, K, magos, puerta drazga, CP5 |
| [vida_muerte_reaparicion](vida_muerte_reaparicion.md) | Vida en rombos, herido, muerte tipo Souls (montón de esperanza, reaparecer en memorial) y reinicio del mundo | vida, rombo, herido, morir, reaparecer, memorial activo, montón, esperanza perdida, Souls, reiniciar el mundo, reiniciables |
| [vista_arcana](vista_arcana.md) | Lo que solo existe con la túnica puesta: `ConjuntoArcano`, el puente y el oratorio de la cámara de la llama, y negar el cambio de atuendo sobre suelo arcano | arcano, vista arcana, conjunto arcano, túnica, puente etéreo, oratorio, pretil, zumbido arcano, disolución, niebla, ruina espectral, piedra fantasma, distorsión, turquesa, violeta, suelo arcano, cambio de atuendo negado, dormidos delatables |
| [vista_arcana_isla](vista_arcana_isla.md) | La isla arcana del tramo 5 (beat ⑧): el puente desde el terraplén, las siete vasijas, el altar vacío y la hondonada | isla arcana, puente arcano, terraplén, hondonada, altar, ObjetoPendiente, tramo 5, secreto, zumbido |
| [zarzas_y_tablones](zarzas_y_tablones.md) | El zarzal del tramo 5: zarzas que solo arden con fuego y el hoyo bajo las tablas podridas | zarza, zarzal, arder, quemar, tablones, tablas, hoyo, secreto, rincón, dormidos del zarzal |
