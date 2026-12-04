--[[
    Preview (Preview_Shared.lua): a background for the stage, the Character window's scene for
    the player's race. It's off for now (SHOW_BACKDROP), since the open section reads cleaner. It
    may come back behind the player's own model.
]]

local env = select(2, ...)
local Shared = env.AX_Modules:Import("@\\Setting\\Preview\\Shared")

local STAGE_INSET = Shared.STAGE_INSET

---@class BackdropArt : Frame one copy of the art
---@field pieces Texture[] the game's four pieces
---@field mirrored boolean flipped, with its narrow pieces on the left

-- The background: the Character window's scene for the player's race (DressUpBackground).
local BACKDROP_PATH = "Interface\\DressUpFrame\\DressUpBackground-"
local BACKDROP_SHADE = 0.45 -- darkened, so the spinner and words stand out
local BACKDROP_FOCUS = 0.45 -- the share of the art's height, from its top, the stage centers on
local BACKDROP_ZOOM = 1.25 -- 1 shows the art's whole height, more zooms in
Shared.SHOW_BACKDROP = false -- off for now, the open section reads cleaner

--- The background behind the scenes: the player's race's scene from the Character window, darkened
--- so the spinner stands out. The art is tall, so it's scaled to the stage's height, and copies
--- side by side fill its width, every other one mirrored so their edges meet.
---@param stage Frame
local function Backdrop(stage)
    local frame = CreateFrame("Frame", nil, stage)
    frame:SetPoint("TOPLEFT", stage, "TOPLEFT", STAGE_INSET, -STAGE_INSET)
    frame:SetPoint("BOTTOMRIGHT", stage, "BOTTOMRIGHT", -STAGE_INSET, STAGE_INSET)
    frame:SetFrameLevel(stage:GetFrameLevel() + 1)
    frame:SetClipsChildren(true)
    frame:EnableMouse(false)
    local path = BACKDROP_PATH .. (select(2, UnitRace("player")) or "Human")

    -- One copy of the art: the game's four pieces, 256 and 64 wide, 256 and 128 tall. A mirrored
    -- copy is flipped, with its narrow pieces on the left.
    local function Copy(mirrored)
        local art = CreateFrame("Frame", nil, frame) --[[@as BackdropArt]]
        art.pieces = {}
        for i = 1, 4 do
            local piece = art:CreateTexture(nil, "BACKGROUND")
            piece:SetTexture(path .. i)
            piece:SetVertexColor(BACKDROP_SHADE, BACKDROP_SHADE, BACKDROP_SHADE)
            if mirrored then piece:SetTexCoord(1, 0, 0, 1) end
            art.pieces[i] = piece
        end
        local p = art.pieces
        local wide, narrow = 1, 2
        p[wide]:SetPoint("TOP", art, "TOP")
        p[wide]:SetPoint(mirrored and "RIGHT" or "LEFT", art, mirrored and "RIGHT" or "LEFT")
        p[narrow]:SetPoint(mirrored and "TOPRIGHT" or "TOPLEFT", p[wide], mirrored and "TOPLEFT" or "TOPRIGHT")
        p[wide + 2]:SetPoint("TOP", p[wide], "BOTTOM")
        p[narrow + 2]:SetPoint("TOP", p[narrow], "BOTTOM")
        p[wide + 2]:SetPoint("LEFT", p[wide], "LEFT")
        p[narrow + 2]:SetPoint("LEFT", p[narrow], "LEFT")
        return art
    end

    local copies = {}
    local function Layout()
        local height = frame:GetHeight()
        local unit = height * BACKDROP_ZOOM / 384
        if unit <= 0 then return end
        local width = 320 * unit
        -- An odd number of copies, the middle one unmirrored and centered.
        local count = math.ceil(frame:GetWidth() / width / 2) * 2 + 1
        for i = 1, count do
            local mirrored = (i - (count + 1) / 2) % 2 == 1
            local art = copies[i]
            if not art or art.mirrored ~= mirrored then
                if art then art:Hide() end
                art = Copy(mirrored)
                art.mirrored = mirrored
                copies[i] = art
            end
            local p = art.pieces
            local wide, narrow = 1, 2
            p[wide]:SetSize(256 * unit, 256 * unit)
            p[narrow]:SetSize(64 * unit, 256 * unit)
            p[wide + 2]:SetSize(256 * unit, 128 * unit)
            p[narrow + 2]:SetSize(64 * unit, 128 * unit)
            art:SetSize(width, 384 * unit)
            art:ClearAllPoints()
            art:SetPoint("CENTER", frame, "CENTER", (i - (count + 1) / 2) * width,
                (BACKDROP_FOCUS - 0.5) * 384 * unit)
            art:Show()
        end
        for i = count + 1, #copies do copies[i]:Hide() end
    end
    frame:SetScript("OnSizeChanged", Layout)
    Layout()
end

Shared.Backdrop = Backdrop
