# La bajada a la aldea: verla de lejos y llegar andando

- **Tarea:** `aldea-de-lejos`
- **Estado:** aprobada
- **Creada:** 2027-01-02 · **Última revisión:** 2027-01-02
- **Requisitos previos:** `arranque-suelo` (ya `implementada`) y `carga-por-proximidad`. **No empezar antes** de la
  segunda.

## Petición original

> Hay dos sitios donde se ve el poblado de refugiados desde lejos. El primero lo quitaría, parecen casas aisladas en medio
> del bosque. El segundo es extraño. parece que entras en un agujero, y que hay un cambio de pantalla al llegar. No
> queremos eso. Debemos verlo (aunque no en un agujero) pero no ir a él directamente. Seguimos avanzando por el camino,
> hacemos algún giro hacia la izquierda de casi 180 grados, seguimos un poco al noroeste, pequeño giro al noreste y ya nos
> encontramos la entrada al pueblo. No habrá transición ni pantalla de carga, solo una empalizada y una puerta con un
> guardia. Dentro solo habrá una extensión vacía, falta diseñar y modelar la aldea. Todo este camino deberá verse
> claramente como un descenso. Siéntete libre de meter elementos como desniveles, rampas, giros con cueva o similares,
> cualquier elemento que de sensación de descenso y que al jugador le pueda resultar estimulante. Quizá signos de que te
> acercas a una zona poblada, poco a poco, antes de llegar a la puerta.

Sobre la vista de lejos: «desde lejos tiene que parecer que sí está hecha, parecido a lo que ya tenemos».

## Resumen

El final del tramo 5 deja de ser una hondonada con «Continuará…». Desde un mirador se ve la aldea abajo, con casas y
luces; se llega bajando en horquilla, con una cueva y cada vez más señales de gente, hasta una empalizada con puerta y
guardia. Dentro, suelo vacío.

## Experiencia de juego buscada

- Respiro después del muro de escudos: **sin enemigos**.
- «Ahí está» en el mirador, y la certeza de que ese sitio es real y se llega andando.
- Bajar se nota todo el rato: rocas que quedan cada vez más arriba, escalones, la cueva.
- La gente aparece poco a poco: primero sus restos, luego sus luces, luego sus voces, por último una persona.

## Alcance

- **Incluye:** el tramo 6 (camino, cueva, empalizada, puerta, suelo interior vacío), el mirador y la maqueta lejana, el
  guardia, el niño del árbol hueco en la puerta si se salvó, un memorial junto a la entrada, y retirar las hondonadas, el
  remate de cámara y el «Continuará…».
- **No incluye:** la aldea (edificios, vecinos, comercio), la mecánica de `docs/mundo/poblados.md` (agresión, alto, estados),
  combate con el guardia, enemigos en el camino, la panorámica del mirador del tramo 4 (no se toca).

## Diseño

Plano aprobado (horquilla A): `recursos/plano_opciones.png`. Coordenadas en el sistema **local del tramo 5** (x = este,
z = sur); el tramo 6 tendrá las suyas. El plano está corrido unos 12 m al norte respecto al dibujo para que el tramo 6
quede entero en z < 0 y no pise el tramo 5. Alturas respecto al final actual (`ALTURA_FIN` = 0). Todo ajustable.

| # | Trozo | Camino (x, z) | Altura | Qué hay |
|---|---|---|---|---|
| 1 | Mirador | (62, 0) → (62, −18) | 0 | Balcón abierto al noroeste, pretil de troncos. Tocones y leña cortada |
| 2 | Primera curva | (62, −18) → (57, −26) → (49, −26) | 0 → −2,5 | Tres escalones de roca de 0,6–0,8 m **a todo lo ancho** (se bajan y se suben saltando, sin rampa al lado) |
| 3 | Bajada al sur | (49, −26) → (44, −20) → (42, −10) | −2,5 → −3,5 | Valla rota y un carro volcado. Pared de roca arriba, cada vez más alta |
| 4 | Cueva de la horquilla | (42, −10) → (41, −2) → (36, −6) | −3,5 → −5 | Garganta cubierta: arcos de roca en las dos bocas, paredes altas al norte y al oeste, penumbra y antorcha |
| 5 | Subida al noroeste | (36, −6) → (32, −10) → (25, −17) | −5 → −6 | Al salir, la empalizada ya grande. Faroles, ropa tendida, una hoguera apagada hace poco |
| 6 | Quiebro al noreste | (25, −17) → (28, −23) → (31, −29) | −6 → −7 | Humo, perro, voces; memorial sobre un caído junto a la entrada |
| 7 | Puerta | (31, −31) | −7 | Empalizada de lado a lado, puerta de troncos, dos antorchas, guardia |
| 8 | Interior | x 15–47, z −62 a −32 | −7 | Suelo llano vacío, cerrado por empalizada y bosque |

