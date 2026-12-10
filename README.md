![ZA Recomp: NVIDIAfied](docs/icon/banner.svg)

**ZA Recomp: NVIDIAfied** is an independent fork of [ZA Recomp](https://github.com/Hexveil404/PokeZ-ARecomp) for running Pokémon Legends: Z-A on PC through static recompilation. It imports your game files and compiles the game code on your machine.

[Português (Brasil)](README.pt-BR.md) · [Windows builds](https://github.com/dotnought/ZA-Recomp-NVIDIAfied/actions/workflows/windows-distribution.yml) · [Report an issue](https://github.com/dotnought/ZA-Recomp-NVIDIAfied/issues)

## What you can do

- Prepare your own base game, update and Mega Dimension DLC in the launcher.
- Import, export, back up and restore saves. Use separate save and settings profiles with shared game files.
- Install and prioritize file replacements and code mods.
- Configure display, graphics, audio, gameplay and input from the launcher or the in-game settings.
- Open in-game settings with **F1**, **Esc**, your controller’s Home button, or its paired Menu and View buttons. Use shoulder buttons or **Q** and **E** to switch settings categories.
- Find diagnostic recording and game-file tools in **Settings → Files** and logs in **About**.

## Interface

![Launcher setup shown in the native Linux build](docs/screenshots/nvidiafied-launcher.png)

[Graphics settings](docs/screenshots/nvidiafied-settings.png) · [Small-window confirmation](docs/screenshots/nvidiafied-dialog.png) · [8-second walkthrough](docs/screenshots/nvidiafied-walkthrough.mp4) · [UI preview and validation](docs/interface.md)

## Install on Windows

1. Download a Windows portable build from [Releases](https://github.com/dotnought/ZA-Recomp-NVIDIAfied/releases) or the artifact on a successful [Windows distribution run](https://github.com/dotnought/ZA-Recomp-NVIDIAfied/actions/workflows/windows-distribution.yml). GitHub wraps the artifact in an outer ZIP.
2. Extract the portable ZIP to a writable location and run `lasrecomp.exe`.
3. In **Play**, choose or drop the folder containing your own **exefs and romfs**, **XCI/NSP and console keys**, or **NUP**. Place supported update and DLC NSPs beside the base package. Select **Prepare game** and wait for extraction and compilation.
4. Select **Play** when the installation is ready.

### Reuse an existing ZA Recomp installation

Close the application. Back up your install and personal data, then extract the new portable **program files** over the existing program folder. Keep its original location and layout. The app uses the same executable, settings filename, profile paths, and game-library identifiers. Leave your `data_root.txt` in place if you use a separate data drive. This keeps your existing extraction, saves, mods, settings, caches, and compatible compiled libraries. A library built against a different game-code ID can still require a one-time compile.

See the [Windows distribution notice](docs/Windows-distribution-notice.md) for the underlying dependency versions and migration details.

## Requirements

| | |
|---|---|
| Windows | 64-bit Windows 10 (1903+) or Windows 11 |
| CPU | x86-64 with AVX2 recommended. Upstream provides a slower compatibility path for some older CPUs |
| GPU | Vulkan 1.2 driver or newer, with Vulkan 1.3 recommended. The inherited DirectX 12 path requires feature level 11_0 and shader model 6.0 |
| Memory and storage | 8 GB RAM, 16 GB recommended. Allow about 12 GB free, plus room for backups and mods |
| Game | Your own legally obtained Pokémon Legends: Z-A, game version 1.0.0, 2.0.0 or 2.0.2 |

The native Linux build remains experimental. See the [Linux build guide](docs/linux.md) and [upstream Linux instructions](https://github.com/Hexveil404/PokeZ-ARecomp#linux-experimental). Source builds use the existing Makefile and platform toolchains. [Windows build guide](docs/BUILD-windows.md)

## Project direction

This milestone updates the launcher, settings and project identity. It inherits ZA Recomp’s existing renderer and upscalers, including its FSR paths and existing NVIDIA integration.

Planned work includes automatic session diagnostics, improved motion-vector reconstruction and validation, improvements to DLSS and DLAA, NVIDIA Reflex, native DLSS Frame Generation, and NVIDIA-focused renderer optimization.

## Credits and licensing

ZA Recomp is maintained upstream by Hexveil404 and contributors. It builds on Peiikai’s LAS Recomp and uses Ryujinx as a behavioral reference. The upstream credits list covers the port, community and third-party components. [ZA Recomp credits](https://github.com/Hexveil404/PokeZ-ARecomp#credits) · [LAS Recomp credits](docs/LASRecomp-README.md#credits)

The project code is under the [MIT License](LICENSE). Dear ImGui is MIT-licensed and Inter is licensed under the SIL Open Font License. Other dependencies retain their own licenses. [Dear ImGui license](third_party/imgui/LICENSE.txt) · [Inter license](third_party/fonts/Inter/LICENSE.txt)

This independent project has no affiliation with NVIDIA, Nintendo, Game Freak, Creatures or The Pokémon Company. Product names and marks belong to their respective owners. Downloads contain the application and its tools. Supply your own game files and any required keys.
