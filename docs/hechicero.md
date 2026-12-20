# Ficha: el hechicero (vestimenta «túnica de mago» del protagonista) — v2

- Script: `arte/personajes/caballero/hechicero_v2.py` (añade piezas al caballero ya construido). Tarea `mago-v2`
  (`juego/tasks/mago-v2/`, referencia `recursos/mago_v2_ref.png`). La v1 es ahora el mago enemigo: `docs/mago_enemigo.md`.
- No es un modelo aparte: va dentro de `caballero_v3_animado.glb`, colgado de los mismos pivotes, así que usa las
  mismas animaciones (más `mirar_baston`, solo de la túnica). El juego enseña u oculta piezas según el equipo (`AparienciaJugador`): las `mago_*` son de la
  túnica; la capa del caballero (`capa_tela`) es de la coraza. Ya no se tiñe nada.
- Vistas: `arte/previews/hechicero/` — `v2_frente`, `v2_juego`, `v2_cara`, `v2_espalda`, `comparativa_v1_v2`;
  hojas `v2_correr_rodar`, `v2_caminar_saltar`, `v2_lanzar_caer`; en el juego `v2_juego_normal`, `v2_juego_cerca`,
  `v2_juego_cerca_espalda`, `v2_juego_tras_muro`.

## Diseño

- **Sombrero granate** (`#7E1C27`) de ala muy ancha y caída, con la punta doblada hacia atrás y enroscada; cinta oscura
  con hebilla de plata. Ala (`rig_ala`, 10 cadenas) y copa (`rig_copa`, 5 huesos) flexibles con muelles.
- **Cara**: un hueco negro sin ojos (material `mago_vacio`, que el importador deja sin luz y negro: no se ve contorno).
- **Capa granate larga** con forro (`#4A1018`) y **cuello alto**; abierta por delante, cuelga a la espalda con los bordes
  por detrás de los brazos (`CAPA_ABRE` 80°; con 128° rodeaba los costados y rozaba las manos). Bajo a ≈ 6 cm del suelo.
- **Túnica negra cruzada** en V hasta el tobillo, con **abertura delantera** desde t = 0,4 del faldón; faldón de
  3 huesos por cadena (16 cadenas).
- **Cinturón** con hebilla de plata y **caída** de 11 cm (el SPEC pedía 25: a esta escala el faldón entero mide 18);
  **zurrón** a su izquierda y **colgante** con borla a su derecha; guantes y **botas negras**.
- **Bastón**: el de siempre (`baston()` sale de `hechicero_v1.py`), en reposo más abierto (`BAST_REPOSO` = (-0,62, -0,12, 1)
  en el marco del torso) para que la vara pase por fuera del ala.
  Guardado (tarea `guardar-armas`): a la espalda, casi horizontal en los riñones y por fuera de la capa granate, con
  el cristal a la izquierda (`fundas.py`, ver `docs/caballero.md`). Holgura con el ala ≥ 6 cm.
- Mangas sin ribete en el puño (no compensa: tendría que seguir a la tela).

Triángulos visibles con la túnica (piezas `mago_*` + bastón): **17.822** (categoría protagonista: tope 20.000, suelo 17.000). Antes 5.312. Tarea `mejora-modelos-triangulos`: `DETALLE = 3`, capa de 13 × 33 (misma forma), faldón de 12 filas × 55 columnas, ala de 12 × 48, copa de 18 lados, mangas y cuello más finos, y lamas de plata (solapas, cinturón, cinta del sombrero, hombros) y botas con puño, correas y puntera.

## Tela con muelles (`animaciones_v3.py`)

| Rig | Cadenas × huesos | Colisión |
|---|---|---|
| `rig_ala`, `rig_copa` | 10 × 1 · 1 × 5 | cara (`colision_ala`, `colision_copa`) |
| `rig_mago_capa` | 9 × 3 | `colision_capa_mago`: perfil de radios por alturas (`CAPA_PERFIL`), brazos con mangas, piernas, cabeza y suelo |
| `rig_faldon` | 16 × 3 | `colision_faldon`: forma de reposo, piernas (radio `pierna_r` 0,115), pies y suelo (`suelo_faldon` 0,065) |
| `rig_cinto`, `rig_colgante` | caída y colgante | las del faldón |
| `rig_manga_R/L` | mangas | brazo y, ahora, también la cara |

- **Los huesos de la capa van 4,5 cm por dentro de la tela** (`CAPA_HUESOS_DENTRO`). Al doblarse una cadena contra el suelo,
  la tela que queda por fuera del hueso sube; la que quedaba por dentro (los valles de las ondas) bajaba y lo atravesaba.
  Las colisiones descuentan ese margen; boca abajo (voltereta) el suelo de la capa sube en proporción.
