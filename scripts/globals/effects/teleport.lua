-----------------------------------
--
-- EFFECT_TELEPORT
--
-----------------------------------

require("scripts/globals/status");
require("scripts/globals/teleports");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
end;

-----------------------------------
-- onEffectTick Action
-----------------------------------

function onEffectTick(target,effect)
end;

-----------------------------------
-- onEffectLose Action
-----------------------------------

function onEffectLose(target,effect)
    local Teleport = effect:getPower();
    if (target:isMob()) then
        -- scripted escapes (Sagelord Molaal Ja) time their own vanish after the Warp animation;
        -- despawning here at effect end cut the animation short (2026-09-19)
        if target:getLocalVar("escaping") == 1 then
            return
        end
        -- instanced mobs must be despawned through their instance (bare id lookup hits the zone list)
        local inst = target:getInstance()
        if inst then
            DespawnMob(target:getID(), inst)
        else
            DespawnMob(target:getID())
        end
    elseif (Teleport == TELEPORT_DEM) then
        toDem(target);
    elseif (Teleport == TELEPORT_HOLLA) then
        toHolla(target);
    elseif (Teleport == TELEPORT_YHOAT) then
        toYhoat(target);
    elseif (Teleport == TELEPORT_VAHZL) then
        toVahzl(target);
    elseif (Teleport == TELEPORT_MEA) then
        toMea(target);
    elseif (Teleport == TELEPORT_ALTEP) then
        toAltep(target);
    elseif (Teleport == TELEPORT_WARP) then
        target:warp();
    elseif (Teleport == TELEPORT_ESCAPE) then
        Escape(target, target:getZoneID());
    elseif (Teleport == RECALL_JUGNER) then
        recallJugner(target);
    elseif (Teleport == RECALL_PASHH) then
        recallPashh(target);
    elseif (Teleport == RECALL_MERIPH) then
        recallMeriph(target);
    elseif (Teleport == FIREFLIES_AZOUPH) then
        LeujaoamSanctumExit(target);
    elseif (Teleport == FIREFLIES_BHAFLAU) then
        MamoolJaTrainingExit(target);
    elseif (Teleport == FIREFLIES_ZHAYOLM) then
        LebrosCavernExit(target);
    elseif (Teleport == FIREFLIES_DVUCCA) then
        PeriqiaExit(target);
    elseif (Teleport == FIREFLIES_REEF) then
        IlrusiAtollExit(target);
    elseif (Teleport == FIREFLIES_ALZADAAL) then
        NyzulIsleExit(target);
    elseif (Teleport == FIREFLIES_CUTTER) then
        -- TODO
    elseif (Teleport == FIREFLIES_Z_REM) then
        -- TODO
    elseif (Teleport == FIREFLIES_A_REM) then
        -- TODO
    elseif (Teleport == FIREFLIES_B_REM) then
        BhaflauRemnantsExit(target);
    elseif (Teleport == FIREFLIES_S_REM) then
        SilverSeaRemnantsExit(target);
    elseif (Teleport == TELEPORT_MAAT) then
        toMaat(target);
    elseif (Teleport == TELEPORT_HOMING) then
        homingRing(target);
    elseif (Teleport == TELEPORT_TO_LEADER) then
        toLeader(target);
    elseif (Teleport == TELEPORT_EXITPROMMEA) then
        toExitPromMea(target);
    elseif (Teleport == TELEPORT_EXITPROMHOLLA) then
        toExitPromHolla(target);
    elseif (Teleport == TELEPORT_EXITPROMDEM) then
        toExitPromDem(target);
    elseif (Teleport == TELEPORT_LUFAISE) then
        toLufaise(target);
    -- Item teleports (LSB ee1f794 destinations; see teleports.lua)
    elseif (Teleport == TELEPORT_CHOCO_SANDORIA) then
        toChocoSandoria(target);
    elseif (Teleport == TELEPORT_CHOCO_BASTOK) then
        toChocoBastok(target);
    elseif (Teleport == TELEPORT_CHOCO_WINDURST) then
        toChocoWindurst(target);
    elseif (Teleport == TELEPORT_REPUBLIC_EARRING) then
        toRepublicEarring(target);
    elseif (Teleport == TELEPORT_FEDERATION_EARRING) then
        toFederationEarring(target);
    elseif (Teleport == TELEPORT_KINGDOM_EARRING) then
        toKingdomEarring(target);
    elseif (Teleport == TELEPORT_MHAURA_EARRING) then
        toMhauraEarring(target);
    elseif (Teleport == TELEPORT_SELBINA_EARRING) then
        toSelbinaEarring(target);
    elseif (Teleport == TELEPORT_KAZHAM_EARRING) then
        toKazhamEarring(target);
    elseif (Teleport == TELEPORT_RABAO_EARRING) then
        toRabaoEarring(target);
    elseif (Teleport == TELEPORT_DUCHY_EARRING) then
        toDuchyEarring(target);
    elseif (Teleport == TELEPORT_EMPIRE_EARRING) then
        toEmpireEarring(target);
    elseif (Teleport == TELEPORT_SAFEHOLD_EARRING) then
        toSafeholdEarring(target);
    elseif (Teleport == TELEPORT_NORG_EARRING) then
        toNorgEarring(target);
    elseif (Teleport == TELEPORT_NASHMAU_EARRING) then
        toNashmauEarring(target);
    elseif (Teleport == TELEPORT_BASTOK_MINES_GLYPH) then
        toBastokMinesGlyph(target);
    elseif (Teleport == TELEPORT_BASTOK_MARKETS_GLYPH) then
        toBastokMarketsGlyph(target);
    elseif (Teleport == TELEPORT_PORT_BASTOK_GLYPH) then
        toPortBastokGlyph(target);
    elseif (Teleport == TELEPORT_EAST_SANDY_GLYPH) then
        toEastSandyGlyph(target);
    elseif (Teleport == TELEPORT_WEST_SANDY_GLYPH) then
        toWestSandyGlyph(target);
    elseif (Teleport == TELEPORT_NORTH_SANDY_GLYPH) then
        toNorthSandyGlyph(target);
    elseif (Teleport == TELEPORT_WINDY_WATERS_GLYPH) then
        toWindyWatersGlyph(target);
    elseif (Teleport == TELEPORT_PORT_WINDY_GLYPH) then
        toPortWindyGlyph(target);
    elseif (Teleport == TELEPORT_WINDY_WOODS_GLYPH) then
        toWindyWoodsGlyph(target);
    elseif (Teleport == TELEPORT_RETRACE) then
        toAlliedNation(target);
    end
end;