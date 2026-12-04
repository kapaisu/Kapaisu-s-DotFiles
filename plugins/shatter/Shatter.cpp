#include "Shatter.hpp"

#include <hyprland/src/desktop/view/window/Window.hpp>
#include <hyprland/src/output/Monitor.hpp>
#include <hyprland/src/render/Renderer.hpp>
#include <hyprland/src/render/Context.hpp>
#include <hyprland/src/render/OpenGL.hpp>
#include <hyprland/src/render/Framebuffer.hpp>
#include <hyprland/src/render/Texture.hpp>
#include <hyprland/src/managers/input/InputManager.hpp>

#include <GLES3/gl32.h>
#include <algorithm>
#include <cmath>
#include <numbers>
#include <random>


using Clock = std::chrono::steady_clock;

static std::vector<SShatter> g_shatters;
static std::vector<float>    g_vertexScratch;
static GLuint                g_program = 0, g_vao = 0, g_vbo = 0;
static GLint                 g_locProj = -1, g_locTex = -1;
static std::mt19937          g_rng{std::random_device{}()};

static constexpr const char* VERT = R"(#version 300 es
uniform mat3 proj;
in vec2 pos;
in vec2 texcoord;
in float alpha;
out vec2 v_uv;
out float v_alpha;
void main() {
    v_uv = texcoord;
    v_alpha = alpha;
    gl_Position = vec4((proj * vec3(pos, 1.0)).xy, 0.0, 1.0);
})";

static constexpr const char* FRAG = R"(#version 300 es
precision highp float;
uniform sampler2D tex;
in vec2 v_uv;
in float v_alpha;
out vec4 fragColor;
void main() {
    fragColor = texture(tex, v_uv) * v_alpha;
})";

static GLuint compile(GLenum type, const char* src) {
    GLuint s = glCreateShader(type);
    glShaderSource(s, 1, &src, nullptr);
    glCompileShader(s);
    GLint ok = 0;
    glGetShaderiv(s, GL_COMPILE_STATUS, &ok);
    if (!ok) {
        glDeleteShader(s);
        return 0;
    }
    return s;
}

static bool ensureGL() {
    if (g_program)
        return true;
    GLuint vs = compile(GL_VERTEX_SHADER, VERT), fs = compile(GL_FRAGMENT_SHADER, FRAG);
    if (!vs || !fs)
        return false;
    g_program = glCreateProgram();
    glAttachShader(g_program, vs);
    glAttachShader(g_program, fs);
    glBindAttribLocation(g_program, 0, "pos");
    glBindAttribLocation(g_program, 1, "texcoord");
    glBindAttribLocation(g_program, 2, "alpha");
    glLinkProgram(g_program);
    glDeleteShader(vs);
    glDeleteShader(fs);
    GLint ok = 0;
    glGetProgramiv(g_program, GL_LINK_STATUS, &ok);
    if (!ok) {
        glDeleteProgram(g_program);
        g_program = 0;
        return false;
    }
    g_locProj = glGetUniformLocation(g_program, "proj");
    g_locTex  = glGetUniformLocation(g_program, "tex");

    GLint prevVao = 0, prevBuf = 0;
    glGetIntegerv(GL_VERTEX_ARRAY_BINDING, &prevVao);
    glGetIntegerv(GL_ARRAY_BUFFER_BINDING, &prevBuf);
    glGenVertexArrays(1, &g_vao);
    glGenBuffers(1, &g_vbo);
    glBindVertexArray(g_vao);
    glBindBuffer(GL_ARRAY_BUFFER, g_vbo);
    glEnableVertexAttribArray(0);
    glEnableVertexAttribArray(1);
    glEnableVertexAttribArray(2);
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 5 * sizeof(float), (void*)0);
    glVertexAttribPointer(1, 2, GL_FLOAT, GL_FALSE, 5 * sizeof(float), (void*)(2 * sizeof(float)));
    glVertexAttribPointer(2, 1, GL_FLOAT, GL_FALSE, 5 * sizeof(float), (void*)(4 * sizeof(float)));
    glBindVertexArray(prevVao);
    glBindBuffer(GL_ARRAY_BUFFER, prevBuf);
    return true;
}

