-- Latent effects for WotG drops that had none. Source: LandSandBoat data/items.yaml (6760d0759d).
-- Deletes only the exact rows it inserts, so it is safe to run again.

-- Kyoshu Kyahan: Footwork active: Attack+20, Accuracy+20
DELETE FROM `item_latents` WHERE itemId=11405 AND modId=23 AND latentId=13 AND latentParam=406;
INSERT INTO `item_latents` VALUES(11405,23,20,13,406);
DELETE FROM `item_latents` WHERE itemId=11405 AND modId=25 AND latentId=13 AND latentParam=406;
INSERT INTO `item_latents` VALUES(11405,25,20,13,406);

-- Patriot's Ring: Allied Tags active: MP+3%
DELETE FROM `item_latents` WHERE itemId=15830 AND modId=6 AND latentId=13 AND latentParam=267;
INSERT INTO `item_latents` VALUES(15830,6,3,13,267);

-- Demagogue's Sash: Allied Tags active: INT+5 MND+5 CHR+5
DELETE FROM `item_latents` WHERE itemId=15924 AND modId=12 AND latentId=13 AND latentParam=267;
INSERT INTO `item_latents` VALUES(15924,12,5,13,267);
DELETE FROM `item_latents` WHERE itemId=15924 AND modId=13 AND latentId=13 AND latentParam=267;
INSERT INTO `item_latents` VALUES(15924,13,5,13,267);
DELETE FROM `item_latents` WHERE itemId=15924 AND modId=14 AND latentId=13 AND latentParam=267;
INSERT INTO `item_latents` VALUES(15924,14,5,13,267);

-- Malagigi's Trousers: Allied Tags active: Fast Cast+10, Store TP+5
DELETE FROM `item_latents` WHERE itemId=16354 AND modId=170 AND latentId=13 AND latentParam=267;
INSERT INTO `item_latents` VALUES(16354,170,10,13,267);
DELETE FROM `item_latents` WHERE itemId=16354 AND modId=73 AND latentId=13 AND latentParam=267;
INSERT INTO `item_latents` VALUES(16354,73,5,13,267);

-- Papilio Kirpan: TP below 100%: Attack+14, Accuracy+5, DMG+6
DELETE FROM `item_latents` WHERE itemId=19126 AND modId=23 AND latentId=6 AND latentParam=1000;
INSERT INTO `item_latents` VALUES(19126,23,14,6,1000);
DELETE FROM `item_latents` WHERE itemId=19126 AND modId=25 AND latentId=6 AND latentParam=1000;
INSERT INTO `item_latents` VALUES(19126,25,5,6,1000);
DELETE FROM `item_latents` WHERE itemId=19126 AND modId=366 AND latentId=6 AND latentParam=1000;
INSERT INTO `item_latents` VALUES(19126,366,6,6,1000);

-- Louhi's Mask: Daytime: ranged damage taken -3% (the physical half already has a row)
DELETE FROM `item_latents` WHERE itemId=11474 AND modId=164 AND latentId=26 AND latentParam=0;
INSERT INTO `item_latents` VALUES(11474,164,-3,26,0);

-- Nasatya's Ring: ranged damage taken -1% (not a latent; the physical half already has a row)
DELETE FROM `item_mods` WHERE itemId=15852 AND modId=164;
INSERT INTO `item_mods` VALUES(15852,164,-1);

-- Terror Shield: Allied Tags active: damage taken -10% (needs the latent_effect.cpp change)
DELETE FROM `item_latents` WHERE itemId=16181 AND modId=160 AND latentId=13 AND latentParam=267;
INSERT INTO `item_latents` VALUES(16181,160,-10,13,267);

-- Sirius Axe: remove old rows that used modId 160 (damage taken) for weapon damage. The correct rows
-- (modId 366) already exist. Without this, the rebuilt server would raise the wielder's damage taken.
DELETE FROM `item_latents` WHERE itemId=17952 AND modId=160;
