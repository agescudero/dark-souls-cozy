# Progreso — mecanica-memorial

## Pasos
- [x] 1. Cadáveres sólidos — archivos: `scripts/escenario/cuerpo_caido.gd` (caja_silueta, crear_colision),
  `scripts/personajes/aliado.gd` (_hacer_solido, centro_tendido) — pruebas: guion `tutorial_cuerpos_solidos`
  (validado rompiendo: sin colisión → 12 fallos).
- [x] 2. Infraestructura de reinicio — `Enemigo.jefe`, `reinicio_memorial`, `revivir()` con `_vida_n` (corrutina
  anulable), `_al_revivir()` (Esqueleto, Arquero), `rearmarse = false` por defecto; `reinicio_memorial = false` en
  claro, presagio, A y B; proyectiles en el grupo `proyectiles`; `Memorial.reiniciar_enemigos()`; reinicio al morir en
  la demo (`Nivel._al_reaparecer`). Probado en el guion `memorial` (validado rompiendo: rearme por defecto, corrutina
  sin anular y proyectiles sin borrar → falla cada uno). Guion `equipo` adaptado (revive a e1 con `revivir()` en vez de esperar el rearme).
- [x] 3. Estado y reglas puras — `scripts/escenario/reglas_memorial.gd`, `EstadoJuego.memoriales` /
  `formar_memorial` / `memorial_formado` — pruebas: `prueba_memorial.gd` (validada rompiendo: 3 fallos; y el caso del
  puesto con el frente torcido, que se añadió tras el fallo encontrado en la demo: 2 fallos con el código viejo).
- [x] 4. Arte del túmulo — `arte/escenario/memorial/memorial_v1.py` → `memorial_v1.glb` (1.472 triángulos), vistas en
  `arte/previews/memorial/`. Importado con `importar_personaje.gd` (como el trono: la unitaria del acabado lo exige).
  Falta que Álvaro lo vea.
- [x] 5. Clips — `respetos`, `arrodillarse`, `hurgar`, `incorporarse` en `animaciones_v3.py`; medidas nuevas en
  `comprobar_choques.py` (`medir_memorial`: manos–cabeza, manos–suelo, cuerpo–suelo; fundas en todos los fotogramas):
  todo ≥ 0 con coraza y túnica. Hoja `arte/previews/caballero/memorial_hoja.png`. `.glb` copiado e importado; clips en
  `Jugador.CLIPS_ACCION`. Falta que Álvaro los vea.
- [x] 6. Componente `Memorial` — `scripts/escenario/memorial.gd`; `Jugador.invulnerable_guion`; textos
  `memorial_*`; estilo de panel `memorial`; 4 sonidos provisionales (`memorial_candil` en bucle);
  `DecoradoTutorial.material_piedra_vieja()` (compartido con el túmulo).
- [x] 7. Demo — caído en la zona de inicio (`Nivel._caido_de_inicio`, `CuerpoCaido.armas_enteras`, `color_capa`) y su
  memorial; guion `memorial` (35 comprobaciones, verde).
- [x] 8. Tutorial — `SecuenciaRuinas` (memorial sobre el aliado al tenderse, salida cerrada ⑮), `Aliado.tendido` / `enterrar()`; guion `tutorial_memorial` (31 comprobaciones; validado rompiendo: aviso sin la regla de zona, reinicio en el tutorial y salida siempre abierta → falla cada uno); `tutorial_ruinas` forma el memorial antes de salir.
- [x] 9. Documentación y batería — `CLAUDE.md`, `docs/caballero.md`, `docs/niveles/tutorial_01.md` y `_audio.md`, `juego/README.md`, `pruebas/LEEME.md`; capturas en `arte/previews/memorial/juego/`; `pruebas.bat` verde (216 s).

## Decisiones técnicas tomadas al implementar
- La caja de cada cuerpo no lleva medidas fijas: se calcula de la silueta real del cuerpo posado (piezas rígidas
  visibles, sin capa/penacho con esqueleto ni las armas de las manos), recortada 3 cm por lado; tendidos, 0,35 m de alto
  como mucho. Sale ≈ 0,73 × 0,29 × 0,87 m en el campamento (el SPEC estimaba 0,55 × 0,35 × 1,15).
- El aliado: la caja en el marco de su modelo, como nodo hermano (`AliadoTendido`), con excepción de colisión para que
  no se empuje a sí mismo.
- El guion de cuerpos sólidos se llama `tutorial_cuerpos_solidos` (no `cuerpos_solidos`): los guiones que juegan el
  tutorial tienen que empezar por `tutorial_`. El cuerpo de la demo se comprueba en `memorial`.