void destroyShatterGL() {
    g_shatters.clear();
    if (g_program)
        glDeleteProgram(g_program);
    if (g_vbo)
        glDeleteBuffers(1, &g_vbo);
    if (g_vao)
        glDeleteVertexArrays(1, &g_vao);
    g_program = g_vao = g_vbo = 0;
}

static float rnd(float a, float b) {
    return std::uniform_real_distribution<float>(a, b)(g_rng);
}

static std::vector<Vector2D> clipToBox(const std::vector<Vector2D>& poly, const CBox& box) {
    auto clipEdge = [](const std::vector<Vector2D>& in, auto inside, auto intersect) {
        std::vector<Vector2D> out;
        out.reserve(in.size() + 2);
        for (size_t i = 0; i < in.size(); ++i) {
            const auto& a  = in[i];
            const auto& b  = in[(i + 1) % in.size()];
            const bool  ia = inside(a), ib = inside(b);
            if (ia)
                out.push_back(a);
            if (ia != ib)
                out.push_back(intersect(a, b));
        }
        return out;
    };
    auto lerpX = [](const Vector2D& a, const Vector2D& b, double x) { return Vector2D{x, a.y + (b.y - a.y) * (x - a.x) / (b.x - a.x)}; };
    auto lerpY = [](const Vector2D& a, const Vector2D& b, double y) { return Vector2D{a.x + (b.x - a.x) * (y - a.y) / (b.y - a.y), y}; };

    const double x0 = box.x, y0 = box.y, x1 = box.x + box.w, y1 = box.y + box.h;
    auto         p  = poly;
    p = clipEdge(p, [&](auto v) { return v.x >= x0; }, [&](auto a, auto b) { return lerpX(a, b, x0); });
    if (p.size() < 3)
        return {};
    p = clipEdge(p, [&](auto v) { return v.x <= x1; }, [&](auto a, auto b) { return lerpX(a, b, x1); });
    if (p.size() < 3)
        return {};
    p = clipEdge(p, [&](auto v) { return v.y >= y0; }, [&](auto a, auto b) { return lerpY(a, b, y0); });
    if (p.size() < 3)
        return {};
    p = clipEdge(p, [&](auto v) { return v.y <= y1; }, [&](auto a, auto b) { return lerpY(a, b, y1); });
    return p.size() < 3 ? std::vector<Vector2D>{} : p;
}

