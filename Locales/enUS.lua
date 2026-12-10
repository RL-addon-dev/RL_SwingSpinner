-- The English strings, and the base for other locales: a key they don't translate shows this
-- text. Grouped by area, as the settings show them, and sorted by key within each group.



local env = select(2, ...)
local L = env.L

-- Spinners
L["Spinner - MainHand"] = "Main Hand"
L["Spinner - OffHand"] = "Off Hand"
L["Spinner - Ranged"] = "Ranged"

-- General
L["Config - Countdown"] = "Show Countdown"
L["Config - FillDirection"] = "Spinner Behavior"
L["Config - FillDirection - 1"] = "Fill"
L["Config - FillDirection - 2"] = "Drain"
L["Config - General"] = "General"
L["Config - Behavior"] = "Behavior"
L["Config - ReadyOpacity"] = "Fade Opacity"

-- Between Swings
L["Config - BetweenSwings - Title"] = "Between Swings"
L["Config - BetweenSwings"] = "Show"
L["Config - BetweenSwings - 1"] = "Never"
L["Config - BetweenSwings - 2"] = "In Combat"
L["Config - BetweenSwings - 3"] = "Always"
L["Config - BetweenSwings - Description"] = "When a spinner stays up once its weapon is ready."
L["Config - ReadyStyle"] = "Look"
L["Config - ReadyStyle - 1"] = "Empty"
L["Config - ReadyStyle - 2"] = "Fade"
L["Config - ReadyStyle - 3"] = "Full"
L["Config - ReadyStyle - Description"] = "How a spinner looks between swings."

-- Out of Range
L["Config - OutOfRange - Title"] = "Out of Range"
L["Config - OutOfRange"] = "Look"
L["Config - OutOfRange - 1"] = "Unchanged"
L["Config - OutOfRange - 2"] = "Color"
L["Config - OutOfRange - 3"] = "Fade"
L["Config - OutOfRange - 4"] = "Hide"
L["Config - OutOfRange - Description"] =
"How a spinner looks while your target is out of its weapon's reach. " ..
"Bows, guns and thrown weapons are also out of range when your target is too close."
L["Config - OutOfRangeColor"] = "Color"
L["Config - OutOfRangeOpacity"] = "Fade Opacity"

-- Style
L["Config - Style"] = "Style"
L["Config - Style - Fixed"] = "Fixed"
L["Config - Style - Fixed - Description"] = "The spinners stay where you place them in Edit Mode."
L["Config - Style - Cursor"] = "Cursor"
L["Config - Style - Cursor - Description"] =
"The spinners follow your mouse pointer. With a controller, they use their fixed location."
L["Config - Style - Nameplate"] = "Nameplate"
L["Config - Style - Nameplate - Description"] = "The spinners sit beside your target's nameplate and move with it."
L["Config - Style - Preview - Enemy"] = "Enemy"
L["Config - Style - Preview - Hint"] = "Click to switch"
L["Config - CursorOffsetX"] = "Horizontal Offset"
L["Config - CursorOffsetX - Description"] = "From the pointer's tip to the first spinner. Higher is further right."
L["Config - CursorOffsetY"] = "Vertical Offset"
L["Config - CursorOffsetY - Description"] = "From the pointer's tip to the spinners. Higher is further up."
L["Config - CursorStack"] = "Stack Spinners"
L["Config - CursorStack - Description"] =
"The off hand and ranged spinners sit inside the main hand's circle, at its size and opacity. " ..
"Spinners combined with the main hand stay in its circle."
L["Config - CursorCenter"] = "Center on Pointer"
L["Config - CursorCenter - Description"] = "The stacked spinners circle the pointer's tip instead of sitting beside it."
L["Config - NameplateSide"] = "Side"
L["Config - NameplateSide - 1"] = "Right"
L["Config - NameplateSide - 2"] = "Left"
L["Config - NameplateSide - Description"] = "Which side of the nameplate the spinners sit on."
L["Config - NameplateGap"] = "Gap"
L["Config - NameplateGap - Description"] = "Points between the nameplate and the spinners."
L["Config - NameplateFriendly"] = "Include Friendly Targets"
L["Config - NameplateFriendly - Description"] =
"Spinners also sit beside friendly targets' nameplates. Off, they only follow enemies and neutral targets."
L["Config - Position - EditMode"] = "Fixed Location"
L["Config - Position - EditMode - Description"] =
"Open Edit Mode to drag each spinner where you want it. Click one to change its size and opacity."
L["Config - Position - Reset"] = "Reset Positions"
L["Config - Position - Reset - Button"] = "Reset"

-- Each spinner
L["Config - CombineHands"] = "Combine With Main Hand"
L["Config - CombineHands - Description"] =
"Shares the main hand's circle as its left half. " ..
"It uses the main hand's location, size and opacity."
L["Config - CombineRanged"] = "Combine With Main Hand"
L["Config - CombineRanged - Description"] =
"Shares the main hand's circle, which shows the weapon you attacked with last. " ..
"It uses the main hand's location, size and opacity, and keeps its own color."
L["Config - Spinner - Color"] = "Color"
L["Config - Spinner - GameColor"] = "Default Color"
L["Config - Spinner - GameColor - Description"] = "Uses the game's own colors. Untick it to pick your own."
L["Config - Spinner - Opacity"] = "Opacity"
L["Config - Spinner - Enable"] = "Enable"
L["Config - Spinner - Enable - MainHand - Description"] =
"Spinner shows for main hand swings, with a main hand weapon equipped or unarmed."
L["Config - Spinner - Enable - OffHand - Description"] = "Spinner only shows when an off hand weapon is equipped."
L["Config - Spinner - Enable - Ranged - Description"] = "Spinner only shows when a ranged weapon is equipped."
L["Config - Spinner - Size"] = "Size"

-- About
L["Config - About"] = "About"
L["Config - About - Developer"] = "Developer"
L["Config - About - Developer - Name"] = "RL"
L["Config - About - Developer - Name - Description"] = "Just a dude doing this for fun"
L["Config - About - Inspirations"] = "Addon Inspirations"
L["Config - About - Inspirations - WaypointUI"] = "WaypointUI by AdaptiveX"
L["Config - About - Inspirations - WaypointUI - Description"] =
"Core of this addon's settings UI was based on AdaptiveX's hard work."
