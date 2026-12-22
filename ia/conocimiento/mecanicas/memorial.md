# Memorial — mecánica

> La «hoguera» del juego: sobre el cadáver de un caballero se forma un túmulo donde descansar, curarse y reaparecer.
> **Palabras clave:** memorial, hoguera, túmulo, caído, cadáver, respetos, arrodillarse, hurgar, descansar, cinta,
> candil, punto de reaparición, reiniciar enemigos.

## Qué hace (para el jugador)
- Sobre el cadáver de un caballero, Y / E (solo con su zona **sin enemigos vivos**) lanza el ritual: guarda las armas,
  anda al puesto, `respetos`, `arrodillarse`, `hurgar`, fundido a negro y queda un **túmulo** (piedras, la espada
  clavada, el escudo, una cinta del color de la capa del caído que ondea y un candil con luz cálida); `incorporarse` y
  panel «Un recuerdo a los caídos.». Al acabar, las armas vuelven a como estaban: se sacan si iban en la mano (salvo en zona
  poblada) y siguen a la espalda si ya lo estaban.
- El escudo del túmulo mira hacia el lado desde el que se presentaron respetos, pero siempre hacia la mitad de abajo
  de la pantalla.
- **Formarlo o descansar después** (Y / E de nuevo): llena la vida (no toca la esperanza), lo convierte en el punto de
  reaparición y **reinicia el mundo** ([vida_muerte_reaparicion](vida_muerte_reaparicion.md)): enemigos a su puesto (salvo jefes y la zona de un memorial formado), vasijas enteras, proyectiles fuera.
- **En el tutorial:** va sobre el aliado (cinta azul noche). La salida
  queda cerrada hasta formarlo («Presenta tus respetos a los caídos»).
- **En la sala del foso** hay otro, sobre K (cinta burdeos, id `foso`); se ofrece cuando caen los magos ([tutorial](tutorial.md)).
- **En el tramo 5:** el caballero de la capa verde musgo (id `descenso`, cinta verde), en el claro de la entrada,
  zona `t5_caido` sin enemigos: se puede formar nada más llegar.
- **En la demo:** un caído en la zona de inicio.
- Todos los cadáveres de caballero son sólidos.

- **El caído ocre (tramo 5, `t5-ejercito`):** memorial `ejercito`, cinta `#8A6A2A`; se ofrece cuando caen los ocho que lo vigilan (`Ejercito`).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Condición para usarlo | ningún enemigo vivo en su zona | `ReglasMemorial.puede_usarse()` |
| Punto de reaparición | el último memorial formado o descansado | `EstadoJuego.memorial_activo`, `Memorial._descansar()` |
| Distancia del puesto de rodillas | 0,9 m | `Memorial.dist_puesto` |
| Clips | `respetos` 1,5 s, `arrodillarse` 1 s, `hurgar` 1,5 s, `incorporarse` 0,75 s | `Memorial.t_*` |
| Fundido al formar / descansar | 0,6 + 2 + 0,6 s / 0,4 + 1 + 0,4 s | `Memorial.t_negro_formar`, `t_negro_descansar` |

## Cómo está hecho
- `Memorial` (componente-nodo; sección «Ritual», `usar()`) y `ReglasMemorial` (pura). `EstadoJuego` guarda los
  memoriales formados y su giro (`formar_memorial()`, `memorial_formado()`, `giro_memorial()`).
- Reinicio: `Memorial._descansar()` → `ReinicioMundo.ejecutar()` (la zona de un memorial formado, `Memorial.zona()`, no se reinicia). Los esqueletos ya no se rearman solos
  (`Enemigo.rearmarse = false`).
- Lo crea el nivel sobre el cuerpo: `Nivel._caido_de_inicio()` (demo) `SecuenciaRuinas` («⑭b», tutorial) `EntradaDescenso._caido()` y `Ejercito._poner_caido()` (tramo 5).
- Modelo del túmulo: `arte/escenario/memorial/memorial_v1.py`; cinta: `cinta.gdshader`; los cuatro clips del
  caballero, en `animaciones_v3.py`.
- Archivos: [escenario_objetos](../estructura/escenario_objetos.md), [nucleo](../estructura/nucleo.md), [arte](../estructura/arte.md).

## Pruebas
- Unitaria `prueba_estado`; guiones `tutorial_memorial`, `tutorial_combate1`, `t5_memorial`.

## Relacionadas
- [vida_muerte_reaparicion](vida_muerte_reaparicion.md), [enemigos](enemigos.md), [armas_guardadas](armas_guardadas.md), [tutorial](tutorial.md).

## Historia
- Tarea `mecanica-memorial`. Tarea `t2-mundo-continuo`: orden propio y «descansar manda». Tarea `muerte-souls`: sin `orden` ni `reinicia_enemigos`; formar y descansar reinicia el mundo también en el tutorial y fija `memorial_activo`.
- Tarea `t3-derrota-sombrero`: el ritual de inspeccionar el sombrero del mago negro (`InspeccionSombrero`) copia este patrón (armas, puesto, `arrodillarse`, `hurgar`, `incorporarse`, panel) sin túmulo ni fundido.
- Tarea `t5-titulo-caido`: cuarto memorial del tutorial, `descenso`.

## Más detalle
- `juego/README.md`, «El memorial».
