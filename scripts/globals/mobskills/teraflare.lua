---------------------------------------------
-- Teraflare
-- Family: Bahamut — Massive Fire magical damage.
-- Source: LSB ee1f794 scripts/actions/mobskills/teraflare.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    -- LSB: available from 10% HP; gate here so it is not used earlier
    if (mob:getHPP() > 10) then
        return 1;
    end
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmgmod = 1;
    local info = MobMagicalMove(mob,target,skill,mob:getMainLvl()*19,ELE_FIRE,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_FIRE,MOBPARAM_WIPE_SHADOWS);

    -- LSB: non-primary targets take 300 less damage when damage was not nullified.
    -- DSP has no skill:getPrimaryTargetID(); use the mob's battle target as primary.
    local primary = mob:getTarget();
    if (primary ~= nil and target:getID() ~= primary:getID() and dmg > 0) then
        dmg = math.max(0, dmg - 300);
    end

    target:delHP(dmg);
    return dmg;
end;
