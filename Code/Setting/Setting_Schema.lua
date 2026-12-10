--[[
    Setting_Schema: the settings, in the General tab, a tab for each spinner, and About.

    The schema's format (every widget type and field) is in libs\AX_Settings\README.md, with a
    full example in libs\AX_Settings\Examples\Schema.example.lua.
]]

local env = select(2, ...)
local Config = env.Config
local L = env.L
local CallbackRegistry = env.AX_Modules:Import("ax_modules\\callback-registry")
local Setting_Define = env.AX_Modules:Import("@\\Setting\\Define")
local Setting_Enum = env.AX_Modules:Import("@\\Setting\\Enum")
local Spinners = env.AX_Modules:Import("@\\Spinners")
local Preview = env.AX_Modules:Import("@\\Setting\\Preview")
local Setting_Schema = env.AX_Modules:New("@\\Setting\\Schema")

local WidgetType = Setting_Enum.WidgetType

local function RefreshShown()
    CallbackRegistry.Trigger(Setting_Enum.Event.Refresh)
end

-- Look only shows while a spinner stays up between swings, and Fade Opacity only with Fade.
local function StaysUp() return Config.Get(Config.Key.BetweenSwings) ~= env.Enum.BetweenSwings.Never end
local function IsFaded() return StaysUp() and Config.Get(Config.Key.ReadyStyle) == env.Enum.ReadyStyle.Faded end
Config.OnChange(Config.Key.BetweenSwings, RefreshShown)
Config.OnChange(Config.Key.ReadyStyle, RefreshShown)

-- Out of Range's Color and Fade Opacity only show with their choice.
local function IsOutOfRange(look) return Config.Get(Config.Key.OutOfRange) == look end
local function IsRangeColor() return IsOutOfRange(env.Enum.OutOfRange.Color) end
local function IsRangeFaded() return IsOutOfRange(env.Enum.OutOfRange.Faded) end
Config.OnChange(Config.Key.OutOfRange, RefreshShown)



-- Row builders

--- A row's description, L[nameKey .. " - Description"], or none when it has no text.
---@param nameKey string
---@return table?
local function Description(nameKey)
    local text = L[nameKey .. " - Description"]
    return text and Setting_Define.Descriptor{ description = text } or nil
end

--- A checkbox row. Its name is L[nameKey], and its description L[nameKey .. " - Description"].
---@param nameKey string
---@param key string a Config.Key value
---@param showWhen function?
---@param disableWhen function?
---@return table
local function CheckButton(nameKey, key, showWhen, disableWhen)
    return {
        widgetName        = L[nameKey],
        widgetDescription = Description(nameKey),
        widgetType        = WidgetType.CheckButton,
        key               = key,
        showWhen          = showWhen,
        disableWhen       = disableWhen
    }
end

--- A dropdown row. Its options are L[nameKey .. " - <n>"], in the order of their Enum values.
---@param nameKey string
---@param key string a Config.Key value
---@param count number how many options
---@param showWhen function?
---@return table
local function Dropdown(nameKey, key, count, showWhen)
    local options = {}
    for i = 1, count do options[i] = L[nameKey .. " - " .. i] end
    return {
        widgetName               = L[nameKey],
        widgetDescription        = Description(nameKey),
        widgetType               = WidgetType.SelectionMenu,
        widgetSelectionMenu_data = options,
        key                      = key,
        showWhen                 = showWhen
    }
end

--- A percent slider row.
---@param nameKey string
---@param key string a Config.Key value
---@param min number
---@param max number
---@param showWhen function
---@return table
local function Percent(nameKey, key, min, max, showWhen)
    return {
        widgetName                 = L[nameKey],
        widgetDescription          = Description(nameKey),
        widgetType                 = WidgetType.Range,
        widgetRange_min            = min,
        widgetRange_max            = max,
        widgetRange_step           = Spinners.PERCENT_STEP,
        widgetRange_textFormatting = "%s%%",
        key                        = key,
        showWhen                   = showWhen
    }
end

--- A slider row in points.
---@param nameKey string
---@param key string a Config.Key value
---@param min number
---@param max number
---@param showWhen function
---@return table
local function Points(nameKey, key, min, max, showWhen)
    return {
        widgetName                 = L[nameKey],
        widgetDescription          = Description(nameKey),
        widgetType                 = WidgetType.Range,
        widgetRange_min            = min,
        widgetRange_max            = max,
        widgetRange_step           = 1,
        widgetRange_textFormatting = "%s",
        key                        = key,
        showWhen                   = showWhen
    }
end

--- A button row. Its button's text is L[nameKey .. " - Button"].
---@param nameKey string
---@param onClick function
---@param showWhen function?
---@return table
local function Button(nameKey, onClick, showWhen)
    return {
        widgetName        = L[nameKey],
        widgetDescription = Description(nameKey),
        widgetType        = WidgetType.Button,
        widgetButton_text = L[nameKey .. " - Button"],
        set               = onClick,
        showWhen          = showWhen
    }
