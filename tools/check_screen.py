"""Check the game, live tilt and calibration from Android's RGBA framebuffer."""

import struct
import sys


def check(screen, data):
    width, height, fmt = struct.unpack_from("<III", data)
    start = len(data) - width * height * 4
    if fmt not in (1, 2) or not 12 <= start <= 20 or (width, height) != (540, 960):
        raise SystemExit(f"Écran de test inattendu, {width} × {height}, format {fmt}.")

    def coverage(box, rgb, tolerance=25, step=4):
        x1, y1, x2, y2 = box
        matches = total = 0
        for y in range(y1, y2, step):
            for x in range(x1, x2, step):
                offset = start + (width * y + x) * 4
                pixel = data[offset : offset + 3]
                matches += max(abs(a - b) for a, b in zip(pixel, rgb)) < tolerance
                total += 1
        return matches / total

    # Generous bounds allow for the safe area and button highlights.
    regions = {
        "menu": ((110, 640, 430, 788), (255, 215, 65), 0.095),
        "jeu": ((17, 18, 156, 90), (35, 41, 79), 0.23),
        "reprise": ((17, 18, 156, 90), (35, 41, 79), 0.23),
        "defaite": ((110, 547, 430, 640), (255, 215, 65), 0.095),
        # Visible red body to the right of the initial x=270.
        "tactile": ((317, 324, 500, 787), (235, 84, 55), 0.0035),
        "pause": ((60, 218, 480, 735), (255, 249, 233), 0.32),
        "options": ((61, 110, 478, 840), (255, 249, 233), 0.33),
    }
    # The turquoise marker on the live accelerometer gauge moves from
    # x=90 to 246. Verify the direction after Android and Godot transforms.
    positions = {"droite": 246, "gauche": 90, "inverse": 246, "neutre": 168}
    if screen in positions:
        x = positions[screen]
        ratio = coverage((x - 13, 382, x + 13, 445), (98, 232, 221), 22, 1)
        minimum = 0.034
    else:
        area, color, minimum = regions[screen]
        ratio = coverage(area, color)
    print(f"{screen} : couleur attendue sur {ratio:.1%} de la zone de contrôle")
    if ratio < minimum:
        raise SystemExit(f"Écran {screen} non reconnu.")
    if screen in ("jeu", "reprise"):
        pause = coverage((472, 29, 508, 76), (35, 41, 79), 26, 1)
        if pause < 0.10:
            raise SystemExit(f"Bouton de pause absent ({pause:.1%}).")
        bottom = coverage((138, 820, 403, 942), (35, 41, 79), 18)
        if bottom > 0.04:
            raise SystemExit(f"Interface inattendue en bas du jeu ({bottom:.1%}).")
    if screen == "defaite":
        card = coverage((69, 220, 470, 731), (255, 249, 233))
        if card < 0.32:
            raise SystemExit(f"Écran de fin absent ({card:.1%}).")
    if screen == "menu":
        # A visible UI on a black framebuffer is not a successful 3D launch.
        sky = coverage((35, 5, 490, 60), (43, 149, 229), 55)
        if sky < 0.40:
            raise SystemExit(f"Ciel 3D absent ({sky:.1%}).")


if __name__ == "__main__":
    check(sys.argv[1], sys.stdin.buffer.read())
