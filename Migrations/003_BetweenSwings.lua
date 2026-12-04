--[[
    Idle Style's Hidden and the Spinner Visibility checkboxes became Between Swings, which says
    when a ready spinner stays up, while Idle Style (now Look) only says how it looks. The spinners
    act much as before: Enemy Targeted becomes In Combat, as attacking your target starts combat.
    Idle Style was Hidden by default, so with none saved a ready spinner never stayed up.
]]

local env = select(2, ...)

env.Config.RegisterMigration({
    flag = "BetweenSwings",
    run  = function(data)
        local style = data.ReadyStyle
        if style == env.Enum.ReadyStyle.Hidden then
            data.ReadyStyle = nil
        elseif style ~= nil then
            local between = env.Enum.BetweenSwings
            if data.ShowAlways == true then
                data.BetweenSwings = between.Always
            elseif data.ShowInCombat == true or data.ShowWithTarget == true then
                data.BetweenSwings = between.Combat
            end
        end
        data.ShowAlways, data.ShowInCombat, data.ShowWithTarget = nil, nil, nil
    end,
})