void spawnShatter(PHLWINDOW window, SP<Render::IFramebuffer> snapshot, void* fadeout) {
    const auto mon = window->m_monitor.lock();
    if (!mon || !snapshot || !snapshot->getTexture())
        return;

    const CBox box = window->geometricBox(Desktop::View::IGeometric::GEOMETRIC_CURRENT);
    if (box.w < 40 || box.h < 40)
        return;

    Vector2D hit = g_pInputManager->getMouseCoordsInternal();
    if (!box.containsPoint(hit))
        hit = box.middle();

    const double reach = std::hypot(std::max(hit.x - box.x, box.x + box.w - hit.x), std::max(hit.y - box.y, box.y + box.h - hit.y)) + 4;

    const int           rays = 11 + (int)rnd(0, 5);
    std::vector<double> angles(rays);
    const double        base = rnd(0, 2 * std::numbers::pi);
    for (int i = 0; i < rays; ++i)
        angles[i] = base + (i + rnd(-0.32F, 0.32F)) * 2 * std::numbers::pi / rays;

    std::vector<double> rings = {0};
    double              r     = rnd(18, 34);
    while (r < reach) {
        rings.push_back(r);
        r *= rnd(1.45F, 1.8F);
    }
    rings.push_back(reach * 1.5);

    std::vector<std::vector<double>> ringJitter(rings.size(), std::vector<double>(rays));
    for (size_t k = 0; k < rings.size(); ++k)
        for (int i = 0; i < rays; ++i)
            ringJitter[k][i] = rings[k] * (k == 0 ? 0 : rnd(0.86F, 1.14F));

    SShatter s;
    s.monitor  = mon;
    s.snapshot = snapshot;
    s.fadeout  = fadeout;
    s.start    = Clock::now();
    s.duration = g_vars.duration->value();
    s.gravity  = g_vars.gravity->value();

    const Vector2D fbSize = snapshot->m_size;
    const double   force  = g_vars.force->value();

    for (size_t k = 0; k + 1 < rings.size(); ++k) {
        for (int i = 0; i < rays; ++i) {
            const int  j  = (i + 1) % rays;
            const auto at = [&](size_t ring, int ray) {
                const double rad = ringJitter[ring][ray];
                return Vector2D{hit.x + std::cos(angles[ray]) * rad, hit.y + std::sin(angles[ray]) * rad};
            };
            std::vector<Vector2D> poly;
            if (k == 0)
                poly = {hit, at(1, i), at(1, j)};
            else
                poly = {at(k, i), at(k + 1, i), at(k + 1, j), at(k, j)};

            poly = clipToBox(poly, box);
            if (poly.size() < 3)
                continue;

            Vector2D c{0, 0};
            for (auto& p : poly)
                c = c + p;
            c = c / (double)poly.size();

            SShard shard;
            shard.origin = c;
            for (auto& p : poly) {
                shard.local.push_back(p - c);
                const Vector2D px = (p - mon->m_position) * mon->m_scale;
                shard.uv.push_back({px.x / fbSize.x, 1.0 - px.y / fbSize.y});
            }

            Vector2D     dir  = c - hit;
            const double dist = std::max(1.0, std::hypot(dir.x, dir.y));
            dir               = dir / dist;
            const double near = std::clamp(1.0 - dist / reach, 0.15, 1.0);
            shard.velocity    = dir * (force * (0.35 + near * 0.9) * rnd(0.75F, 1.25F)) + Vector2D{rnd(-60, 60), rnd(-260, -40) * near};
            shard.spin        = rnd(-7, 7) * (0.4 + near);
            shard.delay       = (float)(dist / reach) * 0.07F;
            s.shards.push_back(std::move(shard));
        }
    }
    g_shatters.push_back(std::move(s));
    g_pHyprRenderer->damageMonitor(mon);
}

bool ownsFadeout(void* fadeout) {
    return std::ranges::any_of(g_shatters, [fadeout](const auto& s) { return s.fadeout == fadeout; });
}

void maintainShatters(PHLMONITOR mon) {
    if (!mon)
        return;
    const auto now     = Clock::now();
    bool       expired = false, active = false;
    std::erase_if(g_shatters, [&](const SShatter& s) {
        const auto sm = s.monitor.lock();
        if (!sm)
            return true;
        if (sm != mon)
            return false;
        if (std::chrono::duration<float>(now - s.start).count() > s.duration + 0.1F) {
            expired = true;
            return true;
        }
        active = true;
        return false;
    });
    if (active || expired)
        g_pHyprRenderer->damageMonitor(mon);
}

void queueShatterPass(Render::CRenderContext& ctx, PHLMONITOR mon) {
    if (!mon)
        return;
    if (std::ranges::any_of(g_shatters, [&](const SShatter& s) { return s.monitor.lock() == mon; }))
        Render::IHyprRenderer::addPassElement(ctx, makeUnique<CShatterPassElement>());
}

