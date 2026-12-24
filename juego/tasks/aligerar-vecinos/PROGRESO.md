# Progreso — aligerar-vecinos

## Pasos
- [x] Unir las piezas de cada vecino al importar (A, B y C): `arte/unir_personaje.gd`, `arte/shaders/personaje_unido.gdshader`,
  `arte/importar_personaje.gd`, `arte/shaders/madera.gdshader`, los 12 `.glb.import` — `prueba_modelos · vecinos_unidos`
- [x] Color de ropa de vecinos y refugiado — guiones `poblado` y `t5_refugiado`
- [x] Animar a 8 Hz fuera de pantalla (D): `aldeano.gd`, `animador.gd` — guion `poblado`
- [x] Presupuesto de triángulos sin las mallas de solo sombra: `arte/presupuesto_triangulos.gd`
- [x] Pruebas validadas rompiendo el código (pieza con sombra, hueso 1 cm, pista de la cabeza, sin tinte, sin apagar,
  sin ritmo reducido, reacción a saltos)
- [x] Medida antes/después, fotos y arranque — `recursos/tabla.md`, `recursos/fotos/`

## Conocimiento
Actualizadas `estructura/{INDICE,arte,personajes,pruebas}.md` y `pruebas/cobertura.txt`.

## Decisiones técnicas tomadas al implementar
- `Animador` no cambia sus filtros de rutas: los vecinos no usan guardia ni capa de brazos.
- `refugiado.gd` (no previsto) usa el modelo del niño: su ropa apagada se adaptó.
- Reimportar: cambiar `nodes/root_name` en los `.import` (también hace que la carpeta principal reimporte al fusionar).
- D retrasa solo la pose; `fotograma()` y la lógica van al día.
- B y C van en el mismo script; no hay medidas separadas de cada uno.
- CA8 con `pruebas.bat cambios` por bloques (norma nueva de CLAUDE.md), no la batería completa.

## Problemas abiertos
- Las medidas «antes» ya cumplen p99 ≤ 16,6 ms: aquí no se reproduce el «no llega a 60 fps».
- Sombras: sin niveles de detalle salen algo más redondas (≈ 3 px en primer plano). Lo valida Álvaro (CA6).
- Al reimportar los vecinos, Godot puede reescribir los `.import` de `arte/texturas/` sin mipmaps. Se restauran con
  `git checkout -- juego/arte/texturas` y reimportando (`recursos/alternar.sh` lo hace solo).

## Última sesión
2026-12-24: implementado y medido; falta validar a ojo y con el PC libre.
