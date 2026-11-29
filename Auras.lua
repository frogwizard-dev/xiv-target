local _, ns = ...
local Auras = {}
ns.Auras = Auras

-- Status effects under a bar, rendered by 12.1's AuraContainer (the engine picks and draws the
-- auras, so it keeps working where addons can't read aura data). Lessons carried over from
-- PersonalResourceTweaks: position the container before setting it up, never anchor anything to
-- it, and size the buttons ourselves (the engine makes them 0x0). One row per bar: Auras.New.

local SORT = AuraContainerSortMethod and AuraContainerSortMethod.Default
local SORT_DIR = AuraContainerSortDirection and AuraContainerSortDirection.Normal

local AuraKit = FrogLib.Auras -- the rows' building blocks (FrogLib's Auras.lua)

local Row = {}
Row.__index = Row

-- unit: the token the row is bound to; settings(): its table ({ enabled, mode, size, max });
-- timers, spacing and font are always the target row's (ns.db.auras).
function Auras.New(unit, settings)
    return setmetatable({ unit = unit, settings = settings, styled = {} }, Row)
end

function Row:StyleButton(slot)
    local cfg, shared, text = self.settings(), ns.db.auras, ns.db.text
    if slot.size ~= cfg.size and pcall(slot.button.SetSize, slot.button, cfg.size, cfg.size) then
        slot.size = cfg.size
    end
    local font, size = shared.font or text.font, math.max(9, math.floor(cfg.size * 0.46))
    ns.Media:SetFont(slot.stack, font, size, text.outline)
    ns.Media:SetFont(slot.duration, font, size, text.outline)
    slot.duration:SetShown(shared.showTimer)
end

function Row:MakeInit(harmful)
    local style = function(slot) self:StyleButton(slot) end
    return function(button)
        -- FFXIV prints the timer under the icon rather than on it.
        local slot = AuraKit.InitButton(button, { border = harmful and { 0.75, 0.12, 0.08 } or nil, style = style })
        table.insert(self.styled, slot)
    end
end

function Row:Layout()
    -- Extra line spacing leaves room for the timer printed under each icon.
    local cfg, shared = self.settings(), ns.db.auras
    return { elementWidth = cfg.size, elementHeight = cfg.size, elementSpacing = shared.spacing,
        lineSpacing = shared.spacing + (shared.showTimer and 12 or 0) }
end

function Row:Signature(top)
    local cfg = self.settings()
    return cfg.mode .. "|" .. cfg.max .. "|" .. top
end

-- top: how far below the anchor's bottom edge the icons start.
function Row:Build(parent, anchor, top)
    local cfg = self.settings()
    AuraKit.Release(self.container)
    self.container = nil
    local built = AuraKit.NewContainer(parent)
    if not built then return end

    built:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -top)
    AuraKit.Flow(built, "TOPLEFT", "RIGHT", "DOWN")

    wipe(self.styled)
    local keys = {}
    local layout = self:Layout()
    local function Add(key, filter, harmful)
        local ok, err = pcall(built.AddAuraGroup, built, key, filter, {
            maxFrameCount = cfg.max, sortMethod = SORT, sortDirection = SORT_DIR,
            initializeFrame = self:MakeInit(harmful), layout = layout,
        })
        if ok then keys[#keys + 1] = key else ns.Print("Couldn't set up status effects:", err) end
    end
    -- Your own debuffs first, like FFXIV; then everyone else's; then the unit's buffs.
    Add("mine", "HARMFUL|PLAYER", true)
    if cfg.mode == "all" then
        Add("others", "HARMFUL|!PLAYER", true)
        Add("buffs", "HELPFUL", false)
    end
    built:SetUnit(self.unit)
    built:UpdateAllAuras()
    self.container, self.keys = built, keys
    self.signature = self:Signature(top)
end

-- top: as in Build. Where the container sits is part of what it's built with, so moving it
-- means building it again. width: how long a line gets before it wraps. off: its bar is off too.
-- A row that's off is unbound, so it reads nothing behind a hidden frame.
function Row:Apply(parent, anchor, top, width, off)
    local cfg = self.settings()
    if off or not cfg.enabled then
        AuraKit.Release(self.container)
        self.container = nil
        return
    end
    if not self.container or self.signature ~= self:Signature(top) then
        self:Build(parent, anchor, top)
    end
    local container = self.container
    if not container then return end
    local layout = self:Layout()
    for _, key in ipairs(self.keys) do
        pcall(container.SetAuraGroupLayout, container, key, layout)
    end
    AuraKit.SetLineSize(container, width + 0.4)
    container:Show()
    for _, slot in ipairs(self.styled) do pcall(self.StyleButton, self, slot) end
end

-- The container is bound to a unit token; a new unit behind it needs a fresh parse.
function Row:UnitChanged()
    if self.container then pcall(self.container.UpdateAllAuras, self.container) end
end
