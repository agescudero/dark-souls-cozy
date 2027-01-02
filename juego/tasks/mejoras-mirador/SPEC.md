# Mejoras del mirador: bosque que tapa el pozo y cámara en tercera persona

- **Tarea:** `mejoras-mirador`
- **Estado:** implementada
- **Creada:** 2027-01-01 · **Última revisión:** 2027-01-02

## Petición original

> - Mirador. Árboles en la zona inferior para tapar el degradado. AHora mismo se ve una especie de pozo sin detalle y queda mal. Más copas de árboles para taparlo.
> - Mirador. Cámara un pelinito más atrás, para que se vea un poco el cogote del personaje, que no parezca tanto una primera persona, sino una tercera cercana.

## Resumen

En la vista del mirador del tramo 4 (el plano de la panorámica y «Contemplar», `Panoramica`), un bosque denso de pinos y
copas redondas tapa la franja donde el paisaje pintado se acaba, y la cámara pasa a una tercera persona cercana que orbita
al caballero: siempre se le ve de espaldas.

Causas medidas en el refinado:
- **Pozo:** bajo los −15° de elevación el telón repite su última fila de píxeles (rayas). Las copas C1 bajan con pendiente
  0,9 y quedan casi todas por debajo del encuadre; solo asoman unos conos negros.
- **Caballero invisible:** mide ≈ 1 m; con la cámara a 2,2 m de alto y 1,6 m detrás queda justo bajo el borde inferior.
- **Tramado raro en el pretil:** el efecto «no tapar al caballero» (`no_tapar.gdshaderinc`) sigue activo en la vista y
  agujerea el pretil.

## Experiencia de juego buscada

Asomarse y contemplar: el caballero de espaldas, grande en primer término (cabeza y hombros), el pretil, un bosque que baja
por la ladera y, detrás, Lordania. Al girar la vista, la cámara le rodea y él se vuelve hacia donde mira.

## Alcance

- **Incluye:** plano de la panorámica y vista libre «Contemplar»: distancia y órbita de la cámara, caballero orientado y
  legible, bosque nuevo, sin tramado en el pretil.
- **No incluye:** cambios en los PNG de los telones ni en `panoramica.py`; la cámara isométrica del juego; tiempos, rumbos,
  botones y límites de giro del plano y de la vista libre; el mirador del poblado Rume; las rayas del mar al extremo
  izquierdo (se leen como reflejos).

## Diseño

### Cámara

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Distancia detrás (`retroceso`) | **3,8 m** (antes 1,6) | sí | `Panoramica.retroceso` |
| Altura de ojos en reposo (`altura_ojos`) | **2,7 m** (antes 2,2) | sí | `Panoramica.altura_ojos` |
| Pivote de la órbita | 1,0 m sobre los pies | sí | `Panoramica.altura_pivote` (nuevo) |
| Cabeceo de referencia | −14° (`cabeceo_c`) | no | — |
| Paralaje lateral | 0 m (antes 2) | sí | `Panoramica.paralaje` |

**Órbita** (probada en el refinado), igual en el plano y en la vista libre:

    desfase = (0, altura_ojos − altura_pivote, retroceso)
    pos = base + (0, altura_pivote, 0) + Ry(−rumbo) · Rx(cabeceo − (−14°)) · desfase
    mirada = GuionPanoramica.direccion(rumbo, cabeceo)

Así el caballero ocupa el mismo sitio de la pantalla con cualquier rumbo y cabeceo. Va como función estática pura en
`GuionPanoramica`. Los telones, el cielo, las luces y el Aullido siguen centrados en el ojo en reposo (`_centro`): la
cámara se separa pocos metros de ellos y no se nota.

- El caballero se orienta al rumbo de la cámara (`Jugador.orientar()`) en cada fotograma del plano y de la vista libre; al
  salir queda mirando al norte.
- Su luz (`AcompanaCaballero`) **no** se apaga en la vista (hoy `_ocultar_otros_tramos()` la oculta). Si aun así no se lee
  la silueta del yelmo, se sube esa luz solo durante la vista.
- Transparencias: mientras la cámara de vista es la actual, `jugador_pos` no puede agujerear nada (p. ej. `CamaraIso` solo
  avisa si es la cámara actual y `Panoramica` lo manda lejos al entrar). Al volver, como siempre.

### Bosque (sustituye a las 1.200 copas C1)

