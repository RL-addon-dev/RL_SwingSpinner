--[[
    Preview (Preview_Shared.lua): the stage, and the builders the settings call. The stage is an
    open section with a line along its bottom, in the color of the settings' input box borders:
    gray, or bronze in WoW Forever's skin. On the picker, a row of bars over the line, one a style,
    lights the picked one in the same color, and fades the others.

    They're AX_Settings Custom widgets: Preview.Build and Preview.ForSpinner(key) build them, and
    their OnSettingRefresh runs whenever the settings refresh.
]]

local env = select(2, ...)
local Config = env.Config
local L = env.L
local Path = env.AX_Modules:Import("ax_modules\\path")
local Sound = env.AX_Modules:Import("ax_modules\\sound")
local UIFont = env.AX_Modules:Import("ax_modules\\ui-font")
local UIKit = env.AX_Modules:Import("ax_modules\\ui-kit")
local Preview = env.AX_Modules:Import("@\\Setting\\Preview")
local Shared = env.AX_Modules:Import("@\\Setting\\Preview\\Shared")

local Frame = unpack(UIKit.UI.Frames)

---@class SettingTab : Frame an AX_Settings tab
---@field _Render fun(self: SettingTab) lays the tab out again (Setting_Constructor's Custom widget)

local STAGE_INSET, STYLES, IsUsed = Shared.STAGE_INSET, Shared.STYLES, Shared.IsUsed
local Scenes, Backdrop = Shared.Scenes, Shared.Backdrop
local Arrange, RefreshSwing = Shared.Arrange, Shared.RefreshSwing
local StepSwing, StepPair = Shared.StepSwing, Shared.StepPair

local HEIGHT = 180
local CAPTION_PADDING = 12

-- The bottom line and the bars, one a style, in the input box border's color (uic-common's
-- input.png, and its forever copy). The picked bar is solid and the others faded.
local LINE_HEIGHT = 1
local LINE_HOVER = 1.4 -- the line is brighter while the pointer is on the stage
local BAR_WIDTH, BAR_HEIGHT, BAR_GAP = 22, 3, 5
local BAR_COLOR = Path.Skin == "forever" and { 150 / 255, 104 / 255, 69 / 255 } or { 113 / 255, 109 / 255, 106 / 255 }
local BAR_FADED, BAR_FADED_HOVER = 0.3, 0.5 -- the others' opacity, a little more while the pointer is on the stage

local DESCRIPTION_ALPHA = 0.6
local HINT_ALPHA, HINT_ALPHA_HOVER = 0.35, 0.7



--- Lifts a scene's spinners into the settings' strata, since the spinner art is made for the
--- world's. A spinner stacked inside another goes on top of it.
---@param scene StyleScene
local function Lift(scene)
    for i, spinner in ipairs({ scene.spinner, scene.partner }) do
        spinner:SetFrameStrata(scene:GetFrameStrata())
        spinner:SetFrameLevel(scene:GetFrameLevel() + 2 + i + (spinner.inset and 2 or 0))
    end
end

--- The style after the picked one, back to the first after the last.
---@return number index into STYLES
local function NextStyle()
    local picked = Config.Get(Config.Key.Placement)
    for i, style in ipairs(STYLES) do
        if style.value == picked then return i % #STYLES + 1 end
    end
    return 1
end

