local _, ns = ...

-- Optionally fades out your target's nameplate (Blizzard's or any nameplate addon's, since they
-- sit on the same plate), so the target bar is the only bar showing for it. It changes the plate's
-- alpha rather than hiding it, which the game still allows in combat. Plates get reused for other
-- units, so a faded one goes back to full as soon as it changes hands. Nothing listens while it's off.
local hidden -- the plate we faded
local events = CreateFrame("Frame")
local listening = false

local function Restore()
    if hidden then hidden:SetAlpha(1) end
    hidden = nil
end

-- The target's plate faded and any other given back, written only when the target's plate changes (or `force`: a
-- plate just handed to a unit may have had its opacity reset). Under the gamepad interface plates are left alone: a
-- nameplate touched by an addon gets the game's interact targeting forbidden there.
local function Fade(force)
    local plate = not FrogLib.Util.GamepadUI() and C_NamePlate.GetNamePlateForUnit("target") or nil
    if plate == hidden and not force then return end
    Restore()
    if plate then
        plate:SetAlpha(0)
        hidden = plate
    end
end

local EVENTS = { "PLAYER_TARGET_CHANGED", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "PLAYER_ENTERING_WORLD",
    "INPUT_DEVICE_INTERFACE_TRANSITION" }

local function Update()
    local on = ns.db and ns.db.hideTargetPlate and true or false
    if on ~= listening then
        listening = on
        for _, event in ipairs(EVENTS) do
            if on then pcall(events.RegisterEvent, events, event) else pcall(events.UnregisterEvent, events, event) end
        end
    end
    if on then Fade() else Restore() end
end
ns.UpdateTargetPlate = Update

-- Any plate coming or going: the target's looked up again, so the plate we faded is given back once it's no longer
-- the target's (whether the target still finds it at its removal or not, it's given back by the time the game hands
-- it to another unit: that unit's arrival looks again). A plate arriving is faded even if it's the one we faded
-- already. The plate frames are compared: whether two units are the same can be secret, and is never tested. The
-- gamepad interface's switch is read a frame later, once it's done.
local function FadeLater() Fade() end
events:SetScript("OnEvent", function(_, event)
    if event == "INPUT_DEVICE_INTERFACE_TRANSITION" then
        C_Timer.After(0, FadeLater)
    else
        Fade(event == "NAME_PLATE_UNIT_ADDED")
    end
end)