std::vector<UP<IPassElement>> CShatterPassElement::draw(Render::CRenderContext& ctx) {
    const auto mon = ctx.m_data.pMonitor.lock();
    if (!mon || !ensureGL())
        return {};

    GLint prevProgram = 0, prevVao = 0, prevBuf = 0, prevTex = 0, prevActive = 0, prevSrcRGB = 0, prevDstRGB = 0, prevSrc = 0, prevDst = 0;
    glGetIntegerv(GL_CURRENT_PROGRAM, &prevProgram);
    glGetIntegerv(GL_VERTEX_ARRAY_BINDING, &prevVao);
    glGetIntegerv(GL_ARRAY_BUFFER_BINDING, &prevBuf);
    glGetIntegerv(GL_ACTIVE_TEXTURE, &prevActive);
    glActiveTexture(GL_TEXTURE0);
    glGetIntegerv(GL_TEXTURE_BINDING_2D, &prevTex);
    glGetIntegerv(GL_BLEND_SRC_RGB, &prevSrcRGB);
    glGetIntegerv(GL_BLEND_DST_RGB, &prevDstRGB);
    glGetIntegerv(GL_BLEND_SRC_ALPHA, &prevSrc);
    glGetIntegerv(GL_BLEND_DST_ALPHA, &prevDst);
    const GLboolean prevBlend   = glIsEnabled(GL_BLEND);
    const GLboolean prevScissor = glIsEnabled(GL_SCISSOR_TEST);

    glUseProgram(g_program);
    glBindVertexArray(g_vao);
    glBindBuffer(GL_ARRAY_BUFFER, g_vbo);
    glEnable(GL_BLEND);
    glDisable(GL_SCISSOR_TEST);
    glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);
    glUniform1i(g_locTex, 0);
    GLint viewport[4] = {0, 0, 1, 1};
    glGetIntegerv(GL_VIEWPORT, viewport);
    const float proj[9] = {2.F / viewport[2], 0.F, -1.F, 0.F, -2.F / viewport[3], 1.F, 0.F, 0.F, 1.F};
    glUniformMatrix3fv(g_locProj, 1, GL_TRUE, proj);

    const auto now = Clock::now();
    for (auto& s : g_shatters) {
        if (s.monitor.lock() != mon)
            continue;
        const float t = std::chrono::duration<float>(now - s.start).count();

        g_vertexScratch.clear();
        for (auto& sh : s.shards) {
            const float  tt    = std::max(0.F, t - sh.delay);
            const float  fade  = std::clamp(1.F - (tt - s.duration * 0.55F) / (s.duration * 0.45F), 0.F, 1.F);
            const float  ang   = sh.spin * tt;
            const float  ca    = std::cos(ang), sa = std::sin(ang);
            const float  crack = t < 0.06F ? 0.F : 1.F;
            const double ox    = sh.origin.x + (sh.velocity.x * tt) * crack;
            const double oy    = sh.origin.y + (sh.velocity.y * tt + 0.5 * s.gravity * tt * tt) * crack;
            const float  shrink = t < 0.06F ? 0.97F : 1.F;

            const size_t n = sh.local.size();
            for (size_t i = 1; i + 1 < n; ++i) {
                for (size_t idx : {(size_t)0, i, i + 1}) {
                    const auto&  l  = sh.local[idx];
                    const double lx = l.x * shrink, ly = l.y * shrink;
                    const double gx = ox + lx * ca - ly * sa;
                    const double gy = oy + lx * sa + ly * ca;
                    const double px = (gx - mon->m_position.x) * mon->m_scale;
                    const double py = (gy - mon->m_position.y) * mon->m_scale;
                    g_vertexScratch.insert(g_vertexScratch.end(), {(float)px, (float)py, (float)sh.uv[idx].x, (float)sh.uv[idx].y, fade});
                }
            }
        }

        if (g_vertexScratch.empty())
            continue;
        glBindTexture(GL_TEXTURE_2D, s.snapshot->getTexture()->m_texID);
        glBufferData(GL_ARRAY_BUFFER, g_vertexScratch.size() * sizeof(float), g_vertexScratch.data(), GL_STREAM_DRAW);
        glDrawArrays(GL_TRIANGLES, 0, g_vertexScratch.size() / 5);
    }

    glBindTexture(GL_TEXTURE_2D, prevTex);
    glActiveTexture(prevActive);
    glBlendFuncSeparate(prevSrcRGB, prevDstRGB, prevSrc, prevDst);
    if (!prevBlend)
        glDisable(GL_BLEND);
    if (prevScissor)
        glEnable(GL_SCISSOR_TEST);
    glBindBuffer(GL_ARRAY_BUFFER, prevBuf);
    glBindVertexArray(prevVao);
    glUseProgram(prevProgram);
    return {};
}
