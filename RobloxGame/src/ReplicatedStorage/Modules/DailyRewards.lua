--[[
    DailyRewards.lua
    7-day login streak. Day 7 is huge to drive D7 retention (LTV's biggest lever).
    Streak resets if player misses > Config.DailyStreakResetHours.
]]

return {
    [1] = { type = "coins",  amount = 500 },
    [2] = { type = "gems",   amount = 25 },
    [3] = { type = "coins",  amount = 2500 },
    [4] = { type = "egg",    eggName = "Basic Egg", amount = 5 },
    [5] = { type = "gems",   amount = 100 },
    [6] = { type = "boost",  boostType = "Boost_2xCoins_15m" },
    [7] = { type = "pet",    petName = "Fox" },        -- big payoff → drives D7 retention
}
