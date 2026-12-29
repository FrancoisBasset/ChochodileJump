"""Validate the game screens directly from Android's raw RGBA framebuffer."""

import struct
import sys


def check(screen, data):
    width, height, fmt = struct.unpack_from("<III", data)
    start = len(data) - width * height * 4
    if fmt not in (1, 2) or not 12 <= start <= 20 or (width, height) != (540, 960):
        raise SystemExit(f"Écran de test inattendu, {width} × {height}, format {fmt}.")

    def coverage(box, rgb):
        x1, y1, x2, y2 = box
        matches = total = 0
        for y in range(y1, y2, 4):
            for x in range(x1, x2, 4):
                offset = start + (width * y + x) * 4
                pixel = data[offset : offset + 3]
                matches += max(abs(a - b) for a, b in zip(pixel, rgb)) < 22
                total += 1
        return matches / total

    # Generous bounds include variations in safe areas and button highlights.
    regions = {
        "menu": ((110, 640, 430, 788), (255, 221, 70), 0.13),
        "jeu": ((138, 795, 403, 947), (41, 35, 74), 0.10),
        "pause": ((60, 218, 480, 735), (255, 247, 220), 0.32),
    }
    area, color, minimum = regions[screen]
    ratio = coverage(area, color)
    print(f"{screen} : couleur attendue sur {ratio:.1%} de la zone de contrôle")
    if ratio < minimum:
        raise SystemExit(f"Écran {screen} non reconnu.")


if __name__ == "__main__":
    check(sys.argv[1], sys.stdin.buffer.read())
