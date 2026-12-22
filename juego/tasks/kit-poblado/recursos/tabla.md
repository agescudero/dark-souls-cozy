# Antes y después (1920 × 1080, sin vsync; RTX 4060)

Draws y triángulos **sin vecinos** (se mueven y falsean la comparación). «Kit» = con el kit menos sin él, vecinos quietos.

| Sitio y zoom | Draws antes → después | Triángulos antes → después | Memoria de vídeo (MB) | Kit: ms / draws / triángulos |
|---|---|---|---|---|
| oeste cerca | 727 → 665 | 49819 → 52139 | 446.8 → 447.0 | +0.06 / +15 / +4756 |
| oeste normal | 770 → 699 | 52671 → 54835 | 446.8 → 447.0 | +0.11 / +15 / +4708 |
| oeste lejos | 807 → 736 | 54450 → 56614 | 446.8 → 447.0 | +0.05 / +15 / +4708 |
| centro cerca | 866 → 822 | 58112 → 62724 | 446.8 → 447.0 | +0.57 / +14 / +6064 |
| centro normal | 1244 → 1167 | 72484 → 79484 | 446.8 → 447.0 | -0.16 / +18 / +9064 |
| centro lejos | 1336 → 1227 | 76829 → 84171 | 446.8 → 447.0 | +0.25 / +23 / +11734 |
| este cerca | 907 → 831 | 51811 → 56471 | 448.1 → 447.0 | -0.47 / +13 / +7804 |
| este normal | 1017 → 915 | 59073 → 64897 | 448.1 → 447.0 | +0.59 / +17 / +10084 |
| este lejos | 1409 → 1281 | 73801 → 80225 | 448.1 → 448.4 | +0.13 / +18 / +11176 |

Los ms totales no se comparan entre pasadas: en el mismo código van de 15 a 35 ms según lo que haga el PC.
La aldea ya no llegaba a 60 fps antes del kit (los 21 vecinos); es una tarea aparte.
