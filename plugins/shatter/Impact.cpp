#include "Impact.hpp"
#include "globals.hpp"

#include <hyprland/src/desktop/view/window/Window.hpp>
#include <hyprland/src/desktop/state/WindowState.hpp>
#include <hyprland/src/workspace/HLWorkspace.hpp>

#include <algorithm>
#include <chrono>
#include <cmath>

using Clock = std::chrono::steady_clock;

struct STrack {
    PHLWINDOWREF      window;
    Vector2D          last;
    Vector2D          peak;
    bool              moving = false;
    Clock::time_point kickedAt;
    bool              seen = false;
};

static std::vector<STrack>  g_tracks;
static Clock::time_point    g_lastTick;
static constexpr double     MOVING_SPEED  = 700.0;
static constexpr double     SETTLED_SPEED = 80.0;
static constexpr auto       COOLDOWN      = std::chrono::milliseconds(380);

void resetImpacts() {
    g_tracks.clear();
}

static double len(const Vector2D& v) {
    return std::hypot(v.x, v.y);
}

static STrack& trackFor(const PHLWINDOW& w) {
    for (auto& t : g_tracks)
        if (t.window.lock() == w)
            return t;
    g_tracks.push_back({.window = w, .last = w->position(Desktop::View::IGeometric::GEOMETRIC_CURRENT)});
    return g_tracks.back();
}

static void kick(const PHLWINDOW& w, const Vector2D& offset, STrack& track, Clock::time_point now) {
    if (now - track.kickedAt < COOLDOWN)
        return;
    auto&      anim = w->positionAnimation();
    const auto goal = anim->goal();
    anim->setValueAndWarp(anim->value() + offset);
    *anim          = goal;
    track.kickedAt = now;
}

static bool eligible(const PHLWINDOW& w) {
    return w && w->mapped() && !w->isHidden() && w->m_workspace && w->m_workspace->visible();
}

void tickImpacts() {
    const auto now = Clock::now();
    const double dt  = std::chrono::duration<double>(now - g_lastTick).count();
    g_lastTick       = now;
    if (!g_vars.impact->value())
        return;

    std::erase_if(g_tracks, [](const STrack& t) { return !t.window.lock(); });
    if (dt <= 0.0 || dt > 0.1) {
        for (auto& t : g_tracks)
            if (auto w = t.window.lock())
                t.last = w->position(Desktop::View::IGeometric::GEOMETRIC_CURRENT);
        return;
    }

    const auto& windows  = Desktop::windowState()->windows();
    const double maxKick = g_vars.impactStrength->value();

    for (const auto& w : windows) {
        if (!eligible(w))
            continue;
        auto&      t   = trackFor(w);
        const auto pos = w->position(Desktop::View::IGeometric::GEOMETRIC_CURRENT);
        const auto vel = (pos - t.last) / dt;
        t.last         = pos;
        const double speed = len(vel);

        if (speed > MOVING_SPEED) {
            if (!t.moving || speed > len(t.peak))
                t.peak = vel;
            t.moving = true;

            const CBox mover = w->geometricBox(Desktop::View::IGeometric::GEOMETRIC_CURRENT);
            const auto dir   = vel / speed;
            for (const auto& o : windows) {
                if (o == w || !eligible(o) || o->m_workspace != w->m_workspace)
                    continue;
                auto& ot = trackFor(o);
                if (ot.moving)
                    continue;
                CBox other = o->geometricBox(Desktop::View::IGeometric::GEOMETRIC_CURRENT);
                if (!mover.copy().intersection(other.copy().expand(-3)).empty()) {
                    const double s = std::clamp(speed / 70.0, 8.0, maxKick);
                    kick(o, dir * s, ot, now);
                }
            }
            continue;
        }

        if (t.moving && speed < SETTLED_SPEED) {
            t.moving          = false;
            const double peak = len(t.peak);
            if (peak < 900.0)
                continue;
            const auto   dir = t.peak / peak;
            const double s   = std::clamp(peak / 60.0, 8.0, maxKick);
            const CBox   me  = w->geometricBox(Desktop::View::IGeometric::GEOMETRIC_GOAL);

            for (const auto& o : windows) {
                if (o == w || !eligible(o) || o->m_workspace != w->m_workspace)
                    continue;
                CBox other = o->geometricBox(Desktop::View::IGeometric::GEOMETRIC_GOAL);
                if (me.copy().expand(40).intersection(other).empty())
                    continue;
                const auto toOther = other.middle() - me.middle();
                if (toOther.x * dir.x + toOther.y * dir.y <= 0)
                    continue;
                kick(o, dir * s, trackFor(o), now);
            }
            kick(w, dir * (s * 0.5), t, now);
        }
    }
}
