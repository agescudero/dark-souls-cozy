# Tutorial 04, «El sello drazgo» — sonido

Lista de lo que debería sonar, para buscar grabaciones **CC0** (dominio público: sin atribución ni regalías) o del paquete Sonniss GDC (ver `juego/audio/LEEME.md`). **No se ha descargado nada.** Mismo formato que `tutorial_03_audio.md`.

Las coordenadas de la cámara del mago son del tramo 3; las demás, del tramo 4.

**Estado tras `t4-atmosfera`:** los emisores del tramo 4 están puestos en `AtmosferaSello` (nodo `Sonido`, datos en `MapaSelloAtmosfera.EMISORES` y `EMISORES_MUDOS`). Los que tienen evento suenan con los sonidos sintetizados de `Sonidos.EVENTOS` (provisionales, hasta que haya grabaciones); los que no, existen **mudos y con nombre**, como `CantoRitual` en el tramo 3, para que solo falte darles un evento.

## Falta por grabar

| Evento propuesto | Cuándo suena | Cómo tiene que sonar | Palabras clave |
|---|---|---|---|
| `viento_acantilado` | **Emisor `VientoAcantilado`, puesto y mudo**, en (36,4, 4,4). En bucle en el mirador (hoy suena `viento` de `VientoMirador`, el del bosque) | Viento alto y abierto, sin ráfagas violentas | cliff wind loop, open night wind |
| `valle_lejano` | **Emisor `ValleLejano`, puesto y mudo**, en (32, 2). Durante la panorámica | Muy lejos: algún perro, una campana suelta, el viento en los pinos | distant village night ambience, faraway bell |
| `goteo_pasillo` | **Emisor `GoteoPasillo`, puesto y mudo**, en (24, 40), fuera del pretil este del pasillo | Un goteo lejano y espaciado, piedra húmeda | slow water drip stone, cave drip ambience |
| `panoramica_entra` | Al cortar a la cámara de la vista (lo dispara `Panoramica`; sin emisor) | Un acorde largo y luminoso, sin ser música | reveal swell, cinematic pad short |
| `cristal_rebote` | La espada golpea un cristal: hoy suena `bloqueo_espada` | Un «ting» seco de cristal duro y chispas, sin romper nada | glass ping hit, metal on crystal, spark |
| `primer_fuego` | El gesto antes del primer disparo | Una respiración y el cristal del bastón que se enciende | magic charge soft, staff glow |
| `vasija_rompe` | Romper una vasija (las nueve del oratorio, y las de todo el juego): **hoy no suena nada**, no hay evento | Cerámica que revienta en pedazos, seca | pottery break, clay pot smash |
| `sello_apaga` | Un sello de brasas se apaga al llegarle la onda (③): **hoy no suena nada** | Un chisporroteo que se ahoga, brasas que mueren | embers hiss out, fire snuffed |
| `fin_seccion` | «Continuará…» (⑪): **hoy no suena nada**; el texto sí existe | Un acorde largo que se apaga, sin ser música | end card sting, soft sustained chord |

## Ya suenan (sintetizados en `Sonidos`, provisionales)

| Evento en el código | Qué es de la lista original | Dónde |
|---|---|---|
| `cristal_surge` | `cristal_resurge`: el cristal sube de la pila (①) | `CristalDrazgo.surgir` |
| `cristal_zumbido` | zumbido en bucle de cada cristal (la pila en (20, 16,5) del tramo 3, y CO (26,5, 15) y CE (37,5, 15)); radio 10 m, +3 dB al fijarlo | `CristalDrazgo` |
| `cristal_rompe` | `cristal_estalla`: una bola rompe un cristal (③ y ⑧) | `CristalDrazgo.romper` |
| `onda_cristal` | `onda_cobalto`: la onda que corre por el suelo hasta los sellos (③) | `OndaCristal` |
| `zumbido_arcano` | zumbido del puente y el oratorio, radio 9 m, desde (28,5, 18) del tramo 3 | `ConjuntoArcano` |
| `arcano_aparece`, `arcano_desaparece` | el puente y el oratorio se materializan o se esfuman | `ConjuntoArcano` |
| `arcano_niega` | intentar cambiar de atuendo sobre suelo arcano | `Jugador.negar_arcano` |
| `atuendo_cambio` | cada cambio de atuendo (0,35 s) | `CambioAtuendo` |
| `hilo_luz` | en bucle en cada hilo, muy bajo | `HiloLuz` |
| `hilo_recoge` | un hilo se recoge hacia la puerta (⑧) | `HiloLuz.recoger` |
| `sello_mitad_apaga`, `sello_deshace` | se apaga media marca del sello; el sello entero se deshace en motas (⑨) | `SelloPuerta` |
| `puerta_estremece` | la puerta baja 5 cm al romper un cristal | `PuertaDrazga.estremecer` |
| `puerta_grande_hunde` | la losa se hunde en 7 s con dos atascos (⑨) | `PuertaDrazga.abrir_con_atascos` |
| `brasas` | la antorcha del pasillo, (27,6, 33,4), −4 dB, 10 m (emisor `BrasasAntorcha`) | `AtmosferaSello` |
| `viento` | el pasillo (`VientoPasillo`, (20, 40), 20 m) y el mirador (`VientoMirador`, (32, 4,5), 30 m) | `AtmosferaSello` |
| `fuego_lanzar`, `fuego_explota`, `fuego_fallo` | las bolas del bastón y el chisporroteo sin maná | `BolaFuego` |
| `moneda`, `esperanza` | recoger el oro y la llamita del oratorio | objetos del escenario |
