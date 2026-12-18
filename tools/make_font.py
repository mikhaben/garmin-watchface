#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow>=11"]
# ///
import argparse
import statistics
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

SPACING = 2
CAP_PROBE_SIZE = 200
PIXEL_SHARP = "1"


def font_for_cap(ttf: Path, cap_px: int) -> ImageFont.FreeTypeFont:
    probe = ImageFont.truetype(str(ttf), CAP_PROBE_SIZE)
    probe_cap = -probe.getbbox("0", mode=PIXEL_SHARP, anchor="ls")[1]
    size = round(CAP_PROBE_SIZE * cap_px / probe_cap)
    font = ImageFont.truetype(str(ttf), size)
    actual = -font.getbbox("0", mode=PIXEL_SHARP, anchor="ls")[1]
    if abs(actual - cap_px) > 1:
        raise SystemExit(f"{ttf.name}: asked for cap {cap_px}px, got {actual}px at size {size}")
    return font


def build(ttf: Path, cap_px: int, chars: str, out: Path, tabular: bool) -> None:
    font = font_for_cap(ttf, cap_px)
    boxes = {ch: font.getbbox(ch, mode=PIXEL_SHARP, anchor="ls") for ch in chars}
    ascent = max(-box[1] for box in boxes.values())
    descent = max(max(box[3] for box in boxes.values()), 0)
    line_height = ascent + descent

    widths = [max(box[2] - box[0], 0) for box in boxes.values()]
    page_w = sum(widths) + SPACING * (len(chars) + 1)
    page_h = line_height + SPACING * 2
    page = Image.new("RGBA", (page_w, page_h), (255, 255, 255, 0))

    lines = [
        f'info face="{ttf.stem}" size={font.size} bold=0 italic=0 smooth=0 spacing={SPACING},{SPACING}',
        f"common lineHeight={line_height} base={ascent} scaleW={page_w} scaleH={page_h} pages=1",
        f'page id=0 file="{out.name}.png"',
        f"chars count={len(chars)}",
    ]
    advances = {ch: round(font.getlength(ch)) for ch in chars}
    cell = round((max(advances.values()) + statistics.median(advances.values())) / 2)
    x = SPACING
    for ch, w in zip(chars, widths):
        x0, y0, x1, y1 = boxes[ch]
        h = max(y1 - y0, 0)
        if w and h:
            glyph = Image.new("L", (w, h), 0)
            draw = ImageDraw.Draw(glyph)
            draw.fontmode = PIXEL_SHARP
            draw.text((-x0, -y0), ch, font=font, fill=255, anchor="ls")
            page.paste(Image.new("RGBA", (w, h), (255, 255, 255, 255)), (x, SPACING), glyph)
        xoffset, xadvance = x0, advances[ch]
        if tabular:
            xoffset, xadvance = x0 + (cell - advances[ch]) // 2, cell
        lines.append(
            f"char id={ord(ch)} x={x} y={SPACING} width={w} height={h} "
            f"xoffset={xoffset} yoffset={ascent + y0} xadvance={xadvance} page=0"
        )
        x += w + SPACING

    out.parent.mkdir(parents=True, exist_ok=True)
    page.save(out.with_suffix(".png"))
    out.with_suffix(".fnt").write_text("\n".join(lines) + "\n")
    print(f"{out.with_suffix('.fnt')}: cap {cap_px}px, size {font.size}, line {line_height}px, page {page_w}x{page_h}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Render a TrueType font as pixel-sharp (1-bit, hinted) BMFont text .fnt and .png for Connect IQ")
    parser.add_argument("--ttf", type=Path, required=True)
    parser.add_argument("--cap", type=int, required=True, help="height of the digit 0 in pixels")
    parser.add_argument("--chars", required=True)
    parser.add_argument("--out", type=Path, required=True, help="output path without extension")
    parser.add_argument("--tabular", action="store_true", help="give every glyph one advance, halfway between the widest and the median, centred, so stacked numbers line up without loose spacing")
    args = parser.parse_args()
    build(args.ttf, args.cap, "".join(dict.fromkeys(args.chars)), args.out, args.tabular)


if __name__ == "__main__":
    main()
