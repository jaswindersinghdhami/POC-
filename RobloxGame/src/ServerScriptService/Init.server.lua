--[[
    Init.server.lua
    Wires every server service to the right Remote and Player event.
]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")

local Remotes = require(ReplicatedStorage.Remotes)

local DataService        = require(script.Parent.Services.DataService)
local EconomyService     = require(script.Parent.Services.EconomyService)
local PetService         = require(script.Parent.Services.PetService)
local RebirthService     = require(script.Parent.Services.RebirthService)
local GamePassService    = require(script.Parent.Services.GamePassService)
local BattlePassService  = require(script.Parent.Services.BattlePassService)
local DailyRewardService = require(script.Parent.Services.DailyRewardService)
local AnalyticsService   = require(script.Parent.Services.AnalyticsService)

local Config             = require(ReplicatedStorage.Modules.Config)
local GamePassData       = require(ReplicatedStorage.Modules.GamePassData)
local ProductData        = require(ReplicatedStorage.Modules.ProductData)

-- Throttling: prevent click-spam exploits
local clickBudget = {}  -- userId -> { tokens, lastRefill }
local CLICK_RATE  = 25  -- max clicks per second
local function allowClick(userId)
    local b = clickBudget[userId]
    local now = os.clock()
    if not b then
        b = { tokens = CLICK_RATE, lastRefill = now }
        clickBudget[userId] = b
    end
    local elapsed = now - b.lastRefill
    b.tokens = math.min(CLICK_RATE, b.tokens + elapsed * CLICK_RATE)
    b.lastRefill = now
    if b.tokens < 1 then return false end
    b.tokens -= 1
    return true
end

-- Push a fresh data snapshot to a single client
local function pushData(player)
    local data = DataService:Get(player)
    if data then Remotes.DataUpdate:FireClient(player, data) end
end

-- ---------- Player join / leave ----------
local function onJoin(player)
    local data = DataService:Load(player)
    if not data then return end

    GamePassService:VerifyAll(player)
    BattlePassService:CheckSeasonRollover(player)

    -- Offline earnings (trickle-in retention nudge)
    if data.stats.lastSave and data.stats.lastSave > 0 then
        local elapsed = math.min(os.time() - data.stats.lastSave, Config.MaxOfflineHours * 3600)
        if elapsed > 0 then
            local rate = EconomyService:GetClickValue(player) * (1 / Config.AutoClickerInterval) * Config.OfflineEarningRate
            local earned = math.floor(rate * elapsed)
            EconomyService:AddCoins(player, earned)
            Remotes.Notify:FireClient(player, { text = ("Welcome back! Earned %d coins offline."):format(earned), color = Color3.fromRGB(80, 220, 120) })
        end
    end

    AnalyticsService:Log(player, "session_start", { rebirths = data.rebirths })
    pushData(player)
end

Players.PlayerAdded:Connect(onJoin)
Players.PlayerRemoving:Connect(function(player)
    AnalyticsService:Log(player, "session_end", {
        clicks = DataService:Get(player) and DataService:Get(player).totalClicks or 0,
    })
    DataService:Release(player)
    clickBudget[player.UserId] = nil
end)

-- ---------- Remote handlers ----------
Remotes.GetData.OnServerInvoke = function(player)
    return DataService:Get(player)
end

Remotes.GetShopInfo.OnServerInvoke = function()
    return { gamePasses = GamePassData, products = ProductData }
end

Remotes.Click.OnServerEvent:Connect(function(player)
    if not allowClick(player.UserId) then return end
    EconomyService:Click(player)
    BattlePassService:AddXP(player, "click")
    -- Don't push data on every click; client predicts. Push every ~30 ticks.
    local data = DataService:Get(player)
    if data and data.totalClicks % 30 == 0 then pushData(player) end
end)

Remotes.HatchEgg.OnServerEvent:Connect(function(player, eggName)
    if type(eggName) ~= "string" then return end
    local result = PetService:Hatch(player, eggName)
    if result then
        Remotes.HatchResult:FireClient(player, result)
        BattlePassService:AddXP(player, "hatch")
        AnalyticsService:Log(player, "egg_hatched", { egg = eggName, pet = result.name, variant = result.isVariant })
        pushData(player)
    end
end)

Remotes.EquipPet.OnServerEvent:Connect(function(player, uid)
    if type(uid) ~= "string" then return end
    if PetService:Equip(player, uid) then pushData(player) end
end)

Remotes.UnequipPet.OnServerEvent:Connect(function(player, uid)
    if type(uid) ~= "string" then return end
    if PetService:Unequip(player, uid) then pushData(player) end
end)

Remotes.Rebirth.OnServerEvent:Connect(function(player)
    if RebirthService:Perform(player) then
        BattlePassService:AddXP(player, "rebirth")
        AnalyticsService:Log(player, "rebirth_complete", { rebirths = DataService:Get(player).rebirths })
        Remotes.Notify:FireClient(player, { text = "Rebirth complete!", color = Color3.fromRGB(255, 200, 60) })
        pushData(player)
    else
        Remotes.Notify:FireClient(player, { text = "Not enough coins to rebirth.", color = Color3.fromRGB(255, 80, 80) })
    end
end)

Remotes.ClaimDaily.OnServerEvent:Connect(function(player)
    if DailyRewardService:Claim(player) then
        AnalyticsService:Log(player, "daily_streak_claim", { streak = DataService:Get(player).dailyStreak })
        pushData(player)
    end
end)

Remotes.ClaimBattlePass.OnServerEvent:Connect(function(player, tier, track)
    if type(tier) ~= "number" or (track ~= "free" and track ~= "premium") then return end
    if BattlePassService:Claim(player, tier, track) then pushData(player) end
end)

Remotes.BuyGamePass.OnServerEvent:Connect(function(player, key)
    local info = GamePassData[key]
    if info and info.id and info.id ~= 0 then
        MarketplaceService:PromptGamePassPurchase(player, info.id)
    end
end)

Remotes.BuyProduct.OnServerEvent:Connect(function(player, key)
    local info = ProductData[key]
    if info and info.id and info.id ~= 0 then
        MarketplaceService:PromptProductPurchase(player, info.id)
    end
end)

print("[Server] Pet Clicker Tycoon initialized.")
