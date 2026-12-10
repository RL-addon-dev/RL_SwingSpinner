--[[
    Saved variables. This file names them, sets their defaults and loads them when the addon loads
    (then fires env.Event.DatabaseReady). It also defines the settings' keys and accessors
    (Config.Key, Config.Get, Config.Set, Config.OnChange), and how the settings UI (AX_Settings)
    reads and writes them.

    Loads after Preload.lua and before libs\AX_Settings\AX_Settings.xml, which reads
    env.AX_SettingsOptions while it loads.

        RL_SwingSpinnerDB              settings
        RL_SwingSpinnerDB_Persistent   the spinners' positions, the settings window's
                                             position, and which migrations (Migrations\) have
                                             run
]]

local env = select(2, ...)

local CallbackRegistry = env.AX_Modules:Import("ax_modules\\callback-registry")
local SavedVariables = env.AX_Modules:Import("ax_modules\\saved-variables")
local Utils_Standard = env.AX_Modules:Import("ax_modules\\utils\\standard")
local WoWClient = env.AX_Modules:Import("ax_modules\\wow-client")

local Config = {}
env.Config = Config



-- Values of settings with a fixed set of choices. They're the positions of the options in the
-- settings' dropdowns (Setting_Schema.lua), so the two must list them in the same order.
local Enum = {}
env.Enum = Enum

-- Spinner Behavior (FillDirection): whether a spinner fills as its swing goes on, or starts full
-- and drains.
Enum.FillDirection = {
    Fill  = 1,
    Drain = 2
}

-- Style (Placement): where the spinners sit. At a fixed location placed in Edit Mode, beside the
-- cursor, or beside the target's nameplate. They're the style cards' order, not a dropdown's.
Enum.Placement = {
    Fixed     = 1,
    Cursor    = 2,
    Nameplate = 3
}

-- Nameplate Side (NameplateSide): which side of the nameplate the spinners sit on.
Enum.Side = {
    Right = 1,
    Left  = 2
}


-- Between Swings (BetweenSwings): when a spinner stays up once its weapon is ready to swing,
-- until the next swing.
Enum.BetweenSwings = {
    Never  = 1,
    Combat = 2,
    Always = 3
}

-- Look (ReadyStyle): how a spinner looks between swings, while it stays up.
Enum.ReadyStyle = {
    Empty  = 1,
    Faded  = 2, -- the full circle at Fade Opacity
    Full   = 3,
    Hidden = 4  -- no longer a choice. Between Swings = Never took its place.
}

-- Out of Range (OutOfRange): how a spinner looks while its weapon can't reach your target.
Enum.OutOfRange = {
    Unchanged = 1,
    Color     = 2, -- tinted with Out of Range's Color
    Faded     = 3, -- at most Out of Range's Fade Opacity
    Hidden    = 4
}



-- Defaults

local NAME = "RL_SwingSpinnerDB"
local NAME_PERSISTENT = "RL_SwingSpinnerDB_Persistent"

local SPINNER_KEYS = { "MainHand", "OffHand", "Ranged" }
local SPINNER_COLORS = {
    MainHand = { r = 1, g = 0.82, b = 0.25 }, -- gold, with Default Color off
    OffHand  = { r = 1, g = 0.5, b = 0 },     -- the addon's name color
    Ranged   = { r = 0.45, g = 0.9, b = 0.3 },
}

-- Each spinner's settings, saved as <spinner><setting> ("MainHandScale"). The spinner's own
-- key ("MainHand") is whether it's used.
local SPINNER_DEFAULTS = {
    [""]    = true,
    Scale   = 100, -- percent
    Opacity = 100, -- percent
}

-- Settings every spinner shares.
local DB_DEFAULTS = {
    -- Each spinner shows while its swing is filling, and between swings as BetweenSwings says.
    BetweenSwings = Enum.BetweenSwings.Never,
    FillDirection = Enum.FillDirection.Fill,
    ReadyStyle   = Enum.ReadyStyle.Full,
    ReadyOpacity = 35,    -- percent, a ready spinner's opacity with Look = Fade
    Countdown    = false, -- seconds left, in the middle of the circle
    CombineHands = false, -- the off hand is the main hand's circle's left half
    CombineRanged = false, -- the ranged spinner shares the main hand's circle
    Placement    = Enum.Placement.Fixed,
    -- Cursor style: from the cursor's tip to the row's left edge, in points.
    CursorOffsetX = 24,
    CursorOffsetY = -8,
    CursorStack   = false,
    CursorCenter  = false,
    -- Nameplate style.
    NameplateSide     = Enum.Side.Right,
    NameplateGap      = 4, -- points from the nameplate
    NameplateFriendly = false, -- friendly targets' nameplates count too
    -- While a weapon can't reach your target.
    OutOfRange        = Enum.OutOfRange.Unchanged,
    OutOfRangeColor   = { r = 1, g = 0.2, b = 0.15 },
    OutOfRangeOpacity = 40, -- percent, with Out of Range = Fade
}
for _, spinner in ipairs(SPINNER_KEYS) do
    for setting, value in pairs(SPINNER_DEFAULTS) do DB_DEFAULTS[spinner .. setting] = value end
    DB_DEFAULTS[spinner .. "Color"] = SPINNER_COLORS[spinner]
    -- The game's own art, untinted, instead of Color. Only the main hand starts with it.
    DB_DEFAULTS[spinner .. "GameColor"] = spinner == "MainHand"
