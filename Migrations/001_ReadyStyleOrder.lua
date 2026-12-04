--[[
    When Ready's choices were once Full, Empty, Hidden, Faded. Saved choices are their positions,
    so they're moved to the same choice in the new order. The flag keeps the name it had before
    this folder.
]]

local env = select(2, ...)

local OLD_READY_STYLES = {
    env.Enum.ReadyStyle.Full, env.Enum.ReadyStyle.Empty, env.Enum.ReadyStyle.Hidden, env.Enum.ReadyStyle.Faded,
}

env.Config.RegisterMigration({
    flag = "readyStyleSorted",
    run  = function(data)
        if data.ReadyStyle ~= nil then data.ReadyStyle = OLD_READY_STYLES[data.ReadyStyle] end
    end,
})
