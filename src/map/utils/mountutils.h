/*
===========================================================================

  Adapted from LandSandBoat (src/map/utils/mountutils.h)
  Copyright (c) 2026 LandSandBoat Dev Teams

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see http://www.gnu.org/licenses/

===========================================================================
*/

#ifndef _MOUNTUTILS_H
#define _MOUNTUTILS_H

#include "../../common/cbasetypes.h"
#include "../entities/charentity.h"
#include "../status_effect_container.h"

// Packed appearance/speed/time word for a personal (raised) chocobo.
// Bit layout is from LandSandBoat and is NOT yet verified against this client build (CLIENT_VER 30170905_5);
// it is also sent in packet 0x00D during a personal ride (the rental constant 0x010CA248 decodes sensibly under it); the mount
// packet phase validates it against a capture.
struct ChocoboCustomProperties
{
    union
    {
        uint32 properties;

        struct
        {
            uint32 largeBeak : 1;
            uint32 unknown1 : 1;
            uint32 unknown2 : 1;
            uint32 largeTalons : 1;
            uint32 unknown4 : 1;
            uint32 unknown5 : 1;
            uint32 fullTail : 1;
            uint32 unknown7 : 1;
            uint32 unknown8 : 1;
            uint32 color : 3;
            uint32 speed : 7;
            uint32 minutes : 6;
            uint32 unknown25 : 7;
        };
    };
};

static_assert(sizeof(ChocoboCustomProperties) == sizeof(uint32), "ChocoboCustomProperties must stay one 32 bit word");

// StatusEffect subpower of EFFECT_MOUNTED marking a ride on the player's registered chocobo (LandSandBoat value).
constexpr uint16 kPersonalChocoboFlag = 0x40;

// EFFECT_MOUNTED power is the mount id: 0 is the chocobo, every other mount is (key item - 3072) + 1.
// This client has key items 3072..3097, so ids 0 and 2..26.
namespace mountutils
{
    const uint16 FIRST_MOUNT_KEYITEM = 3072;
    const uint16 LAST_MOUNT_KEYITEM  = 3097;

    struct MountPacketDefinition
    {
        uint8  mountId;      // 0x037 byte 0x5B, 0x00D bits 4-11 of the word at 0x44
        uint8  chocoboIndex; // 3 bit field: 0x037 byte 0x29 and 0x00D byte 0x20, bits 5-7
        uint32 look;         // 0x00D chocobo appearance word at 0x34
    };

    inline MountPacketDefinition packetDefinition(CCharEntity* PChar)
    {
        CStatusEffect* PMounted = PChar->StatusEffectContainer->GetStatusEffect(EFFECT_MOUNTED);
        if (!PMounted)
        {
            return { 0, 0, 0 };
        }

        const uint8 mountId = (uint8)PMounted->GetPower();
        if (mountId != 0)
        {
            return { mountId, (uint8)((mountId % 8) + 1), 0 };
        }

        if ((PMounted->GetSubPower() & kPersonalChocoboFlag) && PChar->m_chocoboUserData.fieldChocobo != 0)
        {
            return { 0, 2, PChar->m_chocoboUserData.fieldChocobo };
        }

        // Rental chocobo word (decodes as black, large talons, full tail); checked by decoding a captured word.
        return { 0, 1, 0x010CA248 };
    }
}

#endif
