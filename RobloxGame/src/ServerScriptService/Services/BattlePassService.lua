--[[
    BattlePassService.lua
    Awards XP, lets players claim rewards. Premium track requires data.battlePass.premium.
    Season rollover wipes XP/claimed and bumps season number.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config         = require(ReplicatedStorage.Modules.Config)
local BPData         = require(ReplicatedStorage.Modules.BattlePassData)
local DataService    = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)

local BattlePassService = {}

function BattlePassService:CurrentTier(data)
    local total = 0
    for tier, def in ipairs(BPData.Tiers) do
        total += def.xpRequired
        if data.battlePass.xp < total then return tier - 1 end
    end
    return #BPData.Tiers
end

function BattlePassService:AddXP(player, source)
    local data = DataService:Get(player); if not data then return end
    local amount = BPData.XPSources[source] or 0
    if amount == 0 then return end
    data.battlePass.xp += amount
end

local function grantReward(player, reward)
    if not reward then return end
    if reward.type == "coins" then
        EconomyService:AddCoins(player, reward.amount)
    elseif reward.type == "gems" then
        EconomyService:AddGems(player, reward.amount)
    elseif reward.type == "egg" then
        -- Grant free hatches by giving the gem cost (simpler than queueing eggs)
        -- In production you'd track owed-hatches; this works for MVP.
        local EggData = require(ReplicatedStorage.Modules.EggData)
        local egg = EggData.Eggs[reward.eggName]
        if egg and egg.priceGems then
            EconomyService:AddGems(player, egg.priceGems * (reward.amount or 1))
        elseif egg and egg.priceCoins then
            EconomyService:AddCoins(player, egg.priceCoins * (reward.amount or 1))
        end
    elseif reward.type == "pet" then
        local HttpService = game:GetService("HttpService")
        local data = DataService:Get(player)
        local uid = HttpService:GenerateGUID(false)
        data.pets[uid] = { name = reward.petName, isVariant = false }
    elseif reward.type == "boost" then
        local ProductService = require(script.Parent.ProductService)
        local ProductData    = require(ReplicatedStorage.Modules.ProductData)
        local info = ProductData[reward.boostType]
        if info then ProductService:Grant(player, reward.boostType, info) end
    end
end

function BattlePassService:Claim(player, tier, track)
    local data = DataService:Get(player); if not data then return false end
    local current = self:CurrentTier(data)
    if tier > current then return false end
    local def = BPData.Tiers[tier]; if not def then return false end

    local claimedSet = track == "premium" and data.battlePass.claimedPremium or data.battlePass.claimedFree
    if claimedSet[tostring(tier)] then return false end
    if track == "premium" and not data.battlePass.premium then return false end

    grantReward(player, track == "premium" and def.premium or def.free)
    claimedSet[tostring(tier)] = true
    return true
end

-- Season rollover (in production: store season start in DataStore key & compare)
function BattlePassService:CheckSeasonRollover(player)
    local data = DataService:Get(player); if not data then return end
    local seasonLen = Config.SeasonLengthDays * 86400
    local now = os.time()
    if not data.battlePass.startedAt then
        data.battlePass.startedAt = now
        return
    end
    if now - data.battlePass.startedAt >= seasonLen then
        data.battlePass.season += 1
        data.battlePass.xp = 0
        data.battlePass.premium = false
        data.battlePass.claimedFree = {}
        data.battlePass.claimedPremium = {}
        data.battlePass.startedAt = now
    end
end

return BattlePassService
