#pragma once

#include "classreader.hpp"
#include <cstddef>

extern bool april_logging_enabled;
extern int disable_codegen_asserts;
extern const char *require_prefix;
extern bool roblox_require;

extern ConstantPatch constant_patches[CONSTANT_PATCH_MAX];
extern size_t constant_patch_count;
