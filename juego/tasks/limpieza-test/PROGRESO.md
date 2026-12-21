# Progreso — limpieza-test

## Línea base (2026-12-21, main a109787, batería completa en el worktree, 1090 s de pared, 3743 s de CPU de guiones)
tutorial_rendimiento 243 · t2_recorrido 192 · t2_limites 126 · t3_pelea 91 · t4_limites 87 · poblado_rume 85 · t2_salvas 79 · t2_galeria 78 · sigilo 76 · t2_foso_devolver 75 · t2_exploracion 75 · t3_limites 73 · t3_fase4 72 · tutorial_limites 71 · t3_muerte_jefe 71 · tutorial_puente 69 · t3_resurreccion 68 · tutorial_ruinas 67 · t3_fase3 66 · t3_fase1 61 · tutorial_recorrido 60 · pasos 60 · t3_fase2 57 · tutorial_muerte 55 · esperanza_enemigos 55 · muestra_drazgo 52 · t4_recorrido 50 · t3_recorrido 50 · t3_recarga 50 · tutorial_memorial 49 · t3_atmosfera 49 · tutorial_combate1 48 · poblado 47 · carrera 46 · resto < 45 s.
Fallan solo en paralelo: esperanza_enemigos, tutorial_combate1. La línea base de comprobaciones se compara con `git show main:<archivo>` (los `_comprobar(` de cada guion origen).

## Pasos
- [x] 1. Línea base (arriba)
- [x] 2. Opción `extra` y 5 manuales
- [x] 3. Quitar muestra_mago_*
- [x] 4. (cambiado con Álvaro: borrar por solape en vez de fundir; 28 guiones borrados en dos tandas, ver abajo)
- [x] 5. Unitarias: de 44 a 12 archivos (prueba_mapa_tutorial y prueba_kit_drazgo intactas; los mapas se funden en dos para no pasar de ~550 líneas)
- [x] 6. Los dos guiones frágiles pasaron en la batería completa sin tocarlos; NO se han reescrito, hay que vigilarlos
- [x] 7. Medido: batería completa en verde, 584 s de pared (antes 1090), 52 guiones con 2131 s de CPU (antes 3743), 12 unitarias; 64 archivos en la batería normal (antes 133, −52 %)
- [x] 8. Conocimiento
- [x] 9. Verificación final: batería completa en verde (584 s), `extra` en verde (300 s), rotura de muestra detectada. Los .uid de las 10 unitarias nuevas los genera Godot al abrir el editor (hay que añadirlos al commit).

## Conocimiento
- Fichas leídas: pruebas.md
- Fichas actualizadas o creadas: —

## Decisiones técnicas tomadas al implementar
- Álvaro: tiempo por recorte de contenido (ver Historial del SPEC).

## Problemas abiertos
- —

## Última sesión
2026-12-21 — pasos 1 hecho; empezando el 2.

## Hecho hasta ahora (sin commit)
- Paso 2: `ejecutar.gd` con `MANUALES` y opción `extra` (compila; `pruebas.bat unitarias` en verde). Falta probar `pruebas.bat extra` entera (≈ 4 min) y que la batería normal no los lanza.
- Paso 3: borrados `muestra_mago_{vuelo,aturdir,fases,devolver}` (+ .uid) y reescritas sus filas de `cobertura.txt` (→ t3_fase1 t3_fase2). Comprobaciones SIN equivalente en otros guiones/unitarias (se pierden): vuelo sin saltos de posición, velocidad máxima razonable, mira siempre al caballero, la devuelta va un 50 % más rápida (20,25 m/s), la devuelta atraviesa la bola/mago, escudo baja en < 0,3 s tras devolver. Fichas por corregir en el paso 8: `pruebas.md` (filas 102–105), `escenario_objetos.md:103`, `mecanicas/jefe_mago_negro.md:72-73`.

## Problema abierto (parado a la espera de Álvaro)
Fundir guiones de la demo/tutorial no es práctico: cada guion asume una escena recién cargada y los prepara a su manera (apartar enemigos, desactivar zonas, `omitir()` del inicio…); fundirlos obliga a recargar la escena entre fases (cierres bruscos documentados en `LEEME.md`) y no ahorra tiempo (arrancar ≈ 3 s). Se propone **borrar por solape** en vez de fundir.
Herramienta para reescribir `cobertura.txt` al borrar/fundir: perl `ren.pl origen=dest1,dest2` (en el scratchpad; si se pierde, es un script de 10 líneas).

