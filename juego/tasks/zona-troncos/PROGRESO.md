# Progreso — zona-troncos

## Pasos
- [x] 1. Medida de antes (365 órdenes, p99 8,1 ms).
- [x] 2–5. Troncos 1,7 s; A3 y A4 y flechas por vivos; `PatrullaCarril` y los cuatro; tronco mortal y encuadre. — archivos:
  `tramo_descenso_troncos.gd`, `mapa_descenso.gd`, `patrulla_carril.gd` (nuevo), `esqueleto.gd` — pruebas: `prueba_combate`,
  `prueba_mapas_descenso`, `t5_troncos`, `t5_terraplen`, fila en `cobertura.txt`.
- [x] 6. GIF y medida de después.
- [x] 7. Documento de nivel y conocimiento.
- [x] 8. Verificación: `cambios t5.terraplen` y `rendimiento` de los dos guiones, en verde.

## Conocimiento
- Fichas leídas: troncos_rodantes, enemigos, escenario_tramos, personajes, pruebas (tramos).
- Fichas actualizadas: troncos_rodantes, enemigos, mecanicas/INDICE, escenario_tramos, personajes, pruebas.

## Decisiones técnicas tomadas al implementar
- La franja es un componente Node por esqueleto con un `Reloj` compartido que avanza el tramo.
- Encuadre del atropello a 1,3.

## Problemas abiertos
- Una tirada de rotura (intervalo 2,5) acabó con código 139 (cierre de Godot) después de dar su resultado. No se ha
  repetido en las tiradas completas posteriores.

## Última sesión
2026-12-27 — implementada; ronda 1 de ajustes hecha y validada por Álvaro (CA10).
