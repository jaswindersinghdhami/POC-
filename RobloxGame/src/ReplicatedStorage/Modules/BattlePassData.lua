--[[
    BattlePassData.lua
    50 tiers, free + premium tracks. Resets every Config.SeasonLengthDays.
    Players who buy the pass once typically buy every season → recurring.
]]

local Tiers = {}

for tier = 1, 50 do
    Tiers[tier] = {
        xpRequired = 100 + (tier * 50),  -- progressive grind
        free = nil,
        premium = nil,
    }
end

-- Free track: keeps F2P engaged, drives FOMO into Premium
Tiers[1].free  = { type = "coins", amount = 500 }
Tiers[5].free  = { type = "gems",  amount = 25 }
Tiers[10].free = { type = "egg",   eggName = "Basic Egg", amount = 3 }
Tiers[20].free = { type = "gems",  amount = 100 }
Tiers[30].free = { type = "egg",   eggName = "Forest Egg", amount = 2 }
Tiers[40].free = { type = "gems",  amount = 250 }
Tiers[50].free = { type = "pet",   petName = "Wolf" }

-- Premium track (799 Robux): exclusive pet at tier 50 = collector bait
Tiers[1].premium  = { type = "gems",  amount = 100 }
Tiers[5].premium  = { type = "boost", boostType = "Boost_2xCoins_15m" }
Tiers[10].premium = { type = "egg",   eggName = "Mystic Egg", amount = 1 }
Tiers[15].premium = { type = "gems",  amount = 500 }
Tiers[20].premium = { type = "egg",   eggName = "Mystic Egg", amount = 3 }
Tiers[25].premium = { type = "pet",   petName = "Tiger" }
Tiers[30].premium = { type = "gems",  amount = 1000 }
Tiers[35].premium = { type = "egg",   eggName = "Celestial Egg", amount = 1 }
Tiers[40].premium = { type = "pet",   petName = "Phoenix" }
Tiers[45].premium = { type = "egg",   eggName = "Celestial Egg", amount = 3 }
Tiers[50].premium = { type = "pet",   petName = "Cosmic Whale" }  -- season-exclusive

return {
    Tiers = Tiers,
    XPSources = {
        click       = 1,
        hatch       = 25,
        rebirth     = 500,
        dailyLogin  = 100,
        dailyQuest  = 250,
    },
}
