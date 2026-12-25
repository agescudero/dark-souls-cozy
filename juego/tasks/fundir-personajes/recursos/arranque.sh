#!/bin/sh
# Arranque de la demo y del tutorial: s desde que se lanza hasta el primer fotograma (--quit-after 1). Mediana de 5.
G=/c/Users/agesc/Gaming_Develop/herramientas/godot/Godot_v4.7.2-stable_win64_console.exe
cd "$(git rev-parse --show-toplevel)"
for escena in demo tutorial; do
	for i in 1 2 3 4 5; do
		a=$(date +%s%N); "$G" --path juego --quit-after 2 -- --$escena >/dev/null 2>&1; b=$(date +%s%N); echo $(( (b - a) / 1000000 ))
	done | sort -n | sed -n "3s/^/$escena ms: /p"
done
