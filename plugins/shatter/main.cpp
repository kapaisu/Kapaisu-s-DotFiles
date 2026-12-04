#include "globals.hpp"
#include "Shatter.hpp"
#include "Impact.hpp"

#include <hyprland/src/Compositor.hpp>
#include <hyprland/src/desktop/view/window/Window.hpp>
#include <hyprland/src/desktop/state/WindowFadeout.hpp>
#include <hyprland/src/render/Renderer.hpp>
#include <hyprland/src/render/Context.hpp>
#include <hyprland/src/render/Framebuffer.hpp>
#include <hyprland/src/event/EventBus.hpp>

using TFadeoutCreate = SP<Desktop::CWindowFadeout> (*)(PHLWINDOW, SP<Render::IFramebuffer>, float, SP<Render::IFramebuffer>);
using TFadeoutAlpha  = float (*)(void*);

static CFunctionHook* g_createHook = nullptr;
static CFunctionHook* g_alphaHook  = nullptr;

static SP<Desktop::CWindowFadeout> hkCreate(PHLWINDOW window, SP<Render::IFramebuffer> snapshot, float sourceAlpha, SP<Render::IFramebuffer> workspaceSnapshot) {
    auto result = ((TFadeoutCreate)g_createHook->m_original)(window, snapshot, sourceAlpha, workspaceSnapshot);
    if (result && window && snapshot && g_vars.close->value())
        spawnShatter(window, snapshot, result.get());
    return result;
}

static float hkAlpha(void* thisptr) {
    if (ownsFadeout(thisptr))
        return 0.F;
    return ((TFadeoutAlpha)g_alphaHook->m_original)(thisptr);
}

static void* findMethod(const std::string& name, const std::string& mangledPart) {
    for (const auto& m : HyprlandAPI::findFunctionsByName(PHANDLE, name))
        if (m.signature.find(mangledPart) != std::string::npos)
            return m.address;
    return nullptr;
}

APICALL EXPORT std::string PLUGIN_API_VERSION() {
    return HYPRLAND_API_VERSION;
}

APICALL EXPORT PLUGIN_DESCRIPTION_INFO PLUGIN_INIT(HANDLE handle) {
    PHANDLE = handle;

    if (std::string{__hyprland_api_get_hash()} != std::string{__hyprland_api_get_client_hash()}) {
        HyprlandAPI::addNotification(PHANDLE, "[shatter] built for a different Hyprland, rebuild it", CHyprColor{1.0, 0.2, 0.2, 1.0}, 6000);
        throw std::runtime_error("[shatter] version mismatch");
    }

    g_vars.close          = makeShared<Config::Values::CBoolValue>("plugin:shatter:close", "Shatter windows on close", true);
    g_vars.impact         = makeShared<Config::Values::CBoolValue>("plugin:shatter:impact", "Windows knock each other when moved", true);
    g_vars.duration       = makeShared<Config::Values::CFloatValue>("plugin:shatter:duration", "Shatter length in seconds", 0.95F, Config::Values::SFloatValueOptions{.min = 0.3F, .max = 3.F});
    g_vars.force          = makeShared<Config::Values::CFloatValue>("plugin:shatter:force", "Outward shard speed", 780.F, Config::Values::SFloatValueOptions{.min = 0.F, .max = 4000.F});
    g_vars.gravity        = makeShared<Config::Values::CFloatValue>("plugin:shatter:gravity", "Shard gravity", 2600.F, Config::Values::SFloatValueOptions{.min = 0.F, .max = 10000.F});
    g_vars.impactStrength = makeShared<Config::Values::CFloatValue>("plugin:shatter:impact_strength", "Max knock distance in px", 26.F, Config::Values::SFloatValueOptions{.min = 0.F, .max = 120.F});
    for (const auto& v : {SP<Config::Values::IValue>(g_vars.close), SP<Config::Values::IValue>(g_vars.impact), SP<Config::Values::IValue>(g_vars.duration),
                          SP<Config::Values::IValue>(g_vars.force), SP<Config::Values::IValue>(g_vars.gravity), SP<Config::Values::IValue>(g_vars.impactStrength)})
        HyprlandAPI::addConfigValueV2(PHANDLE, v);

    void* createAddr = findMethod("create", "14CWindowFadeout6create");
    void* alphaAddr  = findMethod("alpha", "14CWindowFadeout5alpha");
    if (!createAddr || !alphaAddr) {
        HyprlandAPI::addNotification(PHANDLE, "[shatter] fadeout symbols not found", CHyprColor{1.0, 0.2, 0.2, 1.0}, 6000);
        throw std::runtime_error("[shatter] symbols missing");
    }
    g_createHook = HyprlandAPI::createFunctionHook(PHANDLE, createAddr, (void*)&hkCreate);
    g_alphaHook  = HyprlandAPI::createFunctionHook(PHANDLE, alphaAddr, (void*)&hkAlpha);
    if (!g_createHook->hook() || !g_alphaHook->hook())
        throw std::runtime_error("[shatter] hook failed");

    static auto tickListener  = Event::bus()->m_events.tick.listen([] { tickImpacts(); });
    static auto stageListener = Event::bus()->m_events.render.stage.listen([](const Event::SRenderStageEvent& e) {
        if (e.stage == RENDER_POST_WINDOWS && e.context)
            queueShatterPass(e.context->get(), e.monitor);
        else if (e.stage == RENDER_LAST_MOMENT)
            maintainShatters(e.monitor);
    });

    HyprlandAPI::reloadConfig();
    return {"shatter", "Windows shatter on close and knock each other when moved", "x", "1.0"};
}

APICALL EXPORT void PLUGIN_EXIT() {
    g_pHyprRenderer->context().m_pass.removeAllOfType("CShatterPassElement");
    resetImpacts();
    destroyShatterGL();
}
