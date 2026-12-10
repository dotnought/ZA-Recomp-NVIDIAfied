# Windows distribution

The portable archive combines the rebuilt NVIDIAfied runtime and visual resources with the matching ZA Recomp v0.1.31 Windows distribution’s game-preparation tools and dependency binaries. The rebuild uses the same Windows game-library identifier, `cdf15ceeeb81fa2d`.

- The base distribution and its release notes are available upstream. [ZA Recomp v0.1.31](https://github.com/Hexveil404/PokeZ-ARecomp/releases/tag/v0.1.31)
- The inherited LGPL FFmpeg 9.0.2 DLLs remain separate and replaceable. Their corresponding release source and build configuration are available. [FFmpeg 9.0.2 source](https://ffmpeg.org/releases/ffmpeg-9.0.2.tar.xz) · [ZA Recomp’s build script](https://github.com/Hexveil404/PokeZ-ARecomp/blob/v0.1.31/tools/build_deps_windows.sh)
- The inherited GPL oodec executable includes its license and source reference in `zaprompts/`. [Corresponding decoder source](https://github.com/Hexveil404/PokeZ-ARecomp/tree/v0.1.31/third_party/ooz)
- The inherited DX12 compatibility components and AMD FidelityFX DLLs retain their distributed notices.
- Where included, the LLVM MinGW C++ and unwind libraries are licensed under the Apache 2.0 license with the LLVM exception. [LLVM MinGW release and sources](https://github.com/mstorsjo/llvm-mingw/releases/tag/20261202)

To upgrade, close the original app, back it up, and extract the contents of this archive’s `ZA Recomp` folder over the existing program folder. Keep your data files, profiles and any existing `data_root.txt`. First-time installs can extract to a new writable folder.
