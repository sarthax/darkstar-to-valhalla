/*
===========================================================================

  Records of Eminence packets: 0x110 (sparks), 0x111 (taken objectives),
  0x112 (completed objectives).

===========================================================================
*/

#ifndef _CROEPACKETS_H
#define _CROEPACKETS_H

#include "../../common/cbasetypes.h"
#include "basic.h"

class CCharEntity;

class CRoeUnityPacket : public CBasicPacket
{
public:
    CRoeUnityPacket(CCharEntity* PChar);
};

class CRoeActiveLogPacket : public CBasicPacket
{
public:
    CRoeActiveLogPacket(CCharEntity* PChar);
};

class CRoeCompleteLogPacket : public CBasicPacket
{
public:
    CRoeCompleteLogPacket(CCharEntity* PChar, uint8 part);
};

#endif
