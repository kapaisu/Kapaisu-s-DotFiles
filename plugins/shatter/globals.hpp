#pragma once

#include <hyprland/src/plugins/PluginAPI.hpp>
#include <hyprland/src/config/values/types/BoolValue.hpp>
#include <hyprland/src/config/values/types/FloatValue.hpp>

inline HANDLE PHANDLE = nullptr;

struct SShatterVars {
    SP<Config::Values::CBoolValue>  close;
    SP<Config::Values::CBoolValue>  impact;
    SP<Config::Values::CFloatValue> duration;
    SP<Config::Values::CFloatValue> force;
    SP<Config::Values::CFloatValue> gravity;
    SP<Config::Values::CFloatValue> impactStrength;
};

inline SShatterVars g_vars;
