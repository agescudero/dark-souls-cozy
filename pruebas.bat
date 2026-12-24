@echo off
rem Bateria de pruebas del juego (ver juego\pruebas\LEEME.md). Opciones: unitarias, <guion>..., secuencial
rem En un worktree de tarea (.claude\worktrees\<tarea>\) no hay herramientas\: se usa el Godot de la carpeta principal
set "GODOT=%~dp0herramientas\godot\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%GODOT%" set "GODOT=%~dp0..\..\..\herramientas\godot\Godot_v4.7.2-stable_win64_console.exe"
"%GODOT%" --headless --path "%~dp0juego" -s res://pruebas/preparar.gd
"%GODOT%" --headless --path "%~dp0juego" -s res://pruebas/ejecutar.gd -- %*
exit /b %errorlevel%
