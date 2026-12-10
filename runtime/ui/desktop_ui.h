#pragma once
#include "imgui.h"

struct SDL_Window;

namespace desktop {
inline constexpr char product[] = "ZA Recomp: NVIDIAfied";
inline constexpr ImU32 canvas = IM_COL32(18, 21, 20, 255);
inline constexpr ImU32 panel = IM_COL32(25, 29, 27, 255);
inline constexpr ImU32 surface = IM_COL32(35, 41, 38, 255);
inline constexpr ImU32 border = IM_COL32(55, 65, 59, 255);
inline constexpr ImU32 text = IM_COL32(234, 239, 235, 255);
inline constexpr ImU32 muted = IM_COL32(169, 182, 173, 255);
inline constexpr ImU32 accent = IM_COL32(173, 218, 143, 255);
inline constexpr ImU32 positive = IM_COL32(155, 217, 155, 255);
inline constexpr ImU32 warning = IM_COL32(236, 195, 129, 255);
inline constexpr ImU32 error = IM_COL32(247, 158, 148, 255);
inline constexpr float feedback = 0.10f;
inline constexpr float page_time = 0.17f;
inline constexpr float overlay_time = 0.21f;
inline constexpr float font_raster = 2.0f;

enum class Icon { Play, Mods, Save, Settings, Info, Folder, Close, Up, Down, Trash, Upload, Download, Check };
struct Fonts { ImFont *body, *medium, *title; };

float display_scale(SDL_Window *window, bool pixels);
bool reduced_motion();
float advance(float current, float target, float elapsed, float duration);
float ease(float progress);
float animate(ImGuiID id, bool active, float duration = feedback, float initial = 0);
float page_entry(int page);
bool transitioning();
void style(float scale);
Fonts fonts(ImFontAtlas *atlas, const char *override_path = nullptr);
void mark(ImDrawList *draw, ImVec2 p, float size, ImU32 color = accent);
void icon(ImDrawList *draw, Icon shape, ImVec2 p, float size, ImU32 color);
void brand(float size, ImFont *font);
void heading(const char *title, ImFont *font);
void paragraph(const char *message, ImU32 color = muted);
void status(const char *message, ImU32 color);
void tooltip(const char *message);
void flow(float next_width);
bool action(const char *label, bool enabled = true, bool primary = false, float width = 0);
bool icon_button(const char *id, Icon shape, const char *label, bool enabled = true);
bool navigation(const char *label, bool selected, bool enabled, float width, const Icon *shape = nullptr);
bool switch_button(const char *label, bool *value);
void switch_graphic(ImDrawList *draw, ImVec2 p, float size, float progress);
void progress(float fraction, float scale);
bool dialog(const char *id, float scale, ImGuiWindowFlags flags = ImGuiWindowFlags_NoTitleBar);
void end_dialog();
}