| Parámetro | Valor inicial | ¿Ajustable? |
|---|---|---|
| Árboles | ≈ 7.000 | sí (`Panoramica.copas`) |
| Formas | 2: pino (cono de 6 lados) y copa redonda low-poly, ≈ 60 / 40 %, revueltas | sí |
| Distancia al asomo | 17–150 m, más densos cerca; nunca en `MapaSello.MAPA.grow(MARGEN)` | sí |
| Arco | −120°…+75° (`ARCO_DESDE/HASTA`) | no |
| Cima de cada árbol, como elevación desde el ojo en reposo | `lerp(−33°, −15°, k^0,6)` ± 1,2°, k = distancia de 0 a 1 | sí |
| Tope de la cima | −13,5° (las luces del poblado empiezan en ≈ −11,5°) | no |
| Ancho / alto | 2,2–4,2 m × (0,7 + 0,8·k); alto del pino 1,5–2,3 × ancho; copa redonda ≈ 1–1,3 × | sí |
| Color | de (0,022, 0,040, 0,052) cerca a (0,12, 0,17, 0,27) lejos, ± 20 %; `vertex_color_is_srgb` | sí |
| Material | sin sombreado, sin niebla, sin sombras, color por instancia | no |

La elevación (y no una pendiente fija) es lo que cierra la franja: las cimas lejanas suben hasta donde acaba el arte.
La muestra solo tenía pinos y parecía una sierra: variar tamaños y formas. Si queda una raya de telón sobre las cimas,
subir la cima lejana hasta −14°.

### Casos límite

- Muerte o salir del árbol en pleno plano (depuración): `_restaurar()` deja orientación, luz y transparencias como estaban.
- Pausa: la órbita se congela con el resto.
- Cada atuendo (coraza / túnica con sombrero): el sombrero abulta más; comprobar que no tapa el poblado.
- Ventanas más anchas o estrechas que 16:9: el caballero sigue centrado; los límites de rumbo no cambian.
- La cámara, al orbitar, no atraviesa muros ni pretil en todo el rango (rumbo −83…+38°, cabeceo −14…+8°).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Distancia | 3,8 m (cabeza y hombros) | 2,4 m (solo penacho) y 3,0 m (recomendación de Claude) | Álvaro |
| Al girar | Órbita alrededor del caballero, en rumbo y cabeceo | Girar sobre sí misma: el caballero sale del encuadre | Álvaro |
| Árboles | Pinos y copas redondas | Solo pinos (sierra); solo redondas (no casan con el fondo) | Álvaro |
| Alcance | Plano y «Contemplar» | Solo uno: son la misma vista | Claude |
| El caballero gira con la cámara | Sí, para ver siempre el cogote | Quieto: de perfil al mirar a los lados | Claude |
| Paralaje lateral | Fuera | Con la órbita ya hay paralaje y ±2 m le sacan del centro | Claude |
| Telones | Sin tocar | Alargar el arte hacia abajo: más caro y no es lo pedido | Claude |

## Impacto en lo existente

- `t4_recorrido` comprueba `pan.bosque.visible`; `prueba_copas_de_c1` fija 1.200 copas, ≥ 20 m y 3–6 m: se reescribe.
- `pendiente_ladera` queda sin uso: se quita.
- Bosque y paisaje solo existen durante la vista (`visible = false` fuera): no cambia el juego normal.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/panoramica.gd` | exportados de cámara; `_entrar()`, `_poner_pose()`, `_poner_pose_libre()`, `_ocultar_otros_tramos()`, `_mostrar()`, `_restaurar()`, `_construir_bosque()`, `_malla_copa()`, `_material_copa()` (ya tiene 578 líneas: sacar el bosque a `bosque_panoramica.gd`) |
| `juego/scripts/escenario/bosque_panoramica.gd` (nuevo) | nodo con los dos `MultiMesh`; `Panoramica.bosque` pasa a ser él |
| `juego/scripts/escenario/mapa_panoramica.gd` | `copas()`: posición, tamaño, forma y color |
| `juego/scripts/escenario/guion_panoramica.gd` | función estática de la órbita |
| `juego/scripts/escenario/camara_iso.gd` | `_avisar_transparencias()` |
| `juego/pruebas/unitarias/prueba_guion_panoramica.gd` | órbita y copas |
| `juego/pruebas/guiones/t4_recorrido.gd` | caballero a la vista y orientado |
| `juego/pruebas/cobertura.txt` | el archivo nuevo |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/camara_y_fijado.md` («El plano de la panorámica»),
  `ia/conocimiento/estructura/escenario_tramos.md` («La panorámica del mirador»), `estructura/arte_reglas.md` («Coste y
  ahorro»).
