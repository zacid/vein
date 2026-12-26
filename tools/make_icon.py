"""Draws vein.ico, vein.icns and vein.png, the same drop as icon.c. Needs Pillow."""
import os
from PIL import Image

def drop(x, y):
    dx, dy = x - .5, y - .64
    if dx * dx + dy * dy <= .1024: return True
    if y < .03 or y > .5: return False
    t = (y - .03) / .47
    return abs(dx) <= .288 * t * (.62 + .38 * t)

N = 1024
big = Image.new("RGBA", (N, N), (220, 38, 38, 0))
px = big.load()
for j in range(N):
    for i in range(N):
        x, y = (i + .5) / N, (j + .5) / N
        if drop(x, y):
            px[i, j] = (255, 168, 168, 255) if (x - .39) ** 2 + (y - .68) ** 2 <= .0049 else (220, 38, 38, 255)
sizes = [16, 20, 24, 32, 40, 48, 64, 128, 256]
images = [big.resize((n, n), Image.LANCZOS) for n in sizes]
here = os.path.dirname(os.path.abspath(__file__))
images[-1].save(os.path.join(here, "vein.ico"), sizes=[(n, n) for n in sizes], append_images=images[:-1])
big.resize((512, 512), Image.LANCZOS).save(os.path.join(here, "vein.png"))
# macOS wants some room around the picture.
mac = Image.new("RGBA", (N, N), (220, 38, 38, 0))
mac.paste(big.resize((824, 824), Image.LANCZOS), (100, 100))
mac.save(os.path.join(here, "vein.icns"))
