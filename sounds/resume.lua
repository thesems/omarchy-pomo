-- Seek once after loading; later loop iterations must still start at zero.
local offset = tonumber(mp.get_opt("pomo-start")) or 0
local applied = false
mp.register_event("file-loaded", function()
    if applied then return end
    applied = true
    if offset > 0 then mp.commandv("seek", offset, "absolute+exact") end
end)
