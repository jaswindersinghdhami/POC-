--[[
    DailyRewardService.lua
    Daily login streak. Resets if missed > Config.DailyStreakResetHours.
    D7 reward (Fox pet) is intentionally strong to drive 7-day retention.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config        = require(ReplicatedStorage.Modules.Config)
local DailyRewards  = require(ReplicatedStorage.Modules.DailyRewards)
local DataService   = require(script.Parent.DataService)
local BattlePassService = require(script.Parent.BattlePassService)
local HttpService   = game:GetService("HttpService")

local DailyRewardService = {}

local function grant(player, reward)
    local data = DataService:Get(player)
    local EconomyService = require(script.Parent.EconomyService)
    if reward.type == "coins" then EconomyService:AddCoins(player, reward.amount)
    elseif reward.type == "gems"  then EconomyService:AddGems(player,  reward.amount)
    elseif reward.type == "pet"   then
        local uid = HttpService:GenerateGUID(false)
        data.pets[uid] = { name = reward.petName, isVariant = false }
    elseif reward.type == "boost" then
        local ProductService = require(script.Parent.ProductService)
        local ProductData    = require(ReplicatedStorage.Modules.ProductData)
        ProductService:Grant(player, reward.boostType, ProductData[reward.boostType])
    elseif reward.type == "egg" then
        local EggData = require(ReplicatedStorage.Modules.EggData)
        local egg = EggData.Eggs[reward.eggName]
        if egg and egg.priceGems then EconomyService:AddGems(player, egg.priceGems * reward.amount)
        elseif egg and egg.priceCoins then EconomyService:AddCoins(player, egg.priceCoins * reward.amount) end
    end
end

function DailyRewardService:CanClaim(player)
    local data = DataService:Get(player); if not data then return false end
    local now = os.time()
    return now - data.lastDailyAt >= 86400
end

function DailyRewardService:Claim(player)
    local data = DataService:Get(player); if not data then return false end
    local now = os.time()
    if now - data.lastDailyAt < 86400 then return false end

    -- Reset streak if expired
    if data.lastDailyAt > 0 and (now - data.lastDailyAt) > (Config.DailyStreakResetHours * 3600) then
        data.dailyStreak = 0
    end

    data.dailyStreak = (data.dailyStreak % 7) + 1
    data.lastDailyAt = now
    grant(player, DailyRewards[data.dailyStreak])
    BattlePassService:AddXP(player, "dailyLogin")
    return true
end

return DailyRewardService
