#!/bin/sh
# Uso (desde juego/): sh tasks/aligerar-vecinos/recursos/alternar.sh si|no  — une o no las piezas de los vecinos y reimporta.
G=/c/Users/agesc/Gaming_Develop/herramientas/godot/Godot_v4.7.2-stable_win64_console.exe
if [ "$1" = si ]; then c='res://arte/aldeano/'; r='Vecino'; else c='res://NO/'; r='sin_unir'; fi
sed -i "s|^const CARPETA_UNIDA := \"[^\"]*\"|const CARPETA_UNIDA := \"$c\"|" arte/importar_personaje.gd
for f in arte/aldeano/*.glb.import; do sed -i "s|^nodes/root_name=.*$|nodes/root_name=\"$r\"|" "$f"; done
timeout 500 "$G" --headless --path . --import 2>&1 | grep -E "SCRIPT ERROR|unir_personaje"
# Al reimportar los vecinos, Godot reescribe a veces los .import de las texturas con los ajustes por defecto (sin
# mipmaps): se restauran y se vuelve a importar hasta que queden como en git.
for _ in 1 2 3 4; do
	[ -z "$(git status --porcelain arte/texturas)" ] && break
	git checkout -q -- arte/texturas
	timeout 500 "$G" --headless --path . --import 2>&1 | grep -E "SCRIPT ERROR|unir_personaje"
done
echo "alternar $1: texturas $( [ -z "$(git status --porcelain arte/texturas)" ] && echo bien || echo MAL )"
