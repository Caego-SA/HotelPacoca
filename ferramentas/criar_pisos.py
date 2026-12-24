"""Cria as texturas dos pisos e do telhado. Rode na raiz: python3 ferramentas/criar_pisos.py"""
import numpy as np
from PIL import Image

r = np.random.default_rng(3)
T = 256


def cor(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)


def salvar(nome, a):
    Image.fromarray(np.clip(a, 0, 255).astype("uint8")).save(f"arte/pisos/{nome}.png")


# Tábuas de madeira, com emendas alternadas.
a = np.zeros((T, T, 3))
for i in range(8):
    y = i * 32
    emenda = (i * 97) % T
    for parte in range(2):
        tom = cor("dcb482") * r.uniform(0.93, 1.05)
        xs = (np.arange(T // 2) + emenda + parte * T // 2) % T
        a[y:y + 32, xs] = tom
        a[y:y + 32, xs[0]] = tom * 0.86
    a[y:y + 32] *= (1 + 0.025 * np.sin(np.arange(32) * 0.9 + i)[:, None, None])
    a[y] *= 0.86
salvar("madeira", a)

# Azulejos em xadrez suave.
a = np.zeros((T, T, 3))
for i in range(2):
    for j in range(2):
        a[i * 128:(i + 1) * 128, j * 128:(j + 1) * 128] = cor("eef7f7" if (i + j) % 2 == 0 else "b9dde2")
a[::128] = a[1::128] = a[:, ::128] = a[:, 1::128] = cor("d4e6e6")
salvar("azulejo", a)

# Grama: manchas largas que se repetem sem emenda.
g = np.arange(T) / T * 2 * np.pi
onda = sum(np.sin(g[:, None] * k + r.uniform(0, 6)) * np.sin(g[None] * m + r.uniform(0, 6)) for k, m in ((1, 2), (3, 1), (2, 3), (4, 5)))
a = cor("9ccb84")[None, None] * (1 + 0.022 * onda[..., None])
for _ in range(90):
    y, x = r.integers(0, T, 2)
    for d in range(5):
        a[(y - d) % T, x] = cor("83b86d")
salvar("grama", a)

# Pedras do caminho.
a = np.zeros((T, T, 3)) + cor("c9b99e")
for i in range(4):
    for j in range(4):
        x0 = j * 64 + (32 if i % 2 else 0)
        tom = cor("e6dac4") * r.uniform(0.93, 1.03)
        for y in range(i * 64 + 4, i * 64 + 60):
            a[y, np.arange(x0 + 4, x0 + 60) % T] = tom
salvar("pedra", a)

# Telhas em fileiras arredondadas.
a = np.zeros((T, T, 3))
yy, xx = np.mgrid[0:T, 0:T]
fila = yy // 64
local = (xx + (fila % 2) * 32) % 64 - 32
borda = (yy % 64) - 34 - np.sqrt(np.maximum(0, 1 - (local / 32) ** 2)) * 28
a[:] = cor("c9603f")
a *= (0.86 + 0.2 * (1 - (yy % 64) / 64))[..., None]
a[borda > 0] = cor("93402a")
salvar("telha", a)
