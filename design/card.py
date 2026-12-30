"""Draw lens/src/card.png, the 1200x630 image link previews show.

    python design/card.py [fonts-dir]

fonts-dir defaults to FIRSTREPORT_FONTS, else design/fonts/ (fetch.sh).
Needs Pillow. Colours and faces follow DESIGN.md: white ground, the
wordmark in Source Serif 4 Bold, text in Inter.
"""

import os
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
W, H = 1200, 630
LEFT = 96

TEXT = "#0F172A"
SECONDARY = "#334155"
MUTED = "#64748B"
LINE = "#E2E8F0"


def main() -> None:
    fonts = Path(
        sys.argv[1] if len(sys.argv) > 1
        else os.environ.get("FIRSTREPORT_FONTS", ROOT / "design" / "fonts")
    )
    serif = ImageFont.truetype(str(fonts / "SourceSerif4-Display.woff2"), 136)
    serif.set_variation_by_axes([700])
    sans = ImageFont.truetype(str(fonts / "Inter-Variable.woff2"), 40)
    small = ImageFont.truetype(str(fonts / "Inter-Variable.woff2"), 28)

    img = Image.new("RGB", (W, H), "#FFFFFF")
    d = ImageDraw.Draw(img)
    d.text((LEFT, 104), "First Report", font=serif, fill=TEXT)
    d.text((LEFT, 344), "Who published first, who joined when,", font=sans, fill=SECONDARY)
    d.text((LEFT, 400), "what was written.", font=sans, fill=SECONDARY)
    d.line([(LEFT, 500), (W - LEFT, 500)], fill=LINE, width=2)
    d.text((LEFT, 526), "firstreport.cc", font=small, fill=MUTED)

    out = ROOT / "lens" / "src" / "card.png"
    img.save(out, optimize=True)
    print(f"wrote {out}")


if __name__ == "__main__":
    main()
