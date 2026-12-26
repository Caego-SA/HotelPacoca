"""Cria os sons do jogo do zero. Rode na raiz: python3 ferramentas/criar_sons.py"""
import subprocess
import wave
import numpy as np

TAXA = 44100
PASTA = "arte/sons/"
sorteio = np.random.default_rng(7)


def tempo(s):
    return np.arange(int(TAXA * s)) / TAXA


def envelope(n, ataque, soltura):
    e = np.ones(n)
    a, r = min(n, int(TAXA * ataque)), min(n, int(TAXA * soltura))
    e[:a] = np.linspace(0, 1, a)
    e[n - r:] *= np.linspace(1, 0, r) ** 2
    return e


def filtrar(x, centro, largura):
    """Realça uma faixa de frequências, como uma cavidade da boca."""
    f = np.fft.rfftfreq(len(x), 1 / TAXA)
    return np.fft.irfft(np.fft.rfft(x) * np.exp(-0.5 * ((f - centro) / largura) ** 2), len(x))


def nota(freq, s, brilho=0.35, queda=5.0):
    t = tempo(s)
    x = sum(brilho ** (k - 1) * np.sin(2 * np.pi * freq * k * t) for k in range(1, 5))
    return x * np.exp(-queda * t) * envelope(len(t), 0.004, 0.03)


def voz(freqs, formantes, s, sopro=0.05):
    """Voz animal: um som cheio de harmônicos que varia de altura, moldado por formantes."""
    t = tempo(s)
    f = np.interp(t / s, np.linspace(0, 1, len(freqs)), freqs)
    fase = 2 * np.pi * np.cumsum(f) / TAXA
    fonte = sum(np.sin(k * fase) / k for k in range(1, 26)) + sopro * sorteio.normal(size=len(t)) * 4
    return sum(g * filtrar(fonte, c, l) for c, l, g in formantes)


def juntar(partes):
    fim = max(int(i * TAXA) + len(x) for i, x in partes)
    saida = np.zeros(fim)
    for i, x in partes:
        a = int(i * TAXA)
        saida[a:a + len(x)] += x
    return saida


def salvar(nome, x, pico=0.7):
    x = x / np.max(np.abs(x)) * pico
    with wave.open(PASTA + nome + ".wav", "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TAXA)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def latido(base, s=0.17):
    x = voz([base * 0.8, base * 1.5, base * 1.2, base * 0.6], [(650, 260, 1.0), (1350, 350, 0.7), (2600, 600, 0.25)], s, 0.25)
    return x * envelope(len(x), 0.008, 0.11)


def miado(base, s=0.62):
    n = int(TAXA * s)
    ee = voz([base * 0.9, base * 1.25, base * 1.3, base * 1.05, base * 0.8], [(550, 180, 0.6), (2300, 350, 1.0)], s)
    ao = voz([base * 0.9, base * 1.25, base * 1.3, base * 1.05, base * 0.8], [(900, 260, 1.0), (1500, 300, 0.5)], s)
    abre = np.interp(np.arange(n) / n, [0, 0.25, 0.55, 1], [0, 0.5, 1, 0.7])
    return (ee * (1 - abre) + ao * abre) * envelope(n, 0.07, 0.25)


def ruido(s, centro, largura):
    return filtrar(sorteio.normal(size=int(TAXA * s)), centro, largura)


def efeitos():
    salvar("latido", juntar([(0, latido(330)), (0.24, latido(350))]))
    salvar("miado", miado(560))
    rosnado = voz([95, 110, 100, 90], [(400, 200, 1), (1100, 400, 0.5)], 0.7, 0.3)
    rosnado *= (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 27 * tempo(0.7)))) * envelope(len(rosnado), 0.08, 0.2)
    salvar("rosnado", filtrar(rosnado, 500, 700), 0.55)
    bufo = ruido(0.55, 5200, 1700) * envelope(int(TAXA * 0.55), 0.03, 0.35)
    salvar("bufo", bufo, 0.4)
    salvar("sino", juntar([(0, nota(1319, 0.7, 0.3, 6)), (0.13, nota(1047, 0.9, 0.3, 5))]), 0.45)
    salvar("moeda", juntar([(0, nota(988, 0.12, 0.4, 8)), (0.08, nota(1319, 0.5, 0.4, 8))]), 0.45)
    salvar("nivel", juntar([(i * 0.12, nota(f, 0.9, 0.4, 3.5)) for i, f in enumerate([523, 659, 784, 1047, 1319])]), 0.6)
    salvar("fim", juntar([(i * 0.2, nota(f, 1.1, 0.3, 3)) for i, f in enumerate([784, 659, 587, 523])]), 0.5)
    salvar("clique", nota(740, 0.07, 0.2, 45), 0.35)
    salvar("feliz", juntar([(0, nota(880, 0.2, 0.2, 14)), (0.09, nota(1175, 0.3, 0.2, 12))]), 0.35)
    mordidas = []
    for i in range(4):
        mordidas.append((i * 0.2, ruido(0.09, 1900, 900) * envelope(int(TAXA * 0.09), 0.003, 0.08)))
    salvar("comer", juntar(mordidas), 0.45)
    n = int(TAXA * 0.45)
    varrer = ruido(0.45, 3300, 1300) * np.sin(np.linspace(0, 2 * np.pi, n)) ** 2
    salvar("limpar", varrer, 0.35)
    # Água: bolhas de alturas sorteadas sobre um chiado leve.
    bolhas = [(0, ruido(2.2, 1500, 900) * 0.05 * envelope(int(TAXA * 2.2), 0.2, 0.5))]
    for _ in range(38):
        t = tempo(0.07)
        f = sorteio.uniform(400, 1100)
        bolhas.append((sorteio.uniform(0, 2.0), 0.3 * np.sin(2 * np.pi * (f * t + f * 3 * t ** 2)) * np.exp(-45 * t)))
    salvar("agua", juntar(bolhas), 0.4)


