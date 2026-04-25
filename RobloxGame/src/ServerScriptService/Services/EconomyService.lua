--[[
    EconomyService.lua
    Single source of truth for currency mutations. NEVER trust the client.
    All multipliers (rebirth, pets, game passes, boosts) calculated server-side.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config       = require(ReplicatedStorage.Modules.Config)
local PetData      = require(ReplicatedStorage.Modules.PetData)
local DataService  = require(script.Parent.DataService)

local EconomyService = {}

local function clamp(n, max) return math.min(n, max) end

function EconomyService:GetClickValue(player)
    local data = DataService:Get(player)
    if not data then return 0 end

    local base = Config.BaseCoinsPerClick
    local rebirthMul = 1 + (data.rebirths * Config.RebirthMultiplierGain)

    -- Pet multiplier (sum of equipped pets' contribution)
    local petMul = 1
    for _, uid in ipairs(data.equipped) do
        local pet = data.pets[uid]
        if pet then
            local def = PetData.Pets[pet.name]
            if def then
                petMul += def.multiplier * Config.PetCoinMultiplierBase
            end
        end
    end

    local gpMul = 1
    if data.gamePasses["2xCoins"] then gpMul *= 2 end
    if data.gamePasses["VIP"]      then gpMul *= 1.25 end

    local boostMul = 1
    local now = os.time()
    for boostType, expires in pairs(data.boosts) do
        if expires > now then
            local entry = require(ReplicatedStorage.Modules.ProductData)[boostType]
            if entry and entry.type == "coins" then
                boostMul *= entry.multiplier
            end
        end
    end

    return math.floor(base * rebirthMul * petMul * gpMul * boostMul)
end

function EconomyService:AddCoins(player, amount)
    local data = DataService:Get(player); if not data then return end
    data.coins = clamp(data.coins + amount, Config.MaxCoins)
end

function EconomyService:SpendCoins(player, amount)
    local data = DataService:Get(player); if not data then return false end
    if data.coins < amount then return false end
    data.coins -= amount
    return true
end

function EconomyService:AddGems(player, amount)
    local data = DataService:Get(player); if not data then return end
    if data.gamePasses["2xGems"] then amount *= 2 end
    data.gems = clamp(data.gems + amount, Config.MaxGems)
end

function EconomyService:SpendGems(player, amount)
    local data = DataService:Get(player); if not data then return false end
    if data.gems < amount then return false end
    data.gems -= amount
    return true
end

function EconomyService:Click(player)
    local data = DataService:Get(player); if not data then return end
    local value = self:GetClickValue(player)
    self:AddCoins(player, value)
    data.totalClicks += 1
    return value
end

return EconomyService
