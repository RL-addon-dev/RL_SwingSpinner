--[[
    Preview (Preview_Shared.lua): the spinners in the scenes. They're real ones
    (RL_SwingSpinnerTemplate), drawn by the spinners' own code (Spinners_Display.lua) in their
    color, size and opacity. They swing over and over with the Behavior settings: they fill or
    drain, with the countdown if it's on, then rest as Between Swings says before the next swing.
    With Combine With Main Hand, the off hand is the left half of the main hand's circle, and the
    ranged spinner takes the main hand's whole circle, as in game.
]]

local env = select(2, ...)
local Config = env.Config
local Private = env.AX_Modules:Import("@\\Spinners\\Private")
local Shared = env.AX_Modules:Import("@\\Setting\\Preview\\Shared")

local IsUsed = Shared.IsUsed

-- A spinner's size at 100%. Its Size setting scales it, within the stage's room.
local SPINNER_SIZE = 32
local SPINNER_SIZE_MIN, SPINNER_SIZE_MAX = 16, 72

-- Swing lengths, in seconds. The off hand is a little faster, so a split circle's halves drift.
local SWING, OFF_HAND_SWING = 2.4, 1.8
local REST = 1.6 -- how long a spinner rests, ready, between swings

-- Each spinner's info (Private.SPINNERS), and the one it can share a circle with.
local INFO = {}
for _, info in ipairs(Private.SPINNERS) do INFO[info.key] = info end
local PARTNER = { MainHand = "OffHand", OffHand = "MainHand", Ranged = "MainHand" }



-- Spinners

---@class PreviewSpinner : Spinner
---@field swingLength number
---@field restUntil number when it swings again

