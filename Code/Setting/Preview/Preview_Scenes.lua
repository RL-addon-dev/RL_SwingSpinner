--[[
    Preview (Preview_Shared.lua): a scene a style. Fixed shows the spinner on its own, Cursor
    beside the game's pointer at the Cursor offsets, and Nameplate beside an enemy's nameplate on
    the Nameplate side and gap.
]]

local env = select(2, ...)
local Config = env.Config
local L = env.L
local Shared = env.AX_Modules:Import("@\\Setting\\Preview\\Shared")

local AddSpinners = Shared.AddSpinners
local SCENE_DROP = Shared.SCENE_DROP

-- The nameplate, at the game's own size (Blizzard_NamePlates).
local PLATE_WIDTH, PLATE_HEIGHT = 110, 12
local LEVEL_WIDTH, LEVEL_GAP = 28, 5
local HOSTILE = { r = 1, g = 0, b = 0 } -- an enemy's health bar and name

-- How far the Cursor scene follows its settings, to stay on the stage.
local CURSOR_REACH_X, CURSOR_REACH_Y = 60, 30
local NAMEPLATE_GAP_MAX = 30



---@class StyleScene : Frame
---@field key string the spinner it shows: "MainHand", "OffHand" or "Ranged"
---@field style number its env.Enum.Placement value
---@field spinner PreviewSpinner that spinner
---@field partner PreviewSpinner the spinner it shares a circle with, on top of it while it does
---@field Refresh fun(self: StyleScene)? follows the settings it shows

local Scenes = {}


--- Fixed: the spinner on its own, in the middle.
---@param scene StyleScene
function Scenes.Fixed(scene)
    local spinner = AddSpinners(scene)
    spinner:SetPoint("CENTER", scene, "CENTER", 0, SCENE_DROP)
end

--- Cursor: the spinner past the game's pointer, at the Cursor settings' offset, while the pointer
--- drifts about so it can be seen following.
---@param scene StyleScene
function Scenes.Cursor(scene)
    local pointer = CreateFrame("Frame", nil, scene)
    pointer:SetSize(24, 24)
    local arrow = pointer:CreateTexture(nil, "OVERLAY")
    arrow:SetTexture("Interface\\CURSOR\\Point")
    arrow:SetAllPoints()
    local spinner = AddSpinners(scene)
    pointer:SetFrameLevel(scene:GetFrameLevel() + 10)
    local elapsed = 0
    local function Place()
        local x = -40 + math.sin(elapsed * 0.9) * 30
        local y = SCENE_DROP + 14 + math.sin(elapsed * 1.7) * 10
        pointer:ClearAllPoints()
        pointer:SetPoint("TOPLEFT", scene, "CENTER", x, y)
        spinner:ClearAllPoints()
        if Shared.IsCentered() then
            spinner:SetPoint("CENTER", pointer, "TOPLEFT", 0, 0)
            return
        end
        local offsetX = Clamp(Config.Get(Config.Key.CursorOffsetX), -CURSOR_REACH_X, CURSOR_REACH_X)
        local offsetY = Clamp(Config.Get(Config.Key.CursorOffsetY), -CURSOR_REACH_Y, CURSOR_REACH_Y)
        local width = math.max(spinner:GetWidth(), scene.partner:IsShown() and scene.partner:GetWidth() or 0)
        spinner:SetPoint("CENTER", pointer, "TOPLEFT", offsetX + width / 2, offsetY)
    end
    scene:SetScript("OnUpdate", function(_, delta)
        elapsed = elapsed + delta
        Place()
    end)
    Place()
end

