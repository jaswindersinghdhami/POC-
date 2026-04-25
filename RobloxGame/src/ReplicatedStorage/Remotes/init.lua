--[[
    Remotes/init.lua
    Creates RemoteEvents/RemoteFunctions on first require, returns a table.
    Both server and client require this so names stay synced.
]]

local Remotes = {}

local EVENTS = {
    "Click",            -- C→S: player clicked
    "HatchEgg",         -- C→S: { eggName }
    "EquipPet",         -- C→S: { petUid }
    "UnequipPet",       -- C→S: { petUid }
    "Rebirth",          -- C→S: confirm rebirth
    "ClaimDaily",       -- C→S
    "ClaimBattlePass",  -- C→S: { tier, track }
    "BuyGamePass",      -- C→S: prompt purchase
    "BuyProduct",       -- C→S: prompt purchase
    "DataUpdate",       -- S→C: pushed snapshot of player state
    "Notify",           -- S→C: { text, color }
    "HatchResult",      -- S→C: { petName, rarity, isVariant }
}

local FUNCTIONS = {
    "GetData",          -- C→S→C: initial state
    "GetShopInfo",      -- C→S→C: prices/IDs
}

local container = Instance.new("Folder")
container.Name = "_Remotes"
container.Parent = script

for _, name in ipairs(EVENTS) do
    local r = Instance.new("RemoteEvent")
    r.Name = name
    r.Parent = container
    Remotes[name] = r
end

for _, name in ipairs(FUNCTIONS) do
    local r = Instance.new("RemoteFunction")
    r.Name = name
    r.Parent = container
    Remotes[name] = r
end

return Remotes
