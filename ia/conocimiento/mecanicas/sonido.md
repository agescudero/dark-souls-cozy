# Sonido — mecánica

> Sonidos por evento, ambientes en bucle y pasos sincronizados con los pies. **Palabras clave:** sonido, audio,
> evento, WAV, provisional, sintetizado, ambiente, bucle, pasos, pisada, suelo, aterrizaje, choques.

## Qué hace (para el jugador)
- Cada acción suena con su evento (espadazo, impacto, bloqueo, flecha, fuego, aldeanos, esperanza, moneda, curar,
  alerta de esqueleto, parry fallido, aturdido…). Si no hay grabación, suena un provisional sintetizado.
- **Ambientes en bucle** en el tutorial (grillos, viento, brasas, arroyo, búho) que suenan desde un punto y bajan con
  la distancia.
- **Pasos con los pies:** suenan cuando la animación apoya un pie (no por distancia), a cualquier marcha, de lado o
  hacia atrás; nada durante las acciones ni en el aire. El sonido depende del suelo (tierra en la aldea, piedra en lo
  demás de la demo). Aterrizar tras ≥ 0,2 s en el aire suena `aterrizaje_<suelo>`.
- En el tutorial, choques de espadas lejanos guían hacia las ruinas.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Archivos reales | `juego/audio/<evento>/` (.wav, .ogg, .mp3), uno al azar con variación de tono | `Sonidos.reproducir()` |
| Lista de eventos | tabla de `juego/audio/LEEME.md` | — |
| Apoyos del ciclo de marcha | 0 y 0,5 (de lado, 4 por ciclo) | `Animador.APOYOS_*` |
| Aire mínimo para sonar al aterrizar | 0,2 s | `Jugador.T_AIRE_RUIDOSO` |

## Cómo está hecho
- Autoload `Sonidos`: `reproducir(evento, pos)`, `reproducir_bucle()`, `salir()` (espera a soltar los bucles: evita una
  fuga intermitente al cerrar). Señal `reproducido` para las pruebas.
- Pasos: el `Animador` emite `pisada(fuerte)`; `PasosJugador` decide el sonido con `suelo_en()` del nivel (grupo `mapa`).
- Archivos: [nucleo](../estructura/nucleo.md) (`Sonidos`), [jugador](../estructura/jugador.md) (`PasosJugador`),
  [personajes](../estructura/personajes.md) (`Animador`), [herramientas](../estructura/herramientas.md) (audio).

## Pruebas
- Guion `pasos`; unitaria `prueba_pasos`; muchos guiones escuchan `Sonidos.reproducido`.

## Historia
- Tarea `pasos`: pasos con los pies (sustituyó a `PasosTutorial`).

## Más detalle
- `juego/audio/LEEME.md` (paquete Sonniss GDC 2026 y eventos); `docs/niveles/tutorial_01_audio.md`.
