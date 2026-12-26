/*
===========================================================================

  Records of Eminence packets. Layouts follow LandSandBoat's
  GP_SERV_COMMAND_UNITY / ROE_ACTIVELOG / ROE_LOG.

  Header: byte 0 is the low packet id, byte 1 is length/2 with the low bit
  set for ids above 0xFF.

===========================================================================
*/

#include <string.h>

#include "../../common/socket.h"

#include "roe_packets.h"
#include "../entities/charentity.h"
#include "../utils/charutils.h"
#include "../vana_time.h"

#include <algorithm>

CRoeUnityPacket::CRoeUnityPacket(CCharEntity* PChar)
{
    this->type = 0x10;
    this->size = 0x0B;

    uint32 vanaDays = CVanaTime::getInstance()->getVanaTime() / 86400;

    WBUFL(data, (0x04)) = charutils::GetPoints(PChar, "spark_of_eminence") & 0xFFFFFF;
    WBUFW(data, (0x08)) = std::min<int32>(charutils::GetVar(PChar, "AMANDeeds"), 0xFFFF);
    // 0x0A plaudits: not tracked
    WBUFB(data, (0x0C)) = vanaDays % 6;
    WBUFB(data, (0x0D)) = (vanaDays / 7) % 4;
    memset(data + 0x0E, 0xFF, 6);
}

CRoeActiveLogPacket::CRoeActiveLogPacket(CCharEntity* PChar)
{
    this->type = 0x11;
    this->size = 0x83;

    const eminence_log_t& log = PChar->m_eminenceLog;

    // 64 entries of {id:12, progress:20}; the timed objective is always the last one
    for (int slot = 0; slot < ROE_SLOTS; ++slot)
    {
        int index = slot < ROE_MAX_TAKEN ? slot : 63;
        WBUFL(data, (0x04 + index * 4)) = (log.active[slot] & 0xFFF) | (log.progress[slot] << 12);
    }
}

CRoeCompleteLogPacket::CRoeCompleteLogPacket(CCharEntity* PChar, uint8 part)
{
    this->type = 0x12;
    this->size = 0x45;

    memcpy(data + 0x04, PChar->m_eminenceLog.complete + part * 128, 128);
    WBUFW(data, (0x84)) = part;
}