- **Actualizar o crear al terminar:** las dos primeras (cámara, órbita, bosque, archivo nuevo).
- **Corregido durante el refinado:** nada.

## Arte y sonido

Sin modelos ni sonidos nuevos: las dos mallas de árbol son por código. Referencias en `recursos/`: `0_antes.png`,
**`camara_C_3_8m.png` (distancia elegida)**, `orbita_mirando_arriba.png`, `orbita_mirando_oeste.png`. Las muestras usan
solo pinos y no giran al caballero. `camara_A_2_4m.png` y `camara_B_3_0m.png` son las descartadas.

## Coste de rendimiento

- **Qué se añade:** ≈ 7.000 árboles (antes 1.200) en 2 `MultiMesh`; malla de ≤ 24 triángulos cada una (≤ 170.000 en total);
  sin luces, sombras ni partículas.
- **Ahorro:** 2 órdenes de dibujo (antes 1), material sin sombreado, visible solo durante la vista.
- **Punto de referencia:** el mirador y la vista libre de `tutorial_rendimiento`; p99 < 16,7 ms.
- **Medido al implementar:** órdenes de dibujo de `panoramica`, 132–137 con tope subido de 100 a **200** (decisión de Álvaro; el
  exceso es la sombra de la luz del caballero, +30, y el propio caballero, +28; el bosque, +2). Vista libre: 86 → 86 fps
  medios. p99: **14,8 ms** con el editor cerrado (`pruebas.bat rendimiento` en `main`, 0 fallos). Los 19,1 ms anteriores
  eran con otro Godot abierto.

## Plan de implementación

1. Medir el mirador antes (`tutorial_rendimiento`) y guardar capturas de `t4_recorrido`.
2. Órbita pura + unitaria; cámara nueva en el plano y la vista libre; paralaje a 0.
3. Caballero orientado, luz encendida, transparencias apagadas en la vista.
4. `copas()` nueva + `BosquePanoramica` + unitaria.
5. Capturas (poblado, catedral, pueblo pesquero, mirando arriba, con la túnica), ajustar colores y alturas y enseñárselas a
   Álvaro. Comprobar el recorrido de la cámara en los extremos.
6. Actualizar el conocimiento.

## Criterios de aceptación

- [ ] **CA1** — No quedan rayas del telón entre el pretil y el paisaje pintado, en todo el rango de giro (salvo el mar). · *Captura; lo valida Álvaro*
  - Capturas `recursos/despues_*.png`; pendiente del visto bueno de Álvaro.
- [x] **CA2** — Ningún árbol supera −13,5° desde el ojo; poblado y pueblo pesquero se ven. · *Unitaria; captura*
- [x] **CA3** — Cabeza y hombros del caballero en pantalla y en el mismo sitio con rumbo −83, −5 y +38° y cabeceo −14 y +8°. · *Unitaria de la órbita; guion `t4_recorrido` (proyectando la cabeza con la cámara de vista)*
- [x] **CA4** — El caballero mira hacia donde mira la cámara y al salir queda como estaba previsto. · *Guion `t4_recorrido`*
- [x] **CA5** — El pretil no se tramada en la vista; en el juego normal la transparencia sigue. · *Captura; guion (valor de la cámara actual)*
- [ ] **CA6** — El yelmo se distingue del fondo. · *Álvaro*
- [x] **CA7** — p99 < 16,7 ms en el mirador. · *`tutorial_rendimiento`*
  - 14,8 ms el 2027-01-02, en `main` y sin otro Godot abierto.

## Pruebas

**Bloques:** `pruebas.bat cambios t4 tutorial_avance`; además `pruebas.bat tutorial_rendimiento` para CA7.

Romper a propósito: quitar la rotación de cabeceo de la órbita (cae CA3), subir el tope de cima a −8° (cae CA2), no
orientar al caballero (cae CA4).

## Riesgos

- Mucha silueta repetida puede verse como un patrón: variar escala, giro y tono.
- Al mirar arriba, el pretil tapa el bosque cercano (esperado).

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2027-01-01 — creada.
- 2027-01-01 — aprobada por Álvaro.
- 2027-01-02 — implementada. Desviaciones: cimas lejanas a −14° (con −15° quedaban rayas); copas redondas más estrechas,
  altas y 0,8° más bajas (achatadas parecían rocas); volumen pintado en los vértices; tope `panoramica` a 200.
