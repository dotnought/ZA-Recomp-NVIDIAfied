"""Regenerate the vector identity and platform icons. Requires FontTools, Pillow and Inkscape."""

import subprocess
import tempfile
from pathlib import Path

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.ttLib import TTFont
from PIL import Image


ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "docs/icon"
FONT = ROOT / "third_party/fonts/Inter/Inter-SemiBold.ttf"
MARK = (
    "M8 16H94L61 48H36L51 33H8Z "
    "M66 43L96 84H7L39 53H64L50 67H69L54 48Z"
)
GREEN = "#adda8f"
INK = "#121514"
WHITE = "#eaefeb"


def svg(width, height, title, body):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
        f'viewBox="0 0 {width} {height}" role="img" aria-label="{title}">\n'
        f'<title>{title}</title>\n{body}\n</svg>\n'
    )


def outline(text, x, baseline, size, color):
    with TTFont(FONT) as font:
        glyphs = font.getGlyphSet()
        cmap = font.getBestCmap()
        scale = size / font["head"].unitsPerEm
        paths = []
        for char in text:
            glyph = cmap[ord(char)]
            pen = SVGPathPen(glyphs)
            glyphs[glyph].draw(pen)
            if pen.getCommands():
                paths.append(f'<path transform="translate({x:.3f} {baseline}) scale({scale:.7f} {-scale:.7f})" d="{pen.getCommands()}"/>')
            x += font["hmtx"][glyph][0] * scale
    return f'<g fill="{color}">\n' + "\n".join(paths) + "\n</g>"


def render(source, output, size):
    subprocess.run(
        ["inkscape", str(source), "--export-width", str(size), f"--export-filename={output}"],
        check=True,
        stdout=subprocess.DEVNULL,
    )


def main():
    mark = f'<path fill="{GREEN}" d="{MARK}"/>'
    (OUT / "mark.svg").write_text(svg(100, 100, "ZA Recomp NVIDIAfied mark", mark))
    background = f'<rect x="3" y="3" width="94" height="94" rx="16" fill="{INK}" stroke="#37413b" stroke-width="2"/>'
    icon = background + f'<g transform="translate(14 14) scale(.72)">{mark}</g>'
    (OUT / "icon.svg").write_text(svg(100, 100, "ZA Recomp NVIDIAfied application icon", icon))
    name = "ZA Recomp: NVIDIAfied"
    word = outline("ZA Recomp:", 0, 44, 40, WHITE) + outline("NVIDIAfied", 238, 44, 40, GREEN)
    (OUT / "wordmark.svg").write_text(svg(470, 62, name, word))
    lock = f'<g transform="translate(0 0) scale(.62)">{mark}</g><g transform="translate(78 0)">{word}</g>'
    (OUT / "lockup.svg").write_text(svg(548, 62, name, lock))
    banner = (
        f'<rect width="1280" height="320" fill="{INK}"/>'
        '<path d="M0 310H1280V320H0Z" fill="#293b2e"/>'
        '<path d="M1168 0H1280L1000 320H888Z" fill="#1c2720"/>'
        f'<g transform="translate(86 100) scale(1.2)">{mark}</g>'
        + outline("ZA Recomp:", 245, 178, 63, WHITE)
        + outline("NVIDIAfied", 603, 178, 63, GREEN)
        + outline("Independent PC recompilation project", 248, 223, 21, "#a9b6ad")
    )
    (OUT / "banner.svg").write_text(svg(1280, 320, name, banner))
    render(OUT / "icon.svg", OUT / "icon_1024.png", 1024)
    with tempfile.TemporaryDirectory() as temp:
        icons = []
        for size in (16, 24, 32, 48, 64, 128, 256, 512, 1024):
            file = Path(temp) / f"{size}.png"
            render(OUT / "icon.svg", file, size)
            with Image.open(file) as image:
                icons.append(image.convert("RGBA"))
            if size in (16, 32, 64):
                icons[-1].save(OUT / f"icon_{size}.png")
        icons[6].save(OUT / "icon.ico", sizes=[im.size for im in icons[:7]], append_images=icons[:6])
        icons[-1].save(OUT / "icon.icns", append_images=icons)


if __name__ == "__main__":
    main()
