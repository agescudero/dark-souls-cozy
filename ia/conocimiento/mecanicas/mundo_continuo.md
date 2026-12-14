# Mundo continuo — mecánica

> El juego es un único escenario: de una zona a otra se anda, sin pantallas de carga. **Palabras clave:** mundo, tramo,
> continuo, costura, pantalla de carga, zona nueva, desplazamiento, ampliar el nivel.

## Qué hace (para el jugador)
- Se pasa de una zona a la siguiente andando, sin fundidos ni cargas, y no se nota dónde acaba una.
- En el tutorial: con el memorial del aliado formado, el derrumbe tras el arco roto deja un paso entre dos rocas hacia
  un camino nuevo; a su final, «Continuará…» y la demo (provisional).

## Reglas (norma para todo el proyecto)
La norma está en `docs/arquitectura.md`, «7. Mundo continuo». Lo esencial: zona nueva = tramo, no escena; un tramo no
nombra a otro; excepciones admitidas, menú → partida, «Reiniciar» y «Continuará…» → demo (temporal).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Desplazamiento del Tramo2 | (74, 0, −55,5) | `MapaRuinas.DESPLAZAMIENTO` |
| Camino de entrada | 4 m de ancho, a Y +0,5 | `MapaRuinas.CAMINO`, `ANCHO_CAMINO`, `ALTURA` |
| Rocas del derrumbe (mundo) | (83,5, 5,7) y (88,8, 4,9); paso ≈ 2,66 m | `MapaTutorial.ROCAS` |
| «Continuará…» (local del Tramo2) | segmento (10, 55)–(15, 55), a ≤ 0,8 m | `MapaRuinas.FIN_A`, `FIN_B`, `FinProvisional.distancia` |
| Aumento de arranque que obliga a preguntar | más de 1 s en una tarea | `docs/arquitectura.md` §7 |

## Cómo está hecho
- `NivelPorTramos` compone; cada `Tramo` trabaja en sus coordenadas locales y colgado de su nodo desplazado.
- En la costura: lo pisable es el máximo de los tramos, la altura es continua y cada celda de suelo la construye un
  solo tramo. El bosque y el esparcido se reparten como si el tramo estuviera solo y luego se filtran.
- Las rocas del derrumbe antiguo (`MapaTutorial.DERRUMBE_ANTIGUO`) solo se usan para que el bosque del tramo 1 salga
  árbol por árbol igual que antes.
- Archivos: [escenario_tramos](../estructura/escenario_tramos.md).

## Pruebas
- Unitaria `prueba_tramos` (camino transitable, altura sin escalón, zonas y suelo a ambos lados); guion
  `tutorial_costura` (se anda la costura y sale «Continuará…»).

## Relacionadas
- [tutorial](tutorial.md), [vida_muerte_reaparicion](vida_muerte_reaparicion.md) (orden de checkpoints), [memorial](memorial.md).

## Historia
- Tarea `t2-mundo-continuo`: primer reparto por tramos. (El SPEC está en `juego/tasks/t2-mundo-continuo/`.)

## Más detalle
- `docs/niveles/tutorial_02_prompt.md`, §5.1 y §5.2.
