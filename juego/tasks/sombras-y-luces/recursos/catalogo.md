# Catálogo de ajustes de sombra: qué ahorra cada uno

Exportado, 1920×1080, 2026-12-26. Ms que se ahorran respecto a la base, del punto que menos al que más gana (mediana de
la diferencia ronda a ronda, 5 rondas alternadas). Base RTX 4060: 3,6–8,2 ms. Base integrada: 55–168 ms.
Datos: `ajustes/informe.md` (B, C, D, E, bosque) y `ajustes2/informe.md` (A1, A2, E2; en `ajustes/`, E2, A1 y A2
salieron con tirones de la propia medida y no valen). Base completa a la manera de `rendimiento-base`: `base/informe.md`.

| Id | Ajuste | RTX 4060 | Integrada | Se ve | Hoja | Propuesta |
|---|---|---|---|---|---|---|
| E1 | Mapa de sombras 4096 → 2048 | 0,02–0,09 | 0,2–3,5 | borde algo más dentado, de cerca | `e1_2048` | sí |
| E2 | Filtro del borde, un escalón menos | 0,02–0,10 | 0,8–2,2 | borde algo más dentado, de cerca | `e2_suave` | sí |
| E2 | Filtro duro (dos escalones) | 0,02–0,13 | 1,0–2,5 | dientes claros | `e2_duro` | no |
| B1 | Un solo tramo | 0–0,05 | 0–2,4 | sombras gordas y borrosas, grano en el yelmo | `b1_orto` | no |
| B1 | 2 tramos / 4 recolocados | ≈ 0 / peor | no cumple / peor | — | `b1_2` | no |
| B2 | Alcance 38 m | 0 | 0 | nada: con cámara ortográfica no actúa jugando | `b2_38` | no |
| C | Apagar focos fuera de plano | 0 | 0 | nada (Godot ya los descarta) | — | no se programa |
| D | Sin sombra la luna del caballero | 0–0,15 | 0–1,7 | su sombra queda muy tenue | `d_luna` | no |
| A1 | Detalle del escenario sin sombra | 0–0,09 | solo ejército, 1,4 | se pierden sombras de hiedra y similares | `a1_detalle` | no |
| A2 | (techo) personajes sin ninguna sombra | 0–0,13 | 0–1,7 | todo | `a_personajes` | no se programa |
| — | **Fuera del catálogo:** bosque sin sombra | 0–0,44 | 0–7,2 (cámara) | cámara: solo fuera de los muros; ejército: nada | `x_bosque` | preguntar |

Techo de la tarea (sin ninguna sombra): 4060, 0,15–0,94 ms; integrada, 1,7–13 ms.
