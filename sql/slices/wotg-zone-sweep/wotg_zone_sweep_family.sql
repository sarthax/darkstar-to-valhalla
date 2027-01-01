-- Wings of the Goddess [S] zones: three hunt NMs have mob family 0, which does not exist, so the zone
-- loader's join on mob_family_system drops them and they never spawn. Families follow LandSandBoat's species.
-- Import with the map server stopped. Safe to run again. Not verified in game.

UPDATE `mob_pools` SET familyid=70, skill_list_id=70 WHERE poolid=792 AND familyid=0;  -- Coquecigrue: Cockatrice
UPDATE `mob_pools` SET familyid=87, skill_list_id=87 WHERE poolid=1790 AND familyid=0; -- Graoully: Dragon
UPDATE `mob_pools` SET familyid=71, skill_list_id=71 WHERE poolid=2772 AND familyid=0; -- Muq_Shabeel: Coeurl
