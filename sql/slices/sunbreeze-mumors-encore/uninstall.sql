DELETE FROM bcnm_info WHERE bcnmId=534;
DELETE FROM bcnm_battlefield WHERE bcnmId=534;
DELETE FROM bcnm_loot WHERE LootDropId=181;
DELETE FROM mob_spawn_points WHERE mobid IN (17621560,17621561);
DELETE FROM mob_groups WHERE groupid IN (18812,18813,18814);
DELETE FROM mob_pools WHERE poolid IN (7201,7202,7203);
DELETE FROM mob_skills WHERE mob_skill_id = 307 OR mob_skill_id BETWEEN 4108 AND 4114;
DELETE FROM mob_skill_lists WHERE skill_list_id IN (9008,9009,9010);
DELETE FROM mob_spell_lists WHERE spell_list_id IN (459,460,461);
-- item_basic 3728 intentionally left
