-- Bind npc 17105510 script name to Hauberliond (polutils already Hauberliond).
-- Source: sql/npc_list.sql row 17105510; script lookup uses `name`.
UPDATE `npc_list` SET `name`='Hauberliond' WHERE `npcid`=17105510 AND `polutils_name`='Hauberliond';