end

--- A spinner's tab: whether it's used, then its settings, which only show while it is.
---@param key string "MainHand", "OffHand" or "Ranged"
---@param extra table? a row after Enable
---@param hasOwnLook function? whether its size and opacity are its own, so they show
---@return table
local function SpinnerTab(key, extra, hasOwnLook)
    local function IsUsed() return Config.Get(Config.Key[key]) end
    local function ShowLook() return IsUsed() and (not hasOwnLook or hasOwnLook()) end
    local function ShowColor() return IsUsed() and not Config.Get(Config.Key[key .. "GameColor"]) end
    Config.OnChange(Config.Key[key], RefreshShown)
    Config.OnChange(Config.Key[key .. "GameColor"], RefreshShown)
    -- Edit Mode's dialog changes the size and opacity too.
    Config.OnChange(Config.Key[key .. "Scale"], RefreshShown)
    Config.OnChange(Config.Key[key .. "Opacity"], RefreshShown)
    local settings = {
        widgetName = L["Spinner - " .. key],
        widgetType = WidgetType.Container,
        children   = {
            -- Its preview, in the picked style. It folds away while the spinner is off.
            { widgetType = WidgetType.Custom, widgetCustom_build = Preview.ForSpinner(key) },
            -- Its description says when this spinner shows.
            {
                widgetName        = L["Config - Spinner - Enable"],
                widgetDescription = Description("Config - Spinner - Enable - " .. key),
                widgetType        = WidgetType.CheckButton,
                key               = Config.Key[key]
            },
            CheckButton("Config - Spinner - GameColor", Config.Key[key .. "GameColor"], IsUsed),
            {
                widgetName = L["Config - Spinner - Color"],
                widgetType = WidgetType.ColorInput,
                key        = Config.Key[key .. "Color"],
                -- The picker can hand back the same table again, which the saved variables don't
                -- see as a change.
                set        = function() Spinners.RefreshAll() end,
                showWhen   = ShowColor
            },
            Percent("Config - Spinner - Size", Config.Key[key .. "Scale"],
                Spinners.SCALE_MIN, Spinners.SCALE_MAX, ShowLook),
            Percent("Config - Spinner - Opacity", Config.Key[key .. "Opacity"],
                Spinners.OPACITY_MIN, Spinners.OPACITY_MAX, ShowLook),
        }
    }
    if extra then
        extra.showWhen = IsUsed
        table.insert(settings.children, 3, extra) -- after Enable
    end
    return {
        widgetName = L["Spinner - " .. key],
        widgetType = WidgetType.Tab,
        children   = { settings }
    }
end

--- Whether Stack Spinners puts the off hand and ranged spinners in the main hand's circle.
---@return boolean
local function IsStacked()
    return Config.Get(Config.Key.Placement) == env.Enum.Placement.Cursor and Config.Get(Config.Key.CursorStack)
        and Config.Get(Config.Key.MainHand)
end
Config.OnChange(Config.Key.CursorStack, RefreshShown)

-- The off hand's own size and opacity hide while it's combined with the main hand, whose apply.
local function IsOffHandOwnLook()
    return not (Config.Get(Config.Key.CombineHands) and Config.Get(Config.Key.MainHand)) and not IsStacked()
end
Config.OnChange(Config.Key.CombineHands, RefreshShown)

-- The same for the ranged spinner.
local function IsRangedOwnLook()
    return not (Config.Get(Config.Key.CombineRanged) and Config.Get(Config.Key.MainHand)) and not IsStacked()
end
Config.OnChange(Config.Key.CombineRanged, RefreshShown)

-- Each style's rows only show while it's picked.
local function IsStyle(style) return Config.Get(Config.Key.Placement) == style end
local function IsCursor() return IsStyle(env.Enum.Placement.Cursor) end
local function IsNameplate() return IsStyle(env.Enum.Placement.Nameplate) end
local function IsFixed() return IsStyle(env.Enum.Placement.Fixed) end
Config.OnChange(Config.Key.Placement, RefreshShown)

--- Whether Center on Pointer can be picked, with Stack Spinners on in the Cursor style.
---@return boolean
local function IsCursorStacked() return IsCursor() and Config.Get(Config.Key.CursorStack) == true end

--- Whether the Cursor offsets apply. Center on Pointer puts the stack on the pointer's tip instead.
---@return boolean
local function HasCursorOffset()
    local centered = IsCursorStacked() and Config.Get(Config.Key.CursorCenter) and Config.Get(Config.Key.MainHand)
    return IsCursor() and not centered
end
Config.OnChange(Config.Key.CursorCenter, RefreshShown)

