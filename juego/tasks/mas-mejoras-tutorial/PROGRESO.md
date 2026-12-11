# Progreso — mas-mejoras-tutorial

## Pasos
- [x] 1. Muerte de A — `secuencia_ruinas.gd` (t_a_cae 2,5, traspié 0,8 m / 0,35 s, A muere antes que el aliado) —
  `tutorial_ruinas`. Rota con t_a_cae = 3,2: falla.
- [x] 2. Oro en EstadoJuego — `estado_juego.gd` — `prueba_estado_juego · oro`. Rota: falla.
- [x] 3. ContadorOro — `interfaz/contador_oro.gd` (nuevo), `interfaz.gd`.
- [x] 4. MonedaOro y Destructible.oro — `moneda_oro.gd` (nuevo), `destructible.gd` (`oro`, `vestir()`), `sonidos.gd`,
  `audio/LEEME.md` — guion nuevo `tutorial_oro`; caso en `aldea`. Rotas (radio 0, T_VISIBLE 999, sin zona): fallan.
- [x] 5. Cajas del tutorial — `mapa_tutorial.gd` (`CAJAS_ORO`), `nivel_tutorial.gd` (`_cajas_oro`) —
  `prueba_mapa_tutorial · cajas_oro`. Rota: falla.
- [x] 6. Sentados — `mapa_tutorial.gd` (`SENTADOS`, `objeto()`, `sentado()`, `arboles_sentados()`), `cuerpo_caido.gd`
  (`pose`), `nivel_tutorial.gd` — `prueba_mapa_tutorial · sentados`, `tutorial_decorado`. Rota: falla.
- [x] 7. Carro despejado — `VISTAS` con radios, `vistas()`, `copa_tapa_vista()` — `tutorial_decorado`. Rota: falla.
- [x] 8. Docs (CLAUDE.md, juego/README.md, docs/niveles/tutorial_01*.md, pruebas/LEEME.md), batería completa en verde
  (37 guiones, 226 s) y fotos en `arte/previews/tutorial/mas_mejoras/`.

## Decisiones técnicas tomadas al implementar
- «A ≥ 1,2 m de cualquier objeto» para las cajas se mide del centro de la caja al rectángulo (girado) del objeto.
- Cajas movidas a la mitad noroeste del campamento (en el sureste las tapaban los árboles) y regla nueva en la prueba:
  ≥ 5 m de claro hacia la cámara.
- Dos haces de luna (radio 1,5) sobre los sentados de la salida y de la curva (el SPEC lo admitía si quedaban en sombra).
- La moneda busca el suelo y los obstáculos con rayos contra `Capas.ESCENARIO` (sirve en cualquier nivel).
- Monedas en oro más saturado (B8892E, metálico 0,35): con el primer tono salían casi blancas junto a la hoguera.
- Con «Reiniciar» (oro a 0 estando oculto) el contador no se anima.
- `tutorial_oro` no recarga la escena: «Reiniciar» lo cubre la unitaria.

## Problemas abiertos
- Validación de Álvaro: CA2 (se entiende la muerte de A), CA4 (fotos de sentados y carro), CA10 (monedas y contador).

## Última sesión
2026-12-11 — tarea implementada; falta `/game-commit mas-mejoras-tutorial`.
