# Progreso — solo-lo-que-se-ve

## Pasos
1. [x] Medir antes (`recursos/antes/`)
2. [x] Reglas y unitarias
3. [x] Tramos que duermen y comprobación «sin saltos»
4. [x] Personajes fuera de cámara o lejos
5. [x] Trocear bosque y esparcido
6. [x] Agrupar piezas sueltas: medido y **no aplicado** (no ahorra)
7. [x] Informe final y verificación (batería de bloques: 74 guiones, 0 fallos). Vídeos de las costuras: no grabados
8. [x] Conocimiento

## Conocimiento
- Fichas: `mundo_continuo`, `enemigos`, `zarzas_y_tablones`, `estructura/{personajes,escenario_tramos,pruebas}`, `docs/arquitectura.md` §7.

## Decisiones técnicas (desvíos del SPEC)
- Sin `al_dormir()/al_despertar()`: con los 2 s de espera los guiones sueltan solos cámara, niebla y luz.
- Luna y viento del campamento salen del Tramo1 (`AcompanaCaballero`).
- Decisiones a 10 Hz: no aplicadas (todo el repaso de vigilancia cuesta 0,02 ms; el SPEC pide ≥ 0,1).
- Troceo solo en bosque y esparcido. La vegetación por tramo (≤ 53k triángulos por nodo) se queda entera: ya se descarta con su tramo y trocearla añade órdenes de dibujo.
- Piezas sueltas: agrupar los muros del kit (290 piezas) no baja las órdenes de dibujo (148→148, 294→295, 375→363, 405→405). El resto son piezas de cuerpos, sellos y armas, que se mueven o no suman.
- Despertar en dos tics (ver, y luego procesar).

## Problemas abiertos
- La primera vez que despierta el foso hay un fotograma de ≈ 18–20 ms (CA4 pide ≤ 16,6); las siguientes, 7 ms.
- Un aviso de `piedrecillas.gd:49` salió una vez con el dormir y el troceo apagados (código de antes); no se ha reproducido.
- Las fotos de la cámara de la llama no sirven para comparar: dos tomas del mismo código ya difieren un 40 % (combate en marcha).

## Última sesión
- 2026-12-26: implementada; falta que Álvaro valide CA7 y CA9, y /game-commit.