end

-- The keys settings are saved under, one per default above. Pass them to Config.Get / Set /
-- OnChange (below) and the schema's `key`: Config.Get(Config.Key.BetweenSwings).
local Key = {}
for name in pairs(DB_DEFAULTS) do Key[name] = name end
Config.Key = Utils_Standard.Strict(Key, "setting key")

Config.DB = nil
Config.DBPersistent = nil

local MIGRATIONS = {} -- in the order Migrations.xml loads them

--- Registers a saved-data migration (one file in Migrations\). It runs once, when the saved
--- variables load, and is remembered by its flag in the persistent table.
---@param migration { flag: string, run: fun(data: table, persistent: table) }
function Config.RegisterMigration(migration)
    assert(type(migration.flag) == "string" and type(migration.run) == "function",
        "migration needs a flag and run")
    for _, existing in ipairs(MIGRATIONS) do
        assert(existing.flag ~= migration.flag, "migration flag used twice: " .. migration.flag)
    end
    MIGRATIONS[#MIGRATIONS + 1] = migration
end

local function RunMigrations()
    local data, persistent = Config.DB:GetData(), Config.DBPersistent:GetData()
    for _, migration in ipairs(MIGRATIONS) do
        if not persistent[migration.flag] then
            persistent[migration.flag] = true
            migration.run(data, persistent)
        end
    end
end

--- Loads the saved variables with their defaults, then fires env.Event.DatabaseReady.
function Config.LoadDB()
    Config.DB = SavedVariables.RegisterDatabase(NAME).defaults(DB_DEFAULTS)
    Config.DBPersistent = SavedVariables.RegisterDatabase(NAME_PERSISTENT).defaults({})
    RunMigrations()

    CallbackRegistry.Trigger(env.Event.DatabaseReady)
end

--- A setting's value, or its default. Only after env.Event.DatabaseReady.
---@param key string a Config.Key value
---@return any
function Config.Get(key)
    return Config.DB:GetVariable(key)
end

--- Saves a setting. If the value changed, its Config.OnChange callbacks run.
---@param key string a Config.Key value
---@param value any
function Config.Set(key, value)
    -- A color the same as its default isn't saved, so a later change of default still applies.
    -- The color picker saves its color as soon as it's shown, a little rounded.
    local default = DB_DEFAULTS[key]
    if type(value) == "table" and type(default) == "table" then
        local same = true
        for _, channel in ipairs({ "r", "g", "b" }) do
            if math.abs((value[channel] or 0) - default[channel]) > 0.005 then same = false end
        end
        if same then value = nil end
    end
    Config.DB:SetVariable(key, value)
end

--- Calls `callback(event, value)` whenever a setting is changed (by Config.Set or the settings).
---@param key string a Config.Key value
---@param callback fun(event: string, value: any)
function Config.OnChange(key, callback)
    SavedVariables.OnChange(NAME, key, callback)
end

--- Calls `callback()` whenever any setting changes.
---@param callback function
function Config.OnAnyChange(callback)
    for key in pairs(DB_DEFAULTS) do Config.OnChange(key, callback) end
end

--- The persistent table itself (positions and flags), after env.Event.DatabaseReady.
---@return table
function Config.GetPersistent()
    return Config.DBPersistent:GetData()
end

-- Saved variables exist once the addon has loaded.
CallbackRegistry.Add(WoWClient.Event.OnAddonLoaded, Config.LoadDB)



-- AX_Settings (libs\AX_Settings): read when AX_Settings.xml loads, after this file.
env.AX_SettingsOptions = {
    prefix  = "RLSS",
    title   = env.NAME,
    storage = {
        get = Config.Get,
        set = Config.Set,
    },
    windowPosition = {
        get = function()
            local stored = Config.DBPersistent and Config.DBPersistent:GetData()
            return stored and stored.settingWindowPosition
        end,
        set = function(position)
            Config.DBPersistent:GetData().settingWindowPosition = position
        end,
    },
    getSchema = function() return env.AX_Modules:Import("@\\Setting\\Schema").SCHEMA end,
}
