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
  reaparición y, fuera del tutorial, reinicia a los enemigos (salvo jefes) y borra los proyectiles.
- **En el tutorial:** va sobre el aliado (cinta azul noche); cura y guarda el punto, pero no reinicia a nadie. La salida
- **En la sala del foso** hay otro, sobre K (cinta burdeos, id `foso`, orden 7); se ofrece cuando caen los magos ([tutorial](tutorial.md)).
  queda cerrada hasta formarlo («Presenta tus respetos a los caídos»).
- **En la demo:** un caído en la zona de inicio. Morir también reinicia a los enemigos.
- Todos los cadáveres de caballero son sólidos.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Condición para usarlo | ningún enemigo vivo en su zona | `ReglasMemorial.puede_usarse()` |
| ¿Se reinicia este enemigo? | no si `jefe` o `reinicio_memorial = false` | `ReglasMemorial.se_reinicia()` |
| Orden de checkpoint | 1 por defecto; el del aliado, 3. Descansar manda aunque haya uno posterior | `Memorial.orden`, `SecuenciaRuinas.ORDEN_MEMORIAL`, `EstadoJuego.guardar_checkpoint()` |
| Distancia del puesto de rodillas | 0,9 m | `Memorial.dist_puesto` |
| Clips | `respetos` 1,5 s, `arrodillarse` 1 s, `hurgar` 1,5 s, `incorporarse` 0,75 s | `Memorial.t_*` |
| Fundido al formar / descansar | 0,6 + 2 + 0,6 s / 0,4 + 1 + 0,4 s | `Memorial.t_negro_formar`, `t_negro_descansar` |

## Cómo está hecho
- `Memorial` (componente-nodo; sección «Ritual», `usar()`) y `ReglasMemorial` (pura). `EstadoJuego` guarda los
  memoriales formados y su giro (`formar_memorial()`, `memorial_formado()`, `giro_memorial()`).
- Reinicio: `Memorial.reiniciar_enemigos()` → `Enemigo.revivir()`. Los esqueletos ya no se rearman solos
  (`Enemigo.rearmarse = false`).
- Lo crea el nivel sobre el cuerpo: `Nivel._caido_de_inicio()` (demo) y `SecuenciaRuinas` («⑭b», tutorial).
- Modelo del túmulo: `arte/escenario/memorial/memorial_v1.py`; cinta: `cinta.gdshader`; los cuatro clips del
  caballero, en `animaciones_v3.py`.
- Archivos: [escenario_objetos](../estructura/escenario_objetos.md), [nucleo](../estructura/nucleo.md), [arte](../estructura/arte.md).

## Pruebas
- Unitaria `prueba_memorial`; guiones `memorial`, `tutorial_memorial`, `tutorial_cuerpos_solidos`.

## Relacionadas
- [vida_muerte_reaparicion](vida_muerte_reaparicion.md), [enemigos](enemigos.md), [armas_guardadas](armas_guardadas.md), [tutorial](tutorial.md).

## Historia
- Tarea `mecanica-memorial`. Tarea `t2-mundo-continuo`: orden propio y «descansar manda».
- Tarea `t3-derrota-sombrero`: el ritual de inspeccionar el sombrero del mago negro (`InspeccionSombrero`) copia este patrón (armas, puesto, `arrodillarse`, `hurgar`, `incorporarse`, panel) sin túmulo ni fundido.

## Más detalle
- `juego/README.md`, «El memorial».
