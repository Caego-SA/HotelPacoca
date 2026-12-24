"""Desenha as figuras das partículas em arte/particulas. Rode com: python3 ferramentas/criar_particulas.py"""

import math
from pathlib import Path

from PIL import Image, ImageDraw

PASTA = Path(__file__).resolve().parent.parent / "arte" / "particulas"
LADO = 256


def figura(nome, desenhar):
    # Fundo branco transparente, para a borda não escurecer.
    imagem = Image.new("RGBA", (LADO, LADO), (255, 255, 255, 0))
    desenhar(ImageDraw.Draw(imagem))
    imagem.resize((64, 64), Image.LANCZOS).save(PASTA / f"{nome}.png")


def coracao(d):
    pontos = []
    for i in range(120):
        t = 2 * math.pi * i / 120
        x = 16 * math.sin(t) ** 3
        y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        pontos.append((128 + x * 7, 118 - y * 7))
    d.polygon(pontos, fill="white")


def estrela(d):
    pontos = []
    for i in range(10):
        raio = 118 if i % 2 == 0 else 52
        a = -math.pi / 2 + math.pi * i / 5
        pontos.append((128 + raio * math.cos(a), 134 + raio * math.sin(a)))
    d.polygon(pontos, fill="white")


def nuvem(d):
    for x, y, r in [(90, 150, 60), (160, 150, 62), (125, 100, 66)]:
        d.ellipse((x - r, y - r, x + r, y + r), fill="white")


def bolha(d):
    d.ellipse((14, 14, 242, 242), fill=(255, 255, 255, 90), outline=(255, 255, 255, 255), width=16)
    d.ellipse((70, 60, 118, 108), fill="white")


if __name__ == "__main__":
    PASTA.mkdir(parents=True, exist_ok=True)
    for desenho in (coracao, estrela, nuvem, bolha):
        figura(desenho.__name__, desenho)
