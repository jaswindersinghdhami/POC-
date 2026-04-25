--[[
    EggData.lua
    Egg drop tables. Probabilities are the conversion lever:
      - First egg cheap → reduce friction
      - Mid eggs gem-only → push gem packs (Developer Products = recurring)
      - Mythical egg paid currency only → whale tier
    Tune drop rates carefully; they directly drive gem pack purchases.
]]

local Eggs = {
    ["Basic Egg"] = {
        priceCoins = 100,
        priceGems  = nil,
        unlockRebirth = 0,
        drops = {
            { pet = "Doggo",   weight = 50 },
            { pet = "Kitty",   weight = 35 },
            { pet = "Bunny",   weight = 14 },
            { pet = "Fox",     weight = 1 },  -- tease of next tier
        },
    },

    ["Forest Egg"] = {
        priceCoins = 5000,
        priceGems  = nil,
        unlockRebirth = 1,
        drops = {
            { pet = "Fox",      weight = 60 },
            { pet = "Penguin",  weight = 30 },
            { pet = "Wolf",     weight = 9 },
            { pet = "Tiger",    weight = 1 },
        },
    },

    ["Mystic Egg"] = {
        priceCoins = 250000,
        priceGems  = 50,           -- dual-currency: nudge toward gems
        unlockRebirth = 3,
        drops = {
            { pet = "Wolf",     weight = 50 },
            { pet = "Tiger",    weight = 30 },
            { pet = "Dragon",   weight = 18 },
            { pet = "Phoenix",  weight = 2 },
        },
    },

    ["Celestial Egg"] = {
        priceCoins = nil,
        priceGems  = 500,          -- gems-only → forces gem pack buys
        unlockRebirth = 7,
        drops = {
            { pet = "Dragon",   weight = 45 },
            { pet = "Phoenix",  weight = 35 },
            { pet = "Griffin",  weight = 17 },
            { pet = "Hydra",    weight = 3 },
        },
    },

    ["Void Egg"] = {                -- whale tier
        priceCoins = nil,
        priceGems  = 5000,
        unlockRebirth = 15,
        drops = {
            { pet = "Griffin",      weight = 50 },
            { pet = "Hydra",        weight = 35 },
            { pet = "Cosmic Whale", weight = 13 },
            { pet = "Void Reaper",  weight = 2 },
        },
    },
}

-- Variant chance: every hatch has a small chance to upgrade the rolled pet.
-- Doubled by Lucky game pass; tripled by Lucky Boost developer product.
local VariantChance = {
    Golden  = 0.01,    -- 1%
    Rainbow = 0.001,   -- 0.1%
}

return {
    Eggs = Eggs,
    VariantChance = VariantChance,
}
