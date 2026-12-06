"""Compone un GIF de vista previa a partir de carpetas de fotogramas renderizados.

Requiere Pillow (no viene con Blender):  python -m pip install pillow

Uso (desde la raíz del proyecto):
    python arte/kit/gif.py arte/previews/caballero/demo.gif \
        --fotogramas arte/previews/caballero/fotogramas --titulo "Caballero" --lado 320 \
        caminar:Caminar:bucle correr:Correr:bucle saltar:Saltar defender:Defensa

Cada animación es  carpeta:Etiqueta[:bucle]. Las que no son bucle se quedan en su último fotograma.
"""
import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

FONDO = "#E8E3D8"


def fuente(tam, negrita=False):
    nombres = (["DejaVuSans-Bold.ttf", "arialbd.ttf"] if negrita else ["DejaVuSans.ttf", "arial.ttf"])
    for n in nombres:
        try:
            return ImageFont.truetype(n, tam)
        except OSError:
            continue
    return ImageFont.load_default()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("salida")
    ap.add_argument("animaciones", nargs="+")
    ap.add_argument("--fotogramas", required=True)
    ap.add_argument("--titulo", default="")
    ap.add_argument("--lado", type=int, default=320)
    ap.add_argument("--columnas", type=int, default=4)
    ap.add_argument("--fotogramas-gif", type=int, default=48)
    a = ap.parse_args()

    base = Path(a.fotogramas)
    anims = []
    for spec in a.animaciones:
        partes = spec.split(":")
        carpeta, etiqueta = partes[0], partes[1] if len(partes) > 1 else partes[0]
        bucle = len(partes) > 2 and partes[2] == "bucle"
        imgs = [Image.open(p).convert("RGBA").resize((a.lado, a.lado), Image.LANCZOS)
                for p in sorted((base / carpeta).glob("*.png"))]
        if not imgs:
            raise SystemExit(f"No hay fotogramas en {base / carpeta}")
        anims.append((etiqueta, bucle, imgs))

    T, L, H, cols = a.lado, 38, 52 if a.titulo else 0, a.columnas
    filas = (len(anims) + cols - 1) // cols
    f_tit, f_eti = fuente(26, True), fuente(22)
    frames = []
    for i in range(a.fotogramas_gif):
        im = Image.new("RGB", (min(cols, len(anims)) * T, H + filas * (T + L)), FONDO)
        d = ImageDraw.Draw(im)
        if a.titulo:
            d.text((18, 12), a.titulo, fill="#2B2A28", font=f_tit)
        for k, (etiqueta, bucle, imgs) in enumerate(anims):
            fr = imgs[i % len(imgs)] if bucle else imgs[min(i, len(imgs) - 1)]
            x, y = (k % cols) * T, H + (k // cols) * (T + L)
            im.paste(fr, (x, y + L), fr)
            d.text((x + 14, y + 6), etiqueta, fill="#3A3835", font=f_eti)
        frames.append(im)

    muestra = Image.new("RGB", (frames[0].width, frames[0].height * 4))
    for j, idx in enumerate([0, len(frames) // 4, len(frames) // 2, 3 * len(frames) // 4]):
        muestra.paste(frames[idx], (0, j * frames[0].height))
    paleta = muestra.quantize(colors=255, method=Image.Quantize.MEDIANCUT)
    gif = [f.quantize(palette=paleta, dither=Image.Dither.NONE) for f in frames]
    gif[0].save(a.salida, save_all=True, append_images=gif[1:], duration=42, loop=0, optimize=True)
    print("GIF:", a.salida)


if __name__ == "__main__":
    main()
