---------------------------------------------------
-- Night Terror (Diabolos Lv80 Blood Pact: Rage)
-- Sources: BG-Wiki (Darkness damage, Avatar INT mod, +40% damage to slept targets)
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
    local tp = math.min(300, skill:getTP() / 10);
    local damage = math.floor(512 + 1.72 * (tp + 1) + dINT * 1.5);
    if (target:hasStatusEffect(EFFECT_SLEEP_I) or target:hasStatusEffect(EFFECT_SLEEP_II) or target:hasStatusEffect(EFFECT_LULLABY)) then
        damage = math.floor(damage * 1.4);
    end
    damage = MobMagicalMove(pet, target, skill, damage, ELE_DARK, 1, TP_NO_EFFECT, 0);
    damage = mobAddBonuses(pet, nil, target, damage.dmg, ELE_DARK);
    damage = AvatarFinalAdjustments(damage, pet, skill, target, MOBSKILL_MAGICAL, MOBPARAM_NONE, 1);

    target:delHP(damage);
    target:updateEnmityFromDamage(pet, damage);
    return damage;
end;
