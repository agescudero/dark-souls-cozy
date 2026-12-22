"""Junta los PNG de una carpeta en una hoja de contactos (con el Python de Blender: no hace falta Pillow).

    blender --background --python arte/kit/hoja_png.py -- <carpeta> <salida.png> [columnas]
"""
import sys
from pathlib import Path

import bpy
import numpy as np

A = sys.argv[sys.argv.index("--") + 1:]
carpeta, salida = Path(A[0]), Path(A[1])
columnas = int(A[2]) if len(A) > 2 else 6
fotos = sorted(carpeta.glob("*.png"))
imgs = []
for f in fotos:
    im = bpy.data.images.load(str(f))
    w, h = im.size
    imgs.append(np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4))
filas = (len(imgs) + columnas - 1) // columnas
h, w = imgs[0].shape[:2]
hoja = np.ones((filas * h, columnas * w, 4), dtype=np.float32)
for i, a in enumerate(imgs):
    r, c = divmod(i, columnas)
    hoja[(filas - 1 - r) * h:(filas - r) * h, c * w:(c + 1) * w] = a  # las filas de Blender van de abajo arriba
out = bpy.data.images.new("hoja", columnas * w, filas * h, alpha=True)
out.pixels = hoja.ravel().tolist()
out.filepath_raw = str(salida)
out.file_format = "PNG"
out.save()
print("HOJA", salida, len(imgs))
