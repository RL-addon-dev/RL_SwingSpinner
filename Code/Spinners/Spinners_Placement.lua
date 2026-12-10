--[[
    Spinners (Spinners_Shared.lua): where the spinners sit (Style, saved as Placement). At a fixed
    location placed in Edit Mode, beside the cursor, or beside the target's nameplate. Attached
    spinners line up from one anchor in the order they appeared. The first sits nearest it, and
    the rest close up as spinners before them hide.

    They use their fixed location while Edit Mode is open, and for Cursor with a controller (the
    gamepad UI or ConsolePort), where the mouse cursor is hidden. With Nameplate, they hide while
    the target has no nameplate to sit beside: none, off screen, or friendly unless Include
    Friendly Targets is on.
]]

local env = select(2, ...)
local Config = env.Config
local Private = env.AX_Modules:Import("@\\Spinners\\Private")

local SPINNER_GAP = 4 -- points between attached spinners
local CURSOR_STRATA = "HIGH"

local anchor = CreateFrame("Frame", nil, UIParent)
anchor:SetSize(1, 1)
local watcher = CreateFrame("Frame")
local attached = false -- the spinners sit at the anchor, not their fixed location
local stacked = false
local centered = false
local leftward = false -- the row grows to the left of the anchor (Nameplate Side = Left)
local row = {} ---@type Spinner[] the attached spinners showing, in the order they appeared
local followed = nil ---@type ScriptRegion? the part of the target's nameplate the anchor sits beside



-- Anchors

--- Whether the target is friendly, so its nameplate isn't used unless Include Friendly Targets is
--- on. A secret answer counts as no.
---@return boolean
local function IsSkippedFriend()
    if Config.Get(Config.Key.NameplateFriendly) then return false end
    local friend = UnitIsFriend("player", "target")
    return not issecretvalue(friend) and friend == true
end

--- The outermost part of the target's nameplate on the chosen side, to sit beside. WoW Forever
--- puts the level indicator right of the health bar and the raid marker left of it, so it's that
--- one when it shows, or else the health bar's border. Nameplate parts can't be measured by
--- addons, so it goes by which ones show. Nameplate addons hide the game's nameplate and draw
--- their own, so then it's the nameplate itself, which every addon draws inside. Nil without a
--- target nameplate, for a skipped friendly target, or for a nameplate addons can't use.
---@param gone Frame? a nameplate that's being removed, so it doesn't count
---@return ScriptRegion?
local function TargetPlate(gone)
    local plate = C_NamePlate.GetNamePlateForUnit("target")
    if not plate or plate == gone or IsSkippedFriend() then return nil end
    local unitFrame = plate.UnitFrame
    if not (unitFrame and unitFrame:IsVisible()) then return plate end
    -- A secret alpha counts as shown.
    local alpha = unitFrame:GetEffectiveAlpha()
    if not issecretvalue(alpha) and alpha <= 0 then return plate end
    local outer
    if leftward then
        outer = unitFrame.RaidTargetFrame
    else
        outer = unitFrame.PlayerLevelDiffFrame
    end
    if outer and outer:IsShown() then return outer end
    local bars = unitFrame.HealthBarsContainer
    local healthBar = bars and bars.healthBar
    return (healthBar and healthBar.bgTexture) or bars or unitFrame
end

--- Moves the anchor to the cursor's tip, past it by the Cursor offsets unless the stack is
--- centered on it (Center on Pointer).
local function FollowCursor()
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    x, y = x / scale, y / scale
    if not centered then
        x, y = x + Config.Get(Config.Key.CursorOffsetX), y + Config.Get(Config.Key.CursorOffsetY)
    end
    anchor:ClearAllPoints()
    anchor:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
end

--- Moves the anchor when the part of the target's nameplate to sit beside changes.
local function WatchPlate()
    if TargetPlate() ~= followed then Private.RefreshPlacement() end
end

--- Listens for what moves the anchor: the target and its nameplate for Nameplate, and the gamepad
--- UI turning on or off for Cursor.
---@param placement number? an env.Enum.Placement value, or nil to stop listening
local function RefreshEvents(placement)
    watcher:UnregisterAllEvents()
    local Placement = env.Enum.Placement
    if placement == Placement.Nameplate then
        watcher:RegisterEvent("PLAYER_TARGET_CHANGED")
        watcher:RegisterEvent("NAME_PLATE_UNIT_ADDED")
        watcher:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
    elseif placement == Placement.Cursor and env.HAS_INTERFACE_TRANSITION then
        watcher:RegisterEvent("INPUT_DEVICE_INTERFACE_TRANSITION")
    end
end



-- Placing

