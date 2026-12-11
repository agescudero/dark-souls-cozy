# Videojuego "dark souls cozy"

Acción isométrica low-poly con personajes cabezones (estilo *Tunic*) en un mundo de fantasía oscura.
El arte se genera por código (Python sobre Blender) y el juego se desarrolla con Claude Code.

- Contexto y reglas para Claude Code: [`CLAUDE.md`](CLAUDE.md)
- Conocimiento del juego para la IA (mecánicas, estructura, procedimientos de los comandos `/game-*`): [`ia/`](ia/)
- Herramientas y decisión de motor: [`docs/stack.md`](docs/stack.md)
- Estilo: [`docs/biblia_arte.md`](docs/biblia_arte.md)
- Protagonista: [`docs/caballero.md`](docs/caballero.md)

## Arranque

1. Instalar Git for Windows, Claude Code, Blender 5.3 y Godot 4 (ver `docs/stack.md`).
2. En esta carpeta: `git init` y `git lfs install` (los `.gitattributes` ya mandan los binarios a LFS).
3. Comprobar que el arte se regenera:
   `blender --background --python arte/personajes/caballero/animaciones_v3.py`
4. Abrir Claude Code aquí (`claude`) y pedir la demo jugable.
