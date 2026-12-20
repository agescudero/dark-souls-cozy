# Tutorial 04, «El sello drazgo» — sonido

Lista de lo que debería sonar, para buscar grabaciones **CC0** (dominio público: sin atribución ni regalías) o del paquete Sonniss GDC (ver `juego/audio/LEEME.md`). **No se ha descargado nada.** Mismo formato que `tutorial_03_audio.md`.

Las coordenadas de la cámara del mago son del tramo 3; las demás, del tramo 4.

## Falta por grabar

| Evento propuesto | Cuándo suena | Cómo tiene que sonar | Palabras clave |
|---|---|---|---|
| `cristal_resurge` | El cristal sube de la pila (①) | Un tono cristalino que crece, como un cuenco que empieza a cantar | crystal rise, singing bowl swell, magic appear |
| `cristal_zumbido` | En bucle desde cada cristal drazgo: la pila (20, 16,5) del tramo 3, y CO (26,5, 15) y CE (37,5, 15) del tramo 4. Radio 10 m; +3 dB al fijarlo o al intensificarse | Zumbido eléctrico grave y limpio, con un latido cada 2 s. Que no se confunda con el arcano | electric hum loop, crystal resonance, energy drone |
| `cristal_rebote` | La espada golpea un cristal | Un «ting» seco de cristal duro y chispas, sin romper nada | glass ping hit, metal on crystal, spark |
| `cristal_estalla` | Una bola rompe un cristal (③ y ⑧) | Suave, nada violento: un tintineo cristalino que se abre y un soplo de aire. Más pequeño en los de la sala | crystal shatter soft, chime burst, airy whoosh |
| `onda_cobalto` | La onda corre por el suelo hasta los sellos (③) | Un barrido de aire con un leve brillo tonal | magic wave sweep, shimmer whoosh |
| `zumbido_arcano` | En bucle desde (28,5, 18) del tramo 3, tras la derrota. Radio 9 m, con túnica o sin ella | Coral etéreo, aireado y agudo, con algo de viento: otro timbre que el del cristal | ethereal choir pad, ghostly hum, airy drone loop |
| `arcano_aparece`, `arcano_desaparece` | El puente y el oratorio se materializan o se esfuman | Un soplo luminoso que sube; el mismo, al revés | magic shimmer in, reverse shimmer |
| `arcano_niega` | Intentar cambiar de atuendo sobre suelo arcano | Un chisporroteo apagado, corto | magic fizzle, spell fail soft |
| `atuendo_cambio` | Cada cambio de atuendo (0,35 s) | Tela y metal que se recolocan, con un brillo breve | cloth swish, armor shuffle, quick magic flash |
| `primer_fuego` | El gesto antes del primer disparo | Una respiración y el cristal del bastón que se enciende | magic charge soft, staff glow |
| `hilo_luz` | En bucle en cada hilo, muy bajo | Un zumbido fino que viaja | thin energy beam loop |
| `hilo_recoge` | Un hilo se recoge hacia la puerta (⑧) | Un latigazo de luz hacia dentro | energy snap back, reverse zap |
| `sello_mitad_apaga`, `sello_deshace` | Se apaga media marca del sello; el sello entero se deshace en motas (⑨) | Un acorde que pierde una nota; un acorde que se abre y se disuelve | magic seal break, chime dissolve |
| `puerta_estremece` | La puerta baja 5 cm al romper un cristal | Piedra que cruje, polvo | stone creak short, dust fall |
| `puerta_grande_hunde` | La losa se hunde en 7 s con dos atascos (⑨) | Retumbo grave continuo, piedra que rechina contra piedra; en cada atasco, un golpe seco y piedrecillas | heavy stone door slide, rumble long, stone grind, debris |
| `viento_acantilado` | En bucle en el mirador, emisor en (36,4, 4,4) | Viento alto y abierto, sin ráfagas violentas | cliff wind loop, open night wind |
| `valle_lejano` | Durante la panorámica | Muy lejos: algún perro, una campana suelta, el viento en los pinos | distant village night ambience, faraway bell |
| `panoramica_entra` | Al cortar a la cámara de la vista | Un acorde largo y luminoso, sin ser música | reveal swell, cinematic pad short |

## Ya existen y se reutilizan

| Evento | Para qué |
|---|---|
| `fuego_lanzar`, `fuego_explota`, `fuego_fallo` | Las bolas del bastón y el chisporroteo sin maná |
| `vasija_rompe`, `moneda`, `esperanza` | El oratorio |
| `sello_apaga` | Los sellos de brasas al llegarles la onda |
| `fin_seccion` | «Continuará…» |
