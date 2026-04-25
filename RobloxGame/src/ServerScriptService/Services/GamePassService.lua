--[[
    GamePassService.lua
    Verifies ownership on join + on PromptGamePassPurchaseFinished.
    Game Pass ownership lives on Roblox; we mirror it into player data for fast access.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")

local GamePassData = require(ReplicatedStorage.Modules.GamePassData)
local DataService  = require(script.Parent.DataService)

local GamePassService = {}

local function passByid(id)
    for key, info in pairs(GamePassData) do
        if info.id == id then return key, info end
    end
    return nil, nil
end

function GamePassService:VerifyAll(player)
    local data = DataService:Get(player); if not data then return end
    for key, info in pairs(GamePassData) do
        if info.id and info.id ~= 0 then
            local ok, owns = pcall(function()
                return MarketplaceService:UserOwnsGamePassAsync(player.UserId, info.id)
            end)
            if ok and owns then
                data.gamePasses[key] = true
            end
        end
    end
end

function GamePassService:OnPurchased(player, gamePassId, wasPurchased)
    if not wasPurchased then return end
    local key, info = passByid(gamePassId)
    if not key then return end
    local data = DataService:Get(player); if not data then return end
    data.gamePasses[key] = true
    data.stats.robuxSpent += info.priceRobux
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id, purchased)
    GamePassService:OnPurchased(player, id, purchased)
end)

return GamePassService
