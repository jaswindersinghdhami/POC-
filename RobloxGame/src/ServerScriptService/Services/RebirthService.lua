--[[
    RebirthService.lua
    The prestige loop. Wipes coins (not pets/gems), grants permanent multiplier,
    unlocks higher-tier eggs. The cost curve is the main lever for InstantRebirth
    Developer Product sales.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config        = require(ReplicatedStorage.Modules.Config)
local DataService   = require(script.Parent.DataService)

local RebirthService = {}

function RebirthService:CostFor(rebirths)
    return math.floor(Config.RebirthBaseCost * (Config.RebirthCostMultiplier ^ rebirths))
end

function RebirthService:Perform(player)
    local data = DataService:Get(player); if not data then return false end
    local cost = self:CostFor(data.rebirths)
    if data.coins < cost then return false end
    data.coins = 0
    data.rebirths += 1
    return true
end

function RebirthService:Force(player)
    -- Used by InstantRebirth developer product (skips coin requirement)
    local data = DataService:Get(player); if not data then return false end
    data.coins = 0
    data.rebirths += 1
    return true
end

return RebirthService