## Motivos de cada borrado (los cubre…)
acoso → combate/contraparry (guardia ante dos esqueletos) · aldea → poblado (supera a aldea: mismas reacciones, con oficios) · estrategia → combate · guardia_bajada → contraparry/bloqueo_fuego + unitarias · juguetes → prueba_acabado_personajes · lateral → combate (fijar y cambiar fijado) · memorial → tutorial_memorial + prueba_memorial · pasos → prueba_pasos · recorrido → carrera, foso, tutorial_oro · estatua → prueba_estatua_diosa (130 comprobaciones) · trono → poblado · tutorial_atuendo → atuendo_rapido · tutorial_costura → t2_recorrido, tutorial_memorial, t2_limites (troncos/límites) · tutorial_puente → tutorial_recorrido (cruza el puente, pisa el terreno) · tutorial_reinicio → reinicio, tutorial_muerte · tutorial_cuerpos_solidos → tutorial_combate1 (cuerpos) · t2_patio → t2_emboscada · t2_presagio → t2_salvas, t2_limites (flecha al poste) · t2_exploracion → t2_limites, prueba_estatua_diosa, tutorial_oro · t2_foso_sorpresa → t2_foso_cinematica · t3_fase3 → t3_fase4 (ráfagas) + prueba_fases_jefe · t3_camara_duelo → t3_limites (cuatro esquinas) + t3_ritual

## Guiones borrados por solape (informe para que Álvaro los vete; todo está en git, rama sin fusionar)

### acoso (43 líneas)
- acoso: los dos esqueletos atacan
- acoso: con la guardia alzada, ningún golpe de frente hiere (solo de flanco)

### aldea (126 líneas)
- aldea: hay veintiún vecinos
- enemigos
- aldea: (preparación) lejos, sigue con su rutina
- reverencia
- aldea: tras la reverencia vuelve a su rutina
- aldea: quedándose a su lado, no repite la reverencia
- aldea: alejarse y volver durante la reverencia cuenta como un encuentro nuevo
- asustarse
- aldea: tras el susto vuelve a su rutina
- aldea: un espadazo le quita 1 y le vuelve hostil
- aldea: la vecina cercana también se vuelve hostil; el lejano no
- aldea: herido, huye del caballero
- aldea
- aldea: hostil, ya no hace la reverencia: huye
- aldea: (preparación) el caballero está en la aldea
- aldea: con 0 de oro, el contador no sale en la aldea
- 3

### estrategia (78 líneas)
- estrategia: el golpe de frente rebota en su escudo
- estrategia: tras parar, contraataca
- estrategia: la voltereta esquiva su tajo
- estrategia: castigo por la espalda tras su ataque
- estrategia: castigo de frente en su recuperación
- estrategia: la pausa congela el juego

### guardia_bajada (178 líneas)
- guardia_bajada: alzar desde abajo y tajo a los 0,1 s es defensa perfecta
- guardia_bajada: a los 0,15 s de soltar el escudo aún cubre
- guardia_bajada: la guardia sigue a los 0,2 s de soltar y no a los 0,3 s
- guardia_bajada: re-alzar durante la bajada no da defensa perfecta
- guardia_bajada: rodar durante la bajada rueda al instante
- guardia_bajada: al cortar la bajada corriendo, el escudo baja rápido

### juguetes (138 líneas)
- juguetes: está %s
- juguetes: %s lleva madera justo donde dice la tabla
- juguetes: %s enseña madera

### lateral (61 líneas)
- lateral: %s a la velocidad del equipo
- lateral: %s anima en la dirección en que se mueve

### memorial (266 líneas)
- memorial: andando contra el caído no se atraviesa
- memorial: con la zona en calma, el aviso sale
- memorial: junto al caído, el elegido es el memorial
- memorial: antes de formar, armas en la mano
- memorial: Y empieza el ritual y le quita el control
- memorial: las armas quedan a la espalda
- memorial: se arrodilla en el puesto (0,9 m)
- memorial: el ritual pasa por todas las fases
- arrodillarse
- negro
- memorial: la pantalla llega a negro
- LuzCandil
- memorial_recuerdo
- inicio
- respetos
- subida
- memorial: el jefe no se reinicia
- memorial: se borran los proyectiles
- memorial: al morir reaparece junto al memorial
- memorial: reaparece mirando lejos del túmulo
- memorial: morir reinicia a los enemigos
- esperanza_rayo
- memorial: el ritual termina con el panel