--- Builds a preview: the picked style's scene of `key`'s spinner, under the style's name and
--- what it does. The picker also has the bars and the hint, and picks the next style when
--- clicked. A spinner's tab hides its preview while the spinner is turned off.
---@param parent Frame
---@param tab SettingTab
---@param key string "MainHand", "OffHand" or "Ranged"
---@param picker boolean
---@return Frame
local function New(parent, tab, key, picker)
    -- A spinner's tab starts with its preview folded away while the spinner is off.
    local shown = picker or IsUsed(key)
    local host = Frame("RLSS_Preview" .. key .. (picker and "Picker" or ""))
        :size(UIKit.UI.P_FILL, shown and HEIGHT or 0)
    host:parent(parent)
    host:SetShown(shown)

    -- The stage, an open section with a line along its bottom.
    local stage = CreateFrame("Button", nil, host)
    stage:SetAllPoints(host)
    stage:EnableMouse(picker)
    if picker then stage:RegisterForClicks("LeftButtonUp") end
    local line = stage:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(1, 1, 1, 1)
    line:SetPoint("BOTTOMLEFT", stage, "BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT", stage, "BOTTOMRIGHT")
    line:SetHeight(LINE_HEIGHT)
    if Shared.SHOW_BACKDROP then Backdrop(stage) end

    -- A scene a style, all in the same spot. Only the picked one shows.
    local scenes = {}
    for _, style in ipairs(STYLES) do
        local scene = CreateFrame("Frame", nil, stage) --[[@as StyleScene]]
        scene:SetPoint("TOPLEFT", stage, "TOPLEFT", STAGE_INSET, -STAGE_INSET)
        scene:SetPoint("BOTTOMRIGHT", stage, "BOTTOMRIGHT", -STAGE_INSET, STAGE_INSET)
        scene:SetFrameLevel(stage:GetFrameLevel() + 2)
        scene:SetClipsChildren(true)
        scene.key = key
        scene.style = style.value
        Scenes[style.key](scene)
        scene:SetScript("OnShow", function(self)
            Lift(self)
            for _, spinner in ipairs({ self.spinner, self.partner }) do
                -- A fresh swing each time it shows.
                spinner.swinging, spinner.restUntil = false, 0
            end
        end)
        scene:Hide()
        scenes[style.value] = scene
    end

    -- The picked style's name and what it does at the top.
    local caption = CreateFrame("Frame", nil, stage)
    caption:SetAllPoints(stage)
    caption:SetFrameLevel(stage:GetFrameLevel() + 10)
    local title = caption:CreateFontString(nil, "OVERLAY")
    title:SetFontObject(UIFont.UIFontObjectNormal12)
    title:SetPoint("TOPLEFT", caption, "TOPLEFT", CAPTION_PADDING, -CAPTION_PADDING)
    title:SetPoint("RIGHT", caption, "RIGHT", -CAPTION_PADDING, 0)
    title:SetJustifyH("LEFT")
    local text = caption:CreateFontString(nil, "OVERLAY")
    text:SetFontObject(UIFont.UIFontObjectNormal11)
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -5)
    text:SetPoint("RIGHT", caption, "RIGHT", -CAPTION_PADDING, 0)
    text:SetJustifyH("LEFT")
    text:SetAlpha(DESCRIPTION_ALPHA)

    -- The picker's bars, one a style, at the bottom left, and its hint at the bottom right.
    local bars, hint = {}, nil
    if picker then
        for i in ipairs(STYLES) do
            local bar = caption:CreateTexture(nil, "OVERLAY")
            bar:SetColorTexture(1, 1, 1, 1)
            bar:SetSize(BAR_WIDTH, BAR_HEIGHT)
            bar:SetPoint("BOTTOMLEFT", caption, "BOTTOMLEFT",
                CAPTION_PADDING + (i - 1) * (BAR_WIDTH + BAR_GAP), CAPTION_PADDING)
            bars[i] = bar
        end
        hint = caption:CreateFontString(nil, "OVERLAY")
        hint:SetFontObject(UIFont.UIFontObjectNormal11)
        hint:SetPoint("RIGHT", caption, "RIGHT", -CAPTION_PADDING, 0)
        hint:SetPoint("BOTTOM", bars[1], "CENTER", 0, -5)
        hint:SetJustifyH("RIGHT")
        hint:SetText(L["Config - Style - Preview - Hint"])
    end

    local function Paint()
        local hovered = picker and stage:IsMouseOver()
        local shade = hovered and LINE_HOVER or 1
        line:SetVertexColor(BAR_COLOR[1] * shade, BAR_COLOR[2] * shade, BAR_COLOR[3] * shade)
        if not hint then return end -- only the picker has the bars and the hint
        local picked = Config.Get(Config.Key.Placement)
        local faded = hovered and BAR_FADED_HOVER or BAR_FADED
        hint:SetAlpha(hovered and HINT_ALPHA_HOVER or HINT_ALPHA)
        for i, style in ipairs(STYLES) do
            bars[i]:SetVertexColor(BAR_COLOR[1], BAR_COLOR[2], BAR_COLOR[3], style.value == picked and 1 or faded)
        end
    end
    if picker then
        stage:SetScript("OnEnter", Paint)
        stage:SetScript("OnLeave", Paint)
        -- Picking a style refreshes the settings (Setting_Schema.lua's OnChange for Placement).
        stage:SetScript("OnClick", function()
            Sound.PlaySound("UI", SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            Config.Set(Config.Key.Placement, STYLES[NextStyle()].value)
        end)
    end

    -- Only the picked scene's spinners swing.
    stage:SetScript("OnUpdate", function()
        local scene = scenes[Config.Get(Config.Key.Placement)]
        if not scene then return end
        if scene.partner:IsShown() then
            StepPair(scene.spinner, scene.partner)
        else
            StepSwing(scene.spinner)
        end
    end)

    function host:OnSettingRefresh()
        -- A spinner's tab folds its preview away while the spinner is off, and lays the tab out
        -- again (Setting_Constructor's Custom widget). Only a tab in view, as the settings' own
        -- widgets do. A hidden one is laid out when it's opened.
        local wanted = picker or IsUsed(key)
        if wanted ~= shown then
            shown = wanted
            host:size(UIKit.UI.P_FILL, wanted and HEIGHT or 0)
            host:SetShown(wanted)
            if tab and tab._Render and tab:IsVisible() then tab:_Render() end
        end
        -- Out of view, the scenes wait until it shows again.
        if not host:IsVisible() then return end
        local picked = Config.Get(Config.Key.Placement)
        for _, style in ipairs(STYLES) do
            local scene = scenes[style.value]
            Arrange(scene)
            Lift(scene)
            RefreshSwing(scene.spinner)
            RefreshSwing(scene.partner)
            scene:SetShown(style.value == picked)
            if style.value == picked then
                if scene.Refresh then scene:Refresh() end
                title:SetText(L["Config - Style - " .. style.key])
                text:SetText(L["Config - Style - " .. style.key .. " - Description"])
            end
        end
        Paint()
    end
    host:OnSettingRefresh()
    host:HookScript("OnShow", function() host:OnSettingRefresh() end)
    -- Not every setting refreshes the settings (a color doesn't), so any change refreshes it too.
    Config.OnAnyChange(function() host:OnSettingRefresh() end)
    return host
end

--- Builds the Style picker, for the Style container's Custom widget.
---@param parent Frame
---@param tab SettingTab
---@return Frame
function Preview.Build(parent, tab)
    return New(parent, tab, "MainHand", true)
end

--- A builder for a spinner tab's preview, for its container's Custom widget.
---@param key string "MainHand", "OffHand" or "Ranged"
---@return fun(parent: Frame, tab: SettingTab): Frame
function Preview.ForSpinner(key)
    return function(parent, tab) return New(parent, tab, key, false) end
end
