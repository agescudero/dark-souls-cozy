# Tramo 2: estatuas de Elanda, vasijas y desvíos

- **Tarea:** `t2-desvios-estatuas`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-14 · **Última revisión:** 2026-12-14

## Petición original

> Los beats de exploración del tramo 2 del tutorial. Lee docs/niveles/tutorial_02_prompt.md, beats ②, ④, ⑦ y ⑩, §5.6 (juego) y §9 (textos), y mira el mapa.
>
> - Estatuas E1–E4 con un Interactuable «{interactuar} Observar» que muestra «Elanda, diosa de la esperanza» con mostrar_mensaje_narrativo(). E5, sin interactuable. Ninguna es la estatua de la demo: ni velas, ni esperanza, ni viaje. Sin el destello de lo usable. Si estatua-elanda-variantes ya está, usa sus modelos; si no, la estatua actual con un material más oscuro.
> - Vasijas: tres en el atrio, tres en la hornacina y dos en el balcón D3, en las coordenadas de §4; las que llevan oro sueltan 2 monedas.
> - Llamitas sueltas en el balcón de las raíces (7,8, 22,8) y en el balcón D3 (78,8, 43,4).
> - Arbustos que tapan a medias la cornisa en (25,3, 18,2) y (23,8, 21).
> - Textos nuevos en juego/datos/textos.csv: t2_observar y t2_elanda.
>
> Hecha cuando: leo el mensaje en las cuatro estatuas, rompo las ocho vasijas y me quedo con el oro, y cojo las dos llamitas. Guion t2_exploracion.

## Resumen

El santuario en greybox gana lo que premia explorarlo: cinco estatuas de Elanda (cuatro se pueden observar), ocho
vasijas (seis con oro), dos llamitas en los balcones y dos arbustos en la cornisa. Sigue sin enemigos. Cubre la fase F2
de `docs/niveles/tutorial_02_prompt.md` (beats ②, ④, ⑦, ⑩; §5.6 juego; §9).

## Experiencia de juego buscada

Respiro y curiosidad. Cada estatua es una pausa breve, como un rezo: aviso «Observar», una frase centrada que se va
sola, sin bloquear. Los desvíos pagan con algo visible: oro (tintineo de siempre) o una llamita cuyo blanco se ve al
acercarse. Las estatuas no brillan a destellos: no son objetos que se usen.

## Alcance

- **Incluye:** las cinco estatuas E1–E5 en el sitio de las peanas; el «Observar» de E1–E4; ocho vasijas; dos llamitas;
  dos arbustos; dos textos; el guion `t2_exploracion`; ajustar `t2_recorrido`.
- **No incluye:** las variantes `musgo` y `rota` (tarea `estatua-elanda-variantes`, aún sin modelos: al refinar, su rama
  estaba sin cambios); haces de luna, luciérnagas, niebla, goteo y brillo del relieve (tarea `t2-atmosfera`); el kit
  drazgo; enemigos (`t2-emboscada` y siguientes); tocar la cámara o el balcón para que la llamita se vea desde la plaza.

## Diseño

### Estatuas

Se usa `escenas/estatua_diosa.tscn`, **apagada** (`encendida = false`), con la piedra oscurecida. Sustituyen a las
peanas de greybox (`MapaRuinas.PEANAS`): la estatua trae su pedestal y su colisión (caja 1,1 × 3 × 1,1 m).

| Estatua | Posición local | Y | Variante futura | Observar |
|---|---|---|---|---|
| E1 | (12,5, 44,5) | suelo | musgo | sí |
| E2 | (34, 22,5) | suelo | rota | sí (no con enemigos vivos en la plaza) |
| E3 | **(52,6, 54,4)** | suelo | rota | sí |
| E4 | (87,5, 8,5) | suelo | musgo | sí |
| E5 | (111,8, 9,45) | suelo (+9) | musgo | no |

