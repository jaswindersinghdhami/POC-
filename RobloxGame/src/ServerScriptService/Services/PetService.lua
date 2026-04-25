--[[
    PetService.lua
    Egg hatching (gacha core), pet equip/unequip.
    Hatch result is computed server-side; client sees an animation only.
]]

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config      = require(ReplicatedStorage.Modules.Config)
local PetData     = require(ReplicatedStorage.Modules.PetData)
local EggData     = require(ReplicatedStorage.Modules.EggData)

local DataService    = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)

local PetService = {}

local function rollWeighted(drops)
    local total = 0
    for _, d in ipairs(drops) do total += d.weight end
    local roll = math.random() * total
    local acc = 0
    for _, d in ipairs(drops) do
        acc += d.weight
        if roll <= acc then return d.pet end
    end
    return drops[#drops].pet
end

local function rollVariant(luckyMul)
    local rainbow = EggData.VariantChance.Rainbow * luckyMul
    local golden  = EggData.VariantChance.Golden * luckyMul
    local r = math.random()
    if r < rainbow then return "Rainbow" end
    if r < rainbow + golden then return "Golden" end
    return nil
end

function PetService:Hatch(player, eggName)
    local data = DataService:Get(player); if not data then return nil end
    local egg = EggData.Eggs[eggName]
    if not egg then return nil end
    if data.rebirths < egg.unlockRebirth then return nil end

    -- Pay (coins take priority if both are set; gems-only eggs require gems)
    if egg.priceCoins then
        if not EconomyService:SpendCoins(player, egg.priceCoins) then return nil end
    elseif egg.priceGems then
        if not EconomyService:SpendGems(player, egg.priceGems) then return nil end
    end

    local petName = rollWeighted(egg.drops)

    local luckyMul = 1
    if data.gamePasses["Lucky"] then luckyMul *= 2 end
    local now = os.time()
    if data.boosts["Boost_Lucky_15m"] and data.boosts["Boost_Lucky_15m"] > now then
        luckyMul *= 3
    end
    local variant = rollVariant(luckyMul)

    local finalName = petName
    if variant == "Golden" then
        finalName = "Golden " .. petName
    elseif variant == "Rainbow" then
        finalName = "Rainbow " .. petName
    end
    -- Fall back to base pet if variant doesn't exist for that pet
    if not PetData.Pets[finalName] then finalName = petName end

    local uid = HttpService:GenerateGUID(false)
    data.pets[uid] = { name = finalName, isVariant = variant ~= nil }

    return { uid = uid, name = finalName, rarity = PetData.Pets[finalName].rarity, isVariant = variant ~= nil }
end

local function maxEquipped(data)
    if data.gamePasses["MoreEquipped"] or data.gamePasses["VIP"] then
        return Config.MaxEquippedPetsVIP
    end
    return Config.MaxEquippedPets
end

function PetService:Equip(player, uid)
    local data = DataService:Get(player); if not data then return false end
    if not data.pets[uid] then return false end
    for _, e in ipairs(data.equipped) do
        if e == uid then return false end  -- already equipped
    end
    if #data.equipped >= maxEquipped(data) then return false end
    table.insert(data.equipped, uid)
    return true
end

function PetService:Unequip(player, uid)
    local data = DataService:Get(player); if not data then return false end
    for i, e in ipairs(data.equipped) do
        if e == uid then
            table.remove(data.equipped, i)
            return true
        end
    end
    return false
end

return PetService
