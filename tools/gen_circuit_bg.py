#!/usr/bin/env python3
"""Gera o fundo de circuito integrado (trilhas de PCB, vias e chips) usado
atrás do mapa do Brasil, inspirado no Brazil Silicon Roadmap.

Saída: site/assets/circuit-bg.svg (determinístico: mesma semente => mesmo SVG).
A cor e a opacidade são controladas pelo CSS (currentColor), e o esmaecimento
radial é aplicado com mask-image no contêiner do mapa.

Uso:  python tools/gen_circuit_bg.py [--seed 7]
"""
from __future__ import annotations

import argparse
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "site" / "assets" / "circuit-bg.svg"

SIZE = 1200          # lado do canvas (px)
STEP = 20            # passo da grade das trilhas
N = SIZE // STEP     # células por lado

# 8 direções (dx, dy); trilhas só fazem curvas de 45°
DIRS = [(1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)]


class Board:
    def __init__(self, rng: random.Random):
        self.rng = rng
        self.used: set[tuple[int, int]] = set()
        self.paths: list[str] = []
        self.vias: list[tuple[int, int]] = []
        self.pads: list[tuple[int, int]] = []
        self.chips: list[str] = []

    def free(self, c):
        return 1 <= c[0] < N - 1 and 1 <= c[1] < N - 1 and c not in self.used

    def trace(self, start, d, length, end="via"):
        """Caminhada com curvas de 45°; para ao colidir ou sair da placa."""
        pts = [start]
        cur, di = start, d
        self.used.add(start)
        for step in range(length):
            if step > 1 and self.rng.random() < 0.22:
                di = (di + self.rng.choice([-1, 1])) % 8
            nxt = (cur[0] + DIRS[di][0], cur[1] + DIRS[di][1])
            if not self.free(nxt):
                break
            # evita cruzar diagonais já ocupadas
            if DIRS[di][0] and DIRS[di][1]:
                if (cur[0] + DIRS[di][0], cur[1]) in self.used and (cur[0], cur[1] + DIRS[di][1]) in self.used:
                    break
            self.used.add(nxt)
            pts.append(nxt)
            cur = nxt
        if len(pts) < 3:
            return
        simplified = [pts[0]]
        for a, b, c in zip(pts, pts[1:], pts[2:]):
            if (b[0] - a[0], b[1] - a[1]) != (c[0] - b[0], c[1] - b[1]):
                simplified.append(b)
        simplified.append(pts[-1])
        self.paths.append("M" + "L".join(f"{x * STEP} {y * STEP}" for x, y in simplified))
        (self.vias if end == "via" else self.pads).append(pts[-1])

    def chip(self, cx, cy, w, h):
        """Encapsulamento QFP: corpo + pinos nos quatro lados, com trilhas."""
        cells = {(x, y) for x in range(cx - 1, cx + w + 1) for y in range(cy - 1, cy + h + 1)}
        if any(not (0 <= x < N and 0 <= y < N) or (x, y) in self.used for x, y in cells):
            return False
        self.used |= cells
        x0, y0 = cx * STEP, cy * STEP
        self.chips.append(
            f'<rect x="{x0 + 4}" y="{y0 + 4}" width="{(w - 1) * STEP - 8}" height="{(h - 1) * STEP - 8}" rx="6"/>'
            f'<circle cx="{x0 + 16}" cy="{y0 + 16}" r="4"/>'
        )
        sides = [((cx + i, cy - 1), 6) for i in range(w)] + [((cx + i, cy + h), 2) for i in range(w)] + \
                [((cx - 1, cy + j), 4) for j in range(h)] + [((cx + w, cy + j), 0) for j in range(h)]
        for (px, py), d in sides:
            if self.rng.random() < 0.8:
                self.used.discard((px, py))
                self.trace((px, py), d, self.rng.randint(4, 16), end=self.rng.choice(["via", "via", "pad"]))
        return True

    def bus(self):
        """Barramento: 3–5 trilhas paralelas que seguem juntas."""
        k = self.rng.randint(3, 5)
        d = self.rng.choice([0, 2, 4, 6])
        sx, sy = self.rng.randint(2, N - 3), self.rng.randint(2, N - 3)
        perp = DIRS[(d + 2) % 8]
        length = self.rng.randint(8, 22)
        for i in range(k):
            s = (sx + perp[0] * i * 1, sy + perp[1] * i * 1)
            if self.free(s):
                self.trace(s, d, length)

    def svg(self) -> str:
        vias = "".join(f'<circle cx="{x * STEP}" cy="{y * STEP}" r="4.5"/>' for x, y in self.vias)
        pads = "".join(f'<rect x="{x * STEP - 5}" y="{y * STEP - 5}" width="10" height="10" rx="2"/>'
                       for x, y in self.pads)
        traces = "".join('<path d="' + p + '"/>' for p in self.paths)
        return (
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {SIZE} {SIZE}" '
            f'width="{SIZE}" height="{SIZE}" fill="none" stroke="#5f7db3" '
            f'stroke-linecap="round" stroke-linejoin="round">'
            f'<g stroke-width="2.4">{traces}</g>'
            # preenchimento no cinza do fundo do mapa (--surface): só o contorno aparece
            f'<g stroke-width="2.2" fill="#3a3d43">{vias}{pads}</g>'
            f'<g stroke-width="2.6" fill="#3a3d43">{"".join(self.chips)}</g>'
            f"</svg>"
        )


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed", type=int, default=7)
    args = ap.parse_args()
    rng = random.Random(args.seed)
    board = Board(rng)
    placed, tries = 0, 0
    while placed < 11 and tries < 400:
        tries += 1
        w, h = rng.choice([(4, 4), (5, 5), (6, 4), (3, 6), (7, 7)])
        if board.chip(rng.randint(2, N - w - 3), rng.randint(2, N - h - 3), w, h):
            placed += 1
    for _ in range(26):
        board.bus()
    for _ in range(140):
        s = (rng.randint(2, N - 3), rng.randint(2, N - 3))
        if board.free(s):
            board.trace(s, rng.randrange(8), rng.randint(5, 18))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(board.svg(), encoding="utf-8")
    print(f"{OUT.relative_to(ROOT)}: {placed} chips, {len(board.paths)} trilhas, "
          f"{len(board.vias)} vias, {OUT.stat().st_size / 1024:.0f} KB")


if __name__ == "__main__":
    main()
