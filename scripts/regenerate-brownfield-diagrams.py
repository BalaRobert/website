#!/usr/bin/env python3
"""Regenerate brownfield essay diagrams with generic labels (no infra fingerprints)."""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/images/essays/brownfield-lakehouse-manufacturing"

PAPER = "#f6f1e7"
INK = "#1b2421"
GREEN = "#12332b"
GREEN_BORDER = "#1f6b52"
AMBER = "#e9a23b"
BOX_FILL = "#efe6d4"
BOX_STROKE = "#c4b89a"


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    candidates = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
    ]
    for path in candidates:
        if Path(path).exists():
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def rounded_rect(
    draw: ImageDraw.ImageDraw,
    xy: tuple[int, int, int, int],
    fill: str,
    outline: str,
    width: int = 2,
    radius: int = 8,
) -> None:
    draw.rounded_rectangle(xy, radius=radius, fill=fill, outline=outline, width=width)


def arrow(
    draw: ImageDraw.ImageDraw,
    start: tuple[int, int],
    end: tuple[int, int],
    color: str = INK,
    width: int = 2,
    dashed: bool = False,
) -> None:
    if dashed:
        draw.line([start, end], fill=color, width=width)
    else:
        draw.line([start, end], fill=color, width=width)
    # simple arrowhead
    import math

    ang = math.atan2(end[1] - start[1], end[0] - start[0])
    alen = 10
    left = (end[0] - alen * math.cos(ang - 0.4), end[1] - alen * math.sin(ang - 0.4))
    right = (end[0] - alen * math.cos(ang + 0.4), end[1] - alen * math.sin(ang + 0.4))
    draw.polygon([end, left, right], fill=color)


def label_center(draw: ImageDraw.ImageDraw, box: tuple[int, int, int, int], text: str, fnt: ImageFont.ImageFont) -> None:
    x0, y0, x1, y1 = box
    bbox = draw.multiline_textbbox((0, 0), text, font=fnt, align="center")
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    x = x0 + (x1 - x0 - tw) // 2
    y = y0 + (y1 - y0 - th) // 2
    draw.multiline_text((x, y), text, font=fnt, fill=INK, align="center")


def diagram_1_desktop() -> Image.Image:
    w, h = 784, 486
    img = Image.new("RGB", (w, h), PAPER)
    draw = ImageDraw.Draw(img)
    title_f = font(15, bold=True)
    body_f = font(13)
    small_f = font(11)

    # outer frame
    rounded_rect(draw, (24, 20, w - 24, h - 20), PAPER, GREEN_BORDER, 3, 12)

    # section: high volume domains
    rounded_rect(draw, (48, 40, w - 48, 120), BOX_FILL, GREEN, 2, 10)
    draw.text((56, 46), "High-volume domains", font=title_f, fill=GREEN)

    boxes = [
        (64, 72, 250, 112, "Production data"),
        (292, 72, 478, 112, "Warehouse data"),
        (520, 72, 706, 112, "Finance data"),
    ]
    for x0, y0, x1, y1, txt in boxes:
        rounded_rect(draw, (x0, y0, x1, y1), "#faf6ee", BOX_STROKE, 2, 8)
        label_center(draw, (x0, y0, x1, y1), txt, body_f)

    arrow(draw, (392, 120), (392, 145))

    rounded_rect(draw, (48, 145, w - 48, 250), BOX_FILL, AMBER, 2, 10)
    draw.text((56, 151), "Ingest and serve", font=title_f, fill=INK)

    ingest = [
        (80, 180, 360, 228, "Change capture\non hot tables"),
        (424, 180, 704, 228, "Overnight load"),
    ]
    for x0, y0, x1, y1, txt in ingest:
        rounded_rect(draw, (x0, y0, x1, y1), "#faf6ee", AMBER, 2, 8)
        label_center(draw, (x0, y0, x1, y1), txt, body_f)

    rounded_rect(draw, (320, 268, 464, 308), "#faf6ee", BOX_STROKE, 2, 8)
    label_center(draw, (320, 268, 464, 308), "Local lake", body_f)

    arrow(draw, (220, 228), (220, 268))
    arrow(draw, (220, 268), (320, 288))
    arrow(draw, (392, 288), (392, 330))

    rounded_rect(draw, (48, 330, w - 48, h - 36), BOX_FILL, GREEN, 2, 10)
    draw.text((56, 336), "Who reads what", font=title_f, fill=GREEN)

    readers = [
        (64, 368, 250, 418, "Fast reporting database\nOperational reports"),
        (292, 368, 478, 418, "Query layer\nOps and planning"),
        (520, 368, 706, 418, "Cloud lake\nBusiness analytics"),
    ]
    for x0, y0, x1, y1, txt in readers:
        rounded_rect(draw, (x0, y0, x1, y1), "#faf6ee", GREEN_BORDER, 2, 8)
        label_center(draw, (x0, y0, x1, y1), txt, small_f)

    arrow(draw, (157, 228), (157, 368))
    arrow(draw, (392, 308), (392, 368))
    arrow(draw, (564, 228), (564, 368))
    arrow(draw, (464, 288), (600, 368), dashed=True)
    draw.text((520, 285), "sync", font=small_f, fill=INK)

    return img


