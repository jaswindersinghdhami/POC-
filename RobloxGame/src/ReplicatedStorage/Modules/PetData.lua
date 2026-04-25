--[[
    PetData.lua
    Pet definitions. Higher rarity = bigger multiplier = whale bait.
    Gold/Rainbow variants are the long-tail grind that keeps whales paying for eggs.
]]

local Pets = {
    -- Common
    ["Doggo"]         = { rarity = "Common",    multiplier = 1.0,   icon = "rbxassetid://0" },
    ["Kitty"]         = { rarity = "Common",    multiplier = 1.1,   icon = "rbxassetid://0" },
    ["Bunny"]         = { rarity = "Common",    multiplier = 1.2,   icon = "rbxassetid://0" },

    -- Uncommon
    ["Fox"]           = { rarity = "Uncommon",  multiplier = 2.5,   icon = "rbxassetid://0" },
    ["Penguin"]       = { rarity = "Uncommon",  multiplier = 3.0,   icon = "rbxassetid://0" },

    -- Rare
    ["Wolf"]          = { rarity = "Rare",      multiplier = 7.5,   icon = "rbxassetid://0" },
    ["Tiger"]         = { rarity = "Rare",      multiplier = 9.0,   icon = "rbxassetid://0" },

    -- Epic
    ["Dragon"]        = { rarity = "Epic",      multiplier = 25,    icon = "rbxassetid://0" },
    ["Phoenix"]       = { rarity = "Epic",      multiplier = 30,    icon = "rbxassetid://0" },

    -- Legendary
    ["Griffin"]       = { rarity = "Legendary", multiplier = 100,   icon = "rbxassetid://0" },
    ["Hydra"]         = { rarity = "Legendary", multiplier = 125,   icon = "rbxassetid://0" },

    -- Mythical (gem-only / event)
    ["Cosmic Whale"]  = { rarity = "Mythical",  multiplier = 500,   icon = "rbxassetid://0" },
    ["Void Reaper"]   = { rarity = "Mythical",  multiplier = 750,   icon = "rbxassetid://0" },

    -- Variants (golden / rainbow) -- the whale grind
    ["Golden Doggo"]  = { rarity = "Golden",    multiplier = 5.0,   icon = "rbxassetid://0", variantOf = "Doggo" },
    ["Golden Dragon"] = { rarity = "Golden",    multiplier = 125,   icon = "rbxassetid://0", variantOf = "Dragon" },
    ["Rainbow Hydra"] = { rarity = "Rainbow",   multiplier = 1250,  icon = "rbxassetid://0", variantOf = "Hydra" },
}

local RarityColors = {
    Common    = Color3.fromRGB(180, 180, 180),
    Uncommon  = Color3.fromRGB(100, 220, 100),
    Rare      = Color3.fromRGB(80, 140, 255),
    Epic      = Color3.fromRGB(180, 80, 255),
    Legendary = Color3.fromRGB(255, 180, 30),
    Mythical  = Color3.fromRGB(255, 60, 120),
    Golden    = Color3.fromRGB(255, 215, 0),
    Rainbow   = Color3.fromRGB(255, 100, 200),
}

return {
    Pets = Pets,
    RarityColors = RarityColors,
}
