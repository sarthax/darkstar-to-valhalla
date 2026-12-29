---------------------------------------------------
-- Holy Mist (Carbuncle Lv76 Blood Pact: Rage)
-- Sources: LSB ee1f794 scripts/actions/abilities/pets/holy_mist.lua, BG-Wiki
---------------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/magic");
require("scripts/globals/summon");

function onAbilityCheck(player, target, ability)
    return 0,0;
end;

function onPetAbility(target, pet, skill)
    local dINT = math.floor(pet:getStat(MOD_INT) - target:getStat(MOD_INT));
    local damage = math.floor(600 + dINT * 1.5 + skill:getTP() / 20);
    damage = MobMagicalMove(pet, target, skill, damage, ELE_LIGHT, 1, TP_NO_EFFECT, 0);
    damage = mobAddBonuses(pet, nil, target, damage.dmg, ELE_LIGHT);
    damage = AvatarFinalAdjustments(damage, pet, skill, target, MOBSKILL_MAGICAL, MOBPARAM_NONE, 1);

    target:delHP(damage);
    target:updateEnmityFromDamage(pet, damage);
    return damage;
end;
