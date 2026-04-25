--[[
    Init.client.lua
    Builds the entire UI in code so this project ships standalone (no .rbxm needed).
    Wires controllers to the Remotes.
]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local RunService        = game:GetService("RunService")

local Remotes      = require(ReplicatedStorage.Remotes)
local Format       = require(ReplicatedStorage.Modules.FormatNumber)
local PetData      = require(ReplicatedStorage.Modules.PetData)
local Config       = require(ReplicatedStorage.Modules.Config)
local GamePassData = require(ReplicatedStorage.Modules.GamePassData)
local ProductData  = require(ReplicatedStorage.Modules.ProductData)
local EggData      = require(ReplicatedStorage.Modules.EggData)

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local State = { data = nil }

-- ---------- UI builder helpers ----------
local function new(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    for _, child in ipairs(children or {}) do child.Parent = inst end
    return inst
end

local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }) end
local function pad(n)
    return new("UIPadding", {
        PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n),
        PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n),
    })
end

-- ---------- Root ScreenGui ----------
local screen = new("ScreenGui", {
    Name = "Main",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    Parent = playerGui,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

-- Top HUD: coins + gems + rebirths
local hud = new("Frame", {
    Name = "HUD",
    Size = UDim2.new(0, 360, 0, 56),
    Position = UDim2.new(0.5, -180, 0, 12),
    BackgroundColor3 = Color3.fromRGB(20, 20, 30),
    BackgroundTransparency = 0.2,
    Parent = screen,
}, { corner(12) })

local coinLabel = new("TextLabel", {
    Name = "Coins", Size = UDim2.new(0.4, 0, 1, 0), Position = UDim2.fromScale(0, 0),
    BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(255, 220, 80),
    Font = Enum.Font.GothamBold, TextSize = 22, Text = "0",
    Parent = hud,
})
local gemLabel = new("TextLabel", {
    Name = "Gems", Size = UDim2.new(0.3, 0, 1, 0), Position = UDim2.fromScale(0.4, 0),
    BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(120, 220, 255),
    Font = Enum.Font.GothamBold, TextSize = 22, Text = "0",
    Parent = hud,
})
local rebirthLabel = new("TextLabel", {
    Name = "Rebirths", Size = UDim2.new(0.3, 0, 1, 0), Position = UDim2.fromScale(0.7, 0),
    BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(255, 140, 220),
    Font = Enum.Font.GothamBold, TextSize = 20, Text = "R 0",
    Parent = hud,
})

-- Big click button (center-bottom)
local clickBtn = new("TextButton", {
    Name = "ClickButton",
    Size = UDim2.new(0, 220, 0, 220),
    Position = UDim2.new(0.5, -110, 1, -260),
    BackgroundColor3 = Color3.fromRGB(255, 200, 50),
    Font = Enum.Font.GothamBlack, TextSize = 36,
    Text = "TAP!", TextColor3 = Color3.fromRGB(40, 30, 0),
    AutoButtonColor = false,
    Parent = screen,
}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }), corner(110) })

-- Side buttons: Shop / Pets / Eggs / Battle Pass / Daily / Rebirth
local function makeSideButton(text, y, color, callback)
    local b = new("TextButton", {
        Size = UDim2.new(0, 120, 0, 48),
        Position = UDim2.new(0, 12, 0, y),
        BackgroundColor3 = color,
        Font = Enum.Font.GothamBold, TextSize = 18,
        Text = text, TextColor3 = Color3.new(1, 1, 1),
        AutoButtonColor = true,
        Parent = screen,
    }, { corner(10) })
    b.Activated:Connect(callback)
    return b
end

-- ---------- Modal panel base ----------
local activeModal
local function closeModal() if activeModal then activeModal:Destroy(); activeModal = nil end end

local function makeModal(title)
    closeModal()
    local backdrop = new("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.4, Text = "", AutoButtonColor = false,
        Parent = screen,
    })
    local panel = new("Frame", {
        Size = UDim2.new(0, 600, 0, 480),
        Position = UDim2.new(0.5, -300, 0.5, -240),
        BackgroundColor3 = Color3.fromRGB(30, 30, 45),
        Parent = backdrop,
    }, { corner(14), pad(16) })
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 36), Text = title,
        Font = Enum.Font.GothamBlack, TextSize = 26, TextColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1, Parent = panel,
    })
    new("TextButton", {
        Size = UDim2.new(0, 36, 0, 36), Position = UDim2.new(1, -36, 0, 0),
        Text = "X", Font = Enum.Font.GothamBlack, TextSize = 22,
        BackgroundColor3 = Color3.fromRGB(200, 50, 60), TextColor3 = Color3.new(1, 1, 1),
        Parent = panel,
    }, { corner(8) }).Activated:Connect(closeModal)
    activeModal = backdrop
    return panel
