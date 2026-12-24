#!/bin/sh
# Uso (desde juego/, con el PC libre): sh tasks/aligerar-vecinos/recursos/antes_y_despues.sh
# Mide la aldea sin y con la tarea (≈ 25 min) y deja recursos/mediciones_antes.txt y mediciones_despues.txt.
G=/c/Users/agesc/Gaming_Develop/herramientas/godot/Godot_v4.7.2-stable_win64_console.exe
D=tasks/aligerar-vecinos/recursos
medir() { timeout 900 "$G" --path . -- --piloto --guion=aldea_rendimiento --etiqueta="$1" 2>&1 | grep -E "✓|✗|RESULTADO|SCRIPT ERROR"; }
cp scripts/personajes/aldeano.gd /tmp/aldeano_con_saltos.gd
sed -i 's|if _puede_ir_a_saltos() and not en_pantalla() else 0.0|if false else 0.0|' scripts/personajes/aldeano.gd
sh $D/alternar.sh no
echo "== antes"; medir antes
cp /tmp/aldeano_con_saltos.gd scripts/personajes/aldeano.gd
sh $D/alternar.sh si
echo "== despues"; medir despues