- **Desniveles:** el único camino andando es el principal. Cualquier corte se vuelve a subir saltando; nunca una rampa
  paralela a un escalón (norma de Álvaro, 22-12-2026). Todo es de ida y vuelta.
- **Cueva sin tapar al caballero:** la cámara mira desde el sureste. No hay techo corrido: techo solo en las bocas o con
  recorte, paredes altas al noroeste y bajas al sureste; la sensación de cueva la da la penumbra (como `PenumbraRume`).
- **Vista desde el mirador:** al acercarse a (62, −10), el encuadre se abre y se desplaza hacia la aldea **sin quitar el
  control** (como el de `EncuentroVado`), y vuelve al alejarse. Se ven la empalizada, la puerta y la mitad cercana de la
  aldea. Entre mirador y aldea no crecen árboles que tapen.
- **Maqueta lejana:** tejados, ventanas encendidas, faroles y humo dentro de la empalizada, como los de ahora pero
  **sobre suelo llano**, sin hondonada ni disco oscuro. Sin colisión. Visible mientras el caballero está arriba; **se
  cambia dentro de la cueva**, donde la aldea no se ve (y vuelve al subir más allá de la cueva). Pasada la cueva, el
  interior se ve vacío: es lo esperado hasta que exista la aldea.
- **Puerta y guardia:** cerrada. A ≤ 5 m, el guardia dice una frase y la abre (≈ 2 s, con su choque); se queda abierta
  (`EstadoJuego`, se borra en «Reiniciar»). El guardia usa `aldeano_guardia_v1_animado.glb` (lanza, firmes, reverencia).
  No pelea y no recibe golpes. Frase propuesta (`textos.csv`): «Bajad las armas y sed bienvenido. Aún queda sitio.»
- **Zona poblada:** desde 6 m antes de la puerta y dentro, las armas se guardan solas.
- **Niño del árbol hueco:** si `EstadoJuego.refugiado_descenso`, está de pie junto a la puerta, por dentro.
- **Memorial:** un caído junto a la entrada, con el `Memorial` de siempre (como en `EntradaDescenso`).
- **Final:** no hay. Sin «Continuará…» ni salto a la demo (la demo sigue en el menú de inicio).
- **Carga:** el tramo 6 usa `carga-por-proximidad`; tiene que estar completo antes de que se pueda ver desde ningún punto.
  La maqueta es aparte y barata: cuando exista la aldea real, hará de sustituta hasta que esta se construya en la cueva.
- **«Avanzar»:** salto nuevo «aldea», antes de la puerta.

### Casos límite

- Muere o reinicia en el camino: reaparece en el memorial activo; la maqueta se pone según dónde aparezca (por posición,
  no por disparador de un solo uso). Igual al saltar con «Avanzar».
- Vuelve cuesta arriba: la puerta sigue abierta, la maqueta reaparece tras la cueva y la zona deja de ser poblada.
- Bola de fuego o flecha contra la empalizada, la puerta o el guardia: se apaga sin efecto.
- Ataque en caída desde los escalones: como siempre; en la zona poblada las armas se sacan si ataca.
- Caída fuera de lo pisable: la cota de rescate por defecto es −6 + la altura del nodo (`Tramo.cota_rescate()`). Con el
  suelo a −7, el tramo 6 debe colocar su nodo bajo (p. ej. Y = −8, alturas locales positivas).