- No hay Python en este PC: los GIF se sustituyen por hojas de fotogramas con `hoja_fotogramas.gd`.
- **Arrodillarse sin hundir los pies:** con piernas rígidas, cualquier interpolación entre de pie y plegado mete los pies
  bajo el suelo; las claves de `arrodillarse` e `incorporarse` van cada 3–4 fotogramas, todas pegadas al suelo.
- **Orientación del túmulo:** su ancho (1,1 m) va a lo largo del cuerpo y su frente hacia un lado del cuerpo
  (`Memorial.transform_sobre`): así tapa el cuerpo y el caballero se arrodilla a su costado, no ante la cabeza o los pies.
- **Caído de la demo:** en (2,2, 0, 10,7), girado 100°, a la derecha de la salida a las ruinas. El sitio del SPEC
  (−2,2, 11,2) lo ocupan `CajaInicio1` y `CajaInicio2`.
- `hurgar` se repite volviendo a poner el clip cada segundo (el selector de acciones no hace bucle).
- Si el caballero se atascara camino del puesto, se le coloca y se vuelven a guardar las armas al instante (la `Funda`
  toma el salto por una aparición).
- **Cinta que ondea** (pedido de Álvaro tras probarlo): `arte/shaders/cinta.gdshader`, vértices desplazados según lo lejos que estén del nudo (de lado y algo hacia atrás, nunca hacia el escudo; desfase por sitio). Captura de cerca: `arte/previews/memorial/juego/cinta_vaiven.png`.
- **Orientación del túmulo al formarlo** (pedido de Álvaro tras probarlo: desde arriba, el escudo miraba al norte y no se leía): el memorial gira en el negro para que su +Z (el escudo) mire hacia donde estaba el caballero al pulsar Y, invirtiendo solo la componente vertical en pantalla si quedaba arriba (`ReglasMemorial.frente_tumulo`, con la cámara activa). El caballero se arrodilla en el lado desde el que pulsó (`puesto_formar`). El giro se guarda en `EstadoJuego.memoriales` (antes `true`, ahora el ángulo) y se aplica al recargar. Descansar y reaparecer usan ya el frente nuevo.
- El caído y el memorial de la demo cuelgan de la raíz de la escena (no del `Nivel`, que es `@tool`): como hijos suyos, al cerrar salían ~35 `ERROR: Parameter "material" is null`. **Corrección (2026-12-11):** ese error no era del caído. Es un fallo intermitente que ya tenía la base de la rama (`aee44e6`; `memoria` falla 5 de 16 tiradas sin nada del memorial): el destello del caballero cuando la escena se descarga encima. Lo arregló en `main` la tarea `fallo-memoria-materiales` (4b08449; en `main`, 0 de 16) y llegará al traer `main` en `/game-commit`. Colgar el caído de la raíz no hace daño y se deja; probablemente bastaba con el `Nivel`.
- El `Memorial` recibe su transform **antes** de `add_child`: si el memorial ya estaba formado, `_ready` entierra al aliado y el `Aliado` necesitaba seguir colocado.
- **Orden de `ANIMS`:** los 4 clips nuevos van antes de `rodar`, `recibir_dano` y `caer_bocabajo`. Al final de la lista cambiaban la pose de reposo del `.glb`, la mano derecha de `lanzar` (pista sin animar) quedaba en otro sitio y la bola de fuego nacía en el suelo y estallaba al salir (fallo del guion `equipo`). Anotado en las lecciones de `CLAUDE.md`.
- `ReglasMemorial.puesto` comparaba longitudes de vectores normalizados (siempre 1): elegía mal el lado. Corregido con distancia en el suelo y prueba unitaria.

- **Al traer `main` (2026-12-11; sigilo, pasos, oro y sentados, error-puente, fallo-memoria-materiales):** choques solo de listas (sonidos, documentación, `sigilo = false` junto a `reinicio_memorial = false`), resueltos con ambos lados. `Enemigo.revivir()` no restablecía el sigilo: un muerto volvía con los ojos encendidos; ahora, como `reiniciar()`, vuelve desprevenido y a su mirada inicial (comprobación nueva en `memorial`). El guion `sigilo` activa `rearmarse` en el esqueleto cuyo rearme prueba; `tutorial_cuerpos_solidos` cuenta 8 tendidos más `MapaTutorial.SENTADOS` y empuja también a `SentadoCurva`.

## Problemas abiertos
- (ninguno)

## Última sesión
2026-12-10 — todo hecho y batería en verde. Pendiente: que Álvaro valide CA4, CA15, CA16 y CA17 jugando; después `/game-commit mecanica-memorial`.
