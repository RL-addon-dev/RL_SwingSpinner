--[[
    Show When, When Ready and Countdown were briefly set per spinner. The main hand's are kept, as
    the shared ones. Settings that were removed, the cast spinners' among them, are cleared.
]]

local env = select(2, ...)

env.Config.RegisterMigration({
    flag = "SharedSettings",
    run  = function(data)
        for _, setting in ipairs({ "ShowWhen", "ReadyStyle", "Countdown" }) do
            if data[setting] == nil then data[setting] = data["MainHand" .. setting] end
            for _, spinner in ipairs({ "MainHand", "OffHand", "Ranged" }) do data[spinner .. setting] = nil end
        end
        data.Enabled, data.HideBarTimers, data.Scale, data.Opacity, data.DimOutOfRange = nil, nil, nil, nil, nil
        data.HideCastBar = nil
        for _, setting in ipairs({ "", "Color", "Scale", "Opacity", "SpellName" }) do
            data["PetCast" .. setting], data["PlayerCast" .. setting] = nil, nil
        end
    end,
})
