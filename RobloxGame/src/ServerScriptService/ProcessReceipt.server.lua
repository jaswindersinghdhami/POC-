--[[
    ProcessReceipt.server.lua
    CRITICAL: This is the only place we may grant Developer Product purchases.
    Returning Granted commits the Robux. Returning anything else lets Roblox
    re-issue the receipt later (so transient failures retry safely).

    Idempotency: store processed PurchaseId in a DataStore so we never grant twice.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local DataStoreService   = game:GetService("DataStoreService")
local Players            = game:GetService("Players")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")

local ProductService   = require(script.Parent.Services.ProductService)
local AnalyticsService = require(script.Parent.Services.AnalyticsService)
local ProductData      = require(ReplicatedStorage.Modules.ProductData)

local receiptStore = DataStoreService:GetDataStore("ProcessedReceipts_v1")

local function alreadyProcessed(purchaseId)
    local ok, val = pcall(function() return receiptStore:GetAsync(purchaseId) end)
    return ok and val ~= nil
end

local function markProcessed(purchaseId)
    local ok, err = pcall(function()
        receiptStore:SetAsync(purchaseId, true)
    end)
    if not ok then warn("[Receipt] mark failed:", err) end
end

local function productInfoById(id)
    for _, info in pairs(ProductData) do
        if info.id == id then return info end
    end
    return nil
end

MarketplaceService.ProcessReceipt = function(receiptInfo)
    local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
    if not player then
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end

    if alreadyProcessed(receiptInfo.PurchaseId) then
        return Enum.ProductPurchaseDecision.PurchaseGranted
    end

    local granted = ProductService:GrantById(player, receiptInfo.ProductId)
    if not granted then
        warn("[Receipt] unknown product:", receiptInfo.ProductId)
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end

    markProcessed(receiptInfo.PurchaseId)

    local info = productInfoById(receiptInfo.ProductId)
    AnalyticsService:Log(player, "product_purchase", {
        productId  = receiptInfo.ProductId,
        priceRobux = info and info.priceRobux or 0,
        currency   = receiptInfo.CurrencySpent,
    })

    return Enum.ProductPurchaseDecision.PurchaseGranted
end
