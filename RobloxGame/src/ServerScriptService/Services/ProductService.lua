--[[
    ProductService.lua
    Grants benefits when a Developer Product receipt clears.
    The actual MarketplaceService.ProcessReceipt callback lives in
    ProcessReceipt.server.lua (must be set exactly once and globally).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProductData      = require(ReplicatedStorage.Modules.ProductData)
local DataService      = require(script.Parent.DataService)
local EconomyService   = require(script.Parent.EconomyService)
local RebirthService   = require(script.Parent.RebirthService)

local ProductService = {}

local function productByid(id)
    for key, info in pairs(ProductData) do
        if info.id == id then return key, info end
    end
    return nil, nil
end

function ProductService:GrantById(player, productId)
    local key, info = productByid(productId)
    if not key then return false end
    return self:Grant(player, key, info)
end

function ProductService:Grant(player, key, info)
    local data = DataService:Get(player); if not data then return false end

    if info.gems then
        EconomyService:AddGems(player, info.gems)
    elseif info.coins then
        EconomyService:AddCoins(player, info.coins)
    elseif info.type == "coins" or info.type == "lucky" then
        -- Boost
        local now = os.time()
        local existing = data.boosts[key] or now
        data.boosts[key] = math.max(existing, now) + info.duration
    elseif info.type == "rebirth" then
        RebirthService:Force(player)
    elseif info.type == "battlepass" then
        data.battlePass.premium = true
    elseif info.type == "battlepass_tiers" then
        local BattlePassData = require(ReplicatedStorage.Modules.BattlePassData)
        local xpPerTier = 100  -- approx; actual XP is variable per tier
        data.battlePass.xp += xpPerTier * info.tiers
    else
        return false
    end

    data.stats.robuxSpent += info.priceRobux
    return true
end

return ProductService