end

local function makeScrollList(parent)
    local sf = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -48), Position = UDim2.new(0, 0, 0, 48),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 6, CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = parent,
    })
    new("UIListLayout", {
        Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = sf,
    })
    return sf
end

-- ---------- Shop ----------
local function openShop()
    local panel = makeModal("Shop")
    local list = makeScrollList(panel)

    new("TextLabel", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1,
        Text = "Game Passes (one-time)", Font = Enum.Font.GothamBold, TextSize = 18,
        TextColor3 = Color3.fromRGB(255, 220, 80), TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 0, Parent = list,
    })
    local order = 1
    for key, info in pairs(GamePassData) do
        local owned = State.data and State.data.gamePasses[key]
        local row = new("Frame", {
            Size = UDim2.new(1, -8, 0, 56), BackgroundColor3 = Color3.fromRGB(45, 45, 60),
            LayoutOrder = order, Parent = list,
        }, { corner(8), pad(8) })
        order += 1
        new("TextLabel", { Size = UDim2.new(0.6, 0, 1, 0), BackgroundTransparency = 1,
            Text = info.displayName, Font = Enum.Font.GothamBold, TextSize = 16,
            TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
            Parent = row })
        local btn = new("TextButton", { Size = UDim2.new(0, 140, 1, -8),
            Position = UDim2.new(1, -140, 0, 4),
            BackgroundColor3 = owned and Color3.fromRGB(80, 80, 90) or Color3.fromRGB(70, 200, 90),
            Text = owned and "OWNED" or ("R$ " .. info.priceRobux),
            Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.new(1, 1, 1),
            Parent = row }, { corner(8) })
        if not owned then
            btn.Activated:Connect(function() Remotes.BuyGamePass:FireServer(key) end)
        end
    end

    new("TextLabel", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1,
        Text = "Gems & Boosts (consumable)", Font = Enum.Font.GothamBold, TextSize = 18,
        TextColor3 = Color3.fromRGB(120, 220, 255), TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order, Parent = list })
    order += 1
    for key, info in pairs(ProductData) do
        local row = new("Frame", { Size = UDim2.new(1, -8, 0, 56),
            BackgroundColor3 = Color3.fromRGB(45, 45, 60), LayoutOrder = order, Parent = list,
        }, { corner(8), pad(8) })
        order += 1
        local label = info.label or key
        if info.bonus then label = label .. "  " .. info.bonus end
        if info.popular then label = label .. "  [POPULAR]" end
        if info.best then label = label .. "  [BEST VALUE]" end
        new("TextLabel", { Size = UDim2.new(0.6, 0, 1, 0), BackgroundTransparency = 1,
            Text = label, Font = Enum.Font.GothamBold, TextSize = 16,
            TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
            Parent = row })
        local btn = new("TextButton", { Size = UDim2.new(0, 140, 1, -8),
            Position = UDim2.new(1, -140, 0, 4),
            BackgroundColor3 = Color3.fromRGB(70, 140, 220),
            Text = "R$ " .. info.priceRobux,
            Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.new(1, 1, 1),
            Parent = row }, { corner(8) })
        btn.Activated:Connect(function() Remotes.BuyProduct:FireServer(key) end)
    end
end