- Pausa y menús: nada depende de temporizadores del árbol.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Recorrido | Horquilla A | Giro suave B: menos sensación de bajada | Álvaro |
| De lejos | Parece construida (casas y luces) | Solo empalizada, o empalizada y humo | Álvaro |
| Final | Sin «Continuará…» | Rótulo sin cambio; salto a la demo | Álvaro |
| Carga | `arranque-suelo`, luego carga gradual en tarea propia | Dentro de esta tarea; alargar el tramo 5 | Álvaro |
| Cambio de maqueta | Dentro de la cueva | Al acercarse a la puerta: se vería desaparecer | Claude |
| Guardia | Modelo ya hecho, sin combate | Modelo o combate nuevos: es de `poblados.md` | Claude |
| Lucecitas de ① y del terraplén | Se quitan también | Dejarlas: competirían con la primera vista buena | Claude |
| Enemigos | Ninguno | — | Claude |

## Impacto en lo existente

- Desaparecen `PobladoLejos` y las cuatro hondonadas (`MapaDescensoAtmosfera.POBLADO`, `hundido()`, `en_hondonada()`),
  `RemateDescenso` y `FinProvisional` (solo lo usa el tramo 5). Cambian el terreno y el reparto cercano a esas hondonadas.
- `docs/arquitectura.md` §7 y `CLAUDE.md` («Mundo continuo») citan «Continuará…» → demo como excepción: quitarla.
- `EMISORES_MUDOS` del poblado (`PobladoLejano*`, `Perro`, `PuertaPoblado`, `Voces`): se mueven a los sitios nuevos.
- `NivelPorTramos.zona_poblada_en()` devuelve hoy siempre falso: pasa a preguntar al tramo.
- Pruebas que usan `FIN_A`, `fin`, `remate` o `poblado`: `t4_recorrido`, `t5_recorrido`, `tutorial_memorial`,
  `tutorial_ruinas`, `prueba_mapas_descenso`. Su final pasa a ser cruzar la puerta o desaparece.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/tramo_aldea.gd`, `mapa_aldea.gd`, `campo_aldea.gd`, `decorado_aldea.gd` (nuevos) | Tramo 6 |
| `juego/scripts/escenario/maqueta_aldea.gd`, `puerta_aldea.gd` (nuevos) | Vista lejana; puerta y guardia |
| `juego/scripts/escenario/nivel_tutorial.gd` | `agregar_tramo` del 6, `AVANCES` |
| `juego/scripts/escenario/tramo.gd`, `nivel_por_tramos.gd` | `zona_poblada` |
| `juego/scripts/escenario/tramo_descenso.gd` | Fuera `poblado`, `fin`, `remate`; encuadre del mirador |
| `juego/scripts/escenario/mapa_descenso.gd`, `campo_descenso.gd`, `mapa_descenso_atmosfera.gd`, `vegetacion_descenso.gd`, `atmosfera_descenso.gd` | Fin del recodo abierto al tramo 6, fuera hondonadas, emisores |
| `poblado_lejos.gd`, `remate_descenso.gd`, `fin_provisional.gd` | Se borran (conservar el sombreador `farol_lejano` para la maqueta) |
| `juego/scripts/nucleo/estado_juego.gd` | Puerta abierta |
| `arte/escenario/aldea/empalizada_v1.py` (nuevo) | Empalizada, puerta, arcos de la cueva |
| `juego/pruebas/` y `cobertura.txt` | Ver «Pruebas» |

## Conocimiento

- **Leer para implementar:** `mecanicas/mundo_continuo.md`, `mecanicas/armas_guardadas.md`, `mecanicas/memorial.md`,
  `estructura/escenario_tramos.md` (tramo 5), `estructura/arte_reglas.md`, y las fichas que deje `carga-por-proximidad`.
- **Actualizar o crear:** `mundo_continuo` (tramo 6, fin del «Continuará…»), `armas_guardadas` (zona poblada en el
  tutorial), `escenario_tramos`, `arte`, `acabado_visual` (poblado), `pruebas`.
- **Corregido durante el refinado:** nada.

## Arte y sonido

- **Nuevo:** empalizada (módulo de 2 m, ≈ 3 m de alto), puerta de dos hojas con dintel, arco de roca de la cueva.
- **Reutilizado:** kit de poblado (valla, valla rota, carro, sacos), braseros y antorchas, guardia, refugiado.
- **Sonido:** los emisores mudos del poblado, en su sitio nuevo; `puerta_poblado` al abrir (con nombre aunque no haya
  grabación); grillos.

## Coste de rendimiento

- **Qué se añade:** un tramo de ≈ 90 m de camino y un llano de 32 × 30 m; empalizada y decorado fundidos por grupos (1
  superficie, material del kit); maqueta ≤ 10 órdenes de dibujo; antorchas sin sombra (ninguna luz nueva con sombra).
- **Directrices:** `MultiMesh` y `Trozos` para lo repetido; todo cuelga del nodo del tramo.
- **Terreno horneado** (`arranque-suelo`): el tramo 6 se hornea (`hornear.bat`), sus fuentes van en `Horneado.PREFIJOS` y
  cualquier cambio de un mapa o constructor (también quitar las hondonadas) obliga a hornear. Ver `escenario_tramos.md`.
- **Puntos de referencia:** nuevos «mirador_aldea» y «puerta_aldea», tope propuesto 650 órdenes cada uno; p99 < 16,7 ms.
- **Arranque:** no sube (el tramo se construye por proximidad).

## Plan de implementación

1. Tramo 6 en greybox (datos, terreno, camino, cueva, llano) unido al recodo, con la carga gradual; salto «aldea».
2. Retirar hondonadas, remate y «Continuará…»; ajustar las pruebas que los usan.
3. Maqueta lejana, encuadre del mirador y cambio en la cueva. **Capturas a Álvaro** antes de seguir.
4. Empalizada y puerta en Blender; puerta, guardia, zona poblada, niño y memorial.
5. Señales de gente, penumbra de la cueva, atmósfera y sonido. Capturas de cada trozo a Álvaro.
6. Medir rendimiento y arranque; actualizar el conocimiento.

## Criterios de aceptación

- [ ] **CA1** — No queda ninguna hondonada, plano de cámara ni «Continuará…». · `prueba_mapas_descenso`, `t5_recorrido`
- [ ] **CA2** — Del recodo se anda (y se vuelve) hasta dentro de la empalizada, sin fundidos ni cargas. · `t5_recorrido`
- [ ] **CA3** — Del mirador a la puerta se bajan 7 m y ningún corte deja sin vuelta. · unitaria de mapas
- [ ] **CA4** — Desde el mirador se ve la aldea construida sin perder el control. · captura, Álvaro
- [ ] **CA5** — La maqueta solo cambia con la aldea fuera de cuadro, también al volver, morir o «Avanzar». · `t5_recorrido`
- [ ] **CA6** — La puerta se abre al acercarse y las armas se guardan; el guardia no recibe golpes. · `t5_recorrido`
- [ ] **CA7** — El caballero nunca queda tapado en la cueva. · captura, Álvaro jugando
- [ ] **CA8** — Con el niño salvado está en la puerta; sin salvar, no. · `t5_recorrido`
- [ ] **CA9** — Órdenes de dibujo y p99 dentro de tope, sin subir el arranque. · `pruebas.bat rendimiento`

## Pruebas

**Bloques:** `pruebas.bat cambios @t5.mapa @t5.muro @t5.zarzal tutorial_memorial tutorial_ruinas tutorial_carga
tutorial_avance t4_recorrido`.

Sin guion nuevo: el recorrido va en `t5_recorrido` y `t5_limites`; los datos, en `prueba_mapas_descenso` (o una
`prueba_mapas_aldea` si no cabe). Se rompe a propósito: quitar el cambio de maqueta, dejar la puerta sin abrir y poner un
corte sin riscos.

## Riesgos

- Que la vista desde el mirador no alcance: hay unos 40–50 m hasta la aldea. Validar en el paso 3 con captura; si no
  basta, acercar la aldea o abrir más el encuadre.
- Alturas negativas respecto a 0 (agua, rescate, sombreadores que supongan suelo ≥ 0).
- Árboles del margen del tramo 5 tapando el camino nuevo o la vista.

## Preguntas abiertas

- (Ninguna que cambie lo que se construye.)

## Historial

- 2027-01-02 — creada.
- 2027-01-02 — aprobada por Álvaro.
