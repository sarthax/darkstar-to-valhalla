-----------------------------------
-- Calamitous Wind
-- Ported from LandSandBoat.
-----------------------------------

require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");
require("scripts/globals/monstertpmoves");

-----------------------------------

function onMobSkillCheck(target, mob, skill)
    if (mob:getHPP() >= 50) then
        return 1;
    end
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local info = MobMagicalMove(mob, target, skill, (mob:getMainLvl() + 2) * 4, ELE_WIND, 1, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_MAGICAL, MOBPARAM_WIND, MOBPARAM_IGNORE_SHADOWS);
    target:delHP(dmg);
    if (dmg > 0) then
        target:dispelAllStatusEffect(bit.bor(EFFECTFLAG_DISPELABLE, EFFECTFLAG_FOOD));
    end
    return dmg;
end;
