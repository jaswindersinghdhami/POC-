--[[
    GamePassData.lua
    Game Passes are one-time purchases — but compound revenue as DAU grows.
    Replace the IDs with real Game Pass IDs from the Roblox Creator Dashboard.

    Pricing strategy: Roblox takes 30%. To net $X, list at ~ceil(X / 0.7).
    Robux→USD: 80 Robux ≈ $1 (DevEx). Price these to feel cheap individually
    but combine into a $50+ "complete the collection" upsell.
]]

local GamePasses = {
    ["2xCoins"] = {
        id = 0,                -- TODO: replace with real Game Pass ID
        priceRobux = 199,
        displayName = "2x Coins",
        description = "Permanently double all coin earnings.",
        icon = "rbxassetid://0",
    },
    ["2xGems"] = {
        id = 0,
        priceRobux = 299,
        displayName = "2x Gems",
        description = "Permanently double all gem earnings.",
        icon = "rbxassetid://0",
    },
    ["AutoClicker"] = {
        id = 0,
        priceRobux = 399,
        displayName = "Auto Clicker",
        description = "Click automatically. Stop tapping, start earning.",
        icon = "rbxassetid://0",
    },
    ["Lucky"] = {
        id = 0,
        priceRobux = 499,
        displayName = "Lucky",
        description = "2x Golden/Rainbow pet odds when hatching.",
        icon = "rbxassetid://0",
    },
    ["MoreEquipped"] = {
        id = 0,
        priceRobux = 599,
        displayName = "+3 Equipped Pets",
        description = "Equip up to 6 pets at once for stacked multipliers.",
        icon = "rbxassetid://0",
    },
    ["VIP"] = {
        id = 0,
        priceRobux = 999,
        displayName = "VIP",
        description = "Exclusive chat tag, VIP area, daily 100 gem bonus.",
        icon = "rbxassetid://0",
    },
}

return GamePasses
