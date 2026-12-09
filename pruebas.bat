@echo off
rem Bateria de pruebas del juego (ver juego\pruebas\LEEME.md). Opciones: unitarias, <guion>..., secuencial
"%~dp0herramientas\godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "%~dp0juego" -s res://pruebas/ejecutar.gd -- %*
exit /b %errorlevel%
