-- PvPTooltip Event Manager
-- Handles WoW event registration and tooltip interception (Midnight 12.0.7+).

local EventManager = {}
PvPTooltip.EventManager = EventManager

local eventsRegistered = false

-- Initialize the event manager
function EventManager:Initialize()
    PvPTooltip:Debug("EventManager initializing...")

    if PvPTooltip:IsReady() then
        self:RegisterTooltipEvents()
    end

    PvPTooltip:Debug("EventManager initialized")
end

-- Register tooltip hook via the modern tooltip data API (retail 10.0.2+).
-- Blizzard fires this once per unit tooltip, after unit data is set, so there
-- is no OnShow race and no need for debounce/throttle machinery.
function EventManager:RegisterTooltipEvents()
    if eventsRegistered then
        return
    end

    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tooltip)
        if tooltip == GameTooltip then
            EventManager:OnUnitTooltip(tooltip)
        end
    end)

    -- Live modifier gate: pressing/releasing the configured key while a unit
    -- tooltip is shown re-renders it immediately (SetUnit rebuilds the tooltip
    -- and re-fires our post-call hook), instead of requiring a re-hover.
    local modFrame = CreateFrame("Frame")
    modFrame:RegisterEvent("MODIFIER_STATE_CHANGED")
    modFrame:SetScript("OnEvent", function()
        local mod = PvPTooltipDB and PvPTooltipDB.settings and PvPTooltipDB.settings.modifier
        if mod and mod ~= "always" then
            EventManager:RefreshActiveTooltip()
        end
    end)

    eventsRegistered = true
    PvPTooltip:Debug("Tooltip events registered (TooltipDataProcessor)")
end

-- Whether the optional modifier-key gate currently permits showing PvP info.
-- Shared by the unit tooltip and the name-based surfaces.
function EventManager:ModifierAllows()
    local mod = (PvPTooltipDB and PvPTooltipDB.settings and PvPTooltipDB.settings.modifier) or "always"
    if (mod == "shift" and not IsShiftKeyDown())
        or (mod == "ctrl" and not IsControlKeyDown())
        or (mod == "alt" and not IsAltKeyDown()) then
        return false
    end
    return true
end

-- A unit tooltip's data was set. Tooltips rebuild their lines on each SetUnit,
-- so we enhance directly.
function EventManager:OnUnitTooltip(tooltip)
    if not tooltip or not PvPTooltip:IsReady() then
        return
    end

    -- Modifier gate: optionally show PvP info only while a key is held.
    if not self:ModifierAllows() then
        return
    end

    self:ProcessTooltipUpdate(tooltip, GetTime())
end

-- Re-render the tooltip currently under the cursor so settings changes preview
-- live. SetUnit rebuilds the tooltip, which re-fires our post-call hook (no
-- duplicate lines). No-op when no unit tooltip is shown.
function EventManager:RefreshActiveTooltip()
    if not GameTooltip or not GameTooltip:IsShown() then
        -- TRP3 hides the GameTooltip and shows its own profile tooltip instead.
        if PvPTooltip.TRP3Integration then
            PvPTooltip.TRP3Integration:RefreshActiveTooltip()
        end
        return
    end
    local _, unit = GameTooltip:GetUnit()
    if unit and not (issecretvalue and issecretvalue(unit)) then
        GameTooltip:SetUnit(unit)
    end
end

