#pragma once

#include "globals.hpp"
#include <hyprland/src/render/pass/PassElement.hpp>
#include <chrono>
#include <vector>

namespace Render {
    class IFramebuffer;
    class CRenderContext;
}

struct SShard {
    std::vector<Vector2D> local;
    std::vector<Vector2D> uv;
    Vector2D              origin;
    Vector2D              velocity;
    float                 spin  = 0.F;
    float                 delay = 0.F;
};

struct SShatter {
    PHLMONITORREF                         monitor;
    SP<Render::IFramebuffer>              snapshot;
    void*                                 fadeout = nullptr;
    std::vector<SShard>                   shards;
    std::chrono::steady_clock::time_point start;
    float                                 duration = 1.F;
    float                                 gravity  = 2400.F;
};

class CShatterPassElement : public IPassElement {
  public:
    CShatterPassElement()          = default;
    virtual ~CShatterPassElement() = default;

    virtual std::vector<UP<IPassElement>> draw(Render::CRenderContext& ctx) override;
    virtual bool                          needsLiveBlur(Render::CRenderContext& ctx) override {
        return false;
    }
    virtual bool needsPrecomputeBlur(Render::CRenderContext& ctx) override {
        return false;
    }
    virtual bool disableSimplification(Render::CRenderContext& ctx) override {
        return true;
    }
    virtual const char* passName() override {
        return "CShatterPassElement";
    }
    virtual ePassElementType type() override {
        return EK_CUSTOM;
    }
};

void spawnShatter(PHLWINDOW window, SP<Render::IFramebuffer> snapshot, void* fadeout);
bool ownsFadeout(void* fadeout);
void maintainShatters(PHLMONITOR monitor);
void queueShatterPass(Render::CRenderContext& ctx, PHLMONITOR monitor);
void destroyShatterGL();