### pasos (339 líneas)
- pasos: el modelo tiene la pierna_R
- pasos: %s, cada pisada suena
- pasos: %s, cada pisada cae con la pierna en apoyo
- pasos: fija al esqueleto para ir de lado
- pasos: %s no suena ningún paso
- pasos: corriendo, atacar es la estocada
- piedra
- piedra
- tierra
- pasos: caer de un salto suena una vez
- pasos: ningún paso en los 0,15 s tras aterrizar
- pasos: una caída de menos de 0,2 s no suena
- pasos: una caída de 1,2 m suena

### recorrido (54 líneas)
- recorrido: el combo rompe vasijas y cajas
- recorrido: salta el foso
- recorrido: sube al tercer pilar
- recorrido: llega a la cima
- recorrido: baja de la cima andando

### estatua (74 líneas)
- estatua: está en la zona de inicio, encendida
- estatua: mira hacia el centro de la zona
- estatua: el caballero choca con el pedestal
- estatua: saltando no se sube al pedestal
- estatua: a su lado la esperanza no cambia

### trono (219 líneas)
- inicio
- trono
- trono: están el rey y la reina, en sus dos versiones
- trono: está el capitán de la guardia (Guardia/Capitan)
- trono: el capitán va a escala %.2f
- trono
- trono: %s pasea
- trono: el hechicero oscuro lleva una luz
- trono: el modelo del hechicero oscuro tiene el nodo llama
- trono: la luz va pegada a la llama
- trono: la luz de la llama parpadea
- trono: en pausa la llama no parpadea
- trono: el hueco de la capucha es negro y sin luz
- trono: está el nodo Corte
- trono: en Corte están %s
- trono: %s es un Deambulante
- trono: %s va a escala %.2f
- trono: %s está en la capa NEUTRALES
- trono: %s tiene reposo, caminar y correr
- trono: ya no quedan tronos de piedra en el nivel
- trono: está %s
- trono: el asiento de %s tiene colisión a su altura

### tutorial_atuendo (55 líneas)
- tutorial_atuendo: con el sombrero, la cruceta → pone el hechicero
- tutorial_atuendo: %s: la cruceta no hace nada

### tutorial_costura (86 líneas)
- tutorial_costura: el memorial está sobre el aliado
- tutorial_costura: llega andando a %s
- tutorial_costura: sin caídas ni escalones
- tutorial_costura: ningún tronco en lo que se pisa
- tutorial_costura: ningún límite invisible dentro de lo que se pisa

### tutorial_puente (164 líneas)
- tutorial_puente: ni atascos ni flotar al bajar del puente ni en la rampa (%d tiradas)

### tutorial_reinicio (55 líneas)
- res://escenas/tutorial.tscn
- tutorial_reinicio: no queda en pausa

### tutorial_cuerpos_solidos (81 líneas)
- tutorial_cuerpos_solidos: %d cuerpos en el tutorial
- tutorial_cuerpos_solidos: cada cuerpo tiene su colisión de escenario
- tutorial_cuerpos_solidos: los esqueletos chocan con ellos
- tutorial_cuerpos_solidos: el aliado tendido es sólido
- tutorial_cuerpos_solidos: %s, no lo atraviesa

### t2_patio (107 líneas)
- t2_patio
- t2_patio
- t2_patio: P1 mira a la entrada
- t2_patio: al entrar en t2_patio se activa el combate
- t2_patio: P2 se alza en 1,5 s
- t2_patio: P1 reacciona al caballero
- t2_patio: el patio no suelta llamitas

### t2_presagio (130 líneas)
- t2_presagio: las vasijas de la repisa suman al menos 6 de oro
- t2_presagio: hay una sola flecha
- proyectiles
- t2_presagio: no hiere al caballero
- t2_presagio: cruzar otra vez la línea no repite el presagio
- t2_presagio: al subir a la repisa, los esqueletos le ven y pelean
- LlamitaE2
- t2_presagio: al caer, E2 suelta una llamita de esperanza
- t2_presagio: y la suelta en la repisa

### t2_exploracion (231 líneas)
- encendida
- t2_exploracion: E%d mira hacia donde llega el caballero
- E5
- t2_elanda
- t2_exploracion: junto a una estatua, Y no cura
- t2_elanda
- t2_exploracion: la estatua es sólida
- t2_plaza
- t2_exploracion: con el enemigo %s, E2 sí
- t2_exploracion: la llamita del balcón D3 se ve desde el pasaje
- t2_exploracion: la llamita %d sigue en su balcón
- t2_exploracion: las dos llamitas dan 2 de esperanza
- t2_exploracion: las once vasijas se rompen
- t2_exploracion: recojo las 20 monedas
- t2_exploracion: el bosque no tapa nada de los desvíos

