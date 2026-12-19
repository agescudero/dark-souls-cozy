# Progreso — mago-negro-jefe

## Pasos
- [x] 1. FasesJefe + prueba unitaria — fases_jefe.gd, prueba_fases_jefe.gd (validada rompiendo el umbral: 10 fallos)
- [x] 2. Golpe.tipo / id_rafaga y marcado en Jugador — golpe.gd, jugador.gd
- [x] 3. BolaFuego (alcance, giro, persigue a su origen, atraviesa) — bola_fuego.gd; `arena` y `bloqueo_fuego` en verde. La prueba de persecución y de atravesar va en el guion del paso 8
- [x] 4. Alcance de fijado por enemigo — enemigo.gd (`alcance_fijado`, 0 = el del caballero), fijador.gd (`alcance_de`); comprobado en `muestra_mago_vuelo`
- [x] 5. BarraJefe + `t3_jefe` — barra_jefe.gd, interfaz.gd (`barra_jefe()`), textos.csv, prueba_barra_jefe.gd (validada rompiendo la marca)
- [x] 6. MagoNegro básico — mago_negro.gd, mago_negro.tscn, plan_vuelo.gd, prueba_plan_vuelo.gd (los métodos de bolas, aturdimiento y derrota ya están escritos; se prueban en los pasos 8–9)
- [x] 7. Escena de muestra con ciclo 2 — muestra_mago_negro.gd/.tscn, arranque.gd (`ESCENA_MUESTRA_MAGO`, guiones `muestra_mago_*`), guion `muestra_mago_vuelo` (validado rompiendo el aro). GIF en `recursos/vuelo_ciclo_2.gif`. **PARADA: enseñar el GIF a Álvaro y esperar su visto bueno de los tiempos de vuelo.**
- [x] 8. Bolas, ráfaga, aturdimiento, retirada (ciclos 1, 3, 4) + guion `muestra_mago_devolver` (persecución de la devuelta aunque se mueva, tres seguidas, atraviesa a los esqueletos; §7)
- [x] 9. Cambio de fase, braseros violeta y derrota + guion `muestra_mago_fases`
- [x] 10. Actualizar el conocimiento
- [x] 11. Verificación final

## Conocimiento
- Fichas leídas: mecanicas/{enemigos,proyectiles,defensa,interfaz_y_controles}, estructura/{personajes,combate,interfaz,escenas,escenario_objetos}.
- Fichas actualizadas o creadas: mecanicas/jefe_mago_negro (nueva) + INDICE, proyectiles, enemigos, defensa, interfaz_y_controles, camara_y_fijado; estructura/{personajes,combate,interfaz,escenario_objetos,escenas,pruebas,nucleo}; docs/mago_negro.md
- Archivos nuevos que habrá que poner en su ficha (`prueba_conocimiento`): scripts/personajes/{fases_jefe,plan_vuelo,mago_negro}.gd, scripts/interfaz/barra_jefe.gd, scripts/escenario/muestra_mago_negro.gd, escenas/{mago_negro,muestra_mago_negro}.tscn, pruebas/unitarias/{prueba_fases_jefe,prueba_barra_jefe,prueba_plan_vuelo}.gd, pruebas/guiones/muestra_mago_*.gd

## Decisiones técnicas tomadas al implementar
- `Enemigo.alcance_fijado` vale 0 por defecto y significa «el del caballero» (así `Jugador.alcance_fijar` sigue mandando en los demás); el SPEC decía 9 m por defecto. Mismo comportamiento.
- Los clips del modelo vienen sin bucle (todos `loop_mode = none`): `MagoNegro` rebobina `flotar*` y `aturdido` al acabar (`_elegir_clip`).
- La bola sale de `mano_L` (la derecha lleva el bastón).
- `derrotado` se emite cuando la vida llega a 0 (lo oye la barra: se oculta 1 s después); la caída empieza con `derrotar()` y acaba con `sombrero_caido`.
- `lanzar_rafaga` emite `rafaga_terminada` al soltar la última bola (el brazo aún baja); así el ciclo de la fase 3 dura ~3,9 s.
- El primer golpe que aturde ya cuenta para el tope de 5 (se abre el aturdimiento antes de aplicar el daño).
- La batería con ventana (`--capturas`) salta pasos al guardar fotos: el guion mide el tiempo con `Engine.get_physics_frames()`.
- Python no está instalado: el GIF se monta con `Gif.java` (javax.imageio) desde el directorio temporal de la sesión.

## Problemas abiertos
- **Encuadre en la muestra** (visto en las capturas): con el zoom «lejos» actual y el mago en la esquina contraria al caballero, el mago queda en el borde de la pantalla o fuera (el aro del suelo sí se ve). El SPEC decidió no tocar la cámara; Álvaro decide si basta, si se sube el zoom solo en la muestra o si se adelanta la mezcla 40/40/20.
- El mago negro se ve muy oscuro sobre el suelo oscuro de la muestra. Pendiente de la valoración de Álvaro (subir el relleno de luz de la muestra).

## Última sesión
2026-12-18 — pasos 1–7 hechos. Parada del paso 7: GIF en `juego/tasks/mago-negro-jefe/recursos/vuelo_ciclo_2.gif`. Siguen 8–11.

## Añadido a petición de Álvaro (2026-12-18, tras ver el GIF)
- Tiempos de vuelo aprobados. El encuadre no se toca: salirse de plano al alejarse es parte de la mecánica. Luz de la muestra subida (luna 3,4 + relleno frío).
- Opción **«Avanzar»** en el menú (`menu_inicio.tscn`, metadato `avance`): abre el tutorial y `NivelTutorial.aplicar_avance()` coloca al caballero arriba de la escalinata del tramo 3 (local 20, 29,5), con espada y escudo, 5 de esperanza y ese punto como checkpoint (orden 7). Se consume (`EstadoJuego.avance`). Los demás puntos se añaden a `NivelTutorial.AVANCES`. Guion `tutorial_avance` (validado rompiendo la esperanza) y `prueba_menu_inicio` con tres botones.

## Cierre (2026-12-18)
- `pruebas.bat cambios` cayó a la completa: **TODO BIEN, 0 fallos (676 s)**; un aviso ⚠ conocido del renderizado ficticio al apagar (repetido y verde).
- Guiones nuevos: `muestra_mago_vuelo`, `muestra_mago_devolver`, `muestra_mago_aturdir`, `muestra_mago_fases`, `tutorial_avance`; todos validados rompiendo el código a propósito.
- Comprobado: el tajo desde el suelo NO alcanza al mago a 2,2 m (solo devolviendo bolas o, por probar jugando, con el ataque en caída).
- La devuelta del jefe atraviesa a los esqueletos si vuela a su altura: cerca del caballero va baja (≈ 0,5–0,9 m) y sube hacia el mago; un esqueleto lejos del caballero queda por debajo de la bola.
- Capturas y GIF en `recursos/`: `vuelo_ciclo_2.gif`, `derrota.gif`.
