@echo off
rem Medicion base de rendimiento (juego\pruebas\rendimiento\lanzar.gd). Con Godot cerrado. Informe en
rem juego\tasks\rendimiento-base\recursos\informe.md
set "GODOT=%~dp0herramientas\godot\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%GODOT%" set "GODOT=%~dp0..\..\..\herramientas\godot\Godot_v4.7.2-stable_win64_console.exe"
"%GODOT%" --headless --path "%~dp0juego" -s res://pruebas/preparar.gd
"%GODOT%" --headless --path "%~dp0juego" -s res://pruebas/rendimiento/lanzar.gd -- %*
exit /b %errorlevel%
