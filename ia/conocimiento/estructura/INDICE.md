# Estructura del proyecto — índice

**Cómo usarlo.** Llega aquí desde una ficha de mecánica o buscando el término en «Palabras clave». Abre **solo** la
ficha del dominio que toque: dice qué hace cada archivo y por qué funciones entrar, para leer con `grep -n` y un tramo,
no el archivo entero.

**Lecturas obligatorias según la tarea:**
- Modelar, animar o tocar un `.glb`: [arte_reglas](arte_reglas.md), siempre, antes de empezar.
- Añadir o cambiar una prueba: [pruebas](pruebas.md).
- Un archivo nuevo: añádelo a la ficha de su dominio (lo exige `prueba_salud`).

| Ficha | Qué cubre | Palabras clave |
|---|---|---|
| [arte](arte.md) | Scripts de Blender (kit, personajes, escenario), `.glb` exportados, importación en Godot, sombreadores, texturas, comandos | Blender, modelo, animación, clip, kit, glb, importar, shader, textura, madera, mago negro, mago enemigo, hechicero, estatua, diosa, Elanda, rume, poblado, raíz, presupuesto, triángulos, tabas, cuerno, empujar, atrezo, unir mallas, draw calls, vecinos |
| [arte_reglas](arte_reglas.md) | Arte como código, convenciones del muñeco, control de calidad y lecciones aprendidas | holguras, choques, yelmo, escudo, 24 fps, muelles, ANIMS, triángulos, presupuesto, tope, superficies, draw calls, órdenes de dibujo, coste, ahorro |
| [combate](combate.md) | `scripts/combate/`: `Golpe`, `BolaFuego`, `Flecha`, `Devolucion`, `Percepcion` | golpe, golpeable, proyectil, flecha, bola, devolver, percepción |
| [documentacion](documentacion.md) | Qué hay en `docs/`, `juego/README.md`, `juego/tasks/`, `referencias/` y cada sección | docs, ficha, biblia, arquitectura, SPEC, PROGRESO, referencia |
| [equipo](equipo.md) | `scripts/equipo/`: `Equipo` y `Pieza` | equipo, pieza, catálogo, velocidad, obtenidas, atuendo, ruleta, vida por equipo |
| [escenario_niveles](escenario_niveles.md) | Niveles, mapas, decorado, atmósfera, cámara y secuencias del tutorial | nivel, zona, mapa, decorado, kit de poblado, composición, atmósfera, cámara, cinemática, geometría, poblado, penumbra |
| [escenario_objetos](escenario_objetos.md) | Objetos del escenario: rompibles, interactuables, monedas, llamitas, montón de esperanza, reinicio del mundo, memorial, cuerpos, kit drazgo (y sus piezas monumentales) | destructible, interactuable, moneda, llama, checkpoint, memorial, cuerpo caído, estatua, diosa, Elanda, antorcha, drazgo, arco, columna, muro, muestra, monumental, grabado, círculo ritual, pila |
| [escenario_tramos](escenario_tramos.md) | El mundo continuo: composición de tramos, constructores de terreno y bosque, esparcido, el campamento, el santuario, la cámara de la llama y el sello drazgo (tramo 4) | vista arcana, conjunto arcano, puente etéreo, oratorio, tramo, mundo continuo, proximidad, montaje, costura, zona nueva, terreno, rejilla, límites, bosque, esparcido, santuario, foso, rampa, ladera, Elanda, desvíos, combates, patio, plaza, emboscada, arqueros, escalinata, galería, presagio, cámara de la llama, tramo 3, tramo 4, sello, sala del sello, mirador, bajada, jefe, pasillo, relieve, atmósfera de la cámara, vegetación, hiedra, derrumbe, haz de luna, panorámica, Lordania, telón, silueta, Contemplar, vista libre, mirada libre, luces lejanas, Aullido, luna, hilo de luz, sello de la puerta, estremecer, atasco, horneado, hornear, arranque, tiempo de carga |
| [escenas](escenas.md) | Las `.tscn` y los nodos clave de `demo.tscn` y `tutorial.tscn` | escena, tscn, nodo, demo, tutorial, menú de inicio |
| [herramientas](herramientas.md) | `juego/utilidades/`, rutas de Godot, Blender y Git, audio y textos | utilidad, Godot, Blender, ruta, hoja de contactos, textos.csv, audio |
| [interfaz](interfaz.md) | `scripts/interfaz/`: HUD, contadores, mensajes, cine, menú de inicio | interfaz, HUD, contador, mensaje, cine, menú |
| [jugador](jugador.md) | `Jugador` y sus componentes | jugador, caballero, componente, fijador, carrera, funda, curarse, cambio de atuendo |
| [nucleo](nucleo.md) | Autoloads y utilidades comunes: `Controles`, `Sonidos`, `Recursos`, `Arranque`, `IconosEntrada`, `EstadoJuego`, `Capas`, `Medidas`, `Efectos` | autoload, capas, medidas, radio, efectos, recursos, estado de la partida |
| [personajes](personajes.md) | `Personaje`, enemigos, NPC y `Animador` | personaje, enemigo, esqueleto, arquero, mago, aldeano, deambulante, figurante, rume, animador, flanqueo, grupo de ataque, director de disparos, salva, vigía, tabas |
| [pruebas](pruebas.md) | Batería, base de unitarias, piloto y qué cubre cada guion | prueba, guion, piloto, unitaria, batería, resultado.txt, reloj simulado, cola, batería lenta, intermitente, fixed-fps, rendimiento, medición, fps, CPU, GPU, medidor, presupuesto, draw calls, p99, ventana |