def diagram_1_mobile() -> Image.Image:
    w, h = 346, 660
    img = Image.new("RGB", (w, h), PAPER)
    draw = ImageDraw.Draw(img)
    title_f = font(14, bold=True)
    body_f = font(12)
    small_f = font(11)

    def box(y: int, height: int, text: str, stroke=BOX_STROKE) -> int:
        rounded_rect(draw, (20, y, w - 20, y + height), "#faf6ee", stroke, 2, 8)
        label_center(draw, (20, y, w - 20, y + height), text, body_f)
        return y + height

    y = 24
    rounded_rect(draw, (16, y, w - 16, y + 200), BOX_FILL, GREEN, 2, 10)
    draw.text((24, y + 8), "High-volume domains", font=title_f, fill=GREEN)
    y += 36
    for t in ("Production data", "Warehouse data", "Finance data"):
        y = box(y, 44, t, GREEN_BORDER) + 8
    y += 8
    arrow(draw, (w // 2, y), (w // 2, y + 20))
    y += 24

    rounded_rect(draw, (16, y, w - 16, y + 120), BOX_FILL, AMBER, 2, 10)
    draw.text((24, y + 8), "Ingest and serve", font=title_f, fill=INK)
    y += 36
    y = box(y, 50, "Change capture\non hot tables", AMBER) + 10
    y = box(y, 50, "Overnight load", AMBER) + 10
    y += 16

    ly = y
    y = box(y, 44, "Local lake") + 16
    arrow(draw, (w // 2, ly - 10), (w // 2, ly))
    arrow(draw, (w // 2, y - 16), (w // 2, y + 8))

    rounded_rect(draw, (16, y, w - 16, h - 24), BOX_FILL, GREEN, 2, 10)
    draw.text((24, y + 8), "Who reads what", font=title_f, fill=GREEN)
    y += 40
    for t, stroke in (
        ("Fast reporting database\nOperational reports", GREEN_BORDER),
        ("Query layer\nOps and planning", GREEN_BORDER),
        ("Cloud lake\nBusiness analytics", GREEN_BORDER),
    ):
        y = box(y, 58, t, stroke) + 10

    draw.text((24, h - 52), "Ingest and serve", font=small_f, fill=INK)
    draw.rectangle((16, h - 68, 32, h - 54), outline=AMBER, fill=BOX_FILL)
    draw.text((180, h - 52), "Who reads what", font=small_f, fill=INK)
    draw.rectangle((172, h - 68, 188, h - 54), outline=GREEN_BORDER, fill=BOX_FILL)
    return img


def diagram_2_desktop() -> Image.Image:
    w, h = 784, 512
    img = Image.new("RGB", (w, h), PAPER)
    draw = ImageDraw.Draw(img)
    body_f = font(13)
    small_f = font(11)

    rounded_rect(draw, (16, 16, w - 16, h - 16), PAPER, GREEN_BORDER, 3, 12)

    src = (292, 40, 492, 88)
    rounded_rect(draw, src, "#faf6ee", GREEN, 2, 8)
    label_center(draw, src, "ERP database", body_f)

    left_col = [
        (48, 120, 280, 168, "Overnight load"),
        (48, 188, 280, 236, "Cloud lake"),
        (48, 256, 280, 304, "Business analytics"),
    ]
    for box in left_col:
        rounded_rect(draw, box[:4], "#faf6ee", BOX_STROKE, 2, 8)
        label_center(draw, box[:4], box[4], body_f)

    mid_top = (320, 120, 520, 168)
    rounded_rect(draw, mid_top, "#faf6ee", AMBER, 2, 8)
    label_center(draw, mid_top, "Change capture pilot", body_f)

    mid = (320, 200, 520, 248)
    rounded_rect(draw, mid, "#faf6ee", BOX_STROKE, 2, 8)
    label_center(draw, mid, "Local lake", body_f)

    mid_bot = (320, 280, 520, 328)
    rounded_rect(draw, mid_bot, "#faf6ee", BOX_STROKE, 2, 8)
    label_center(draw, mid_bot, "Query serving", body_f)

    mid_end = (320, 360, 520, 408)
    rounded_rect(draw, mid_end, "#faf6ee", GREEN_BORDER, 2, 8)
    label_center(draw, mid_end, "Production and\nwarehouse supervision", small_f)

    right = [
        (552, 200, 736, 248, "Fast reporting database"),
        (552, 280, 736, 328, "Operational reports"),
    ]
    for box in right:
        rounded_rect(draw, box[:4], "#faf6ee", GREEN_BORDER, 2, 8)
        label_center(draw, box[:4], box[4], body_f)

    arrow(draw, (340, 88), (164, 120))
    arrow(draw, (452, 88), (420, 120))
    arrow(draw, (164, 168), (164, 188))
    arrow(draw, (164, 236), (164, 256))
    arrow(draw, (420, 168), (420, 200))
    arrow(draw, (420, 248), (420, 280))
    arrow(draw, (420, 328), (420, 360))
    arrow(draw, (520, 224), (644, 224))
    arrow(draw, (644, 248), (644, 280))

    arrow(draw, (520, 224), (280, 224), dashed=True)
    draw.text((360, 206), "object sync", font=small_f, fill=INK)

    return img


def diagram_2_mobile() -> Image.Image:
    w, h = 346, 611
    img = Image.new("RGB", (w, h), PAPER)
    draw = ImageDraw.Draw(img)
    body_f = font(12)
    small_f = font(11)

    def step(y: int, text: str) -> int:
        rounded_rect(draw, (24, y, w - 24, y + 48), "#faf6ee", BOX_STROKE, 2, 8)
        label_center(draw, (24, y, w - 24, y + 48), text, body_f)
        return y + 48

    y = 20
    rounded_rect(draw, (16, y, w - 16, y + 56), "#faf6ee", GREEN, 2, 8)
    label_center(draw, (16, y, w - 16, y + 56), "ERP database", body_f)
    y += 70

    draw.text((28, y), "Batch path", font=small_f, fill=INK)
    y += 18
    for t in ("Overnight load", "Cloud lake", "Business analytics"):
        arrow(draw, (w // 2, y - 8), (w // 2, y))
        y = step(y, t) + 12

    y += 8
    draw.text((28, y), "Lake path", font=small_f, fill=INK)
    y += 18
    for t in ("Change capture pilot", "Local lake", "Query serving", "Production and warehouse supervision"):
        arrow(draw, (w // 2, y - 8), (w // 2, y))
        y = step(y, t) + 12

    y += 8
    draw.text((28, y), "Fast reports", font=small_f, fill=INK)
    y += 18
    arrow(draw, (w // 2, y - 8), (w // 2, y))
    y = step(y, "Fast reporting database") + 12
    arrow(draw, (w // 2, y - 8), (w // 2, y))
    step(y, "Operational reports")
    return img


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    diagram_1_desktop().save(OUT / "diagram-1.png")
    diagram_1_mobile().save(OUT / "diagram-1-mobile.png")
    diagram_2_desktop().save(OUT / "diagram-2.png")
    diagram_2_mobile().save(OUT / "diagram-2-mobile.png")
    print("Wrote brownfield diagrams to", OUT)


if __name__ == "__main__":
    main()