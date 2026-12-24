"""Cria as texturas dos pisos e do telhado. Rode na raiz: python3 ferramentas/criar_pisos.py"""
import numpy as np
from PIL import Image, ImageDraw

r = np.random.default_rng(3)
T = 256


def cor(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)


def salvar(nome, a):
    Image.fromarray(np.clip(a, 0, 255).astype("uint8")).save(f"arte/pisos/{nome}.png")


# Tábuas de madeira lisas, em quatro tons claros, com emendas desencontradas.
G = 512
im = Image.new("RGB", (G, G))
d = ImageDraw.Draw(im)
tons = ["eed4b0", "e7caa4", "f3dcbb", "e2c49e"]
for i in range(8):
    y, emenda = i * 64, int(r.integers(0, G // 2))
    for parte in range(2):
        tom = tuple(int(c) for c in cor(tons[r.integers(0, 4)]))
        for x in (emenda + parte * G // 2, emenda + parte * G // 2 - G):
            d.rectangle((x, y, x + G // 2, y + 64), fill=tom)
            d.line((x, y, x, y + 64), fill="#cdae89", width=2)
    d.line((0, y, G, y), fill="#cdae89", width=2)
im.save("arte/pisos/madeira.png", optimize=True)

# Azulejos em xadrez suave.
a = np.zeros((T, T, 3))
for i in range(2):
    for j in range(2):
        a[i * 128:(i + 1) * 128, j * 128:(j + 1) * 128] = cor("eef7f7" if (i + j) % 2 == 0 else "b9dde2")
a[::128] = a[1::128] = a[:, ::128] = a[:, 1::128] = cor("d4e6e6")
salvar("azulejo", a)

# Grama em triângulos que se repetem sem emenda.
N, lado = 6, G / 6
desvio = r.uniform(-0.3, 0.3, (N, N, 2))
claro = r.uniform(-9, 9, (N, N, 2))
im = Image.new("RGB", (G, G))
d = ImageDraw.Draw(im)


def canto(i, j):
    return tuple((np.array([i, j]) + desvio[i % N, j % N]) * lado)


for i in range(-1, N + 1):
    for j in range(-1, N + 1):
        for k, pontas in enumerate(((canto(i, j), canto(i + 1, j), canto(i, j + 1)), (canto(i + 1, j), canto(i + 1, j + 1), canto(i, j + 1)))):
            d.polygon(pontas, fill=tuple(int(c + claro[i % N, j % N, k]) for c in cor("b2d096")))
im.save("arte/pisos/grama.png", optimize=True)

# Pedras do caminho.
a = np.zeros((T, T, 3)) + cor("d3c8b6")
for i in range(4):
    for j in range(4):
        x0 = j * 64 + (32 if i % 2 else 0)
        tom = cor("eee6d8") * r.uniform(0.93, 1.03)
        for y in range(i * 64 + 4, i * 64 + 60):
            a[y, np.arange(x0 + 4, x0 + 60) % T] = tom
salvar("pedra", a)

# Telhas lisas em fileiras, cada uma com um tom de coral.
a = np.zeros((T, T, 3))
for i in range(4):
    for j in range(4):
        x0 = j * 64 + (32 if i % 2 else 0)
        a[i * 64:(i + 1) * 64, np.arange(x0, x0 + 64) % T] = cor("e58d73") * r.uniform(0.94, 1.05)
        a[i * 64:(i + 1) * 64, np.arange(x0, x0 + 3) % T] = cor("c46f58")
    a[i * 64:i * 64 + 5] = cor("c46f58")
salvar("telha", a)