- **Orientación (decidido por Álvaro tras ver las fotos, 2026-12-15):** cada una **mira hacia donde llega el
  caballero**, como si lo recibiera: E1 al arco, E2 a la escalinata, E3 al centro de la hornacina, E4 a lo alto de la
  escalinata grande y E5 a la plataforma del foso (`MapaRuinas.ESTATUAS`, tercer campo). Antes miraban a la cámara.
- **Observar:** `Interactuable` con `texto_clave = &"t2_observar"`, radio el de siempre (1,75 m), `altura_aviso` ≈ 1,8 m
  (ajustar con la foto). Al activarlo, `Interfaz.mostrar_mensaje_narrativo(tr(&"t2_elanda"))`. Se puede repetir.
- **Con enemigos vivos (decidido por Álvaro):** mientras quede algún enemigo **vivo y no dormido** en la zona de la
  estatua, su `Interactuable.activo` es `false` (no sale el aviso e Y cura). Es la misma regla del memorial: sacar el
  recuento de `Memorial.vivos_en_zona()` a una función estática reutilizable (zona como parámetro) y usarla en los dos
  sitios. Una estatua **sin zona** (`zona_en` devuelve `&""`: E1, E3, E4) siempre está activa. Hoy solo afecta a E2
  (`t2_plaza`); con F1 de pie desde el principio, E2 se podrá observar al limpiar la plaza.
- Sin `BrilloUsable`. Sin velas, sin dar esperanza, sin viaje.

### Vasijas (`Destructible`, tipo `VASIJA`)

| Sitio | Posición local | Oro |
|---|---|---|
| Atrio | (7,6, 50,8) | 2 |
| Atrio | (8,2, 45,2) | 0 |
| Atrio | (17,2, 44,6) | 2 |
| Hornacina | (49, 59,5) | 2 |
| Hornacina | (53,5, 58,8) | 2 |
| Hornacina | **(54,1, 56)** (el documento dice (54,9, 55,8), que cae 0,5 m fuera) | 0 |
| Balcón D3 | (77, 41,3) | 2 |
| Balcón D3 | (80,6, 41,4) | 2 |

Total: 12 monedas. Rotas, siguen rotas al morir (no se recarga la escena); «Reiniciar» las repone.

### Llamitas

`escenas/llama_esperanza.tscn`, valor 1 cada una, en (7,8, 22,8) (Y +2,5) y (78,8, 43,4) (Y +8,5), con la luz de la
llamita del desvío del tramo 1 (alcance 6 m, energía 2,2).

### Arbustos

Greybox: 2–3 esferas verdes achatadas por arbusto (≈ 1,2 m de alto, ≈ 0,7 m de radio), en (25,3, 18,2) y (23,8, 21),
con `liso.gdshader` (se desvanecen si tapan al caballero). **Sin colisión.**

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Orientación de las estatuas | hacia donde llega el caballero | sí | datos de estatuas en `MapaRuinas` |
| Radio de desvanecido de las estatuas | 1,2 m (de serie, 2,4) | sí | `MapaRuinas.HUECO_ESTATUAS` |
| Tono de la piedra (sobre el de la demo) | 0,85 (0,7 al refinar; subido tras las fotos) | sí (con foto) | `EstatuaDiosa`, propiedad exportada nueva `tono := 1.0` |
| Monedas por vasija con oro | 2 | sí | `MapaRuinas` |
| Valor de cada llamita | 1 | sí | `MapaRuinas` |

### Casos límite

