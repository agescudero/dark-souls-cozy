# Objetos y oro — mecánica

> Objetos rompibles, monedas de oro, interactuables y el contador de oro. **Palabras clave:** vasija, caja, romper,
> trozos, oro, moneda, recoger, pisar, contador de oro, interactuar, observar, Elanda, Y, E, aviso flotante, brillo.

## Qué hace (para el jugador)
- **Santuario de Elanda (tramo 2 del tutorial):** ocho vasijas (atrio, hornacina y balcón D3), seis con 2 monedas.
- **Estatuas de Elanda:** miran hacia donde llega el caballero, como si lo recibieran. Junto a E1–E4, «Observar» (Y / E) muestra «Elanda, diosa de la esperanza»; no brillan ni dan
  esperanza. La de la plaza (E2) no lo ofrece mientras quede un enemigo vivo en su zona, y entonces Y cura.
- **Vasijas y cajas:** vuelven enteras, con su oro, al reiniciar el mundo (morir o descansar; `Destructible.reiniciar_mundo()`). Se rompen a golpes (la vasija de uno, la caja de dos; un golpe fuerte o la bola de fuego,
  de una vez) y salen trozos con física que se encogen.
- **Oro:** algunas cajas sueltan monedas (en el tutorial, 4 cajas del campamento con 2 cada una; en la demo, ninguna).
  Las monedas saltan, rebotan y quedan tumbadas con un destello; se recogen **pisándolas** (sin imán) y no caducan.
  El oro se conserva al morir y al pasar a la demo; `gastar_oro()` está listo para comerciantes futuros.
- **Contador de oro** (abajo a la derecha): sale 3 s al cambiar, en zonas pobladas si hay oro, con el menú de equipo
  y cuando alguien lo pide (comerciantes).
- **Interactuables:** cerca y delante, sale su aviso flotante; Y / E lo activa (recoger, leer, el memorial). Si hay
  algo delante, Y interactúa en vez de curar. «Lo que brilla se puede usar.»

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Golpes para romper | vasija 1, caja 2; fuerza ≥ 1,5 cuenta doble | `Destructible`, `Golpe.ROMPE_DE_UNA` |
| Monedas por caja | campo `oro` (0 en la demo) | `Destructible.oro` |
| Vasijas del santuario | 11; 20 monedas en total (8 en la repisa, la recompensa de la cuesta) | `MapaRuinas.VASIJAS` |
| Recoger moneda | 0,5 m en horizontal, 0,8 m en vertical; no en los primeros 0,4 s | `MonedaOro.radio_recoger`, `alto_recoger`, `t_sin_recoger` |
| Contador visible tras un cambio | 3 s | `ContadorOro.T_VISIBLE` |

## Cómo está hecho
- `Destructible` (contrato golpeable; `MonedaOro.soltar()` al romperse; se oculta, no se borra), `MonedaOro`, `EstadoJuego.sumar_oro()` (señal
  `oro_cambiado`), `ContadorOro.debe_verse()` / `pedir_visible()`.
- `Interactuable` (señal `interactuado`; el nivel decide qué pasa) y el componente `Interaccion` del jugador elige el
  más cercano delante; `BrilloUsable` marca lo usable.
- Archivos: [escenario_objetos](../estructura/escenario_objetos.md), [interfaz](../estructura/interfaz.md), [jugador](../estructura/jugador.md), [nucleo](../estructura/nucleo.md).

## Pruebas
- Guiones `carrera` (vasijas), `t2_limites` (santuario), `tutorial_combate1`, `tutorial_inicio` (recoger las armas), `memoria`. `t3_sombrero` (el sombrero del mago negro, interactuable con `BrilloUsable`).

## Relacionadas
- [combate_ataque](combate_ataque.md), [curacion_y_esperanza](curacion_y_esperanza.md) (llamitas), [memorial](memorial.md).

## Historia
- Tarea `mas-mejoras-tutorial`: oro, monedas y contador.
- Tarea `t2-desvios-estatuas`: vasijas del santuario y «Observar» en las estatuas de Elanda.
- Tarea `muerte-souls`: las vasijas y cajas rotas vuelven con el reinicio del mundo (se ocultan en vez de borrarse).
- Tarea `vista-arcana`: el oratorio arcano del tramo 3 lleva nueve vasijas con 25 monedas en total (`MapaCamara.ARCANO_ORO`); solo existen con la túnica puesta ([vista_arcana](vista_arcana.md)).
