-----------------------------------
-- Area: Lower Jeuno
-- NPC: Susu
-- Standard Merchant NPC
-----------------------------------

require("scripts/globals/shop");
package.loaded["scripts/zones/Lower_Jeuno/TextIDs"] = nil;
require("scripts/zones/Lower_Jeuno/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)

player:showText(npc,SUSU_SHOP_DIALOG);

stock = {0x1227,20000,        -- Banishga II
     0x1248,244,        -- Barsleep
     0x1249,400,        -- Barpoison
     0x124a,780,        -- Barparalyze
     0x124b,2030,        -- Barblind
     0x124c,4608,        -- Barsilence
     0x1256,244,        -- Barsleepra
     0x1257,400,        -- Barpoisonra
     0x1258,780,        -- Barparalyzra
     0x1259,2030,        -- Barblindra
     0x125a,4608,        -- Barsilencera
     0x1214,8586,        -- Cursna
     0x1215,35000,        -- Holy
     0x1211,2330,        -- Silena
     0x1212,19200,        -- Stona
     0x1213,13300,
     0x1292,33306,        -- LSB ee1f794
     0x1293,148500,        -- LSB ee1f794
     0x1297,39368,        -- LSB ee1f794
     0x1298,166250,        -- LSB ee1f794
     0x129C,27744,        -- LSB ee1f794
     0x129D,131750,        -- LSB ee1f794
     0x12A1,19932,        -- LSB ee1f794
     0x12A2,108000,        -- LSB ee1f794
     0x12A6,45930,        -- LSB ee1f794
     0x12A7,185000,        -- LSB ee1f794
     0x12AB,22682,        -- LSB ee1f794
     0x12AC,116000,        -- LSB ee1f794
     0x12AF,21307,        -- LSB ee1f794
     0x12B0,112000,        -- LSB ee1f794
     0x12B4,26244,        -- LSB ee1f794
     0x12B5,127500,        -- LSB ee1f794
     0x12B9,19800,        -- LSB ee1f794
     0x12BA,95625,        -- LSB ee1f794
     0x12BE,12000,        -- LSB ee1f794
     0x12BF,69875,        -- LSB ee1f794
     0x12C3,31681,        -- LSB ee1f794
     0x12C4,144000,        -- LSB ee1f794
     0x12C8,13050,        -- LSB ee1f794
     0x12C9,82250,        -- LSB ee1f794
     0x12CC,71250,        -- LSB ee1f794
     0x12CE,52500,        -- LSB ee1f794
     0x12D0,56250,        -- LSB ee1f794
     0x12D2,60000,        -- LSB ee1f794
     0x12D4,63750,        -- LSB ee1f794
     0x12D6,67500,        -- LSB ee1f794
     0x1303,18720,        -- LSB ee1f794
     0x1311,11200,        -- LSB ee1f794
}        -- Viruna

showShop(player, STATIC, stock);
end;

-----------------------------------
-- onEventUpdate
-----------------------------------

function onEventUpdate(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

-----------------------------------
-- onEventFinish
-----------------------------------

function onEventFinish(player,csid,option)
    -- printf("CSID: %u",csid);
    -- printf("RESULT: %u",option);
end;