--- Moves the anchor to the cursor or the target's nameplate, or detaches the spinners, then places
--- every spinner again.
---@param gone Frame? a nameplate that's being removed
function Private.RefreshPlacement(gone)
    local placement = Private.IsOn() and Config.Get(Config.Key.Placement) or nil
    RefreshEvents(placement)
    local Placement = env.Enum.Placement
    local cursor = placement == Placement.Cursor and not env.UsesController() and not Private.editing
    local watching = placement == Placement.Nameplate and not Private.editing
    leftward = watching and Config.Get(Config.Key.NameplateSide) == env.Enum.Side.Left
    local plate = watching and TargetPlate(gone) or nil
    followed = plate
    stacked = cursor and Config.Get(Config.Key.CursorStack) == true
    local main = Private.bySwingType[Private.PlayerSwingType.MainHand]
    centered = stacked and Config.Get(Config.Key.CursorCenter) == true and main ~= nil and Private.IsUsed(main)
    for _, spinner in ipairs(Private.spinners) do spinner:SetFrameStrata(cursor and CURSOR_STRATA or "LOW") end

    -- A nameplate can finish its layout after its events, and its level indicator can come and
    -- go, so the part to sit beside is checked each frame.
    anchor:SetScript("OnUpdate", (cursor and FollowCursor) or (watching and WatchPlate) or nil)
    anchor:ClearAllPoints()
    if cursor then
        FollowCursor()
    elseif plate then
        local gap = Config.Get(Config.Key.NameplateGap)
        if leftward then
            anchor:SetPoint("CENTER", plate, "LEFT", -gap, 0)
        else
            anchor:SetPoint("CENTER", plate, "RIGHT", gap, 0)
        end
    end
    attached = cursor or plate ~= nil
    Private.RefreshLayout()
    for _, spinner in ipairs(Private.spinners) do Private.Place(spinner) end
    Private.RefreshShown()
end

--- Whether the spinners stack inside the main hand's circle now (Stack Spinners). Only while
--- they follow the cursor, so not in Edit Mode or with a controller.
---@return boolean
function Private.StacksSpinners()
    return stacked
end

--- Whether Nameplate hides the spinners, since the target has no nameplate to sit beside. Edit
--- Mode still shows them.
---@return boolean
function Private.HiddenByPlacement()
    if Private.editing or not Private.IsOn() or attached then return false end
    return Config.Get(Config.Key.Placement) == env.Enum.Placement.Nameplate
end

--- Puts `spinner` at the anchor, after the spinners before it in the row, going right or left
--- (Nameplate Side). One that isn't in the row goes at its end.
---@param spinner Spinner
---@return boolean placed false when the spinners use their fixed location
function Private.PlaceAttached(spinner)
    if not attached then return false end
    local x = 0
    for _, other in ipairs(row) do
        if other == spinner then break end
        x = x + other:GetWidth() * other:GetScale() + SPINNER_GAP
    end
    local scale = spinner:GetScale()
    if centered then
        spinner:SetPoint("CENTER", anchor, "CENTER", x / scale, 0)
    elseif leftward then
        spinner:SetPoint("RIGHT", anchor, "CENTER", -x / scale, 0)
    else
        spinner:SetPoint("LEFT", anchor, "CENTER", x / scale, 0)
    end
    return true
end

--- Whether `spinner` takes a spot in the row. It does while it shows, or while a spinner that
--- sits on it shows instead (a combined ranged spinner).
---@param spinner Spinner
---@return boolean
local function TakesSpot(spinner)
    if spinner.follows then return false end
    if spinner:IsShown() then return true end
    for _, other in ipairs(Private.spinners) do
        if other.follows == spinner and other:IsShown() then return true end
    end
    return false
end

--- Updates the row after spinners show or hide. Ones that hid leave it, and ones that showed
--- join its end. Every spinner is placed again when it changes.
function Private.RefreshRow()
    if not attached then
        wipe(row)
        return
    end
    local changed = false
    for i = #row, 1, -1 do
        if not TakesSpot(row[i]) then
            table.remove(row, i)
            changed = true
        end
    end
    for _, spinner in ipairs(Private.spinners) do
        if TakesSpot(spinner) and not tContains(row, spinner) then
            row[#row + 1] = spinner
            changed = true
        end
    end
    if changed then
        for _, spinner in ipairs(Private.spinners) do Private.Place(spinner) end
    end
end

--- Whether `unit` is the target. A secret answer counts as yes.
---@param unit string
---@return boolean
local function IsTarget(unit)
    local same = UnitIsUnit(unit, "target")
    return issecretvalue(same) or same == true
end

watcher:SetScript("OnEvent", function(_, event, unit)
    -- Only the target's nameplate matters. The others come and go all the time in a crowd.
    local plateEvent = event == "NAME_PLATE_UNIT_ADDED" or event == "NAME_PLATE_UNIT_REMOVED"
    if plateEvent and not IsTarget(unit) then return end
    local gone = event == "NAME_PLATE_UNIT_REMOVED" and C_NamePlate.GetNamePlateForUnit(unit) or nil
    Private.RefreshPlacement(gone)
end)
