-----------------------------------
-- Area: Port Windurst
-- NPC: Taniko-Maniko
-- Standard Merchant NPC
-- Confirmed shop stock, August 2013
-----------------------------------

require("scripts/globals/shop");
package.loaded["scripts/zones/Port_Windurst/TextIDs"] = nil;
require("scripts/zones/Port_Windurst/TextIDs");

-----------------------------------
-- onTrade Action
-----------------------------------

function onTrade(player,npc,trade)
end;

-----------------------------------
-- onTrigger Action
-----------------------------------

function onTrigger(player,npc)
    player:showText(npc,TANIKOMANIKO_SHOP_DIALOG);

    stock = {
        0x4181,  2542,1,     --Brass Zaghnal
        0x4302,  7128,1,     --Wrapped Bow
        0x43AB,   162,1,     --Ice Arrow
        0x43AC,   162,1,     --Lightning Arrow

        0x4015,   104,2,     --Cat Baghnakhs
        0x4001,   129,2,     --Cesti
        0x4109,  5864,2,     --Bone Pick
        0x4301,   482,2,     --Self Bow
        0x43A6,     3,2,     --Wooden Arrow
        0x439C,    54,2,     --Hawkeye
        0x4380,  1575,2,     --Boomerang

        0x4102,  4198,3,     --Bone Axe
        0x4180,   309,3,     --Bronze Zaghnal
        0x41C0,    97,3,     --Harpoon
        0x4300,    39,3,     --Shortbow
        0x43A7,     4,3, --Bone Arrow

     0x4007,900,3,        -- LSB ee1f794
     0x4017,1690,3,        -- LSB ee1f794
     0x4040,156,3,        -- LSB ee1f794
     0x4041,930,3,        -- LSB ee1f794
     0x4042,2030,3,        -- LSB ee1f794
     0x4080,3495,3,        -- LSB ee1f794
     0x4092,672,3,        -- LSB ee1f794
     0x40B5,1860,3,        -- LSB ee1f794
}
    showNationShop(player, NATION_WINDURST, stock);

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
