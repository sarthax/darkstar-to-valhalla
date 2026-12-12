/*
 * Racing-only runtime storage and scheduler bridge.
 * Copyright (C) 2026
 */
#ifndef _CHOCOBO_RACING_UTILS_H
#define _CHOCOBO_RACING_UTILS_H

#include <cstdint>
#include <string>

#include "../../common/sql.h"

struct ChocoboRacingConfig
{
    bool enabled = false;
    uint32_t period = 900;
    int32_t epochOffset = 1848287;
    uint32_t registrationOpen = 23;
    uint32_t registrationClose = 29;
    uint32_t bettingClose = 47;
    uint32_t bettingCloseNotice = 53;
    uint32_t start = 359;
    uint32_t finish = 555;
    uint32_t fieldSeed = 7531;
    uint32_t simulatorSeed = 23197;
};

namespace chocoboracingutils
{
    bool Initialize(const ChocoboRacingConfig& config, const char* user, const char* password,
                    const char* host, uint16_t port, const char* database);
    void Tick(int64_t unixSeconds);
    void Shutdown();
    bool Enabled();
    int64_t Now();
}

#endif
