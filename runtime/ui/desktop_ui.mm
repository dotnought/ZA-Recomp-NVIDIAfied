#include "desktop_ui.h"

#include <SDL3/SDL.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include "imgui_internal.h"
extern "C" {
#include "paths.h"
#include "settings.h"
}
#ifdef _WIN32
#include <windows.h>
#elif defined(__APPLE__)
#import <AppKit/AppKit.h>
#endif

namespace desktop {
namespace {
ImVec4 rgba(ImU32 c) { return ImGui::ColorConvertU32ToFloat4(c); }
ImU32 tint(ImU32 c) { return ImGui::GetColorU32(c); }
bool moving;
ImVec2 point(ImVec2 p, float x, float y, float size) {
    return {p.x + x * size, p.y + y * size};
}
bool exists(const char *path) {
    if (!path || !*path) return false;
    FILE *file = fopen(path, "rb");
    if (!file) return false;
    fclose(file);
    return true;
}

bool hit(const char *label, ImVec2 size) {
    ImGui::PushStyleColor(ImGuiCol_NavCursor, ImVec4(0, 0, 0, 0));
    const bool pressed = ImGui::InvisibleButton(label, size, ImGuiButtonFlags_EnableNav);
    ImGui::PopStyleColor();
    return pressed;
}

void button_surface(ImVec2 a, ImVec2 b, float strength, bool selected) {
    auto *draw = ImGui::GetWindowDrawList();
    const float r = ImGui::GetStyle().FrameRounding;
    if (selected) draw->AddRectFilled(a, b, tint(IM_COL32(40, 56, 43, 255)), r);
    if (strength > 0)
        draw->AddRectFilled(a, b, tint(IM_COL32(194, 225, 201, (int)(strength * 34))), r);
    if (ImGui::IsItemFocused() && ImGui::GetCurrentContext()->NavCursorVisible)
        draw->AddRect(a, b, tint(accent), r, 0, 1.5f);
}
}

float display_scale(SDL_Window *window, bool pixels) {
    if (!window) return 1;
    const float density = SDL_GetWindowPixelDensity(window);
    const float display = SDL_GetWindowDisplayScale(window);
    return std::clamp(display / (!pixels && density > 0 ? density : 1), 0.75f, 4.0f);
}

bool reduced_motion() {
    if (g_settings.ui_reduce_motion) return true;
    static const char *env = getenv("LARECOMP_REDUCE_MOTION");
    if (env && *env) return atoi(env) != 0;
#ifdef _WIN32
    static uint64_t sample_at;
    static bool reduced;
    const uint64_t now = SDL_GetTicks();
    if (!sample_at || now >= sample_at) {
        BOOL enabled = TRUE;
        if (SystemParametersInfoW(SPI_GETCLIENTAREAANIMATION, 0, &enabled, 0)) reduced = !enabled;
        sample_at = now + 1000;
    }
    return reduced;
#elif defined(__APPLE__)
    return [[NSWorkspace sharedWorkspace] accessibilityDisplayShouldReduceMotion];
#else
    return false;
#endif
}

float advance(float current, float target, float elapsed, float duration) {
    const float step = duration > 0 ? std::max(0.0f, elapsed) / duration : 1.0f;
    return current < target ? std::min(target, current + step) : std::max(target, current - step);
}

float ease(float t) {
    t = std::clamp(t, 0.0f, 1.0f);
    return t * t * (3 - 2 * t);
}

float animate(ImGuiID id, bool active, float duration, float initial) {
    auto *state = ImGui::GetStateStorage();
    const float target = active ? 1.0f : 0.0f;
    const ImGuiID target_id = id ^ 0x58b23eafU;
    const bool changed = state->GetBool(target_id, initial > .5f) != active;
    state->SetBool(target_id, active);
    float elapsed = ImGui::GetIO().DeltaTime;
    // The input may have just woken an idle window. Its transition starts with this frame, rather than spending
    // the entire idle interval on motion that did not exist yet.
    if (changed) elapsed = std::min(elapsed, 1.0f / 60);
    const float value = advance(state->GetFloat(id, initial), target, elapsed, reduced_motion() ? 0.0f : duration);
    state->SetFloat(id, value);
    moving |= value != target;
    return ease(value);
}

float page_entry(int page) {
    ImGuiStorage *state = ImGui::GetStateStorage();
    auto key = ImGui::GetID("##transition-page"), time = ImGui::GetID("##transition-time");
    if (state->GetInt(key, -999) != page) {
        state->SetInt(key, page);
        state->SetFloat(time, (float)ImGui::GetTime());
    }
    float t = reduced_motion() ? 1 : ((float)ImGui::GetTime() - state->GetFloat(time)) / page_time;
    moving |= t < 1;
    return ease(t);
}

bool transitioning() { return moving; }

void style(float scale) {
    moving = false;
    ImGuiStyle s;
    ImGui::StyleColorsDark(&s);
    s.WindowPadding = {16, 14};
    s.FramePadding = {12, 7};
    s.ItemSpacing = {9, 8};
    s.ItemInnerSpacing = {7, 6};
    s.CellPadding = {8, 6};
    s.WindowRounding = 8;
    s.ChildRounding = 6;
    s.FrameRounding = 5;
    s.PopupRounding = 7;
    s.GrabRounding = 5;
    s.ScrollbarRounding = 5;
    s.ScrollbarSize = 12;
    s.WindowBorderSize = 1;
    s.ChildBorderSize = 1;
    s.PopupBorderSize = 1;
    s.TabBorderSize = 0;
    s.Colors[ImGuiCol_Text] = rgba(text);
    s.Colors[ImGuiCol_TextDisabled] = rgba(muted);
    s.Colors[ImGuiCol_WindowBg] = rgba(canvas);
    s.Colors[ImGuiCol_ChildBg] = rgba(panel);
    s.Colors[ImGuiCol_PopupBg] = rgba(panel);
    s.Colors[ImGuiCol_Border] = rgba(border);
    s.Colors[ImGuiCol_Separator] = rgba(border);
    s.Colors[ImGuiCol_FrameBg] = rgba(surface);
    s.Colors[ImGuiCol_FrameBgHovered] = rgba(IM_COL32(50, 60, 54, 255));
    s.Colors[ImGuiCol_FrameBgActive] = rgba(IM_COL32(57, 73, 60, 255));
    s.Colors[ImGuiCol_Button] = s.Colors[ImGuiCol_FrameBg];
    s.Colors[ImGuiCol_ButtonHovered] = s.Colors[ImGuiCol_FrameBgHovered];
    s.Colors[ImGuiCol_ButtonActive] = s.Colors[ImGuiCol_FrameBgActive];
    s.Colors[ImGuiCol_Header] = s.Colors[ImGuiCol_FrameBg];
    s.Colors[ImGuiCol_HeaderHovered] = s.Colors[ImGuiCol_FrameBgHovered];
    s.Colors[ImGuiCol_HeaderActive] = s.Colors[ImGuiCol_FrameBgActive];
    s.Colors[ImGuiCol_Tab] = rgba(panel);
    s.Colors[ImGuiCol_TabHovered] = s.Colors[ImGuiCol_FrameBgHovered];
    s.Colors[ImGuiCol_TabSelected] = s.Colors[ImGuiCol_FrameBgActive];
    s.Colors[ImGuiCol_TabSelectedOverline] = rgba(accent);
    s.Colors[ImGuiCol_TabDimmed] = s.Colors[ImGuiCol_Tab];
    s.Colors[ImGuiCol_TabDimmedSelected] = s.Colors[ImGuiCol_TabSelected];
    s.Colors[ImGuiCol_CheckMark] = rgba(accent);
    s.Colors[ImGuiCol_SliderGrab] = rgba(accent);
    s.Colors[ImGuiCol_SliderGrabActive] = rgba(text);
    s.Colors[ImGuiCol_NavCursor] = rgba(accent);
    s.Colors[ImGuiCol_ScrollbarBg] = rgba(canvas);
    s.Colors[ImGuiCol_ScrollbarGrab] = rgba(IM_COL32(69, 82, 73, 255));
    s.Colors[ImGuiCol_ScrollbarGrabHovered] = rgba(IM_COL32(93, 109, 98, 255));
    s.Colors[ImGuiCol_TitleBg] = s.Colors[ImGuiCol_TitleBgActive] = rgba(panel);
    s.Colors[ImGuiCol_ModalWindowDimBg] = ImVec4(0.03f, 0.04f, 0.03f, 0.66f);
    s.Colors[ImGuiCol_PlotHistogram] = rgba(accent);
    s.Colors[ImGuiCol_TextSelectedBg] = ImVec4(0.57f, 0.75f, 0.50f, 0.35f);
    s.ScaleAllSizes(scale);
    ImGui::GetStyle() = s;
}

Fonts fonts(ImFontAtlas *atlas, const char *override_path) {
    char regular[1024]{}, medium[1024]{}, fallback[1024]{}, jp[1024]{};
    rt_resource("Inter-Regular.ttf", "third_party/fonts/Inter/Inter-Regular.ttf", regular, sizeof regular);
    rt_resource("Inter-SemiBold.ttf", "third_party/fonts/Inter/Inter-SemiBold.ttf", medium, sizeof medium);
    rt_resource("DejaVuSans.ttf", "third_party/fonts/DejaVu/DejaVuSans.ttf", fallback, sizeof fallback);
    rt_resource("BIZUDPGothic-Regular.ttf", "third_party/fonts/BIZUDPGothic/BIZUDPGothic-Regular.ttf", jp, sizeof jp);
    if (!exists(jp) && exists("C:/Windows/Fonts/meiryo.ttc")) snprintf(jp, sizeof jp, "C:/Windows/Fonts/meiryo.ttc");
    const char *body = exists(override_path) ? override_path : exists(regular) ? regular : fallback;
    const char *bold = exists(override_path) ? override_path : exists(medium) ? medium : body;
    static const ImWchar latin[] = {0x20, 0x24F, 0x2000, 0x206F, 0x2190, 0x21FF, 0x25A0, 0x25FF, 0};
    auto add = [&](const char *path, float size, bool japanese) {
        ImFontConfig cfg;
        cfg.SizePixels = size * font_raster;
        cfg.OversampleH = cfg.OversampleV = 1;
        ImFont *font = exists(path) ? atlas->AddFontFromFileTTF(path, cfg.SizePixels, &cfg, latin) : nullptr;
        if (!font) font = atlas->AddFontDefault(&cfg);
        if (font && japanese && exists(jp)) {
            cfg.MergeMode = true;
            // The standard Japanese subset fits on devices with a small maximum atlas texture.
            atlas->AddFontFromFileTTF(jp, cfg.SizePixels, &cfg, atlas->GetGlyphRangesJapanese());
        }
        return font;
    };
    return {add(body, 16, true), add(bold, 16, false), add(bold, 30, false)};
}

void mark(ImDrawList *draw, ImVec2 p, float size, ImU32 col) {
    const ImVec2 upper[] = {point(p, .08f, .16f, size), point(p, .94f, .16f, size),
        point(p, .61f, .48f, size), point(p, .36f, .48f, size), point(p, .51f, .33f, size), point(p, .08f, .33f, size)};
    const ImVec2 lower[] = {point(p, .66f, .43f, size), point(p, .96f, .84f, size),
        point(p, .07f, .84f, size), point(p, .39f, .53f, size), point(p, .64f, .53f, size),
        point(p, .50f, .67f, size), point(p, .69f, .67f, size), point(p, .54f, .48f, size)};
    draw->AddConcavePolyFilled(upper, IM_ARRAYSIZE(upper), tint(col));
    draw->AddConcavePolyFilled(lower, IM_ARRAYSIZE(lower), tint(col));
}

void icon(ImDrawList *draw, Icon shape, ImVec2 p, float size, ImU32 col) {
    const auto q = [&](float x, float y) { return point(p, x, y, size); };
    col = tint(col);
    const float weight = std::max(1.2f, size * 0.085f);
    const auto line = [&](float x, float y, float u, float v) { draw->AddLine(q(x, y), q(u, v), col, weight); };
    const auto box = [&](float x, float y, float u, float v) { draw->AddRect(q(x, y), q(u, v), col, size * .1f, 0, weight); };
    switch (shape) {
    case Icon::Play: draw->AddTriangleFilled(q(.30f,.16f), q(.87f,.50f), q(.30f,.84f), col); break;
    case Icon::Mods: box(.14f,.16f,.73f,.73f); line(.82f,.32f,.82f,.83f); line(.82f,.83f,.30f,.83f); break;
    case Icon::Save: box(.18f,.14f,.82f,.86f); box(.34f,.56f,.66f,.83f); line(.34f,.30f,.64f,.30f); break;
    case Icon::Settings:
        for (int i = 0; i < 3; ++i) {
            const float y = .24f + i * .26f, x = i == 1 ? .65f : .35f;
            line(.14f,y,.86f,y);
            draw->AddCircleFilled(q(x,y), size * .10f, col);
        }
        break;
    case Icon::Info:
        draw->AddCircle(q(.5f,.5f), size * .39f, col, 0, weight);
        draw->AddCircleFilled(q(.5f,.34f), weight * .57f, col);
        line(.5f,.46f,.5f,.70f);
        break;
    case Icon::Folder: box(.12f,.36f,.88f,.82f); line(.12f,.36f,.12f,.21f); line(.12f,.21f,.42f,.21f); line(.42f,.21f,.56f,.36f); break;
    case Icon::Close: line(.26f,.26f,.74f,.74f); line(.74f,.26f,.26f,.74f); break;
    case Icon::Up: line(.25f,.62f,.50f,.37f); line(.50f,.37f,.75f,.62f); break;
    case Icon::Down: line(.25f,.38f,.50f,.63f); line(.50f,.63f,.75f,.38f); break;
    case Icon::Trash: box(.28f,.34f,.72f,.86f); line(.18f,.29f,.82f,.29f); line(.39f,.17f,.61f,.17f); break;
    case Icon::Upload: line(.5f,.2f,.5f,.68f); line(.5f,.2f,.28f,.42f); line(.5f,.2f,.72f,.42f); line(.17f,.81f,.83f,.81f); break;
    case Icon::Download: line(.5f,.16f,.5f,.66f); line(.5f,.66f,.28f,.44f); line(.5f,.66f,.72f,.44f); line(.17f,.81f,.83f,.81f); break;
    case Icon::Check: line(.18f,.52f,.41f,.74f); line(.41f,.74f,.83f,.26f); break;
    }
}

void brand(float size, ImFont *font) {
    mark(ImGui::GetWindowDrawList(), ImGui::GetCursorScreenPos(), size);
    ImGui::Dummy({size, size});
    ImGui::SameLine();
    ImGui::PushFont(font);
    ImGui::AlignTextToFramePadding();
    ImGui::TextUnformatted(product);
    ImGui::PopFont();
}

void heading(const char *title, ImFont *font) {
    ImGui::PushFont(font);
    paragraph(title, text);
    ImGui::PopFont();
}

void paragraph(const char *message, ImU32 col) {
    ImGui::PushStyleColor(ImGuiCol_Text, col);
    ImGui::PushTextWrapPos(0);
    ImGui::TextUnformatted(message);
    ImGui::PopTextWrapPos();
    ImGui::PopStyleColor();
}

void status(const char *message, ImU32 col) {
    const float unit = ImGui::GetFontSize();
    ImVec2 p = ImGui::GetCursorScreenPos();
    ImGui::GetWindowDrawList()->AddCircleFilled(point(p, .29f, .54f, unit), unit * .17f, tint(col));
    ImGui::Dummy({unit * .72f, unit});
    ImGui::SameLine(0, unit * .15f);
    paragraph(message, col);
}

void tooltip(const char *message) {
    if (!ImGui::IsItemHovered(ImGuiHoveredFlags_DelayNormal)) return;
    if (ImGui::BeginTooltip()) {
        float t = reduced_motion() ? 1.0f : ease((GImGui->HoveredIdTimer - .30f) / feedback);
        moving |= t < 1;
        ImGui::PushStyleVar(ImGuiStyleVar_Alpha, .65f + .35f * t);
        ImGui::PushTextWrapPos(std::min(ImGui::GetFontSize() * 26, ImGui::GetIO().DisplaySize.x * .75f));
        ImGui::TextUnformatted(message);
        ImGui::PopTextWrapPos();
        ImGui::PopStyleVar();
        ImGui::EndTooltip();
    }
}

void flow(float next_width) {
    const float end = ImGui::GetWindowPos().x + ImGui::GetWindowContentRegionMax().x;
    if (ImGui::GetItemRectMax().x + ImGui::GetStyle().ItemSpacing.x + next_width <= end) ImGui::SameLine();
}

bool action(const char *label, bool enabled, bool primary, float width) {
    ImGui::BeginDisabled(!enabled);
    const ImVec2 pad = ImGui::GetStyle().FramePadding;
    const float avail = std::max(1.0f, ImGui::GetContentRegionAvail().x);
    const float raw_width = ImGui::CalcTextSize(label, nullptr, true).x + 2 * pad.x;
    const float actual = std::min(avail, std::max(width, raw_width));
    const float wrap = std::max(1.0f, actual - 2 * pad.x + .5f);
    const ImVec2 measured = ImGui::CalcTextSize(label, nullptr, true, wrap);
    const float height = measured.y + 2 * pad.y;
    const ImVec2 a = ImGui::GetCursorScreenPos(), b = {a.x + actual, a.y + height};
    const bool pressed = hit(label, {actual, height});
    const float strength = animate(ImGui::GetItemID() ^ 0x5155d5aeU, ImGui::IsItemHovered() || ImGui::IsItemActive());
    const ImU32 normal = primary ? accent : surface;
    const ImU32 hover = primary ? IM_COL32(194, 234, 168, 255) : IM_COL32(56, 70, 61, 255);
    const ImU32 active = primary ? IM_COL32(151, 196, 123, 255) : IM_COL32(63, 83, 67, 255);
    const auto color = ImGui::IsItemActive() ? tint(active) :
        ImGui::GetColorU32(ImLerp(rgba(normal), rgba(hover), strength));
    auto *draw = ImGui::GetWindowDrawList();
    const float rounding = ImGui::GetStyle().FrameRounding;
    draw->AddRectFilled(a, b, color, rounding);
    if (ImGui::IsItemFocused() && GImGui->NavCursorVisible)
        draw->AddRect(a, b, tint(primary ? text : accent), rounding, 0, 1.5f);
    const ImVec4 clip(a.x, a.y, b.x, b.y);
    draw->AddText(ImGui::GetFont(), ImGui::GetFontSize(),
        {a.x + std::max(pad.x, (actual - measured.x) * .5f), a.y + pad.y}, tint(primary ? canvas : text),
        label, ImGui::FindRenderedTextEnd(label), wrap, &clip);
    ImGui::EndDisabled();
    return pressed;
}

bool icon_button(const char *id, Icon shape, const char *label, bool enabled) {
    ImGui::BeginDisabled(!enabled);
    const float size = ImGui::GetFrameHeight();
    bool pressed = hit(id, {size, size});
    const ImVec2 a = ImGui::GetItemRectMin(), b = ImGui::GetItemRectMax();
    const float hot = animate(ImGui::GetID("##icon-hover") ^ ImGui::GetItemID(), ImGui::IsItemHovered() || ImGui::IsItemActive());
    button_surface(a, b, hot, false);
    icon(ImGui::GetWindowDrawList(), shape, point(a, .24f, .24f, size), size * .52f,
         enabled ? text : muted);
    ImGui::EndDisabled();
    tooltip(label);
    return pressed;
}

bool navigation(const char *label, bool selected, bool enabled, float width, const Icon *shape) {
    ImGui::BeginDisabled(!enabled);
    const float fs = ImGui::GetFontSize(), height = ImGui::GetFrameHeight() + fs * .25f;
    bool pressed = hit(label, {std::max(1.0f, width), height});
    const auto id = ImGui::GetItemID();
    float hot = animate(id ^ 0x3fe0b71dU, ImGui::IsItemHovered() || ImGui::IsItemActive());
    float current = animate(id ^ 0x72a3ebadU, selected);
    const ImVec2 a = ImGui::GetItemRectMin(), b = ImGui::GetItemRectMax();
    auto *draw = ImGui::GetWindowDrawList();
    button_surface(a, b, hot, selected);
    if (current > 0) {
        const float mid = (a.y + b.y) * .5f, half = height * .25f * current;
        draw->AddRectFilled({a.x, mid - half}, {a.x + fs * .16f, mid + half}, tint(accent), 2);
    }
    const ImU32 col = selected ? accent : enabled ? text : muted;
    if (shape) icon(draw, *shape, {a.x + fs * .61f, a.y + (height - fs) * .5f}, fs, col);
    const ImVec2 pos(a.x + fs * (shape ? 2.05f : .72f), a.y + (height - fs) * .5f);
    ImGui::PushStyleColor(ImGuiCol_Text, col);
    ImGui::RenderTextEllipsis(draw, pos, {b.x - fs * .38f, b.y}, b.x - fs * .38f, b.x - fs * .38f,
                             label, ImGui::FindRenderedTextEnd(label), nullptr);
    ImGui::PopStyleColor();
    ImGui::EndDisabled();
    return pressed;
}

void switch_graphic(ImDrawList *draw, ImVec2 p, float size, float value) {
    const float r = size * .5f;
    ImVec4 a = rgba(border), b = rgba(accent);
    ImU32 col = ImGui::GetColorU32(ImLerp(a, b, value));
    draw->AddRectFilled(p, point(p, 1.8f, 1, size), col, r);
    const float x = r + value * size * .8f;
    draw->AddCircleFilled({p.x + x, p.y + r}, r * .72f, tint(value > .52f ? canvas : text));
}

bool switch_button(const char *label, bool *value) {
    const float fs = ImGui::GetFontSize(), width = ImGui::CalcTextSize(label, nullptr, true).x + fs * 3.1f;
    const ImVec2 a = ImGui::GetCursorScreenPos();
    const float height = ImGui::GetFrameHeight();
    bool pressed = hit(label, {std::min(width, std::max(1.0f, ImGui::GetContentRegionAvail().x)), height});
    const float initial = *value ? 1.0f : 0.0f;
    if (pressed) *value = !*value;
    const float v = animate(ImGui::GetItemID() ^ 0x8316f770U, *value, page_time, initial);
    const float hot = animate(ImGui::GetItemID() ^ 0x2bc379ddU, ImGui::IsItemHovered() || ImGui::IsItemActive());
    const auto b = ImGui::GetItemRectMax();
    button_surface(a, b, hot, false);
    switch_graphic(ImGui::GetWindowDrawList(), {a.x + fs * .5f, a.y + (height-fs) * .5f}, fs, v);
    ImGui::RenderTextEllipsis(ImGui::GetWindowDrawList(), {a.x + fs * 2.65f, a.y + (height-fs)*.5f},
                             {b.x - fs * .35f, b.y}, b.x - fs * .35f, b.x - fs * .35f, label, ImGui::FindRenderedTextEnd(label), nullptr);
    return pressed;
}

void progress(float fraction, float scale) {
    const ImVec2 p = ImGui::GetCursorScreenPos();
    const float width = std::max(1.0f, ImGui::GetContentRegionAvail().x), h = 6 * scale;
    ImGui::Dummy({width, h});
    auto *draw = ImGui::GetWindowDrawList();
    draw->AddRectFilled(p, {p.x + width, p.y + h}, tint(surface), h / 2);
    float from = 0, to = width * std::clamp(fraction, 0.0f, 1.0f);
    if (fraction < 0) {
        float t = reduced_motion() ? .5f : (float)fmod(ImGui::GetTime(), 1.4) / 1.4f;
        const float x = width * 1.25f * t - width * .25f;
        from = std::max(0.0f, x);
        to = std::min(width, x + width * .25f);
    }
    if (to > from) draw->AddRectFilled({p.x + from, p.y}, {p.x + to, p.y + h}, tint(accent), h / 2);
}

bool dialog(const char *id, float scale, ImGuiWindowFlags flags) {
    const ImVec2 ds = ImGui::GetIO().DisplaySize;
    const float margin = 12 * scale, width = std::max(1.0f, std::min(620 * scale, ds.x - 2 * margin));
    ImGui::SetNextWindowPos({ds.x * .5f, ds.y * .5f}, ImGuiCond_Always, {.5f, .5f});
    ImGui::SetNextWindowSizeConstraints({width, 1}, {width, std::max(1.0f, ds.y - 2 * margin)});
    if (!ImGui::BeginPopupModal(id, nullptr, flags | ImGuiWindowFlags_AlwaysAutoResize |
        ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoSavedSettings)) return false;
    const auto entry_id = ImGui::GetID("##dialog-entry");
    if (ImGui::IsWindowAppearing()) ImGui::GetStateStorage()->SetFloat(entry_id, 0);
    const float entry = animate(entry_id, true, page_time);
    ImGui::PushStyleVar(ImGuiStyleVar_Alpha, ImGui::GetStyle().Alpha * (.78f + .22f * entry));
    ImGui::PushTextWrapPos(0);
    return true;
}

void end_dialog() {
    ImGui::PopTextWrapPos();
    ImGui::PopStyleVar();
    ImGui::EndPopup();
}
}