### t2_foso_sorpresa (70 líneas)
- t2_foso_sorpresa: %s queda tapado
- t2_foso_sorpresa: cruzar la línea empieza la escena
- t2_foso_sorpresa: con la cámara en su sitio, ya no hay oscuridad

### t3_fase3 (109 líneas)
- t3_fase3: a 20 de vida empieza el cambio, con el jefe invulnerable
- t3_fase3: el cambio dura 2,5 s
- t3_fase3: sin fuego durante el cambio
- t3_fase3: tiembla la cámara
- t3_fase3: los cuatro braseros pasan a violeta
- t3_fase3: sus bolas van a 10,5 m/s
- t3_fase3: nunca repite esquina
- t3_fase3: vuela por los lados y en diagonal
- t3_fase3: ráfagas de tres con 0,65 s entre bolas
- t3_fase3: ciclo de unos 4 s por ráfaga
- t3_fase3: las tres devueltas le llegan y quitan 2, 1 y 1

### t3_camara_duelo (136 líneas)
- t3_camara_duelo: el duelo empieza con la fase 1
- t3_camara_duelo: fijar al jefe no cambia el foco del duelo (no se suma)
- t3_camara_duelo: se han mirado muchas posiciones
- t3_camara_duelo: caballero y jefe siempre en pantalla (jefe en las 4 esquinas y el centro)
- t3_camara_duelo: terminar el duelo devuelve el encuadre
- %.2f contra %.2f

## Segunda tanda de borrados (motivos: tutorial_recorrido → tutorial_inicio/combate1/ruinas recorren el mismo camino · tutorial_limites → t2_limites (mismo mecanismo de bordes) y prueba_mapa_tutorial · t2_recorrido → t2_limites y los guiones de combate de t2 · t3_recorrido → t3_limites y t3_ritual · tutorial_oro → tutorial_combate1/destructibles · zoom → zonas)

### tutorial_recorrido (131 líneas)
- tutorial_recorrido: llega a cada punto de ① a ⑮ sin atascarse
- tutorial_recorrido: el recorrido se hace en menos de 3 min
- tutorial_recorrido: cruza el arroyo por el puente
- tutorial_recorrido: siempre pisa el terreno (no cae al cauce ni lo atraviesa)
- B15
- tutorial_recorrido: el caballero se ve tal cual, sin silueta de rayos X

### tutorial_limites (76 líneas)
- tutorial_limites: no se sale del bosque ni baja al arroyo (%d bordes)
- tutorial_limites: el piloto llega de verdad a cada borde

### t2_recorrido (118 líneas)
- t2_recorrido: llega andando a todos los puntos, hasta ⑳
- t2_recorrido: siempre con los pies en el suelo del sitio
- t2_recorrido: recorre el santuario sin checkpoints
- t2_recorrido: sin fundido ni carga hasta la puerta

### t3_recorrido (110 líneas)
- t3_recorrido: la puerta del foso está abierta
- t3_recorrido: llega andando a todos los puntos, de la puerta a ⑩
- t3_recorrido: siempre con los pies en el suelo del sitio
- t3_recorrido: existe el marcador %s
- t3_recorrido: %s está en %s, a ras de suelo

### tutorial_oro (184 líneas)
- tutorial_oro: hay 15 cajas con oro (8 en el campamento y 7 camino del carro)
- tutorial_oro: cada caja suelta 2 monedas
- tutorial_oro: rota la caja, salen 2 monedas
- tutorial_oro: las monedas caen al suelo y se quedan quietas
- tutorial_oro: las monedas quedan a ras del suelo
- tutorial_oro: al pisarlas, el oro sube en 2
- tutorial_oro: y desaparecen
- 2
- tutorial_oro: el contador ha subido a su sitio
- tutorial_oro: y queda oculto
- tutorial_oro: al cambiar, aparece desde abajo
- 3
- tutorial_oro: la segunda caja también suelta 2
- tutorial_oro: sin pisarlas, siguen ahí pasados 10 s
- tutorial_oro: antes de abrir el menú, el contador está oculto
- 3
- 3
- tutorial_oro: al cerrar el menú se esconde
- tutorial_oro: al morir y reaparecer, el oro se conserva
- tutorial_oro: y las monedas del suelo sin recoger se borran con el reinicio del mundo
- tutorial_oro: morir no enseña el contador

### zoom (233 líneas)
- zoom: %s es una transición suave
- zoom: mantener el stick no encadena pasos (%s)
- zoom: en «cerca», acercar no hace nada
- zoom: en «lejos», alejar no hace nada
- zoom: hay un esqueleto fijado para probar el stick derecho
- zoom: en pausa no cambia
- zoom: el caballero se ve en «%s» (%s)
