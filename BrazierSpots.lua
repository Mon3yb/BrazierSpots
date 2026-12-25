-- Brazier Spots: where the Brazier of Invocation works.
-- Locations: the in-game book "Brazier of Invocation: User's Manual".

local BRAZIER = 22057
local REENTRY_SECONDS = 15 * 60 -- coming back within this time counts as the same run
local MESSAGE_DELAY = 3         -- let the loading screen go away first

-- map = instance ID. The wings of a dungeon share one ID, so the text names the wing.
local SPOTS = {
    { map = 229, dungeon = "Lower Blackrock Spire", room = "War Master Voone's room",       boss = "Mor Grayhoof" },
    { map = 229, dungeon = "Upper Blackrock Spire", room = "The Beast's room",              boss = "Lord Valthalak" },
    { map = 429, dungeon = "Dire Maul East",        room = "Alzzin the Wildshaper's room",  boss = "Isalien" },
    { map = 329, dungeon = "Stratholme (Living)",   room = "Balnazzar's room",              boss = "Jarien and Sothos" },
    { map = 289, dungeon = "Scholomance",           room = "Ras Frostwhisper's room",       boss = "Kormok" },
}

local function IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

local function CurrentMap()
    if not IsInInstance() then return nil end
    local map = select(8, GetInstanceInfo())
    if IsSecret(map) then return nil end
    return map
end

local function HasSpot(map)
    for _, spot in ipairs(SPOTS) do
        if spot.map == map then return true end
    end
    return false
end

-- Tooltip --------------------------------------------------------------------

local function AddSpots(tooltip, data)
    if not tooltip or tooltip:IsForbidden() then return end
    local id = data and data.id
    if IsSecret(id) or id ~= BRAZIER then return end

    local here = CurrentMap()
    tooltip:AddLine(" ")
    tooltip:AddLine("Works in:", 1, 0.82, 0)
    for _, spot in ipairs(SPOTS) do
        if spot.map == here then -- the dungeon we are in: all green
            tooltip:AddDoubleLine(spot.dungeon .. ": " .. spot.room, spot.boss, 0.1, 1, 0.1, 0.1, 1, 0.1)
        else -- blue dungeon, white room, orange boss
            tooltip:AddDoubleLine("|cff69ccf0" .. spot.dungeon .. ":|r " .. spot.room, spot.boss, 1, 1, 1, 1, 0.5, 0)
        end
    end
    tooltip:Show()
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, AddSpots)

-- Messages -------------------------------------------------------------------

local function Print(text)
    print("|cffff8000Brazier Spots:|r " .. text)
end

local banner

local function ShowBanner(text)
    if not banner then
        banner = CreateFrame("Frame", nil, UIParent)
        banner:SetPoint("TOP", 0, -180)
        banner:SetFrameStrata("HIGH")
        banner.text = banner:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        banner.text:SetPoint("CENTER")
        banner.text:SetFont(STANDARD_TEXT_FONT, 24, "OUTLINE")
        banner.text:SetTextColor(1, 0.5, 0)
        banner.text:SetSpacing(4)
        -- dark box, so the text stays readable on bright ground
        local background = banner:CreateTexture(nil, "BACKGROUND")
        background:SetAllPoints()
        background:SetColorTexture(0, 0, 0, 0.65)
        banner.fade = banner:CreateAnimationGroup()
        local alpha = banner.fade:CreateAnimation("Alpha")
        alpha:SetFromAlpha(1)
        alpha:SetToAlpha(0)
        alpha:SetStartDelay(6)
        alpha:SetDuration(1.5)
        banner.fade:SetScript("OnFinished", function() banner:Hide() end)
    end
    banner.fade:Stop()
    banner.text:SetText(text)
    banner:SetSize(banner.text:GetStringWidth() + 40, banner.text:GetStringHeight() + 24)
    banner:Show()
    banner.fade:Play()
end

-- "bags", "bank" or nil
local function WhereIsBrazier()
    if C_Item.GetItemCount(BRAZIER) > 0 then return "bags" end
    if C_Item.GetItemCount(BRAZIER, true) > 0 then return "bank" end
end

local function Announce(map, where)
    local lines = {}
    for _, spot in ipairs(SPOTS) do
        if spot.map == map then
            local text = ("%s: %s summons %s"):format(spot.dungeon, spot.room, spot.boss)
            lines[#lines + 1] = text
            Print(text .. ".")
        end
    end
    if where == "bank" then
        lines[#lines + 1] = "Your brazier is in the bank!"
        Print("Your brazier is in the bank!")
    end
    ShowBanner(table.concat(lines, "\n"))
end

-- Entering a dungeon ---------------------------------------------------------

local insideMap        -- brazier dungeon we are in
local leftAt = {}      -- [map] = when we last left it

local function OnEnteringWorld(isLogin, isReload)
    local map = CurrentMap()
    if not HasSpot(map) then map = nil end
    if map == insideMap then return end

    if insideMap then leftAt[insideMap] = GetTime() end
    insideMap = map
    if not map or isLogin or isReload then return end

    -- Same run again (corpse run, repair trip): stay quiet.
    if leftAt[map] and GetTime() - leftAt[map] < REENTRY_SECONDS then return end

    C_Timer.After(MESSAGE_DELAY, function()
        if insideMap ~= map then return end
        local where = WhereIsBrazier()
        if where then Announce(map, where) end
    end)
end

-- "%s has been reset." in the client's language, as a Lua pattern
local RESET_PATTERN = "^" .. INSTANCE_RESET_SUCCESS
    :gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0")
    :gsub("%%%d?%$?s", ".+") .. "$"

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("CHAT_MSG_SYSTEM")
events:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "PLAYER_ENTERING_WORLD" then
        OnEnteringWorld(arg1, arg2)
    elseif not IsSecret(arg1) and arg1:match(RESET_PATTERN) then
        wipe(leftAt) -- a reset dungeon is a new run
    end
end)

-- Slash command --------------------------------------------------------------

SLASH_BRAZIERSPOTS1 = "/brazier"
SlashCmdList.BRAZIERSPOTS = function(input)
    if strtrim(input):lower() == "test" then
        Announce(289, WhereIsBrazier())
        return
    end
    -- In a brazier dungeon: show its message again. Elsewhere: list all spots.
    local map = CurrentMap()
    if HasSpot(map) then
        Announce(map, WhereIsBrazier())
        return
    end
    for _, spot in ipairs(SPOTS) do
        Print(("%s: %s summons %s."):format(spot.dungeon, spot.room, spot.boss))
    end
end
