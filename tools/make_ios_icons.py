import sys
from pathlib import Path

from PIL import Image


REPO_ROOT = Path(__file__).resolve().parent.parent
LAUNCHER_DIR = REPO_ROOT / "game" / "launcher"
FOREGROUND_PATH = LAUNCHER_DIR / "adaptive_foreground.png"
BACKGROUND_PATH = LAUNCHER_DIR / "adaptive_background.png"
OUTPUT_DIR = LAUNCHER_DIR / "ios_icons"

SIZES = [1024, 180, 167, 152, 120, 114, 87, 80, 76, 60, 58, 40]


def build_source() -> Image.Image:
    background = Image.open(BACKGROUND_PATH).convert("RGBA")
    foreground = Image.open(FOREGROUND_PATH).convert("RGBA")

    if foreground.size != background.size:
        foreground = foreground.resize(background.size, Image.NEAREST)

    composed = Image.alpha_composite(background, foreground)
    return composed.convert("RGB")


def make_icons() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    source = build_source()
    source_size = max(source.size)

    for size in SIZES:
        if size > source_size:
            resized = source.resize((size, size), Image.NEAREST)
        else:
            resized = source.resize((size, size), Image.LANCZOS)

        output_path = OUTPUT_DIR / f"icon_{size}.png"
        resized.convert("RGB").save(output_path, format="PNG")
        print(f"wrote {output_path.relative_to(REPO_ROOT)} ({size}x{size}, RGB)")


def main() -> int:
    make_icons()
    return 0


if __name__ == "__main__":
    sys.exit(main())
