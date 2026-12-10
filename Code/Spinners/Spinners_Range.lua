--[[
    Spinners (Spinners_Shared.lua): out of range. While you have a target, each weapon's reach is
    checked a few times a second, and a spinner whose weapon can't reach is tinted, faded or hidden
    as Out of Range says (Spinners_Display.lua). Nothing runs without a target, or with Out of
    Range = Unchanged, and a spinner only changes when its answer does.

    A weapon's reach:
        - Melee weapons use a 5 yard item's range (ReachesMelee). Auto Attack has no range in WoW
          Forever.
        - A wand uses Shoot's.
        - Bows, guns and thrown weapons use the first ranged attack you know (Auto Shot, Shoot Bow,
          Throw...). They're also out of range when your target is in melee range, too close.
    When the game can't say (a target you can't attack), it isn't out of range.

    The game has its own swing range check (C_SwingTimer.EnableRangeCheck and
    PLAYER_SWING_RANGE_UPDATE), but in WoW Forever it gives no answers yet, and the game's own swing
    timer bars don't fade either.
]]

local env = select(2, ...)
local Config = env.Config
local Private = env.AX_Modules:Import("@\\Spinners\\Private")

local CHECK_INTERVAL = 0.2 -- seconds between checks while you have a target
-- An item whose range is 5 yards, about melee range (Voodoo Charm, as LibRangeCheck uses it). It
-- needn't be in your bags. Unlike in Retail, it answers on enemies in combat too.
local MELEE_RANGE_ITEM = 8149
local SHOOT_WAND = 5019
-- Ranged attacks, asked in this order: Auto Shot, Shoot, Shoot Bow, Shoot Gun, Shoot Crossbow,
-- Throw.
local RANGED_ATTACKS = { 75, 3018, 2480, 7918, 7919, 2764 }
local RANGED_SLOT = 18
-- A wand's item class and subclass (Enum.ItemClass.Weapon, Enum.ItemWeaponSubclass.Wand).
local WEAPON_CLASS, WAND_SUBCLASS = 2, 19

local driver = CreateFrame("Frame")
local wanted = false -- Out of Range changes the spinners' look, and they're on
local ticker ---@type FunctionContainer? checks while you have a target
local rangedAttack ---@type number|false|nil the spell for the ranged weapon's reach, false for none, nil to look up
local isWand = false



-- Reading the range

--- Whether `spinner` shows `look` (an Enum.OutOfRange value) now, since its weapon can't reach
--- your target. Edit Mode shows every spinner as usual.
---@param spinner Spinner
---@param look number
---@return boolean
function Private.ShowsOutOfRange(spinner, look)
    return spinner.outOfRange == true and not Private.editing and Config.Get(Config.Key.OutOfRange) == look
end

--- Whether a wand is in the ranged slot.
---@return boolean
local function IsWandEquipped()
    local itemID = GetInventoryItemID("player", RANGED_SLOT)
    if not itemID then return false end
    local _, _, _, _, _, classID, subclassID = C_Item.GetItemInfoInstant(itemID)
    return classID == WEAPON_CLASS and subclassID == WAND_SUBCLASS
end

--- The spell whose range is the ranged weapon's reach, or false when you know none. It's looked
--- up again after your spells or gear change.
---@return number|false
local function GetRangedAttack()
    if rangedAttack ~= nil then return rangedAttack end
    isWand = IsWandEquipped()
    rangedAttack = false
    if isWand then
        rangedAttack = SHOOT_WAND
        return rangedAttack
    end
    for _, spellID in ipairs(RANGED_ATTACKS) do
        if C_SpellBook.IsSpellKnown(spellID, Enum.SpellBookSpellBank.Player) then
            rangedAttack = spellID
            break
        end
    end
    return rangedAttack
end

--- Whether `spellID` reaches your target, or nil when the game can't say.
---@param spellID number
---@return boolean?
local function Reaches(spellID)
    local inRange = C_Spell.IsSpellInRange(spellID, "target")
    if inRange == nil or issecretvalue(inRange) then return nil end
    return inRange == true
end

--- Whether your target is in melee range, or nil when the game can't say.
---@return boolean?
local function ReachesMelee()
    local inRange = C_Item.IsItemInRange(MELEE_RANGE_ITEM, "target")
    if inRange == nil or issecretvalue(inRange) then return nil end
    return inRange == true
end

--- Saves whether `spinner`'s weapon can't reach your target, and recolors it.
---@param spinner Spinner
---@param out boolean
---@return boolean changed
local function SetOutOfRange(spinner, out)
    if spinner.outOfRange == out then return false end
    spinner.outOfRange = out
    Private.Tint(spinner)
    return true
end

--- Checks each weapon's reach, and shows the spinners whose answer changed.
local function CheckRange()
    local melee = ReachesMelee()
    local ranged
    local spellID = GetRangedAttack()
    if spellID then
        ranged = Reaches(spellID)
        if not isWand and melee == true then ranged = false end
    end
    local changed = false
    for swingType, spinner in pairs(Private.bySwingType) do
        local reaches = melee
        if swingType == Private.PlayerSwingType.Ranged then reaches = ranged end
        if SetOutOfRange(spinner, reaches == false) then changed = true end
    end
    if changed then Private.RefreshShown() end
end

--- Puts every spinner back in range.
local function ClearAll()
    local changed = false
    for _, spinner in ipairs(Private.spinners) do
        if SetOutOfRange(spinner, false) then changed = true end
    end
    if changed then Private.RefreshShown() end
end

--- Checks while you have a target and the spinners want it, and stops otherwise.
local function RefreshTicker()
    local target = UnitExists("target")
    local run = wanted and (issecretvalue(target) or target == true)
    if run then
        if not ticker then ticker = C_Timer.NewTicker(CHECK_INTERVAL, CheckRange) end
        CheckRange()
    elseif ticker then
        ticker:Cancel()
        ticker = nil
        ClearAll()
    end
end



-- Events

-- A new target starts or stops the checks. New spells or gear only mean looking the ranged attack
-- up again, which the next check does.
driver:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_TARGET_CHANGED" then
        RefreshTicker()
    else
        rangedAttack = nil
    end
end)

--- Follows the range while the spinners are on and Out of Range changes their look.
---@param on boolean the spinners are on
function Private.RefreshRangeEvents(on)
    wanted = on and Config.Get(Config.Key.OutOfRange) ~= env.Enum.OutOfRange.Unchanged
    if wanted then
        driver:RegisterEvent("PLAYER_TARGET_CHANGED")
        driver:RegisterEvent("SPELLS_CHANGED")
        driver:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    else
        driver:UnregisterAllEvents()
    end
    RefreshTicker()
end