- El aviso solo sale con el control y en el suelo (lo hace `Interaccion`): no sale saltando, en cinemática ni en menú.
- Junto a una estatua, con mando, Y observa en vez de curar (salvo con enemigos vivos en su zona).
- El mensaje narrativo no bloquea; si sale otro, lo sustituye.
- Con las armas guardadas, las vasijas se rompen como hoy en el resto del juego (sin reglas nuevas).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Orientación de las estatuas | Hacia donde llega el caballero; E3 y una vasija intercambian sitio | A la cámara: parecían fuera de lugar. Al sur/al centro con E3 en su sitio: de espaldas | Álvaro |
| Observar con enemigos vivos | Desactivado | Siempre activo: Y no curaría junto a E2 en la emboscada | Álvaro |
| Llamita del balcón de las raíces «visible desde la plaza» | Dejarlo así: se ve desde el final de la cornisa (desde la plaza está a ≈ 18 m y la cámara abarca ≤ 10 m a cada lado). `t2-atmosfera` guiará con luciérnagas | Adelantar luciérnagas; acortar la cornisa | Álvaro |
| Modelo de las estatuas | El actual, oscurecido, las cinco enteras | Esperar a las variantes | Álvaro (petición) |
| Vasija vacía de la hornacina | Movida a (54,1, 56) | Fuera de lo pisable | Claude |
| Dónde va el código | Componente nuevo `DesviosRuinas` (`escenario/desvios_ruinas.gd`) creado por `TramoRuinas`; datos en `MapaRuinas` | Meterlo en `DecoradoRuinas` (solo son primitivas) | Claude |
| Arbustos | Sin colisión, se desvanecen | Sólidos: estrechan una cornisa de 2,6 m | Claude |

## Impacto en lo existente

- `t2_recorrido` pasa junto a las dos llamitas y las recogerá: su comprobación `esperanza == 2` pasa a 4.
- Las vasijas son sólidas: comprobar que `t2_recorrido` y `t2_limites` no se atascan con ninguna.
- `tutorial_02_prompt.md` (§4 ②, ④ y ⑦, §5.6) y `tutorial_02_nivel.json`: actualizar la vasija movida, la orientación,
  la regla de «Observar» y la visibilidad de la llamita (lo pide su §0.4).