-- Process the tooltip update with error handling and performance tracking.
function EventManager:ProcessTooltipUpdate(tooltip, startTime)
    local processingStartTime = startTime or GetTime()

    -- Don't require tooltip:IsShown(): on a fresh hover Blizzard runs the post-call
    -- before Show(), and some frames (PlayerFrame's health bar) never refresh after.
    if not tooltip then
        return
    end

    local unitName, unitID = tooltip:GetUnit()
    if not unitName or not unitID then
        return
    end

    -- Midnight 12.0: GetUnit() returns secret values in restricted contexts
    -- (world cursor / instanced content), even for units whose identity we're
    -- allowed to know (party/raid, open world). The "mouseover" token is a
    -- plain string resolving to the same hovered unit, so retry through it;
    -- units whose identity is truly restricted (arena enemies) return a secret
    -- name there too, and those can never be looked up — bail quietly.
    if issecretvalue and (issecretvalue(unitName) or issecretvalue(unitID)) then
        local mouseoverName = UnitName("mouseover")
        if issecretvalue(mouseoverName) or not mouseoverName then
            return
        end
        unitName, unitID = mouseoverName, "mouseover"
    end

    PvPTooltip:Debug("Processing tooltip for unit: " .. tostring(unitName) .. " (" .. tostring(unitID) .. ")")

    self:EnhanceTooltipForUnit(tooltip, unitID)

    local processingTime = (GetTime() - processingStartTime) * 1000 -- ms

    if PvPTooltip.Config and PvPTooltip.Config.Performance and
       PvPTooltip.Config.Performance.slowQueryThreshold and
       processingTime > PvPTooltip.Config.Performance.slowQueryThreshold then
        PvPTooltip:Debug(string.format("Slow tooltip processing: %.2fms for unit %s",
            processingTime, tostring(unitName)))
    end
end

-- Append the PvP block for `unitID` to `tooltip`. Returns true iff lines were
-- added. Takes the unit explicitly so it also serves tooltips that carry no unit
-- data of their own (TRP3's profile tooltip, built from plain AddLine calls).
function EventManager:EnhanceTooltipForUnit(tooltip, unitID)
    -- Best-effort: the hovered unit's active spec, used to highlight the matching
    -- Solo Shuffle / Blitz line. Only available when inspect data is present (party,
    -- arena, recently inspected); 0/nil otherwise, in which case all specs show plainly.
    local currentSpec ---@type number?
    if UnitIsPlayer(unitID) and GetInspectSpecialization then
        local spec = GetInspectSpecialization(unitID)
        if not (issecretvalue and issecretvalue(spec)) and spec and spec > 0 then
            currentSpec = spec
        end
    end

    local enhanceOk, result = pcall(self.EnhanceTooltipWithPvPInfo, self, tooltip, unitID, currentSpec)
    if not enhanceOk then
        PvPTooltip:Debug("Error enhancing tooltip: " .. tostring(result) .. " - graceful degradation")
        return false
    end
    return result
end

-- Enhance tooltip with PvP information. Errors are caught by the pcall in
-- EnhanceTooltipForUnit, so a broken lookup never breaks the underlying tooltip.
-- Returns true iff lines were added.
function EventManager:EnhanceTooltipWithPvPInfo(tooltip, unitID, currentSpec)
    if not (PvPTooltip.PlayerLookup and PvPTooltip.TooltipRenderer) then
        PvPTooltip:Debug("Lookup/renderer module not available - graceful degradation")
        return false
    end

    local playerData = PvPTooltip.PlayerLookup:FindPlayerData(unitID)
    if not playerData then
        -- No data for this player: leave the tooltip untouched (quiet).
        PvPTooltip:Debug("No PvP data found for unit: " .. tostring(unitID))
        return false
    end

    return PvPTooltip.TooltipRenderer:EnhanceTooltip(tooltip, playerData, currentSpec)
end

-- Append the PvP block to an arbitrary tooltip for a player identified by name
-- (not a unit). Used by LFG/Guild/Friends surfaces. Returns true iff PvP lines
-- were added, so a caller owning a fresh tooltip can decide keep vs. hide.
function EventManager:EnhanceTooltipByName(tooltip, fullName)
    if not tooltip or not fullName or not PvPTooltip:IsReady() then
        return false
    end

    -- Midnight 12.0: name may be a secret value (LFG APIs in restricted contexts).
    if issecretvalue and issecretvalue(fullName) then
        return false
    end

    if not self:ModifierAllows() then
        return false
    end

    if not (PvPTooltip.PlayerLookup and PvPTooltip.TooltipRenderer) then
        return false
    end

    local added = false
    local enhanceOk, err = pcall(function()
        local playerData = PvPTooltip.PlayerLookup:FindPlayerDataByName(fullName)
        if not playerData then
            return
        end
        if PvPTooltip.TooltipRenderer:EnhanceTooltip(tooltip, playerData) then
            added = true
            tooltip:Show()
        end
    end)
    if not enhanceOk then
        PvPTooltip:Debug("EnhanceTooltipByName error: " .. tostring(err) .. " - graceful degradation")
    end
    return added
end

-- Check if events are currently registered
function EventManager:AreEventsRegistered()
    return eventsRegistered
end

-- Return the module for proper loading
return EventManager