--- A spinner for a scene, set up as the spinners make theirs (Spinners.lua's CreateSpinner), so
--- the spinners' own code draws it in its color, size and opacity.
---@param parent Frame
---@param key string "MainHand", "OffHand" or "Ranged"
---@return PreviewSpinner
local function MiniSpinner(parent, key)
    local spinner = CreateFrame("Frame", nil, parent, "RL_SwingSpinnerTemplate") --[[@as PreviewSpinner]]
    spinner:SetSize(SPINNER_SIZE, SPINNER_SIZE)
    spinner.info = INFO[key]
    spinner.hasWeapon = true
    spinner.swinging, spinner.draining = false, false
    spinner.startTime, spinner.endTime = 0, 0
    spinner.swingLength = key == "OffHand" and OFF_HAND_SWING or SWING
    spinner.restUntil = 0
    Private.SetUpFonts(spinner)
    Private.SetUpSides(spinner)
    spinner:Show()
    return spinner
end

--- Draws the spinner ready, as Look says. With Between Swings = Never it's see-through
--- instead, so it keeps its place. Any other choice keeps it up, as if its time had come.
---@param spinner PreviewSpinner
local function ShowReady(spinner)
    Private.ShowReady(spinner)
    if Config.Get(Config.Key.BetweenSwings) == env.Enum.BetweenSwings.Never then spinner:SetAlpha(0) end
end

--- Starts a swing, as a real one starts (Spinners_Swing.lua's PlaySwing), but drawn here each
--- frame whether it fills or drains.
---@param spinner PreviewSpinner
---@param now number
local function StartSwing(spinner, now)
    local parts = spinner.parts
    parts.anim:Stop()
    parts.bar:Show()
    parts.glow:Show()
    parts.tip:Show()
    spinner.swinging = true
    spinner.draining = Private.IsDrain()
    spinner.startTime, spinner.endTime = now, now + spinner.swingLength
    spinner.Countdown:SetShown(Private.WantsCountdown(spinner))
    Private.RefreshAlpha(spinner)
end

--- Moves a swing under way along, as Private.UpdateProgress does, and rests the spinner once
--- it's ready.
---@param spinner PreviewSpinner
---@param now number
local function Advance(spinner, now)
    if not spinner.swinging then return end
    if now >= spinner.endTime then
        ShowReady(spinner)
        spinner.restUntil = now + REST
        return
    end
    local parts = spinner.parts
    local done = (now - spinner.startTime) / spinner.swingLength
    if spinner.draining then done = 1 - done end
    parts.bar:SetRadialProgressBarPercent(done)
    parts.glow:SetAlpha(done)
    parts.tip:SetRotation(parts.tipStart + parts.tipTurn * done)
    if spinner.Countdown:IsShown() then Private.UpdateCountdown(spinner) end
end

--- Swings a spinner over and over, resting between swings.
---@param spinner PreviewSpinner
local function StepSwing(spinner)
    local now = GetTime()
    if not spinner.swinging and now >= spinner.restUntil then StartSwing(spinner, now) end
    Advance(spinner, now)
end

--- Swings the two halves of a split circle together: the faster off hand waits, ready, for the
--- main hand, and both start their next swing at once. Either half can come first.
---@param one PreviewSpinner
---@param other PreviewSpinner
local function StepPair(one, other)
    local now = GetTime()
    local rested = now >= math.max(one.restUntil, other.restUntil)
    if not one.swinging and not other.swinging and rested then
        StartSwing(one, now)
        StartSwing(other, now)
    end
    Advance(one, now)
    Advance(other, now)
end

--- Follows the Behavior settings and the spinner's look at once: a swing under way takes the new
--- direction and countdown, and a resting spinner its new Look.
---@param spinner PreviewSpinner
local function RefreshSwing(spinner)
    Private.Tint(spinner)
    if spinner.swinging then
        spinner.draining = Private.IsDrain()
        spinner.Countdown:SetShown(Private.WantsCountdown(spinner))
        Private.RefreshAlpha(spinner)
    else
        ShowReady(spinner)
    end
end

--- Draws `spinner` as a whole circle or one half of it, starting a fresh swing when it changes.
---@param spinner PreviewSpinner
---@param side string "Full", "Left" or "Right"
local function SetSide(spinner, side)
    if spinner.side == side then return end
    Private.SetSide(spinner, side)
    spinner.swinging, spinner.restUntil = false, 0
end


--- Lays a scene's spinners out as Combine With Main Hand does (Private.RefreshLayout): the off
--- hand is the left half of the main hand's circle, with the main hand's size and opacity, and a
--- combined ranged spinner takes the main hand's whole circle. Then sizes them from Size. With
--- Stack Spinners, the Cursor scene stacks a pair that isn't combined, as in game.
---@param scene StyleScene
local function Arrange(scene)
    local spinner, partner = scene.spinner, scene.partner
    local key = spinner.info.key
    spinner.follows, partner.follows = nil, nil
    spinner.inset, partner.inset = nil, nil
    local split = key ~= "Ranged" and Config.Get(Config.Key.CombineHands) == true
        and IsUsed("MainHand") and IsUsed("OffHand")
    local shares = key == "Ranged" and Config.Get(Config.Key.CombineRanged) == true and IsUsed("MainHand")
    local stacked = not (split or shares) and scene.style == env.Enum.Placement.Cursor
        and Config.Get(Config.Key.CursorStack) == true
        and IsUsed("MainHand") and IsUsed(key == "MainHand" and "OffHand" or key)
    if stacked then
        local outer, inner = partner, spinner
        if key == "MainHand" then outer, inner = spinner, partner end
        SetSide(outer, "Full")
        SetSide(inner, "Full")
        inner.follows, inner.inset = outer, Private.STACK_INSETS[1]
        spinner.shares = false
        partner:Show()
        local size = Clamp(SPINNER_SIZE * Config.Get(Private.KeyOf(outer, "Scale")) / 100, SPINNER_SIZE_MIN,
            SPINNER_SIZE_MAX)
        outer:SetSize(size, size)
        inner:SetSize(size * inner.inset, size * inner.inset)
        return
    end
    if split then
        local main, off = spinner, partner
        if key == "OffHand" then main, off = partner, spinner end
        SetSide(main, "Right")
        SetSide(off, "Left")
        off.follows = main
    else
        SetSide(spinner, "Full")
        if shares then spinner.follows = partner end
    end
    spinner.shares = shares
    partner:SetShown(split)
    local look = spinner.follows or spinner
    local scale = Config.Get(Private.KeyOf(look, "Scale")) / 100
    local size = Clamp(SPINNER_SIZE * scale, SPINNER_SIZE_MIN, SPINNER_SIZE_MAX)
    spinner:SetSize(size, size)
    partner:SetSize(size, size)
end

--- Gives a scene its spinner and that spinner's partner, on the same spot. The scene places the
--- spinner.
---@param scene StyleScene
---@return PreviewSpinner
function Shared.AddSpinners(scene)
    local spinner = MiniSpinner(scene, scene.key)
    local partner = MiniSpinner(scene, PARTNER[scene.key])
    partner:SetPoint("CENTER", spinner, "CENTER", 0, 0)
    scene.spinner, scene.partner = spinner, partner
    return spinner
end

Shared.Arrange = Arrange
Shared.RefreshSwing = RefreshSwing
Shared.StepSwing = StepSwing
Shared.StepPair = StepPair