- Cadenas de la capa y del faldón con 6 iteraciones y un ajuste final de largos (`Cadena(..., iteraciones, cierre)`):
  si la colisión acortaba un tramo, el hueso siguiente salía de más.
- Los muelles se declaran en `hechicero_v2.MUELLES` y las medidas en `hechicero_v2.medidas()`.

## Holguras (`comprobar_choques.py`, los 11 clips de la túnica, todos los fotogramas)

En cm. «Brazos–sombrero» es bastón, mangas y guantes contra cara y sombrero ya deformados. La tela contra el suelo cuenta
lo que baja más que el cuerpo rígido (en `correr` y `paso_*` los pies del caballero se hunden hasta 6 cm).

| Clip | capa–brazos | capa–cuerpo | capa–suelo | faldón–suelo | tela–piernas | cuello–cabeza | caída/colgante–piernas | bastón–ala | brazos–sombrero | bastón–suelo | sombrero–suelo |
|---|---|---|---|---|---|---|---|---|---|---|---|
| reposo | 5,0 | 3,4 | 5,4 | 4,9 | 7,4 | 6,3 | 10,1 | 15,7 | 6,8 | 9,1 | 54,8 |
| caminar | 4,4 | 3,4 | 7,2 | 4,0 | 2,9 | 6,0 | 3,6 | 15,0 | 6,6 | 6,7 | 55,9 |
| correr | 3,1 | 3,2 | 9,4 | 3,0 | **−3,2** | 3,6 | 1,0 | 13,8 | 5,8 | 4,6 | 52,5 |
| caminar_atras | 4,8 | 3,4 | 4,5 | 4,8 | 7,3 | 6,4 | 6,7 | 15,5 | 6,2 | 7,4 | 56,1 |
| paso_der / paso_izq | 4,9 / 4,8 | 3,3 | 4,7 | 2,1 | 0,5 | 4,5 | 8,5 / 9,7 | 14,3 / 15,3 | 6,0 / 5,2 | 5,3 / 9,0 | 52,4 / 52,8 |
| saltar | 3,7 | 3,3 | 4,6 | 3,2 | 4,0 | 5,8 | 4,8 | 13,5 | 3,5 | 7,0 | 44,8 |
| rodar | 0,4 | 0,8 | 0,3 | 1,5 | **−4,4** | 4,6 | **−0,5** | 14,0 | 2,4 | 5,8 | 0,3 |
| recibir_dano | 0,1 | 0,6 | 0,5 | 3,0 | 4,0 | 0,2 | 10,0 | 15,7 | 5,4 | 9,1 | 16,4 |
| caer_bocabajo | 0,1 | 0,2 | 3,5 | 0,7 | 2,8 | 0,2 | 4,0 | 14,1 | 1,2 | 6,2 | 1,4 |
| lanzar | 0,1 | 3,1 | 5,0 | 4,5 | 4,4 | 5,0 | 2,7 | 15,7 | 2,3 | 8,5 | 55,3 |

Además: capa–piernas ≥ 3,2 y ala–cuello alto ≥ 8,2 en todos.

**Excepción aceptada por Álvaro (2026-12-08):** en `correr` (fotograma 1) y `rodar` (fotograma 4) los clips del caballero
suben la punta de la bota hasta la cintura, en el marco del torso; ahí la túnica va fija al cinturón y la bota asoma
3–4 cm (y 0,5 cm por la caída del cinturón). Desde la cámara del juego no se ve.
Ampliada el 2026-12-09 a `esprintar` (tarea `correr`): tela–piernas −3,4 cm (fotograma 1) y caída–bota −0,4 cm
(fotograma 7), por la misma causa.

**`mirar_baston`** (tarea `clip-mirar-baston`, primer fuego): el cristal queda ante la cara en el **fotograma 8** (el código lo enciende ahí); sin cruces; bastón/mangas–cara/sombrero **1,3 cm** (fotograma 12, manga–cara), capa–brazos 2,4, bastón–ala 15,6, bastón–suelo 9,1. Termina en la pose «recoge» de `lanzar` (su fotograma 6).

Los otros 9 clips (combo, defensa, ataque en caída) imprimen las holguras pero no se exigen: con la túnica no se juegan.
No se miden las mangas contra la túnica.
Las holguras nuevas se validaron rompiendo el modelo: faldón hasta el suelo sin tope → faldón–suelo −3,6; faldón
estrecho sin colisión con las piernas → tela–piernas −2,0.
