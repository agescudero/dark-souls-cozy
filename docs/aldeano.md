# Ficha: los aldeanos

Tarea `mejorar-aldeanos`. Doce tipos de vecino que viven en el poblado de la zona `aldea` de la demo (21 en total).

## Plantel

| Tipo | Rasgos | Madera | Utensilio | Puesto |
|---|---|---|---|---|
| Granjero | sombrero de paja, zurrón | roble | azada | huerto |
| Leñador | gorro de lana, barba larga | cedro | hacha | tajo |
| Panadera | cofia, delantal blanco | arce | pala con pan | horno |
| Herrero | calvo, barba cuadrada, delantal de cuero | nogal | mazo | fragua |
| Pescador | sombrero flexible, botas altas | haya | caña | estanque |
| Pastora | pañuelo y bufanda | olivo | cayado | corral |
| Anciana | moño, chal | boj oscuro | bastón | banco (teje sentada) |
| Niño / Niña | pequeños (74 %), sin cejas; coletas la niña | arce / haya | — / flor | juego (en el sitio) |
| Mercader | sombrero con pluma, bolsa, fardo | olivo viejo | bolsa | mercadillo |
| Tabernera | pelo recogido, delantal | roble | jarra | mesas |
| Guardia | gorra acolchada con refuerzos, tabardo, bigote | tejo | lanza | garitas de las entradas |

- **Cuerpo y cara:** `arte/personajes/aldeano/aldeano_v2.py` (`VARIANTES`, `TOCADOS`, `UTENSILIOS`). Las mismas proporciones
  y el mismo rostro humano que el rey, la reina, el curandero y el sacerdote (elipsoide, pinceladas, pelo en tiras), piel
  de madera y telas con trama (estándar de tejido, `arte_reglas.md`). Torso redondeado, faldón y mangas con muelles,
  manos de muñón sin dedos (mitón, puño cerrado si empuñan algo y pulgar de tocón). 10.686–11.864 triángulos cada uno (común, 12.000); `-- contar` imprime los doce. Cada oficio añade su detalle en `_x_<oficio>` (`OFICIOS`). Vistas: `blender --background --python aldeano_v2.py -- <tipo>`;
  hojas en `arte/previews/aldeano/` (`hoja_plantel_v2.png`, `con_realeza.png`).
- **Clips:** `clips_aldeano.py`. Todos tienen reposo, caminar, correr, reacciones (`reverencia`, `asustarse`, `saludar`,
  `asombro`), sociales (`hablar`, `escuchar`, `reir`, `senalar`), descanso (`sentarse`, `sentado`, `levantarse`,
  `estirarse`, `bostezar`, `comer`), `recibir_dano` y `caer_bocabajo`; cada tipo, además, los de su oficio (`OFICIO`) y
  los niños los de juego. Los utensilios largos no siguen al brazo: su pivote («baston») se orienta con la clave `BAST`.
- **Exportar:** `animaciones_v3.py -- personaje aldeano_<tipo>`; copiar el `.glb` a `juego/arte/aldeano/` (con su `.import`,
  que lleva `import_script`) y añadir su madera en `Maderas.PERSONAJES`.
- **Holguras:** `comprobar_choques.py -- personaje aldeano_<tipo> <clips…>`. Quedan sin cerrar unos 1,2 cm de la
  bocamanga contra el puño o el mango, y la tela del faldón contra las botas al correr o sentarse (hasta ≈ 9 cm, al
  levantarse): las botas asoman bajo el bajo y no se ve.

## En el juego

- Escenas `escenas/aldeano_<tipo>.tscn` (cada una con su `PerfilAldeano` de `datos/aldeanos/<tipo>.tres`), script
  `scripts/personajes/aldeano.gd`. En `demo.tscn`, nodo `Aldeanos` con 21 vecinos y `color_ropa` por individuo.
- **Perfil de oficio** (`PerfilAldeano` + `ActividadAldeano`, datos): actividades con clip, fase, puesto, duración, peso,
  clip de entrada y de salida (sentarse/levantarse).
- **Fases «de pega»:** `TRABAJO → DESCANSO → COMIDA → CHARLA` en bucle, con duración al azar y fase inicial distinta por
  vecino (`PlanRutina`, lógica pura con prueba unitaria). Entre actividades pasea.
- **Puestos** (`Puesto`, grupo `puestos`) repartidos por `VidaAldea` (reservas con aforo). El poblado (`PobladoAldea`)
  los coloca con las piezas del escenario (huerto, tajo, fragua, horno, estanque, corral, taberna, mercadillo, bancos).
- **Estados:** a los de siempre (`RUTINA, REVERENCIA, SUSTO, HUIDA, HERIDO, MUERTO`) se suman `IR_A_PUESTO`,
  `TRABAJANDO`, `CHARLANDO` y `SALUDANDO`. Una reacción cancela la actividad y suelta el puesto.
- **Charlas:** de dos en dos; el que empieza camina hasta el otro, se encaran a 1,1 m y se turnan (`hablar`/`escuchar`/`reir`)
  cada 4 s. Si uno huye, muere o es golpeado, el otro lo deja.
- **Reacciones al caballero (radio 3 = 1,75 m, una por encuentro):** coraza → reverencia (el guardia, «firmes»); túnica →
  susto (los niños, además, corren a esconderse); otra ropa → saludo con la mano (quien trabaja solo levanta la vista y
  sigue; los niños se acercan y lo siguen a 2 m hasta 8 s).
- **Hostilidad, huida y muerte:** como siempre (primer golpe: hostil y huye, también los vecinos a ≤ 6 m; 2 golpes: muere
  y el cuerpo se queda). Nadie sale de la zona `aldea`.
- Sonidos: los de siempre (`aldeano_reverencia`, `aldeano_susto`, `aldeano_herido`, `aldeano_muere`, sintetizados). Sin
  sonidos de oficio todavía (el fotograma del golpe de hacha, mazo y azada está en `ActividadAldeano.golpe_en` y
  `F_GOLPE` de `clips_aldeano.py`, listo para engancharlos).
