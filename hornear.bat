@echo off
rem Calcula el terreno de los tramos y lo guarda en juego\datos\horneado (ver juego\utilidades\hornear_terreno.gd)
set "GODOT=%~dp0herramientas\godot\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%GODOT%" set "GODOT=%~dp0..\..\..\herramientas\godot\Godot_v4.7.2-stable_win64_console.exe"
"%GODOT%" --headless --path "%~dp0juego" --import
"%GODOT%" --headless --path "%~dp0juego" -s res://utilidades/hornear_terreno.gd
exit /b %errorlevel%
