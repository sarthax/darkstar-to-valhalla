/*
 * Racing-only runtime storage and scheduler bridge.
 * Copyright (C) 2026
 */
#ifndef _CHOCOBO_RACING_UTILS_H
#define _CHOCOBO_RACING_UTILS_H

#include <cstdint>
#include <cstddef>
#include <string>

struct lua_State;

struct ChocoboRacingConfig
{
    bool enabled = false;
    bool spectator = false; // grandstand race playback for the recurring races; off until retail qualification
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
    std::string integrityKey;
};

namespace chocoboracingutils
{
    bool Initialize(const ChocoboRacingConfig& config, const char* user, const char* password,
                    const char* host, uint16_t port, const char* database);
    void Tick(int64_t unixSeconds);
    void Shutdown();
    bool Enabled();
    int Query(lua_State* L);
    int64_t Now();
    bool SignConfiguredPayload(const char* payload, size_t payloadLength, unsigned char signature[32]);
    bool VerifyConfiguredPayload(const char* payload, size_t payloadLength,
                                 const unsigned char* signature, size_t signatureLength);
}

#endif
