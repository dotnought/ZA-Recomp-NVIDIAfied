#!/usr/bin/env python3
"""Capture the native launcher and settings surfaces without game files.

Run with an active display and a Vulkan driver on Windows/Linux, or Metal on macOS.
On Linux, Xvfb and the Mesa lavapipe ICD can provide both dependencies.
"""

import argparse
import os
from pathlib import Path
import struct
import subprocess
import tempfile

DISPLAYS = (
    (800, 480), (1280, 720), (1280, 800), (1366, 768), (1920, 1080),
    (1920, 1200), (2560, 1440), (2560, 1600), (3440, 1440), (3840, 2160),
    (5120, 1440), (5120, 2880), (7680, 4320), (923, 637), (480, 960),
)


def fixtures(data):
    files = (
        "mods/Example texture adjustments with a longer name/romfs/preview.txt",
        "mods/Example translation/romfs/preview.txt",
        "save/save_0/main",
        "save/backup-2026-11-10_10-15-30/main",
    )
    for name in files:
        file = data / name
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_bytes(b"Local UI fixture. Contains no game data.\n")


def capture(exe, output, width, height, state, scale=1, reduced=False):
    output.unlink(missing_ok=True)
    with tempfile.TemporaryDirectory(prefix="zarecomp-ui-") as root:
        fixtures(Path(root))
        env = dict(os.environ, LARECOMP_DATA_ROOT=root, LARECOMP_NO_UPDATE_CHECK="1",
                   LARECOMP_WINDOW=f"{width}x{height}", LARECOMP_LAUNCHER_SHOT=f"18:{state}",
                   LARECOMP_UI_PREVIEW_SCALE=str(scale), LARECOMP_SHOT_PATH=str(output),
                   LARECOMP_REDUCE_MOTION=str(int(reduced)))
        result = subprocess.run([str(exe)], env=env, capture_output=True, timeout=90)
        if result.returncode or not output.exists():
            raise RuntimeError(f"{state} {width}x{height} failed\n{result.stderr.decode(errors='replace')}")
    data = output.read_bytes()
    if not data.startswith(b"\x89PNG\r\n\x1a\n") or data[-8:-4] != b"IEND":
        raise ValueError(f"Incomplete native capture: {output}")
    actual = struct.unpack_from(">II", data, 16)
    if actual != (width, height):
        raise AssertionError(f"{state}: requested {(width, height)}, got {actual}")
    print(f"{state:16} {width:4} × {height:<4} {scale:g}×  {output.name}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("exe", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--matrix", action="store_true", help="also capture the complete resolution and scale matrix")
    args = parser.parse_args()
    output = args.output.resolve()
    exe = args.exe.resolve()
    output.mkdir(parents=True, exist_ok=True)
    states = (
        ("setup", 1280, 800, 1), ("ready", 1280, 800, 1), ("extracting", 800, 480, 1),
        ("mods:pt", 923, 637, 1), ("saves", 480, 960, 1), ("about", 1280, 720, 1),
        ("fail7:pt", 800, 480, 1), ("askdelete", 800, 480, 1),
        ("settings:8", 1280, 800, 1), ("overlay:0", 1366, 768, 1),
        ("overlay:8:pt", 800, 480, 1),
    )
    for state, w, h, scale in states:
        capture(exe, output / (state.replace(":", "-") + ".png"), w, h, state, scale)
    if args.matrix:
        for w, h in DISPLAYS:
            capture(exe, output / f"overlay-{w}x{h}.png", w, h, "overlay:0")
        for scale in (1.25, 1.5, 1.75, 2, 2.5, 3):
            capture(exe, output / f"settings-{scale:g}x.png", 1280, 800, "settings:0:pt", scale, True)


if __name__ == "__main__":
    main()
