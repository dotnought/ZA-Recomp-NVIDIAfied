#!/usr/bin/env python3
"""Package a runtime build with the pinned, compatible ZA Recomp Windows tools."""

import argparse
import hashlib
from pathlib import Path
import shutil
import tempfile
import zipfile


ROOT = Path(__file__).resolve().parents[2]
BASE_SHA256 = "42b64c21108b13d9371eb83832481403451c6f20485281f4017348e9080b7626"
BASE_VERSION = "v0.1.31"
BASE_GAME_LIBRARY = "cdf15ceeeb81fa2d"
EXTRA_DLLS = {"libc++.dll", "libunwind.dll"}


def digest(file):
    with file.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def package(base, build, output, game_library, extra):
    if digest(base) != BASE_SHA256:
        raise ValueError(f"Expected the official ZA Recomp Windows archive for {BASE_VERSION}")
    if game_library != BASE_GAME_LIBRARY:
        raise ValueError(f"Incompatible game library ID: expected {BASE_GAME_LIBRARY}, got {game_library}")
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="zarecomp-windows-") as temp:
        staging = Path(temp)
        with zipfile.ZipFile(base) as archive:
            archive.extractall(staging)
        app = staging / "ZA Recomp"  # Required by the in-app updater and existing installs.
        for name in ("Baloo2-SemiBold.ttf", "Baloo2-OFL.txt"):
            (app / name).unlink(missing_ok=True)
        files = {
            build / "lasrecomp.exe": "lasrecomp.exe",
            build / "lasrecomp.dll.a": "lasrecomp.dll.a",
            ROOT / "docs/icon/icon_1024.png": "icon.png",
            ROOT / "third_party/fonts/Inter/Inter-Regular.ttf": "Inter-Regular.ttf",
            ROOT / "third_party/fonts/Inter/Inter-SemiBold.ttf": "Inter-SemiBold.ttf",
            ROOT / "third_party/fonts/Inter/LICENSE.txt": "Inter-OFL.txt",
            ROOT / "third_party/imgui/LICENSE.txt": "Dear-ImGui-LICENSE.txt",
            ROOT / "docs/Windows-distribution-notice.md": "Windows-distribution-notice.md",
        }
        for name in ("README.md", "README.pt-BR.md", "LICENSE", "recomplauncher.json"):
            files[ROOT / name] = name
        for dll in extra:
            if dll.name not in EXTRA_DLLS:
                raise ValueError(f"Unexpected extra runtime file: {dll.name}")
            files[dll] = dll.name
        for src, dest in files.items():
            shutil.copyfile(src, app / dest)
        for png in (ROOT / "docs/screenshots").glob("nvidiafied-*.png"):
            folder = app / "docs/screenshots"
            folder.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(png, folder / png.name)
        # The ZIP's README references its banner directly.
        (app / "docs/icon").mkdir(parents=True, exist_ok=True)
        shutil.copyfile(ROOT / "docs/icon/banner.svg", app / "docs/icon/banner.svg")
        entries = sorted((file.relative_to(app).as_posix(), file) for file in app.rglob("*")
                         if file.is_file() and file.suffix.lower() in (".exe", ".dll"))
        (app / "program-files.txt").write_text(
            "".join(f"{digest(file)} {file.stat().st_size} {name}\n" for name, file in entries),
            encoding="utf-8", newline="\n",
        )
        candidates = sorted(file for file in app.rglob("*") if file.is_file())
        with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as archive:
            for file in candidates:
                info = zipfile.ZipInfo(file.relative_to(staging).as_posix(), (2026, 12, 10, 0, 0, 0))
                info.compress_type = zipfile.ZIP_DEFLATED
                with file.open("rb") as source, archive.open(info, "w") as target:
                    shutil.copyfileobj(source, target)
    with zipfile.ZipFile(output) as archive:
        bad = archive.testzip()
        if bad:
            raise ValueError(f"Archive verification failed for {bad}")
    print(f"{digest(output)}  {output.name}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base", type=Path)
    parser.add_argument("build", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--game-library", required=True)
    parser.add_argument("--runtime-dll", type=Path, action="append", default=[])
    args = parser.parse_args()
    package(args.base, args.build, args.output, args.game_library, args.runtime_dll)


if __name__ == "__main__":
    main()
