--[[
    The settings' color picker used to save each color as soon as it was shown, so the defaults of
    the time stuck. Saved colors are cleared, so the current defaults apply. The flag keeps the
    name it had before this folder.
]]

local env = select(2, ...)

env.Config.RegisterMigration({
    flag = "savedColorsCleared",
    run  = function(data)
        for _, spinner in ipairs({ "MainHand", "OffHand", "Ranged" }) do data[spinner .. "Color"] = nil end
    end,
})
