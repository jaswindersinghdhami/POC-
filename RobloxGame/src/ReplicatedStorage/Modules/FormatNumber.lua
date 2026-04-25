--[[
    FormatNumber.lua
    Big numbers feel good. 1234567 → "1.23M".
]]

local SUFFIXES = {
    "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc",
}

local function format(n)
    if n == nil then return "0" end
    if n < 1000 then
        return tostring(math.floor(n))
    end
    local idx = math.floor(math.log(n, 1000))
    idx = math.min(idx, #SUFFIXES - 1)
    local val = n / (1000 ^ idx)
    return string.format("%.2f%s", val, SUFFIXES[idx + 1])
end

return { format = format }
