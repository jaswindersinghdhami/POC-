--[[
    Config.lua
    Central tunable values. Tune these to optimize ARPDAU.
]]

local Config = {}

-- Core economy
Config.BaseCoinsPerClick      = 1
Config.AutoClickerInterval    = 0.5  -- seconds (Game Pass holders)
Config.MaxOfflineHours        = 8    -- offline earnings cap
Config.OfflineEarningRate     = 0.5  -- 50% of online rate while offline

-- Rebirth: prestige loop. Each rebirth multiplies all earnings.
Config.RebirthBaseCost        = 10000
Config.RebirthCostMultiplier  = 5      -- cost grows fast → drives Robux pressure
Config.RebirthMultiplierGain  = 0.25   -- +25% per rebirth

-- Pets: gacha core loop
Config.MaxEquippedPets        = 3      -- Game Pass increases this
Config.MaxEquippedPetsVIP     = 6
Config.PetCoinMultiplierBase  = 0.1    -- each pet adds 10% of its rarity tier

-- Daily reward streak (retention driver)
Config.DailyStreakResetHours  = 48     -- miss 2 days → reset

-- Battle pass season length (forces re-purchase)
Config.SeasonLengthDays       = 35
Config.BattlePassPremiumOnly  = false  -- false = free track + premium track

-- Currency caps (anti-exploit)
Config.MaxCoins               = 1e15
Config.MaxGems                = 1e9

-- DataStore
Config.DataStoreName          = "PlayerData_v3"  -- bump on schema change
Config.AutoSaveInterval       = 60               -- seconds

return Config