-- ---------- Eggs ----------
local function openEggs()
    local panel = makeModal("Hatch Eggs")
    local list = makeScrollList(panel)
    local order = 1
    for name, egg in pairs(EggData.Eggs) do
        local row = new("Frame", { Size = UDim2.new(1, -8, 0, 64),
            BackgroundColor3 = Color3.fromRGB(45, 45, 60), LayoutOrder = order, Parent = list,
        }, { corner(8), pad(8) })
        order += 1
        local locked = State.data and State.data.rebirths < egg.unlockRebirth
        local price = egg.priceCoins and (Format.format(egg.priceCoins) .. " coins")
            or (egg.priceGems .. " gems")
        new("TextLabel", { Size = UDim2.new(0.6, 0, 1, 0), BackgroundTransparency = 1,
            Text = name .. "  •  " .. price ..
                   (locked and ("  (Rebirth " .. egg.unlockRebirth .. ")") or ""),
            Font = Enum.Font.GothamBold, TextSize = 16,
            TextColor3 = locked and Color3.fromRGB(150, 150, 150) or Color3.new(1, 1, 1),
            TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
        local btn = new("TextButton", { Size = UDim2.new(0, 140, 1, -8),
            Position = UDim2.new(1, -140, 0, 4),
            BackgroundColor3 = locked and Color3.fromRGB(80,80,90) or Color3.fromRGB(255, 200, 50),
            Text = locked and "LOCKED" or "HATCH",
            Font = Enum.Font.GothamBold, TextSize = 16,
            TextColor3 = Color3.fromRGB(40, 30, 0),
            Parent = row }, { corner(8) })
        if not locked then
            btn.Activated:Connect(function() Remotes.HatchEgg:FireServer(name) end)
        end
    end
end

-- ---------- Pets (inventory) ----------
local function openPets()
    local panel = makeModal("Pets")
    local list = makeScrollList(panel)
    local data = State.data; if not data then return end
    local order = 1
    for uid, pet in pairs(data.pets) do
        local def = PetData.Pets[pet.name]
        local equipped = false
        for _, e in ipairs(data.equipped) do if e == uid then equipped = true break end end
        local row = new("Frame", { Size = UDim2.new(1, -8, 0, 48),
            BackgroundColor3 = Color3.fromRGB(45, 45, 60), LayoutOrder = order, Parent = list,
        }, { corner(8), pad(8) })
        order += 1
        local rarityColor = def and PetData.RarityColors[def.rarity] or Color3.new(1,1,1)
        new("TextLabel", { Size = UDim2.new(0.7, 0, 1, 0), BackgroundTransparency = 1,
            Text = pet.name .. "  •  " .. (def and def.rarity or "?") ..
                   "  •  x" .. (def and def.multiplier or 1),
            Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = rarityColor,
            TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
        local btn = new("TextButton", { Size = UDim2.new(0, 110, 1, -8),
            Position = UDim2.new(1, -110, 0, 4),
            BackgroundColor3 = equipped and Color3.fromRGB(220, 80, 80) or Color3.fromRGB(80, 200, 100),
            Text = equipped and "UNEQUIP" or "EQUIP",
            Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.new(1,1,1),
            Parent = row }, { corner(8) })
        btn.Activated:Connect(function()
            if equipped then Remotes.UnequipPet:FireServer(uid)
            else Remotes.EquipPet:FireServer(uid) end
        end)
    end
end

-- ---------- Daily ----------
local function openDaily()
    local panel = makeModal("Daily Reward")
    local data = State.data
    local canClaim = data and (os.time() - (data.lastDailyAt or 0) >= 86400)
    new("TextLabel", { Size = UDim2.new(1, 0, 0, 60), Position = UDim2.new(0, 0, 0, 60),
        BackgroundTransparency = 1, Text = "Streak: " .. (data and data.dailyStreak or 0) .. " / 7",
        Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = Color3.new(1, 1, 1),
        Parent = panel })
    local btn = new("TextButton", { Size = UDim2.new(0, 200, 0, 60),
        Position = UDim2.new(0.5, -100, 0.5, 0),
        BackgroundColor3 = canClaim and Color3.fromRGB(80, 200, 100) or Color3.fromRGB(80,80,90),
        Text = canClaim and "CLAIM" or "Come back tomorrow",
        Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = Color3.new(1,1,1),
        Parent = panel }, { corner(10) })
    if canClaim then btn.Activated:Connect(function() Remotes.ClaimDaily:FireServer(); closeModal() end) end
end

-- ---------- Rebirth ----------
local function openRebirth()
    local panel = makeModal("Rebirth")
    local data = State.data; if not data then return end
    local cost = math.floor(Config.RebirthBaseCost * (Config.RebirthCostMultiplier ^ data.rebirths))
    new("TextLabel", { Size = UDim2.new(1, 0, 0, 100), Position = UDim2.new(0, 0, 0, 60),
        BackgroundTransparency = 1,
        Text = ("Cost: %s coins\nCurrent: R%d  (+%d%% earnings)\nAfter rebirth: R%d  (+%d%%)"):format(
            Format.format(cost), data.rebirths,
            math.floor(data.rebirths * Config.RebirthMultiplierGain * 100),
            data.rebirths + 1,
            math.floor((data.rebirths + 1) * Config.RebirthMultiplierGain * 100)
        ),
        Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = Color3.new(1, 1, 1),
        Parent = panel })
    local affordable = data.coins >= cost
    local btn = new("TextButton", { Size = UDim2.new(0, 220, 0, 60),
        Position = UDim2.new(0.5, -110, 1, -80),
        BackgroundColor3 = affordable and Color3.fromRGB(255, 100, 200) or Color3.fromRGB(80,80,90),
        Text = affordable and "REBIRTH" or "Not enough coins",
        Font = Enum.Font.GothamBold, TextSize = 20, TextColor3 = Color3.new(1,1,1),
        Parent = panel }, { corner(10) })
    if affordable then btn.Activated:Connect(function() Remotes.Rebirth:FireServer(); closeModal() end) end
end

makeSideButton("Shop",        80,  Color3.fromRGB(70, 140, 220), openShop)
makeSideButton("Eggs",        140, Color3.fromRGB(255, 200, 50), openEggs)
makeSideButton("Pets",        200, Color3.fromRGB(80, 200, 100), openPets)
makeSideButton("Daily",       260, Color3.fromRGB(220, 120, 80), openDaily)
makeSideButton("Rebirth",     320, Color3.fromRGB(255, 100, 200), openRebirth)

-- ---------- Click handler (predicted) ----------
local function fireClick()
    Remotes.Click:FireServer()
    -- Tiny pop animation for tactile feedback
    TweenService:Create(clickBtn, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = UDim2.new(0, 200, 0, 200) }):Play()
    task.delay(0.06, function()
        TweenService:Create(clickBtn, TweenInfo.new(0.08), { Size = UDim2.new(0, 220, 0, 220) }):Play()
    end)
end
clickBtn.Activated:Connect(fireClick)
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Space then fireClick() end
end)

-- Auto-clicker (Game Pass) — client predicts, server validates rate.
task.spawn(function()
    while true do
        task.wait(Config.AutoClickerInterval)
        if State.data and State.data.gamePasses["AutoClicker"] then
            Remotes.Click:FireServer()
        end
    end
end)

-- ---------- Data sync ----------
local function applyData(data)
    State.data = data
    coinLabel.Text    = "💰 " .. Format.format(data.coins or 0)
    gemLabel.Text     = "💎 " .. Format.format(data.gems or 0)
    rebirthLabel.Text = "R " .. (data.rebirths or 0)
end

Remotes.DataUpdate.OnClientEvent:Connect(applyData)
local initial = Remotes.GetData:InvokeServer()
if initial then applyData(initial) end

-- Notifications
local toastFrame = new("Frame", { Size = UDim2.new(0, 360, 0, 0),
    Position = UDim2.new(0.5, -180, 0, 80),
    BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y,
    Parent = screen,
})
new("UIListLayout", { Padding = UDim.new(0, 6),
    HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = toastFrame })

Remotes.Notify.OnClientEvent:Connect(function(payload)
    local toast = new("TextLabel", { Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = payload.color or Color3.fromRGB(60, 60, 80),
        Text = payload.text, Font = Enum.Font.GothamBold, TextSize = 16,
        TextColor3 = Color3.new(1, 1, 1), Parent = toastFrame,
    }, { corner(8) })
    task.delay(4, function()
        TweenService:Create(toast, TweenInfo.new(0.4), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
        task.wait(0.5); toast:Destroy()
    end)
end)

Remotes.HatchResult.OnClientEvent:Connect(function(result)
    local color = PetData.RarityColors[result.rarity] or Color3.new(1, 1, 1)
    local toast = new("TextLabel", { Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = color,
        Text = "🥚 You hatched: " .. result.name .. " (" .. result.rarity .. ")!",
        Font = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = Color3.new(0, 0, 0),
        Parent = toastFrame }, { corner(8) })
    task.delay(4, function() toast:Destroy() end)
end)

print("[Client] UI ready.")
