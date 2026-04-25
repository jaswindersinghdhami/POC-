--[[
    ProductData.lua
    DEVELOPER PRODUCTS = the recurring revenue engine.
    Unlike Game Passes, these are CONSUMABLE — players can rebuy infinitely.
    Most $1M+ Roblox games earn 60-80% of revenue from gem packs + boosts.

    Replace `id` with real Developer Product IDs from Creator Dashboard.
]]

local Products = {
    -- GEM PACKS (the core whale loop)
    ["Gems_Small"]  = { id = 0, priceRobux = 99,   gems = 100,    label = "Handful of Gems" },
    ["Gems_Medium"] = { id = 0, priceRobux = 499,  gems = 600,    label = "Bag of Gems",      bonus = "+20%" },
    ["Gems_Large"]  = { id = 0, priceRobux = 999,  gems = 1400,   label = "Chest of Gems",    bonus = "+40%", popular = true },
    ["Gems_Mega"]   = { id = 0, priceRobux = 2499, gems = 4000,   label = "Vault of Gems",    bonus = "+60%" },
    ["Gems_Ultra"]  = { id = 0, priceRobux = 9999, gems = 20000,  label = "Galaxy of Gems",   bonus = "+100%", best = true },

    -- COIN PACKS (lower margin but accessibility)
    ["Coins_Small"] = { id = 0, priceRobux = 49,   coins = 5000 },
    ["Coins_Large"] = { id = 0, priceRobux = 299,  coins = 100000 },

    -- BOOSTS (consumable timed boosts — repeat purchase pressure)
    ["Boost_2xCoins_15m"] = { id = 0, priceRobux = 49,  duration = 900,  multiplier = 2, type = "coins" },
    ["Boost_3xCoins_30m"] = { id = 0, priceRobux = 149, duration = 1800, multiplier = 3, type = "coins" },
    ["Boost_Lucky_15m"]   = { id = 0, priceRobux = 99,  duration = 900,  multiplier = 3, type = "lucky" },

    -- INSTANT REBIRTH (skip the grind — premium shortcut)
    ["InstantRebirth"] = { id = 0, priceRobux = 199, type = "rebirth" },

    -- BATTLE PASS PREMIUM TRACK (resets every season → recurring)
    ["BattlePassPremium"] = { id = 0, priceRobux = 799, type = "battlepass" },
    ["BattlePassTier_5"]  = { id = 0, priceRobux = 199, type = "battlepass_tiers", tiers = 5 },
}

return Products
