local mp = require 'mp'

-- Seconds the key must stay down before playback speed changes
local HOLD_DELAY = 0.3
local RIGHT_HOLD_SPEED = 2
local LEFT_HOLD_SPEED = 0.5
local SEEK_SECONDS = 10

local function bind_arrow(key, name, hold_multiplier, seek_seconds)
    local hold_timer = nil
    local speed_before_hold = nil
    local clicks, last_click = 0, 0

    local function on_down()
        if hold_timer then
            hold_timer:kill()
        end
        hold_timer = mp.add_timeout(HOLD_DELAY, function()
            hold_timer = nil
            -- Changing speed does nothing while paused: let the release count as a normal press
            if mp.get_property_native("pause") then return end
            speed_before_hold = mp.get_property_number("speed", 1)
            local target = speed_before_hold * hold_multiplier
            mp.set_property_number("speed", target)
            mp.osd_message(string.format("%gx", target), 3600)
        end)
    end

    local function restore_hold()
        if hold_timer then
            hold_timer:kill()
            hold_timer = nil
        end
        if speed_before_hold then
            mp.set_property_number("speed", speed_before_hold)
            speed_before_hold = nil
            mp.osd_message("", 0)
            return true
        end
        return false
    end

    local function on_up()
        if restore_hold() then return end

        local now = mp.get_time()
        local window = mp.get_property_number("input-doubleclick-time", 300) / 1000
        clicks = (now - last_click <= window) and clicks + 1 or 1
        last_click = now

        if clicks < 2 then return end

        -- Every extra press after the second keeps seeking
        mp.commandv("seek", seek_seconds, "relative")
        mp.osd_message(string.format("%+ds", seek_seconds * (clicks - 1)), 1)
    end

    mp.add_key_binding(key, name, function(e)
        if e.event == "down" then
            on_down()
        elseif e.event == "up" or e.event == "press" then
            on_up()
        elseif e.event == "cancel" then
            restore_hold()
        end
    end, { complex = true })
end

bind_arrow("RIGHT", "arrow-right-hold-seek", RIGHT_HOLD_SPEED, SEEK_SECONDS)
bind_arrow("LEFT", "arrow-left-hold-seek", LEFT_HOLD_SPEED, -SEEK_SECONDS)
