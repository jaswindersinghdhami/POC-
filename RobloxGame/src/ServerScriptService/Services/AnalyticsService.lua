--[[
    AnalyticsService.lua
    Lightweight event logging. In production, integrate PlayFab / GameAnalytics
    or pipe to your own ingest endpoint via HttpService.
    Track these events religiously — they're how you tune ARPDAU:
      - session_start (DAU)
      - first_purchase (conversion)
      - rebirth_complete (depth/retention)
      - egg_hatched (gacha engagement)
      - product_purchase (revenue)
      - daily_streak_claim (retention)
]]

local AnalyticsService = {}

function AnalyticsService:Log(player, event, payload)
    -- Replace this print with a real analytics sink.
    payload = payload or {}
    payload.userId  = player and player.UserId or 0
    payload.userName = player and player.Name or "system"
    payload.event   = event
    payload.ts      = os.time()
    print("[ANALYTICS]", event, game:GetService("HttpService"):JSONEncode(payload))
end

return AnalyticsService
