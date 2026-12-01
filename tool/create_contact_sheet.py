#!/usr/bin/env python3
"""Create a compact visual-review sheet from the Flutter screen captures."""

from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

SOURCE = Path("docs/screenshots")
OUTPUT = SOURCE / "00-contact-sheet.png"
FILES = sorted(
    path
    for path in SOURCE.glob("*.png")
    if path.name != OUTPUT.name and path.name != "18-home-tablet-light.png"
)
COLUMNS = 4
THUMB_SIZE = (195, 422)
CELL_WIDTH = 219
CELL_HEIGHT = 466


def font(size: int, bold: bool = False):
    name = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    path = Path("/usr/share/fonts/truetype/dejavu") / name
    try:
        return ImageFont.truetype(str(path), size)
    except OSError:
        return ImageFont.load_default()


if not FILES:
    raise SystemExit("Nenhuma captura encontrada em docs/screenshots.")

rows = (len(FILES) + COLUMNS - 1) // COLUMNS
sheet = Image.new("RGB", (COLUMNS * CELL_WIDTH + 20, rows * CELL_HEIGHT + 76), "#E9E9EE")
draw = ImageDraw.Draw(sheet)
draw.text((20, 18), "QMath — Revisão visual Android", fill="#1D1D1F", font=font(24, True))
draw.text((20, 49), f"{len(FILES)} telas e estados · claro, escuro e responsivo", fill="#6E6E73", font=font(13))

for index, path in enumerate(FILES):
    x = 20 + (index % COLUMNS) * CELL_WIDTH
    y = 76 + (index // COLUMNS) * CELL_HEIGHT
    image = Image.open(path).convert("RGB")
    image.thumbnail(THUMB_SIZE, Image.Resampling.LANCZOS)
    card = Image.new("RGB", THUMB_SIZE, "white")
    card.paste(image, ((THUMB_SIZE[0] - image.width) // 2, 0))
    sheet.paste(card, (x, y + 28))
    label = path.stem.replace("-", " ").replace("_", " ")
    draw.text((x, y + 5), label, fill="#1D1D1F", font=font(12, True))

sheet.save(OUTPUT, optimize=True)
print(f"Visão geral criada: {OUTPUT}")