- Una estatua con `zona` vacía no debe contar los enemigos sin zona (por eso la excepción).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/mapa_ruinas.gd` | Sección de muros y piezas: `PEANAS` → datos de estatuas; vasijas, llamitas y arbustos (409 líneas: leer por tramos) |
| `juego/scripts/escenario/desvios_ruinas.gd` (nuevo) | Crea estatuas, «Observar», vasijas y llamitas; activa o desactiva el «Observar» |
| `juego/scripts/escenario/tramo_ruinas.gd` | `_ready()`: añade `DesviosRuinas`; `objetos_solidos()`: suma la huella de las estatuas, antes de construir el bosque |
| `juego/scripts/escenario/decorado_ruinas.gd` | `_objetos()`: quita las peanas; añade los arbustos |
| `juego/scripts/escenario/estatua_diosa.gd` | `tono` exportado; la clave de `Recursos` incluye el tono (la de la demo no cambia) |
| `juego/scripts/escenario/memorial.gd` | `vivos_en_zona()` usa la función estática común |
| `juego/datos/textos.csv` | `t2_observar,{interactuar} Observar` y `t2_elanda,"Elanda, diosa de la esperanza"` (**entre comillas**: lleva coma); reimportar |
| `juego/pruebas/guiones/t2_exploracion.gd` (nuevo), `t2_recorrido.gd` | Ver «Pruebas» |
| `juego/pruebas/unitarias/prueba_mapa_ruinas.gd` | Lo nuevo, dentro de lo pisable |

## Conocimiento

- **Leer para implementar:** `mecanicas/objetos_y_oro.md`, `mecanicas/mundo_continuo.md`,
  `mecanicas/curacion_y_esperanza.md`; `estructura/escenario_tramos.md`, `estructura/escenario_objetos.md`,
  `estructura/pruebas.md`.
- **Actualizar al terminar:** `objetos_y_oro` (vasijas con oro del santuario; «Observar» y su regla), `mundo_continuo`
  (el santuario ya tiene estatuas, vasijas y llamitas), `escenario_tramos` (`desvios_ruinas.gd`), `escenario_objetos`
  (`tono` de `EstatuaDiosa`), `pruebas` (`t2_exploracion`). Palabras clave: Elanda, observar.
- **Corregido durante el refinado:** `escenario_objetos`: la piedra de la estatua ya se desvanece si tapa al caballero.

## Arte y sonido

Sin modelos ni animaciones nuevas. Sonidos: los que ya existen (vasija, moneda, llamita).

## Plan de implementación

1. Textos y datos en `MapaRuinas`, con su unitaria (vista fallar).
2. `DesviosRuinas` con las estatuas apagadas y oscuras en lugar de las peanas; arbustos.
3. «Observar» y la regla de enemigos vivos (función estática común con `Memorial`).
4. Vasijas y llamitas.
5. Guion `t2_exploracion`; ajustar `t2_recorrido`; `pruebas.bat` en verde.
6. Fotos desde la cámara de juego (las cinco estatuas, los tres grupos de vasijas, cornisa, los dos balcones y el
   pasaje) en `arte/previews/tutorial_02/desvios/`, y enseñárselas a Álvaro.
7. Actualizar el conocimiento, el documento de diseño y el JSON.

## Criterios de aceptación

- [x] **CA1** — E1–E4 enseñan «Observar» con el icono del botón y al activarlo sale «Elanda, diosa de la esperanza»;
  se puede repetir. E5 no tiene `Interactuable`. · guion `t2_exploracion`
- [x] **CA2** — Las cinco estatuas están apagadas, sin destello, y el caballero no las atraviesa. · guion
- [x] **CA3** — Con un esqueleto vivo en `t2_plaza`, E2 no ofrece «Observar»; dormido o muerto, sí. · guion (añade un
  esqueleto a la plaza)
- [x] **CA4** — Las ocho vasijas se rompen desde suelo pisable; pisando las monedas, el oro sube 12. · guion
- [x] **CA5** — Las dos llamitas se recogen: esperanza +2. · guion
- [x] **CA6** — Todo lo colocado está dentro de lo pisable (estatuas, vasijas, llamitas). · `prueba_mapa_ruinas`
- [x] **CA7** — Desde algún punto del pasaje la llamita del balcón D3 queda dentro de la pantalla (la promesa de ⑩) y
  no la tapa nada. · guion (proyección de la cámara) + foto
- [ ] **CA8** — Las estatuas se distinguen de noche y miran bien; los arbustos tapan a medias sin ocultar el camino. ·
  fotos; Álvaro
- [x] **CA9** — `pruebas.bat` en verde. 

## Pruebas

- Nuevo guion `t2_exploracion` (CA1–CA5, CA7). Puede colocar al caballero en cada sitio sin recorrer el santuario.
- `prueba_mapa_ruinas`: CA6. `t2_recorrido`: esperanza esperada 4.
- **Romper a propósito:** quitar la regla de enemigos vivos (CA3); poner `oro = 0` (CA4); dejar la vasija en
  (54,9, 55,8) (CA6); no conectar la señal de `interactuado` (CA1).

## Riesgos

- **E3:** resuelto al intercambiarla con la vasija, reducir el desvanecido y ensanchar su claro. Queda en la sombra
  del borde norte hasta que `t2-atmosfera` ponga el haz de luna.
- La estatua mide 3,45 m y el material oscuro de noche y sin haz de luna puede perderse: ajustar `tono`.
- Árboles del bosque pueden tapar las llamitas o las vasijas del borde: comprobar con las fotos.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-14 — creada y aprobada por Álvaro.
- 2026-12-14 — implementada. Evidencia: CA1–CA5 y CA7, guion `t2_exploracion` (27 comprobaciones); CA6, `prueba_mapa_ruinas`; CA9, `pruebas.bat` entera en verde (48 guiones). CA8 pendiente de Álvaro (fotos en `arte/previews/tutorial_02/desvios/`). Añadido al implementar: claro del bosque hacia la cámara (`MapaRuinas.tapa_desvio()`), porque las copas tapaban hornacina, balcón de las raíces y arbustos.
- 2026-12-15 — a petición de Álvaro, las estatuas miran hacia donde llega el caballero y E3 se intercambia con la vasija.
