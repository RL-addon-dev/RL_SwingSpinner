--[[
    Shown When was a dropdown, saved as its choice's position: Combat, Combat/Target, then Always.
    Auto Attack came in third for a while (showWhenSorted). Its choice becomes the checkboxes,
    which 003_BetweenSwings then turns into Between Swings. Auto Attack, and Swing Recharging
    after it, were settings too. A filling swing always shows now, so they're cleared.
]]

local env = select(2, ...)

env.Config.RegisterMigration({
    flag = "ShowWhen",
    run  = function(data, persistent)
        local choice = data.ShowWhen
        if choice ~= nil then
            if choice == 3 and not persistent.showWhenSorted then choice = 4 end
            data.ShowInCombat = choice == 1 or choice == 2
            data.ShowWithTarget = choice == 2
            data.ShowAlways = choice == 4
        end
        data.ShowWhen, data.ShowAutoAttack, data.ShowRecharging, persistent.showWhenSorted = nil, nil, nil, nil
    end,
})
