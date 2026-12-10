--[[
    Preview: the previews of the spinners in the picked style (Fixed, Cursor or Nameplate), in the
    settings. Each style is a scene of a spinner in that spot: on its own, next to the game's
    pointer, or beside a nameplate drawn from WoW Forever's art.

    The Style picker at the top of the General tab shows the main hand's, with the style's name
    and what it does, and clicking it picks the next style. Each spinner's tab shows its own,
    without the picker, so its color, size and opacity can be seen as they're set.

    The files share this one's values and helpers (Shared).

        Preview_Shared.lua    this, what the files share
        Preview_Spinner.lua   the spinners in the scenes, and their swings
        Preview_Scenes.lua    a scene a style
        Preview_Backdrop.lua  the race background behind the scenes, off for now
        Preview.lua           the stage, and the builders the settings call (Preview)
]]

local env = select(2, ...)
local Config = env.Config
env.AX_Modules:New("@\\Setting\\Preview")
local Shared = env.AX_Modules:New("@\\Setting\\Preview\\Shared")

Shared.STAGE_INSET = 4 -- keeps the scenes clear of the stage's bottom line
Shared.SCENE_DROP = -16 -- the scenes sit a little low, clear of the caption

Shared.STYLES = {
    { value = env.Enum.Placement.Fixed, key = "Fixed" },
    { value = env.Enum.Placement.Cursor, key = "Cursor" },
    { value = env.Enum.Placement.Nameplate, key = "Nameplate" },
}

--- Whether a spinner is turned on.
---@param key string "MainHand", "OffHand" or "Ranged"
---@return boolean
function Shared.IsUsed(key)
    return Config.Get(Config.Key[key]) == true
end

--- Whether Center on Pointer puts the stacked spinners on the pointer's tip.
---@return boolean
function Shared.IsCentered()
    return Config.Get(Config.Key.CursorStack) == true and Config.Get(Config.Key.CursorCenter) == true
        and Shared.IsUsed("MainHand")
end
