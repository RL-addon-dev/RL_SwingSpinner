--[[
    Spinners (Spinners_Shared.lua): creating the spinners once the saved variables load, and
    applying the settings whenever they change. Spinners.RefreshAll and Spinners.ResetPositions
    are used by the settings (Setting_Schema.lua).
]]

local env = select(2, ...)
local Config = env.Config
local CallbackRegistry = env.AX_Modules:Import("ax_modules\\callback-registry")
local Spinners = env.AX_Modules:Import("@\\Spinners")
local Private = env.AX_Modules:Import("@\\Spinners\\Private")

--- Turns the spinners on or off, from the settings.
local function Refresh()
    local on = Private.IsOn()
    Private.RefreshSwingEvents(on)
    Private.RefreshRangeEvents(on)
    if not on then
        for _, spinner in ipairs(Private.spinners) do Private.ShowReady(spinner) end
    end
    Private.RefreshShown()
end

--- Applies every setting again.
function Spinners.RefreshAll()
    if #Private.spinners == 0 then return end
    Private.RefreshLook()
    Private.RefreshPlacement()
    Refresh()
    Private.RefreshDialog()
end

--- Moves the spinners back to their default locations.
function Spinners.ResetPositions()
    Config.GetPersistent().positions = nil
    for _, spinner in ipairs(Private.spinners) do Private.Place(spinner) end
end

---@param info table one of Private.SPINNERS
---@return Spinner
local function CreateSpinner(info)
    local spinner = CreateFrame("Frame", "RL_SwingSpinner" .. info.key, UIParent,
        "RL_SwingSpinnerTemplate") --[[@as Spinner]]
    spinner.info = info
    spinner.hasWeapon = false
    spinner.swinging = false
    spinner.draining = false
    spinner.outOfRange = false
    spinner.startTime, spinner.endTime = 0, 0
    spinner:SetDontSavePosition(true)
    Private.SetUpFonts(spinner)
    Private.SetUpSides(spinner)
    Private.SetUpSwing(spinner)
    Private.ShowReady(spinner)
    Private.AddToEditMode(spinner)
    return spinner
end

local function SetUp()
    if not env.HAS_SWING_EVENTS then return end
    for _, info in ipairs(Private.SPINNERS) do
        local spinner = CreateSpinner(info)
        Private.spinners[#Private.spinners + 1] = spinner
        Private.bySwingType[Private.PlayerSwingType[info.key]] = spinner
    end
    Private.RefreshLook()
    Private.RefreshPlacement()

    Config.OnAnyChange(Spinners.RefreshAll)
    Private.SetUpReticle()
    Private.SetUpEditMode()

    Refresh()
end

CallbackRegistry.Add(env.Event.DatabaseReady, SetUp)
