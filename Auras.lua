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

-- One container per row for the whole session: the engine never frees an aura group's buttons (ten at a time),
-- so a new container for each change left the old one's behind. It hangs from a holder of ours, placed before any
-- group is added (a container with no rect never shows an aura) and moved instead of the container. Groups are
-- only ever added: "mine" first, then others' debuffs and buffs the first time mode "all" wants them; after that
-- the mode turns them on and off.
function Row:Build(parent)
    local built = AuraKit.NewContainer(parent)
    if not built then return false end
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(1, 1)
    built:SetPoint("TOPLEFT", holder, "TOPLEFT")
    AuraKit.Flow(built, "TOPLEFT", "RIGHT", "DOWN")
    self.container, self.holder, self.keys, self.has, self.on = built, holder, {}, {}, {}
    return true
end

function Row:AddGroup(key, filter, harmful)
    local cfg = self.settings()
    local ok, err = pcall(self.container.AddAuraGroup, self.container, key, filter, {
        maxFrameCount = cfg.max, sortMethod = SORT, sortDirection = SORT_DIR,
        initializeFrame = self:MakeInit(harmful), layout = self:Layout(),
    })
    if ok then
        self.keys[#self.keys + 1] = key
        self.has[key], self.on[key] = true, true
    else
        ns.Print("Couldn't set up status effects:", err)
    end
end

-- top: how far below the anchor's bottom edge the icons start; width: how long a line gets before it wraps;
-- off: its bar is off too. A row that's off is unbound, so it reads nothing behind a hidden frame.
function Row:Apply(parent, anchor, top, width, off)
    local cfg = self.settings()
    if off or not cfg.enabled then
        if self.container and self.bound then
            pcall(self.container.SetUnit, self.container, "none")
            self.container:Hide()
            self.bound = false
        end
        return
    end
    if not self.container and not self:Build(parent) then return end
    local container = self.container
    self.holder:ClearAllPoints()
    self.holder:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -top)
    -- Your own debuffs first, like FFXIV; then everyone else's; then the unit's buffs.
    if not self.has.mine then self:AddGroup("mine", "HARMFUL|PLAYER", true) end
    local all = cfg.mode == "all"
    if all and not self.has.others then
        self:AddGroup("others", "HARMFUL|!PLAYER", true)
        self:AddGroup("buffs", "HELPFUL", false)
    end
    local layout = self:Layout()
    for _, key in ipairs(self.keys) do
        -- (Each switch makes the engine parse every aura again, so only on a change.)
        local wanted = key == "mine" or all
        if self.on[key] ~= wanted and pcall(container.SetAuraGroupEnabled, container, key, wanted) then
            self.on[key] = wanted
        end
        pcall(container.SetAuraGroupMaxFrameCount, container, key, cfg.max)
        pcall(container.SetAuraGroupLayout, container, key, layout)
    end
    AuraKit.SetLineSize(container, width + 0.4)
    container:Show()
    -- Bound last, once it has groups: the engine only listens for aura events then.
    if not self.bound then
        container:SetUnit(self.unit)
        container:UpdateAllAuras()
        self.bound = true
    end
    for _, slot in ipairs(self.styled) do pcall(self.StyleButton, self, slot) end
end

-- The container is bound to a unit token; a new unit behind it needs a fresh parse.
function Row:UnitChanged()
    if self.container and self.bound then pcall(self.container.UpdateAllAuras, self.container) end
end
