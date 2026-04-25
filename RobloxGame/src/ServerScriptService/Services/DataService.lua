--[[
    DataService.lua
    Player save data with retry-on-fail loading and session locking.
    For production, swap in ProfileService (loleris) — this is a working
    pattern but ProfileService handles edge cases (BindToClose, session
    migration, reconciliation) more robustly.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players          = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Modules.Config)

local store = DataStoreService:GetDataStore(Config.DataStoreName)

local DataService = {}
local cache = {}      -- userId -> data table
local locks = {}      -- userId -> boolean (saving)

local DEFAULT = {
    coins        = 0,
    gems         = 0,
    rebirths     = 0,
    totalClicks  = 0,
    pets         = {},        -- { [uid] = { name, isVariant } }
    equipped     = {},        -- list of uids
    gamePasses   = {},        -- { [passKey] = true }
    boosts       = {},        -- { [boostType] = expiresAtUnix }
    dailyStreak  = 0,
    lastDailyAt  = 0,
    battlePass   = {
        season    = 1,
        xp        = 0,
        premium   = false,
        claimedFree    = {},
        claimedPremium = {},
    },
    stats = {
        robuxSpent = 0,
        joinedAt   = 0,
        lastSave   = 0,
    },
}

local function deepCopy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = deepCopy(v) end
    return out
end

local function reconcile(saved, default)
    -- Add any keys present in default but missing in saved (forward compat).
    for k, v in pairs(default) do
        if saved[k] == nil then
            saved[k] = deepCopy(v)
        elseif type(v) == "table" and type(saved[k]) == "table" then
            reconcile(saved[k], v)
        end
    end
    return saved
end

function DataService:Load(player)
    local key = "u_" .. player.UserId
    local data
    local attempts = 0
    while attempts < 5 do
        attempts += 1
        local ok, result = pcall(function() return store:GetAsync(key) end)
        if ok then
            data = result or deepCopy(DEFAULT)
            break
        end
        warn("[DataService] Load failed for", player.Name, "attempt", attempts, result)
        task.wait(2 ^ attempts)
    end
    if not data then
        -- Refuse to overwrite real data with defaults; kick player.
        player:Kick("Could not load your save data. Please rejoin.")
        return nil
    end
    data = reconcile(data, DEFAULT)
    if data.stats.joinedAt == 0 then data.stats.joinedAt = os.time() end
    cache[player.UserId] = data
    return data
end

function DataService:Get(player)
    return cache[player.UserId]
end

function DataService:Save(player)
    local data = cache[player.UserId]
    if not data then return end
    if locks[player.UserId] then return end
    locks[player.UserId] = true
    data.stats.lastSave = os.time()
    local key = "u_" .. player.UserId
    local attempts = 0
    while attempts < 5 do
        attempts += 1
        local ok, err = pcall(function() store:SetAsync(key, data) end)
        if ok then break end
        warn("[DataService] Save failed for", player.Name, "attempt", attempts, err)
        task.wait(2 ^ attempts)
    end
    locks[player.UserId] = false
end

function DataService:Release(player)
    self:Save(player)
    cache[player.UserId] = nil
end

-- Periodic autosave
task.spawn(function()
    while true do
        task.wait(Config.AutoSaveInterval)
        for _, player in ipairs(Players:GetPlayers()) do
            DataService:Save(player)
        end
    end
end)

-- Save on shutdown
game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(function() DataService:Save(player) end)
    end
    task.wait(5)  -- give saves a chance to complete
end)

return DataService
