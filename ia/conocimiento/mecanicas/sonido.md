# Sonido — mecánica

> Sonidos por evento, ambientes en bucle y pasos sincronizados con los pies. **Palabras clave:** sonido, audio,
> evento, WAV, provisional, sintetizado, ambiente, bucle, pasos, pisada, suelo, aterrizaje, choques.

## Qué hace (para el jugador)
- Cada acción suena con su evento (espadazo, impacto, bloqueo, flecha, fuego, aldeanos, esperanza, esperanza_recuperada (alivio al recoger el montón de la muerte), moneda, curar, atuendo_cambio (el cambio rápido de atuendo),
  alerta de esqueleto, parry fallido, aturdido…). Si no hay grabación, suena un provisional sintetizado.
- **Ambientes en bucle** en el tutorial (grillos, viento, brasas, arroyo, búho) que suenan desde un punto y bajan con
  la distancia.
- **Pasos con los pies:** suenan cuando la animación apoya un pie (no por distancia), a cualquier marcha, de lado o
  hacia atrás; nada durante las acciones ni en el aire. El sonido depende del suelo (tierra en la aldea, piedra en lo
  demás de la demo). Aterrizar tras ≥ 0,2 s en el aire suena `aterrizaje_<suelo>`.
- En el tutorial, choques de espadas lejanos guían hacia las ruinas, y el rótulo de zona suena con `zona_nueva`
  (`Interfaz.mostrar_rotulo_zona()`).
- En el santuario: viento en la terraza, brasas en braseros y antorchas, y explosiones apagadas con cada fogonazo hasta la
  cinemática del foso. Al caer el último mago, los bucles callan 2,5 s. Lo que aún no tiene grabación está puesto y mudo.
- En la cámara de la llama: brasas en los cuatro braseros y en la antorcha del recodo, viento tras el arco y `CantoRitual` (mudo) sobre la pila. Al caer el jefe, los bucles callan 2,5 s. El resto de lo que falta (cántico, vuelo, herido…) lo pondrá cada actor cuando haya grabación: `docs/niveles/tutorial_03_audio.md`.

- El cuerno del vigía es un toque ronco y grave con eco largo (≈ 2,75 s), sintetizado a archivo.
- Al empezar partida desde el menú suena `empezar_partida` (campanada grave de ≈ 3,6 s, provisional `Sonidos._campana()`).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Archivos reales | `juego/audio/<evento>/` (.wav.ogg.mp3), uno al azar con variación de tono | `Sonidos.reproducir()` |
| Lista de eventos | tabla de `juego/audio/LEEME.md` | — |
| Apoyos del ciclo de marcha | 0 y 0,5 (de lado, 4 por ciclo) | `Animador.APOYOS_*` |
| Aire mínimo para sonar al aterrizar | 0,2 s | `Jugador.T_AIRE_RUIDOSO` |
| Emisores del santuario (los mudos, con `stream` nulo y sin evento) | tabla de `docs/niveles/tutorial_02_audio.md` | `MapaRuinasAtmosfera.EMISORES_MUDOS`, `EXPLOSIONES` |
| Emisores de la cámara de la llama (los que suenan y el mudo) | tabla de `docs/niveles/tutorial_03_audio.md` | `MapaCamaraAtmosfera.EMISORES`, `EMISORES_MUDOS` |

## Cómo está hecho
- Autoload `Sonidos`: `reproducir(evento, pos)`, `reproducir_bucle()`, `salir()` (espera a soltar los bucles: evita una
  fuga intermitente al cerrar). Señal `reproducido` para las pruebas.
- Pasos: el `Animador` emite `pisada(fuerte)`; `PasosJugador` decide el sonido con `suelo_en()` del nivel (grupo `mapa`).
- Archivos: [nucleo](../estructura/nucleo.md) (`Sonidos`), [jugador](../estructura/jugador.md) (`PasosJugador`),
  [personajes](../estructura/personajes.md) (`Animador`), [herramientas](../estructura/herramientas.md) (audio).

## Pruebas
- Guiones `carrera`, `t2_atmosfera`; unitaria `prueba_modelos`; muchos guiones escuchan `Sonidos.reproducido`.

## Historia
- Tarea `menu-inicio`: eventos `empezar_partida` y `menu_mover` (el «tic» del menú de inicio).
- Tarea `t5-refugiado`: evento `sollozo` (bucle en el refugiado; provisional `Sonidos._sollozo()`). El oyente es la
  cámara, a 30 m del caballero: el alcance de un bucle 3D tiene que contar con ello.
- Tarea `pasos`: pasos con los pies (sustituyó a `PasosTutorial`).
- Tarea `t2-atmosfera`: emisores del santuario.
- Tarea `t3-atmosfera`: emisores de la cámara de la llama.

## Más detalle
- `juego/audio/LEEME.md` (paquete Sonniss GDC 2026 y eventos); `docs/niveles/tutorial_01_audio.md`.

- Tarea `fijar-blancos`: dos eventos del cristal drazgo: `cristal_zumbido` (bucle, `reproducir_bucle`; sube 3 dB al fijarlo) y `cristal_rompe`; el rebote del acero reutiliza `bloqueo_espada`.
- Tarea `t3-cristal-pila`: dos eventos nuevos, `cristal_surge` (acorde cristalino suave al resurgir el cristal de la pila) y `onda_cristal` (soplo largo de la onda del estallido); el estallido en sí sigue siendo `cristal_rompe`.
- Tarea `t5-atmosfera`: emisores del descenso (viento, grillos, arroyo, brasas) y siete mudos con nombre (poblado ×4, perro, puerta, voces); lo que falta, en `docs/niveles/tutorial_05_audio.md`. El viento calla en el último recodo.
- Tarea `pulir-descenso`: `cuerno_vigia` pasa del zumbido provisional a `juego/audio/cuerno_vigia/cuerno.wav` (`utilidades/generar_cuerno.gd`, variante «c»; unitaria `prueba_modelos`).
