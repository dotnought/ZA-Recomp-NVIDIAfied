# Interface implementation and verification

The launcher and the in-game settings use SDL3 and Dear ImGui on the existing Vulkan and Metal backends. SDL3 supplies platform windows, DPI, controllers and native file dialogs. The new C++ presentation components own layout, typography, focus feedback, switches, steppers, progress indicators, and confirmation dialogs. Launcher views call the existing import, compile, mod, save and updater operations.

A separate native widget toolkit would have required another window and input integration for the launcher, and an embedded renderer for the in-game overlay. Keeping the existing renderer integration also preserves its texture and frame lifecycle. The interface borrows the bounded reading widths and restrained surface hierarchy of desktop settings utilities. It uses the independently drawn NVIDIAfied mark and the SIL OFL Inter typeface.

The main navigation moves from a sidebar to a measured row or a compact selector. Settings categories wrap from their measured label widths and use a selector when vertical space is limited. Settings rows measure both columns, scroll in bounded panes and move context below the list when needed. The in-game panel reads the SDL display scale in rendered pixels and increases its reading size when both dimensions can accommodate a larger panel. The launcher uses SDL’s logical window dimensions and framebuffer ratio. Windows declares per-monitor DPI awareness.

Motion advances with elapsed time. Page switches replace the outgoing view immediately, individual controls reverse their feedback toward the latest state, and the overlay can reverse its opening or closing motion. The launcher waits for SDL events between background polls when idle. Windows and macOS system reduced-motion settings, the in-app **Settings → Video → Interface → Reduce motion** setting, and the preview’s `LARECOMP_REDUCE_MOTION` switch skip transitions.

## Native captures

Build the runtime and run the capture script on a graphical system with working Vulkan or Metal. The test uses a temporary data directory and creates synthetic mod and save entries. The renderer and settings components are the same ones used by the application.

```sh
python3 tools/test_ui_preview.py build/lasrecomp build/ui-preview
python3 tools/test_ui_preview.py build/lasrecomp build/ui-matrix --matrix
```

The matrix checks every requested physical resolution, a portrait window, a nonstandard intermediate size, and the 125%, 150%, 175%, 200%, 250% and 300% interface scale branches. Run the full matrix on a display or virtual display at least 7680×4320. The capture script verifies PNG dimensions and frame completion. The scale override exercises layout from a single display. Moving a window between differently scaled Windows monitors still needs a native system.

The repository screenshots show the native Linux launcher, the production in-game settings surface run without game files, and a confirmation in an 800×480 window. The walkthrough records native pointer and keyboard interaction on Linux. Keyboard and an SDL virtual controller both moved through Video settings, toggled Show FPS and persisted the value on exit. A complete game session, hardware controller capture, native Windows DPI switching, and overlay cost during gameplay require separate verification.