--- A targeted enemy's nameplate as WoW Forever draws it, from the same art: the health bar on its
--- background, the target's yellow border, the name above, and the level indicator to the right.
---@param scene StyleScene
---@return Frame plate
---@return Frame level its level indicator, the plate's right edge
local function Nameplate(scene)
    local plate = CreateFrame("Frame", nil, scene)
    plate:SetSize(PLATE_WIDTH, PLATE_HEIGHT)

    local back = plate:CreateTexture(nil, "BACKGROUND")
    back:SetAtlas("UI-HUD-CoolDownManager-Bar-BG")
    back:SetPoint("TOPLEFT", plate, "TOPLEFT", -2, 3)
    back:SetPoint("BOTTOMRIGHT", plate, "BOTTOMRIGHT", 6, -6)
    local health = plate:CreateTexture(nil, "ARTWORK")
    health:SetAtlas("UI-HUD-CoolDownManager-Bar")
    health:SetVertexColor(HOSTILE.r, HOSTILE.g, HOSTILE.b)
    health:SetPoint("TOPLEFT", plate, "TOPLEFT")
    health:SetPoint("BOTTOMLEFT", plate, "BOTTOMLEFT")
    health:SetWidth(PLATE_WIDTH * 0.72)
    local border = plate:CreateTexture(nil, "OVERLAY")
    border:SetAtlas("UI-HUD-CoolDownManager-Selected-yellow")
    border:SetPoint("TOPLEFT", back, "TOPLEFT", -3, 2)
    border:SetPoint("BOTTOMRIGHT", back, "BOTTOMRIGHT", 0, 2)

    local name = plate:CreateFontString(nil, "OVERLAY", "SystemFont_NamePlate_Outlined")
    name:SetPoint("BOTTOM", plate, "TOP", 0, 4)
    name:SetTextColor(HOSTILE.r, HOSTILE.g, HOSTILE.b)
    name:SetText(L["Config - Style - Preview - Enemy"])

    local level = CreateFrame("Frame", nil, plate)
    level:SetPoint("TOPLEFT", plate, "TOPRIGHT", LEVEL_GAP, 3)
    level:SetPoint("BOTTOMLEFT", plate, "BOTTOMRIGHT", LEVEL_GAP, -2)
    level:SetWidth(LEVEL_WIDTH)
    local levelArt = level:CreateTexture(nil, "BACKGROUND")
    levelArt:SetAtlas("ui-hud-nameplates-levelindicator")
    levelArt:SetAllPoints()
    local levelBorder = level:CreateTexture(nil, "OVERLAY")
    levelBorder:SetAtlas("ui-hud-nameplates-levelindicator-rectangle-selected")
    levelBorder:SetPoint("TOPLEFT", level, "TOPLEFT", -3, 3)
    levelBorder:SetPoint("BOTTOMRIGHT", level, "BOTTOMRIGHT", 3, -4)
    local levelText = level:CreateFontString(nil, "OVERLAY", "SystemFont_NamePlateLevel")
    levelText:SetPoint("CENTER", level, "CENTER", 0, 0)
    levelText:SetText(tostring(UnitLevel("player")))
    return plate, level
end

--- Nameplate: the target's nameplate, with the spinner on the side and at the gap the Nameplate
--- settings pick. The whole group stays centered.
---@param scene StyleScene
function Scenes.Nameplate(scene)
    local plate, level = Nameplate(scene)
    local spinner = AddSpinners(scene)
    -- The plate's width, from its left edge to the level indicator's right.
    local plateWidth = PLATE_WIDTH + LEVEL_GAP + LEVEL_WIDTH
    function scene:Refresh()
        local leftward = Config.Get(Config.Key.NameplateSide) == env.Enum.Side.Left
        local gap = math.min(Config.Get(Config.Key.NameplateGap), NAMEPLATE_GAP_MAX) + 1
        local size = spinner:GetWidth()
        local groupWidth = plateWidth + gap + size
        plate:ClearAllPoints()
        spinner:ClearAllPoints()
        if leftward then
            -- The plate's own left edge is its health bar's border, a little past the bar.
            plate:SetPoint("LEFT", scene, "CENTER", -groupWidth / 2 + size + gap, SCENE_DROP)
            spinner:SetPoint("RIGHT", plate, "LEFT", -gap - 2, 0)
        else
            plate:SetPoint("LEFT", scene, "CENTER", -groupWidth / 2, SCENE_DROP)
            spinner:SetPoint("LEFT", level, "RIGHT", gap, 0)
        end
    end
    scene:Refresh()
end

Shared.Scenes = Scenes
