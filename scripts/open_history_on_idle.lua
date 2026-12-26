local mp = require("mp")

local function show_history()
    if mp.get_property_bool("idle-active", false) then
        mp.commandv("script-binding", "memo-history")
    end
end

-- Show history when returning to idle, and close it as soon as playback starts
mp.observe_property("idle-active", "bool", function(name, is_idle)
    if is_idle == true then
        mp.add_timeout(0.1, show_history)
    elseif is_idle == false then
        mp.commandv("script-message-to", "uosc", "close-menu", "memo-history")
        mp.commandv("script-message-to", "memo", "memo-clear")
    end
end)