def musica():
    """32 compassos calmos em dó maior: melodia de caixinha, acordes e baixo."""
    batida = 60 / 92
    acordes = [("C", [48, 60, 64, 67]), ("Am", [45, 60, 64, 69]), ("F", [41, 60, 65, 69]), ("G", [43, 59, 62, 67])]
    ponte = [("F", [41, 60, 65, 69]), ("Em", [40, 59, 64, 67]), ("Dm", [38, 62, 65, 69]), ("G", [43, 59, 62, 67])]
    frases = [
        [(0, 76), (1, 79), (1.5, 76), (2, 72), (3, 74)], [(0, 76), (1.5, 72), (2, 69)],
        [(0, 72), (1, 74), (1.5, 76), (2, 77), (3, 76)], [(0, 74), (2, 71), (3, 67)],
        [(0, 76), (1, 79), (1.5, 81), (2, 79), (3, 76)], [(0, 72), (1, 76), (2, 81)],
        [(0, 81), (1, 79), (1.5, 77), (2, 76), (3, 74)], [(0, 72), (0.5, 74), (1, 71), (2, 72)],
    ]
    frases_ponte = [
        [(0, 81), (1.5, 84), (2, 81)], [(0, 79), (1.5, 83), (2, 79)], [(0, 77), (1, 81), (2, 77), (3, 74)], [(0, 74), (1, 79), (2, 83)],
        [(0, 84), (1, 81), (2, 77)], [(0, 79), (1, 76), (2, 71)], [(0, 74), (1, 77), (2, 81), (3, 77)], [(0, 79), (2, 74), (3, 71)],
    ]
    hz = lambda m: 440 * 2 ** ((m - 69) / 12)
    partes = []
    for c in range(32):
        na_ponte = 16 <= c < 24
        _, a = (ponte if na_ponte else acordes)[c % 4]
        inicio = c * 4 * batida
        for b in (0, 2):
            partes.append((inicio + b * batida, 0.42 * nota(hz(a[0]), 1.1, 0.25, 2.6)))
        for b in (1, 3):
            for n in a[1:]:
                partes.append((inicio + b * batida, 0.09 * nota(hz(n), 0.45, 0.2, 7)))
        # A primeira volta entra só com os acordes nos dois compassos iniciais.
        if c >= 2:
            for b, m in (frases_ponte if na_ponte else frases)[c % 8]:
                partes.append((inicio + b * batida, 0.24 * nota(hz(m), 1.3, 0.22, 3.2)))
    x = juntar(partes)
    eco = np.zeros(len(x) + TAXA)
    for atraso, g in ((0, 1), (0.19, 0.18), (0.37, 0.09), (0.55, 0.05)):
        a = int(atraso * TAXA)
        eco[a:a + len(x)] += g * x
    salvar("musica", eco, 0.6)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", PASTA + "musica.wav", "-c:a", "libvorbis", "-q:a", "3", PASTA + "musica.ogg"], check=True)
    subprocess.run(["rm", PASTA + "musica.wav"], check=True)


def pequenos():
    """Pássaros e hamsters. Fica por último para não mudar o sorteio dos outros sons."""
    def assobio(freqs, s):
        f = np.interp(np.linspace(0, 1, int(TAXA * s)), np.linspace(0, 1, len(freqs)), freqs)
        fase = 2 * np.pi * np.cumsum(f) / TAXA
        return (np.sin(fase) + 0.18 * np.sin(2 * fase)) * envelope(len(f), 0.012, s * 0.55)

    salvar("piado", juntar([(0, assobio([2500, 3300, 2900], 0.11)), (0.14, assobio([2600, 3500, 3000], 0.11)), (0.3, assobio([3100, 2700, 3400, 2500], 0.26))]), 0.4)
    salvar("piado_bravo", juntar([(i * 0.12, assobio([3300, 2300, 2000], 0.1) + 0.25 * ruido(0.1, 3200, 900) * envelope(int(TAXA * 0.1), 0.01, 0.06)) for i in range(4)]), 0.42)
    salvar("guincho", juntar([(0, assobio([1500, 2100, 1900], 0.08)), (0.12, assobio([1600, 2300, 1800], 0.1))]), 0.35)
    salvar("guincho_bravo", juntar([(i * 0.09, assobio([2400, 1900, 1500], 0.08)) for i in range(5)]), 0.38)


if __name__ == "__main__":
    efeitos()
    musica()
    pequenos()