--- An About tab text row, on the page's background.
---@param nameKey string
---@return table
local function Credit(nameKey)
    return {
        widgetName        = L[nameKey],
        widgetType        = WidgetType.Text,
        widgetDescription = Description(nameKey),
        widgetTransparent = true
    }
end



Setting_Schema.SCHEMA = {
    {
        widgetName = L["Config - General"],
        widgetType = WidgetType.Tab,
        children   = {
            {
                widgetName = L["Config - Style"],
                widgetType = WidgetType.Container,
                children   = {
                    { widgetType = WidgetType.Custom, widgetCustom_build = Preview.Build },
                    -- Cursor
                    Points("Config - CursorOffsetX", Config.Key.CursorOffsetX,
                        Spinners.OFFSET_MIN, Spinners.OFFSET_MAX, HasCursorOffset),
                    Points("Config - CursorOffsetY", Config.Key.CursorOffsetY,
                        Spinners.OFFSET_MIN, Spinners.OFFSET_MAX, HasCursorOffset),
                    CheckButton("Config - CursorStack", Config.Key.CursorStack, IsCursor),
                    CheckButton("Config - CursorCenter", Config.Key.CursorCenter, IsCursorStacked),
                    -- Nameplate
                    Dropdown("Config - NameplateSide", Config.Key.NameplateSide, 2, IsNameplate),
                    Points("Config - NameplateGap", Config.Key.NameplateGap,
                        Spinners.GAP_MIN, Spinners.GAP_MAX, IsNameplate),
                    CheckButton("Config - NameplateFriendly", Config.Key.NameplateFriendly, IsNameplate),
                    -- Fixed
                    {
                        widgetName        = L["Config - Position - EditMode"],
                        widgetDescription = Description("Config - Position - EditMode"),
                        widgetType        = WidgetType.Text,
                        showWhen          = IsFixed
                    },
                    Button("Config - Position - Reset", Spinners.ResetPositions, IsFixed),
                }
            },
            {
                widgetName = L["Config - Behavior"],
                widgetType = WidgetType.Container,
                children   = {
                    Dropdown("Config - FillDirection", Config.Key.FillDirection, 2),
                    CheckButton("Config - Countdown", Config.Key.Countdown),
                }
            },
            {
                widgetName = L["Config - BetweenSwings - Title"],
                widgetType = WidgetType.Container,
                children   = {
                    Dropdown("Config - BetweenSwings", Config.Key.BetweenSwings, 3),
                    -- Hidden, the last of Look's choices, is left out (Between Swings = Never).
                    Dropdown("Config - ReadyStyle", Config.Key.ReadyStyle, 3, StaysUp),
                    Percent("Config - ReadyOpacity", Config.Key.ReadyOpacity,
                        Spinners.READY_OPACITY_MIN, Spinners.READY_OPACITY_MAX, IsFaded),
                }
            },
            {
                widgetName = L["Config - OutOfRange - Title"],
                widgetType = WidgetType.Container,
                children   = {
                    Dropdown("Config - OutOfRange", Config.Key.OutOfRange, 4),
                    {
                        widgetName = L["Config - OutOfRangeColor"],
                        widgetType = WidgetType.ColorInput,
                        key        = Config.Key.OutOfRangeColor,
                        -- The picker can hand back the same table again (see SpinnerTab).
                        set        = function() Spinners.RefreshAll() end,
                        showWhen   = IsRangeColor
                    },
                    Percent("Config - OutOfRangeOpacity", Config.Key.OutOfRangeOpacity,
                        Spinners.OPACITY_MIN, Spinners.OPACITY_MAX, IsRangeFaded),
                }
            },
        }
    },
    SpinnerTab("MainHand"),
    SpinnerTab("OffHand", CheckButton("Config - CombineHands", Config.Key.CombineHands), IsOffHandOwnLook),
    SpinnerTab("Ranged", CheckButton("Config - CombineRanged", Config.Key.CombineRanged), IsRangedOwnLook),
    {
        widgetName         = L["Config - About"],
        widgetType         = WidgetType.Tab,
        widgetTab_isFooter = true,
        children           = {
            {
                widgetName       = L["Config - About"],
                widgetType       = WidgetType.Title,
                widgetTitle_info = Setting_Define.TitleInfo{
                    imagePath = env.ICON, text = env.NAME_ALT, subtext = env.VERSION_STRING
                }
            },
            {
                widgetName        = L["Config - About - Inspirations"],
                widgetType        = WidgetType.Container,
                widgetTransparent = true,
                children          = { Credit("Config - About - Inspirations - WaypointUI") }
            },
            {
                widgetName        = L["Config - About - Developer"],
                widgetType        = WidgetType.Container,
                widgetTransparent = true,
                children          = { Credit("Config - About - Developer - Name") }
            },
        }
    },
}
