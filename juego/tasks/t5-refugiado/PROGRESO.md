# Progreso — t5-refugiado

## Pasos
- [x] 1. `t5-zarzal` en la rama (adelantada a `main`, db5c9cb).
- [x] 2. Árbol hueco — `arbol_refugio.gd`, `decorado_descenso.gd`, `mapa_descenso.gd`.
- [x] 3. `Refugiado` temblando y sollozando — `refugiado.gd`, `refugiado.tscn`, `refugio_descenso.gd`, `sonidos.gd`.
- [x] 4. Ofrecer, con las dos respuestas — `interfaz.gd`, `textos.csv`, `estado_juego.gd`.
- [x] 5. Marcha, árboles de la ruta y desaparición — `tramo_descenso.gd`.
- [x] 6. Persistencia y zarza del rincón — `zarza.gd` (`no_vuelve`), `zarzal_descenso.gd`.
- [x] 7. Guion `t5_refugiado`, unitarias, cobertura, documentos, fichas y capturas.
- [x] Verificación final (`pruebas.bat cambios`); detalle en el CA10 del SPEC.

## Conocimiento
- Fichas leídas: npc, curacion_y_esperanza, sonido, zarzas_y_tablones; estructura personajes, escenario_tramos,
  escenario_objetos, pruebas.
- Fichas actualizadas: npc, curacion_y_esperanza, sonido, zarzas_y_tablones, índice de mecánicas; estructura
  personajes, escenario_tramos, pruebas; `juego/pruebas/LEEME.md`.

## Decisiones técnicas tomadas al implementar
- Sollozo: alcance de 44 m (no 22): el oyente es la cámara, a 30 m del caballero.
- El árbol es una malla continua en `ArbolRefugio`; las duelas sueltas parecían una torre o un erizo.
- La huida baja la ladera del norte (2,2 m); la altura cambia a 1,6 m/s como mucho.
- `TramoDescenso.apagar()` retira también el refugio.
- No hay codificador de GIF en el PC: en su lugar, `arte/previews/tutorial_05/refugiado/hoja_refugiado.png`.

## Validación rompiendo el código
Vistas fallar: no gastar; no marcar a salvo; zarza siempre repuesta; sollozo sin callar; niño golpeable; sin temblor en
bucle; desaparecer a la vista; tronco sin choque; sin reinicio del estado (unitaria); puesto fuera del rincón (unitaria).

## Última sesión
2026-12-22 — implementada. Pendiente de Álvaro: verlo, oír el sollozo y decidir si aclarar el tronco.
