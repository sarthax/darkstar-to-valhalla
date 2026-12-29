-- nm-scripts-11: mob_pools fills ONLY when currently 0 / default
-- AND pool is not shared by differently-named mobs in other zones.
-- immunity: fill only if immunity = 0
-- cmbDmgMult: fill only if cmbDmgMult = 100 (schema default)
-- Never overwrites a non-default Valhalla value.
-- Sourced from LSB ee1f794 addImmunity / BASE_DAMAGE_MULTIPLIER.

-- Odqan poolid 2945: SKIP SQL — shared across zones [25, 77] names=['Odqan', 'Vahi']; apply resists in script only if needed

-- Stray poolid 3784: SKIP SQL — shared across zones [16, 18, 20, 22] names=['Divine_Ascetic', 'Divine_Disseminator', 'Plenilune_Ronin', 'Stray']; apply resists in script only if needed

-- Stray poolid 3784: SKIP SQL — shared across zones [16, 18, 20, 22] names=['Divine_Ascetic', 'Divine_Disseminator', 'Plenilune_Ronin', 'Stray']; apply resists in script only if needed

-- Stray poolid 3784: SKIP SQL — shared across zones [16, 18, 20, 22] names=['Divine_Ascetic', 'Divine_Disseminator', 'Plenilune_Ronin', 'Stray']; apply resists in script only if needed

-- Stray poolid 3784: SKIP SQL — shared across zones [16, 18, 20, 22] names=['Divine_Ascetic', 'Divine_Disseminator', 'Plenilune_Ronin', 'Stray']; apply resists in script only if needed

-- Keeper_of_Halidom poolid 2203 (shared zones [77, 121] same name — intentional)
UPDATE `mob_pools` SET cmbDmgMult = 150 WHERE `poolid` = 2203;
