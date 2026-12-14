-- Raid Debuff Watch
--
-- A row of icons, one per raid debuff, for your hostile target. Each spot
-- shows the debuff's icon in grey ("missing"). Over it sits one of the game's
-- aura containers pointed at your target, filtered to that debuff from ANY
-- caster: when the debuff is on, the game draws its icon in colour there, with
-- the time left and the stack count, covering the grey one.
--
-- Forever hides the target's auras from addons in combat, so the addon never
-- reads them: like Warlock Kit and BetterBlizzPlates, it lets the game draw.
--
-- Spell IDs come from ForeverAuras' SpellNameData.lua (every ID the Forever
-- client has for that name); extra IDs (NPC versions) do no harm.
--
-- Debuffs that are personal in Forever (Improved Shadow Bolt, Shadow Weaving,
-- Improved Scorch, Winter's Chill, Stormstrike) are left out on purpose.
--
-- Options: Esc > Options > AddOns > Raid Debuff Watch, or /rdw.
-- /rdw lock   lock or unlock (unlocked: drag to move, shown without target)

-- The addon's folder name (for its own icon), whatever the folder is called.
local ADDON_FOLDER = ...

local NAME = "|cffff7f3fRaid Debuff Watch|r"

local DEBUFFS = {
    { key = "elements", name = "Curse of the Elements", on = true, classes = { WARLOCK = true },
      ids = { 1311680, 1311677, 1311676, 440892, 11724, 11723, 402792 } },
    { key = "reckless", name = "Curse of Recklessness", on = true, classes = { WARLOCK = true },
      ids = { 11717, 7659, 7658, 704, 16231, 1225841 } },
    -- Sunder Armor and Expose Armor don't stack: one spot for both. Two
    -- containers in it, Expose Armor's over Sunder Armor's, so when both are
    -- on the target, Expose Armor shows (a 5-point Expose Armor, the usual
    -- one, is worth 5 Sunders).
    { key = "armor", name = "Sunder / Expose Armor", on = true, classes = { WARRIOR = true, ROGUE = true },
      ids = { 11597, 11596, 8380, 7405, 7386, 11971, 13444, 15502, 15572, 16145, 21081, 24317, 25051, 27991, 365663,
              11198, 11197, 8650, 8649, 8648, 8647, 8651, 8652 },
      layers = {
          { key = "armor_expose", ids = { 11198, 11197, 8650, 8649, 8648, 8647, 8651, 8652 } },
          { key = "armor_sunder", ids = { 11597, 11596, 8380, 7405, 7386, 11971, 13444, 15502, 15572, 16145, 21081, 24317, 25051, 27991, 365663 } },
      },
      -- The grey icon: both, half each (Sunder Armor left, Expose Armor
      -- right), or just the one your group can apply.
      greys = { { class = "WARRIOR", id = 11597 }, { class = "ROGUE", id = 11198 } } },
    { key = "faerie", name = "Faerie Fire", on = true, classes = { DRUID = true },
      ids = { 9907, 9749, 778, 770, 784, 1070, 6950, 13424, 13752, 16498, 20656, 21670, 1286041, 1288561, 1289452 } },
    -- Demoralizing Shout and Roar don't stack either: one spot, Shout over
    -- Roar (about as strong: 140 and 138 attack power at top rank). Any
    -- warrior can shout (no stance needed), but only a druid in Bear Form can
    -- roar, so only druid tanks count ("ROAR", see RoarDruid below).
    { key = "demo", name = "Demoralizing Shout / Roar", on = true, classes = { WARRIOR = true, ROAR = true },
      ids = { 11556, 11555, 11554, 6190, 1160, 13730, 16244, 19778, 23511, 27579,
              9898, 9747, 9490, 1735, 99, 10968, 15727, 15971, 20753, 27551 },
      layers = {
          { key = "demo_shout", ids = { 11556, 11555, 11554, 6190, 1160, 13730, 16244, 19778, 23511, 27579 } },
          { key = "demo_roar", ids = { 9898, 9747, 9490, 1735, 99, 10968, 15727, 15971, 20753, 27551 } },
      },
      greys = { { class = "WARRIOR", id = 11556 }, { class = "ROAR", id = 9898 } } },
    { key = "thunder", name = "Thunder Clap", on = true, classes = { WARRIOR = true },
      ids = { 11581, 11580, 8205, 8204, 8198, 6343, 11582, 13532, 413589, 461810, 461826, 461827, 461828, 461829, 461830 } },
    { key = "mark", name = "Hunter's Mark", on = true, classes = { HUNTER = true },
      ids = { 14325, 14324, 14323, 1130, 1213268 } },
    { key = "crusader", name = "Judgement of the Crusader", on = true, classes = { PALADIN = true },
      ids = { 20303, 20302, 20301, 20300, 20188, 21183, 25942, 25943, 456496 } },
    { key = "wisdom", name = "Judgement of Wisdom", on = true, classes = { PALADIN = true },
      ids = { 20355, 20354, 20353, 20352, 20268, 20186, 25757, 25758 } },
    { key = "light", name = "Judgement of Light", on = true, classes = { PALADIN = true },
      ids = { 20346, 20345, 20344, 20343, 20342, 20341, 20267, 20185, 25752, 25753, 28775 } },
    { key = "weakness", name = "Curse of Weakness", on = false, classes = { WARLOCK = true },
      ids = { 11708, 11707, 7646, 6205, 1108, 702, 1109, 8552, 11980, 12493, 12741, 17227, 18267, 21007 } },
}

-- Debuffs of which each player of the class can keep only one on a target
-- at a time: one curse per warlock, one judgement per paladin. With fewer
-- such players than debuffs, the row shows one shared spot per player
-- (the game fills them with whichever of these debuffs are on), instead of
-- one spot per debuff with the rest staying grey for nothing.
local EXCLUSIVE = {
    { key = "curses", class = "WARLOCK", members = { "elements", "reckless", "weakness" } },
    { key = "judgements", class = "PALADIN", members = { "crusader", "wisdom", "light" } },
}
local BY_KEY = {}
for _, d in ipairs(DEBUFFS) do BY_KEY[d.key] = d end
local GROUP_OF = {}
for _, g in ipairs(EXCLUSIVE) do
    for _, k in ipairs(g.members) do GROUP_OF[k] = g end
end

local DEFAULT_SIZE, GAP = 30, 3

local db
local bar               -- the row
local spots = {}        -- [key] = { f = spot frame, grey = texture, c = container }
local failed            -- the game refused a container: stop trying
local pendingLayout     -- a layout asked for in combat, done when it ends

local function Print(msg) print(NAME .. ": " .. msg) end

local function IsOn(d)
    local v = db.on[d.key]
    if v == nil then return d.on end
    return v
end

-- A value, or nil when the game hides it (a secret value).
local function Plain(v)
    if v ~= nil and issecretvalue and issecretvalue(v) then return nil end
    return v
end

----------------------------------------------------------------------------
-- Which druids can roar: only in Bear Form, so in practice only tanks.
-- A druid counts if the group role says TANK, or if their talents have
-- Thick Hide (every raid tank build on Wowhead takes it 3/3, no DPS build
-- does). A druid whose talents can't be read yet still counts, as before,
-- unless they chose the Healer or Damage role.
-- Talents of others are read by inspecting them (out of combat, in range,
-- one at a time); see the inspect queue further down.
----------------------------------------------------------------------------
local THICK_HIDE = { [16929] = true, [16930] = true, [16931] = true, [19609] = true, [1306459] = true }
local thickHide = {}   -- [guid] = Thick Hide rank read from the talents
local playerThick      -- the same for you

-- Thick Hide's rank in the talents just inspected (inspect true) or yours,
-- or nil when they can't be read.
local function ReadThickHide(inspect)
    -- Forever's talent trees (C_Traits), matched by spell ID (any language).
    if C_Traits and C_Traits.GetConfigInfo then
        local configId
        if inspect then
            configId = Constants and Constants.TraitConsts and Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID
        else
            local S = C_SpecializationInfo
            if S and S.GetActiveSpecGroup and S.GetCombatConfigIDForSpecGroup then
                local ok, id = pcall(function() return S.GetCombatConfigIDForSpecGroup(S.GetActiveSpecGroup()) end)
                configId = ok and Plain(id) or nil
            end
            if not configId and C_ClassTalents and C_ClassTalents.GetActiveConfigID then
                local ok, id = pcall(C_ClassTalents.GetActiveConfigID)
                configId = ok and Plain(id) or nil
            end
        end
        if configId then
            local ok, rank, spent = pcall(function()
                local config = C_Traits.GetConfigInfo(configId)
                if not config or not config.treeIDs then return nil end
                local found, total = nil, 0
                for _, treeId in ipairs(config.treeIDs) do
                    for _, nodeId in ipairs(C_Traits.GetTreeNodes(treeId) or {}) do
                        local node = C_Traits.GetNodeInfo(configId, nodeId)
                        if node and node.ID ~= 0 and node.entryIDs then
                            -- Ranks the player chose (not those the tree grants
                            -- for free, which an empty read would still show).
                            local r = tonumber(Plain(node.ranksPurchased or node.currentRank or node.activeRank)) or 0
                            total = total + r
                            for _, entryId in ipairs(node.entryIDs) do
                                local entry = C_Traits.GetEntryInfo(configId, entryId)
                                local def = entry and entry.definitionID and C_Traits.GetDefinitionInfo(entry.definitionID)
                                if def and THICK_HIDE[def.spellID] then found = r end
                            end
                        end
                    end
                end
                return found, total
            end)
            -- No point spent at all: the talents weren't really read.
            if ok and rank and (spent or 0) > 0 then return rank end
        end
    end
    -- Older talent functions, matched by the talent's name in your language.
    if GetNumTalentTabs and GetNumTalents and GetTalentInfo then
        local want = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(16929)
        if not want then return nil end
        local ok, rank, spent = pcall(function()
            local found, total = nil, 0
            for tab = 1, GetNumTalentTabs(inspect) or 0 do
                for i = 1, GetNumTalents(tab, inspect) or 0 do
                    local name, _, _, _, r = GetTalentInfo(tab, i, inspect)
                    r = tonumber(Plain(r)) or 0
                    total = total + r
                    if name == want then found = r end
                end
            end
            return found, total
        end)
        if ok and rank and (spent or 0) > 0 then return rank end
        return nil
    end
end

-- Can this druid roar? (true until their talents say otherwise)
local function RoarDruid(unit)
    local ok, role = pcall(UnitGroupRolesAssigned, unit)
    if ok and Plain(role) == "TANK" then return true end
    local rank
    if UnitIsUnit(unit, "player") then
        rank = playerThick
    else
        local guid = Plain(UnitGUID(unit))
        rank = guid and thickHide[guid]
    end
    if rank ~= nil then return rank > 0 end
    -- Talents not read yet: a druid who chose Healer or Damage doesn't count,
    -- one with no role still does (as before).
    role = ok and Plain(role)
    return not (role == "HEALER" or role == "DAMAGER")
end

-- How many players of each class are in your group or raid (you alone when
-- solo), or nil when the game hides one of them (then nothing is filtered).
-- "ROAR" counts the druids who can roar (see RoarDruid).
local function GroupClasses()
    local count = {}
    local function Add(unit)
        if not UnitExists(unit) then return true end
        local ok, _, class = pcall(UnitClass, unit)
        if not ok or class == nil or (issecretvalue and issecretvalue(class)) then return false end
        count[class] = (count[class] or 0) + 1
        if class == "DRUID" and RoarDruid(unit) then count.ROAR = (count.ROAR or 0) + 1 end
        return true
    end
    if IsInRaid() then
        -- (the raid units include you)
        for i = 1, 40 do if not Add("raid" .. i) then return nil end end
    else
        if not Add("player") then return nil end
        if IsInGroup() then
            for i = 1, 4 do if not Add("party" .. i) then return nil end end
        end
    end
    return count
end

-- A short text naming the classes and their numbers, to tell when the
-- group's make-up changes.
local function ClassKey(classes)
    if not classes then return "?" end
    local t = {}
    for class, n in pairs(classes) do t[#t + 1] = class .. n end
    table.sort(t)
    return table.concat(t, ",")
end
local lastClassKey -- the classes the row was last laid out for

-- Can someone in the group put it on? (Always yes with the filter off.)
local function Castable(d, classes)
    if not db.byGroup or not classes then return true end
    for class in pairs(d.classes) do
        if classes[class] then return true end
    end
    return false
end

local function IconOf(d)
    for _, id in ipairs(d.ids) do
        local tex = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(id)
        if tex then return tex end
    end
    return 134400 -- question mark
end

-- A frame inside a game slot, made the way Warlock Kit makes them (the
-- slot accepts frames made with this template; plain ones as a fallback).
local function SlotFrame(parent)
    local ok, f = pcall(CreateFrame, "Frame", nil, parent, "DisableUntrustedLayoutScriptsTemplate")
    if not (ok and f) then f = CreateFrame("Frame", nil, parent) end
    f:SetAllPoints(parent)
    if f.EnableMouse then f:EnableMouse(false) end
    return f
end

-- Dress a game slot: size it (the game draws nothing in an unsized slot),
-- then the icon with a black edge, the time and the stack count, on frames
-- inside it, as Warlock Kit does.
local function DressSlot(slot, size)
    slot:SetSize(size, size)
    if slot.EnableMouse then slot:EnableMouse(false) end
    local base = SlotFrame(slot)
    local top = SlotFrame(slot)
    local edge = base:CreateTexture(nil, "BACKGROUND")
    edge:SetAllPoints(slot)
    edge:SetColorTexture(0, 0, 0, 1)
    local icon = base:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", slot, "TOPLEFT", 1, -1)
    icon:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", -1, 1)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    slot:SetIcon(icon)
    local time = top:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    time:SetPoint("CENTER", slot, "CENTER", 0, 0)
    pcall(slot.SetDurationText, slot, time, {})
    local count = top:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    count:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", -1, 1)
    if not (slot.SetApplicationCount and pcall(slot.SetApplicationCount, slot, count, {})) then
        count:SetAlpha(0)
    end
end

-- A container for d (key, ids) with `count` icons in a row (1 by default).
local function MakeContainer(d, parent, size, count)
    count = count or 1
    local set = {}
    for _, id in ipairs(d.ids) do set[id] = true end
    local c = CreateFrame("AuraContainer", nil, parent, "CustomAuraContainerTemplate")
    c:EnableMouse(false)
    c:SetUnit("none")
    c:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    c:SetSize(count * size + (count - 1) * GAP, size)
    c:SetFlowLayoutAnchorPoint("TOPLEFT")
    c:SetFlowLayoutGrowthDirection(1, -1)
    c:SetFlowLayoutAxis(0)
    c.rdwGroup, c.rdwIds = "rdw_" .. d.key, d.idsKey or d.key
    c:AddAuraGroup(c.rdwGroup, "HARMFUL", {
        maxFrameCount = count, sortMethod = 5, sortDirection = 0,
        candidateFilters = { includeSpellIDs = set },
        layout = { elementWidth = size, elementHeight = size, elementSpacing = GAP, lineSpacing = 0, groupSpacing = 0 },
        initializeFrame = function(slot)
            -- Before the game locks the slot: make everything now.
            local ok, err = pcall(DressSlot, slot, size)
            if not ok then Print("couldn't dress an icon (" .. tostring(err) .. ").") end
        end,
    })
    return c
end

-- Point a container at the current target. A container keeps the mob
-- "target" meant when it was set, and setting "target" again is ignored as
-- no change, so it's pointed at nothing first (as Warlock Kit does).
local function PointAtTarget(c)
    pcall(c.SetUnit, c, "none")
    pcall(c.SetUnit, c, "target")
end

-- New target: re-point every shown spot (works in combat).
local function Retarget()
    for _, s in pairs(spots) do
        if s.f:IsShown() then
            for _, c in ipairs(s.active) do PointAtTarget(c) end
        end
    end
end

-- Tell the player a change waits for the end of combat.
local function Deferred()
    if pendingLayout then Print("applied when combat ends.") end
end

local function GreyAlpha() return (db.showMissing or not db.locked) and 0.7 or 0 end

-- A new spot on the row (frame only; its grey icons and container come next).
local function NewSpot()
    local s = { greys = {}, cs = {}, bad = {}, active = {} }
    s.f = CreateFrame("Frame", nil, bar)
    s.f:EnableMouse(false)
    s.f:Hide()
    return s
end

-- The spot's grey icons: one per entry, side by side. An entry that is a
-- list of textures shares its square between them, a vertical band each.
local function SetGreys(s, textures, size)
    local n = 0
    for i, entry in ipairs(textures) do
        local list = type(entry) == "table" and entry or { entry }
        local band = size / #list
        for j, tex in ipairs(list) do
            n = n + 1
            local g = s.greys[n]
            if not g then
                g = s.f:CreateTexture(nil, "ARTWORK")
                g:SetDesaturated(true)
                g:SetVertexColor(0.6, 0.6, 0.6)
                s.greys[n] = g
            end
            -- The matching band of the icon (inside its 0.08-0.92 crop).
            local l = 0.08 + 0.84 * (j - 1) / #list
            local r = 0.08 + 0.84 * j / #list
            g:SetTexCoord(l, r, 0.08, 0.92)
            g:SetTexture(tex)
            g:ClearAllPoints()
            g:SetPoint("TOPLEFT", s.f, "TOPLEFT", (i - 1) * (size + GAP) + (j - 1) * band, 0)
            g:SetSize(band, size)
            g:SetAlpha(GreyAlpha())
            g:Show()
        end
    end
    for i = n + 1, #s.greys do s.greys[i]:Hide() end
end

-- The spell IDs of d, as the set a container's filter takes.
local function IdSet(d)
    local set = {}
    for _, id in ipairs(d.ids) do set[id] = true end
    return set
end

-- The spot's container for this size and number of icons, made once and
-- kept (a container's slot size and count are fixed when it's made). A
-- shared spot whose debuff list changed keeps its container: only its
-- spell filter is changed (as BetterBlizzPlates does). Returns the
-- container and whether it was made or changed, or nil and the error.
local function ContainerFor(s, d, size, count)
    local ck = (d.layer and (d.key .. ":") or "") .. size .. ":" .. count
    if s.bad[ck] then return nil, "refused before" end
    local c = s.cs[ck]
    local idsKey = d.idsKey or d.key
    if c and c.rdwIds ~= idsKey then
        local ok = pcall(c.SetAuraGroupCandidateFilters, c, c.rdwGroup, { includeSpellIDs = IdSet(d) })
        if ok then
            c.rdwIds = idsKey
            return c, true
        end
        -- Refused: set this one aside and make a new one below.
        pcall(c.SetUnit, c, "none")
        c:Hide()
        c = nil
    end
    if c then return c, false end
    local ok, made = pcall(MakeContainer, d, s.f, size, count)
    if not ok then
        s.bad[ck] = true
        return nil, made
    end
    s.cs[ck] = made
    return made, true
end

-- Show spot s at x with `count` icons for d (a debuff, or a shared spot's
-- pseudo-debuff), each grey icon showing `texture`. If the game refuses
-- a container for a new size or number of icons, a spot that already has
-- one keeps it as it was. Returns its width, or nil and the error.
local function PlaceSpot(s, d, x, size, count, texture)
    local repoint = not s.f:IsShown()
    -- One container, or several stacked (d.layers, the top one first).
    local layers = {}
    if d.layers then
        for i, L in ipairs(d.layers) do layers[i] = { key = L.key, ids = L.ids, layer = true } end
    else
        layers[1] = d
    end
    local function Build(sz, n)
        local list, changed = {}, false
        for i, L in ipairs(layers) do
            local c, ch = ContainerFor(s, L, sz, n)
            if not c then return nil, ch end
            if ch then changed = true end
            list[i] = c
        end
        return list, changed
    end
    local list, changed = Build(size, count)
    if not list then
        local err = changed
        if s.c and (s.size ~= size or s.count ~= count) then
            -- Keep every layer as it was (said once per refused kind).
            local ck = size .. ":" .. count
            if not s.told then s.told = {} end
            if not s.told[ck] then
                s.told[ck] = true
                Print("couldn't change an icon (" .. tostring(err) .. "); it stays as it was.")
            end
            list, changed = Build(s.size, s.count)
            if list then size, count = s.size, s.count end
        end
        if not list then return nil, err end
    end
    if changed then repoint = true end
    -- Put away the containers no longer used.
    local same = #s.active == #list
    for i = 1, #list do if s.active[i] ~= list[i] then same = false end end
    if not same then
        for _, old in ipairs(s.active) do
            local kept = false
            for _, c in ipairs(list) do if c == old then kept = true end end
            if not kept then pcall(old.SetUnit, old, "none") old:Hide() end
        end
        s.active = list
        repoint = true
    end
    s.c = list[1]
    s.size, s.count = size, count
    local w = count * size + (count - 1) * GAP
    s.f:ClearAllPoints()
    s.f:SetPoint("TOPLEFT", bar, "TOPLEFT", x, 0)
    s.f:SetSize(w, size)
    local textures = {}
    for i = 1, count do textures[i] = texture end
    SetGreys(s, textures, size)
    for i, c in ipairs(list) do
        -- (the first, on top)
        c:SetFrameLevel(s.f:GetFrameLevel() + 1 + (#list - i))
        c:Show()
    end
    s.f:Show()
    -- Only a spot just shown or with a new or changed container: re-pointing
    -- the others would reset their icons for nothing.
    if repoint then for _, c in ipairs(list) do PointAtTarget(c) end end
    return w
end

local function HideSpot(s)
    if s and s.f:IsShown() then
        for _, c in ipairs(s.active) do pcall(c.SetUnit, c, "none") end
        s.f:Hide()
    end
end

-- Make the missing spots and place the shown ones (out of combat only).
local function Layout()
    if InCombatLockdown() then pendingLayout = true return end
    pendingLayout = false
    if failed then return end
    local size = db.size
    local x = 0
    local classes = GroupClasses()
    lastClassKey = ClassKey(classes)

    -- Which exclusive groups get shared spots, and how many.
    local shared = {} -- [group key] = { n = spots, list = enabled members }
    for _, g in ipairs(EXCLUSIVE) do
        local list = {}
        for _, k in ipairs(g.members) do
            local d = BY_KEY[k]
            if IsOn(d) and Castable(d, classes) then list[#list + 1] = d end
        end
        local players = db.byGroup and classes and classes[g.class]
        if players and players > 0 and players < #list then
            shared[g.key] = { n = players, list = list }
        end
    end

    local placed = {}
    local function Fail(err)
        failed = true
        Print("the game refused an aura container (" .. tostring(err) .. ").")
    end
    for _, d in ipairs(DEBUFFS) do
        local g = GROUP_OF[d.key]
        local sh = g and shared[g.key]
        if sh then
            -- The group's shared spot, where its first enabled member goes.
            HideSpot(spots[d.key])
            if not placed[g.key] and d == sh.list[1] then
                placed[g.key] = true
                local key = "group:" .. g.key
                local s = spots[key] or NewSpot()
                spots[key] = s
                local ids, names = {}, {}
                for _, m in ipairs(sh.list) do
                    for _, id in ipairs(m.ids) do ids[#ids + 1] = id end
                    names[#names + 1] = m.key
                end
                -- Every grey slot shows the same icon (the group's first
                -- enabled one): the game fills the slots from the left with
                -- whatever is on, so a grey slot only means "one more fits".
                local pseudo = { key = g.key, idsKey = table.concat(names, "+"), ids = ids }
                local w, err = PlaceSpot(s, pseudo, x, size, sh.n, IconOf(sh.list[1]))
                if not w then Fail(err) return end
                x = x + w + GAP
            end
        else
            if g then HideSpot(spots["group:" .. g.key]) end
            local s = spots[d.key]
            if IsOn(d) and Castable(d, classes) then
                if not s then s = NewSpot() spots[d.key] = s end
                local tex = IconOf(d)
                if d.greys then
                    -- Half each, or only those your group can apply.
                    tex = {}
                    for _, gr in ipairs(d.greys) do
                        if not (db.byGroup and classes) or classes[gr.class] then
                            tex[#tex + 1] = IconOf({ ids = { gr.id } })
                        end
                    end
                    if #tex == 0 then tex = IconOf(d) end
                end
                local w, err = PlaceSpot(s, d, x, size, 1, tex)
                if not w then Fail(err) return end
                x = x + w + GAP
            else
                HideSpot(s)
            end
        end
    end
    bar:SetSize(math.max(x - GAP, size), size)
end

-- A unit function's answer, or `fallback` if the game hides it.
local function Ask(fn, ...)
    local ok, v = pcall(fn, ...)
    if not ok or (issecretvalue and issecretvalue(v)) then return nil end
    return v
end

-- Is the target the kind chosen in the options ("all", "elite", "boss")?
local function TargetKindOK()
    if db.units == "all" then return true end
    local class = Ask(UnitClassification, "target")
    if class == nil then return true end -- hidden: don't hide the row for it
    if class == "worldboss" then return true end
    local elite = class == "elite" or class == "rareelite"
    if db.units == "elite" then return elite end
    if not elite then return false end
    -- Boss: an elite with a skull level (a skull alone is any mob 10+ levels
    -- above you), or, in a dungeon, an elite 2+ levels above you.
    local level = Ask(UnitLevel, "target")
    if level == -1 then return true end
    local _, instance = IsInInstance()
    return instance == "party" and level ~= nil and level >= UnitLevel("player") + 2
end

local function GroupOK()
    if db.group == "raid" then return IsInRaid() end
    if db.group == "group" then return IsInGroup() end
    return true
end

-- Shown when every condition chosen in the options holds, or always while
-- unlocked (to move it) or with "Always show" on.
local function Refresh()
    if not bar then return end
    local show = not db.locked or db.alwaysShow
    if not show and UnitExists("target") then
        local harm = Ask(UnitCanAttack, "player", "target")
        if harm == nil then harm = true end
        show = harm and GroupOK() and TargetKindOK()
            and (not db.combatOnly or InCombatLockdown() or UnitAffectingCombat("player"))
            and true or false
    end
    bar:SetAlpha(show and 1 or 0)
    local greyAlpha = GreyAlpha()
    for _, s in pairs(spots) do
        for _, g in ipairs(s.greys) do g:SetAlpha(greyAlpha) end
    end
end

local function SetLocked(locked)
    db.locked = locked
    bar:EnableMouse(not locked)
    bar.bg:SetShown(not locked)
    -- Unlocked: above the options window, so it can be dragged from there.
    bar:SetFrameStrata(locked and "MEDIUM" or "FULLSCREEN_DIALOG")
    Refresh()
end

local function SavePosition()
    local p, _, rp, x, y = bar:GetPoint(1)
    db.pos = { p, rp, x, y }
end

local function Build()
    bar = CreateFrame("Frame", "RaidDebuffWatchFrame", UIParent)
    bar:SetFrameStrata("MEDIUM")
    bar:SetClampedToScreen(true)
    bar:SetMovable(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", function(self) if not InCombatLockdown() then self:StartMoving() end end)
    bar:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() SavePosition() end)
    bar:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Raid Debuff Watch")
        GameTooltip:AddLine("Drag to move, then lock it (options or /rdw lock).", 1, 1, 1)
        GameTooltip:Show()
    end)
    bar:SetScript("OnLeave", function() GameTooltip:Hide() end)
    bar.bg = bar:CreateTexture(nil, "BACKGROUND")
    bar.bg:SetPoint("TOPLEFT", -4, 4)
    bar.bg:SetPoint("BOTTOMRIGHT", 4, -4)
    bar.bg:SetColorTexture(0, 0.5, 1, 0.3)
    local pos = db.pos
    if pos then
        bar:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    else
        bar:SetPoint("CENTER", UIParent, "CENTER", 0, -180)
    end
    Layout()
    SetLocked(db.locked)
end


----------------------------------------------------------------------------
-- Options panel (Esc > Options > AddOns > Raid Debuff Watch, or /rdw)
----------------------------------------------------------------------------

local panel, category
local TestRetarget -- set by the diagnostics below
local widgets = {} -- each has :Sync() to show the saved value

local function Tip(frame, text)
    frame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(text, 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local function Label(parent, text, font, x, y)
    local fs = parent:CreateFontString(nil, "ARTWORK", font or "GameFontNormal")
    fs:SetPoint("TOPLEFT", x, y)
    fs:SetJustifyH("LEFT")
    fs:SetText(text)
    return fs
end

local function Check(parent, x, y, text, get, set, tip)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", x, y)
    cb:SetSize(26, 26)
    local fs = cb:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    fs:SetPoint("LEFT", cb, "RIGHT", 2, 0)
    fs:SetText(text)
    cb:SetHitRectInsets(0, -fs:GetStringWidth() - 4, 0, 0)
    cb:SetScript("OnClick", function(self) set(self:GetChecked() and true or false) end)
    if tip then Tip(cb, tip) end
    function cb:Sync() self:SetChecked(get() and true or false) end
    widgets[#widgets + 1] = cb
    return cb
end

-- One of several choices for db[field] (round-ish checkboxes acting as radios).
local function Radio(parent, x, y, text, field, value, tip)
    return Check(parent, x, y, text,
        function() return db[field] == value end,
        function() db[field] = value for _, w in ipairs(widgets) do w:Sync() end Refresh() end,
        tip)
end

local function Button(parent, x, y, w, text, fn, tip)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetPoint("TOPLEFT", x, y)
    b:SetSize(w, 22)
    b:SetText(text)
    b:SetScript("OnClick", fn)
    if tip then Tip(b, tip) end
    return b
end

local function SyncAll() for _, w in ipairs(widgets) do w:Sync() end end

local function BuildPanel()
    panel = CreateFrame("Frame")
    panel.name = "Raid Debuff Watch"

    Label(panel, "|TInterface\\AddOns\\" .. ADDON_FOLDER .. "\\icon:20:20|t Raid Debuff Watch", "GameFontNormalLarge", 16, -16)
    Label(panel, "Your hostile target's raid debuffs: grey when missing, in colour with time left when on (whoever cast it).",
        "GameFontHighlightSmall", 16, -40)

    -- Position and size
    Label(panel, "Position and size", "GameFontNormal", 16, -70)
    local move = Button(panel, 16, -90, 160, "", function()
        SetLocked(not db.locked) SyncAll()
    end, "Unlocked: the row shows (grey) even without a target, over this window. Drag it with the left mouse button, then lock it.")
    function move:Sync() self:SetText(db.locked and "Unlock to move" or "Lock") end
    widgets[#widgets + 1] = move

    local sizeText = Label(panel, "", "GameFontHighlight", 200, -94)
    local sizeHolder = { Sync = function() sizeText:SetText("Icon size: " .. db.size) end }
    widgets[#widgets + 1] = sizeHolder
    local function Resize(delta)
        db.size = math.max(16, math.min(64, db.size + delta))
        Layout() Deferred() SyncAll()
    end
    Button(panel, 300, -90, 26, "-", function() Resize(-2) end)
    Button(panel, 328, -90, 26, "+", function() Resize(2) end)

    -- When to show
    Label(panel, "When to show (the target must always be an enemy)", "GameFontNormal", 16, -126)
    Check(panel, 16, -146, "Only in combat",
        function() return db.combatOnly end,
        function(v) db.combatOnly = v Refresh() end,
        "Hide the row out of combat.")
    Check(panel, 200, -146, "Always show",
        function() return db.alwaysShow end,
        function(v) db.alwaysShow = v Refresh() end,
        "Show the row all the time, even without a target (the icons stay grey). Overrides the other conditions.")

    Label(panel, "Group:", "GameFontHighlight", 20, -180)
    Radio(panel, 90, -174, "Anywhere", "group", "any")
    Radio(panel, 200, -174, "In a group or raid", "group", "group")
    Radio(panel, 360, -174, "In a raid only", "group", "raid")

    Label(panel, "Target:", "GameFontHighlight", 20, -208)
    Radio(panel, 90, -202, "Any enemy", "units", "all")
    Radio(panel, 200, -202, "Elites and bosses", "units", "elite")
    Radio(panel, 360, -202, "Bosses only", "units", "boss",
        "Bosses: world bosses, elites with a skull level and, in a dungeon, elites 2+ levels above you.")

    Check(panel, 16, -232, "Show missing debuffs in grey",
        function() return db.showMissing end,
        function(v) db.showMissing = v Refresh() end,
        "Unchecked: only the debuffs on the target show; the others leave an empty spot.")

    Check(panel, 16, -258, "Only debuffs your group can apply",
        function() return db.byGroup end,
        function(v) db.byGroup = v Layout() Deferred() end,
        "Hide a debuff when nobody in your group or raid has the class for it (solo: only yours), and show one curse spot per warlock and one judgement spot per paladin. Demoralizing Roar counts only druid tanks (group role Tank, or Thick Hide in their talents, read by inspecting them out of combat). Updated when the group changes, after combat if it changes during one.")

    -- Debuffs
    Label(panel, "Debuffs", "GameFontNormal", 16, -294)
    local half = math.ceil(#DEBUFFS / 2)
    for i, d in ipairs(DEBUFFS) do
        local col, row = (i <= half) and 0 or 1, (i <= half) and (i - 1) or (i - half - 1)
        Check(panel, 16 + col * 260, -314 - row * 26, d.name,
            function() return IsOn(d) end,
            function(v)
                db.on[d.key] = v
                Layout()
                Deferred()
            end)
    end
    Button(panel, 16, -314 - half * 26 - 10, 160, "Reset to defaults", function()
        if InCombatLockdown() then Print("not in combat.") return end
        RaidDebuffWatchDB = nil
        ReloadUI()
    end, "Resets everything and reloads the interface.")

    panel:SetScript("OnShow", SyncAll)

    if Settings and Settings.RegisterCanvasLayoutCategory then
        category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end

local function OpenOptions()
    if category and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(category:GetID())
    elseif InterfaceOptionsFrame_OpenToCategory then
        InterfaceOptionsFrame_OpenToCategory(panel)
    end
end

----------------------------------------------------------------------------
-- Inspect queue: the druids' talents (Thick Hide), one at a time, out of
-- combat, in inspect range, when the Inspect window isn't open.
----------------------------------------------------------------------------
local checkedAt = {}   -- [guid] = GetTime() of the last try or answer
local unreadable = {}  -- [guid] = true: answered, but the talents couldn't be read
local RECHECK, RETRY, TIMEOUT = 300, 30, 6 -- seconds
local QUIET = 4        -- seconds to leave after anyone else's inspect
local pendingGuid, pendingUnit, pendingSince
-- Other addons (ForeverBuffChecker...) inspect too: note when they do, so we
-- don't replace their request or clear the data they're about to read.
local sending = false  -- true while we call NotifyInspect ourselves
local lastOtherInspect = 0
if NotifyInspect then
    hooksecurefunc("NotifyInspect", function()
        if not sending then lastOtherInspect = GetTime() end
    end)
end

local function GroupUnits()
    local units = {}
    if IsInRaid() then
        for i = 1, 40 do units[#units + 1] = "raid" .. i end
    elseif IsInGroup() then
        for i = 1, 4 do units[#units + 1] = "party" .. i end
    end
    return units
end

local function IsDruid(unit)
    local ok, _, class = pcall(UnitClass, unit)
    return ok and Plain(class) == "DRUID"
end

local function InInspectRange(unit)
    if not CheckInteractDistance then return true end
    local ok, near = pcall(CheckInteractDistance, unit, 1)
    if not ok then return true end
    return Plain(near) and true or false
end

local function InspectOpen() return InspectFrame and InspectFrame:IsShown() end

-- The row follows who can roar: lay it out again when that changed.
local function ClassesChanged()
    if db and bar and ClassKey(GroupClasses()) ~= lastClassKey then Layout() end
end

local function InspectStep()
    if not db or not db.byGroup or not IsInGroup() or not NotifyInspect then return end
    local now = GetTime()
    if pendingGuid then
        if now - pendingSince < TIMEOUT then return end
        pendingGuid = nil -- no answer: someone else first, this one later
    end
    if InCombatLockdown() or InspectOpen() or now - lastOtherInspect < QUIET then return end
    for _, unit in ipairs(GroupUnits()) do
        if UnitExists(unit) and not UnitIsUnit(unit, "player") and IsDruid(unit) then
            local guid = Plain(UnitGUID(unit))
            local last = guid and checkedAt[guid]
            local wait = (thickHide[guid or ""] ~= nil or unreadable[guid or ""]) and RECHECK or RETRY
            if guid and (not last or now - last >= wait) and UnitIsConnected(unit)
                and (not CanInspect or CanInspect(unit)) and InInspectRange(unit) then
                checkedAt[guid] = now
                pendingGuid, pendingUnit, pendingSince = guid, unit, now
                sending = true
                pcall(NotifyInspect, unit)
                sending = false
                return
            end
        end
    end
end

local function OnInspectReady(guid)
    guid = Plain(guid)
    if not guid then return end
    local unit = guid == pendingGuid and pendingUnit or nil
    if unit and Plain(UnitGUID(unit)) ~= guid then unit = nil end -- the raid was reordered
    if not unit then
        -- Another addon's inspect: use it too if it's a druid of the group.
        for _, u in ipairs(GroupUnits()) do
            if Plain(UnitGUID(u)) == guid then unit = u break end
        end
    end
    if not unit or Plain(UnitGUID(unit)) ~= guid or not IsDruid(unit) then
        if guid == pendingGuid then pendingGuid = nil end
        return
    end
    local mine = guid == pendingGuid
    local rank = ReadThickHide(true)
    if rank ~= nil then
        thickHide[guid], unreadable[guid] = rank, nil
        checkedAt[guid] = GetTime()
    elseif mine then
        -- (another addon's inspect may already be cleared: only ours counts)
        unreadable[guid] = true
        checkedAt[guid] = GetTime()
    end
    if mine then
        -- Clear only if nobody else asked for an inspect since ours.
        if ClearInspectPlayer and not InspectOpen() and lastOtherInspect < pendingSince then
            ClearInspectPlayer()
        end
        pendingGuid = nil
    end
    ClassesChanged()
end

local function ReadOwnTalents()
    local ok, _, class = pcall(UnitClass, "player")
    if ok and class == "DRUID" then
        playerThick = ReadThickHide(false)
        ClassesChanged()
    end
end

-- Talent events come in bursts (and some are about others' inspects):
-- read once, a second after the first one of a burst.
local ownReadQueued = false
local function ReadOwnTalentsSoon()
    if ownReadQueued then return end
    ownReadQueued = true
    C_Timer.After(1, function() ownReadQueued = false ReadOwnTalents() end)
end

----------------------------------------------------------------------------

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_TARGET_CHANGED")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:RegisterEvent("PLAYER_REGEN_DISABLED")
f:RegisterEvent("GROUP_ROSTER_UPDATE")
f:RegisterEvent("UNIT_FACTION")
-- (events this client may not have: a refusal must not stop the addon)
for _, e in ipairs({ "INSPECT_READY", "PLAYER_ROLES_ASSIGNED", "ROLE_CHANGED_INFORM",
        "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED" }) do
    pcall(f.RegisterEvent, f, e)
end
f:SetScript("OnEvent", function(_, event, unit)
    if event == "INSPECT_READY" then
        if db and bar then OnInspectReady(unit) end
        return
    elseif event == "PLAYER_ROLES_ASSIGNED" or event == "ROLE_CHANGED_INFORM" then
        ClassesChanged()
        return
    elseif event == "TRAIT_CONFIG_UPDATED" or event == "PLAYER_TALENT_UPDATE" or event == "CHARACTER_POINTS_CHANGED" then
        if db and bar then ReadOwnTalentsSoon() end
        return
    end
    if event == "PLAYER_LOGIN" then
        RaidDebuffWatchDB = RaidDebuffWatchDB or {}
        db = RaidDebuffWatchDB
        db.on = db.on or {}
        -- Sunder Armor and Expose Armor were two spots: keep the choice
        -- (on if either was on).
        if db.on.armor == nil and (db.on.sunder ~= nil or db.on.expose ~= nil) then
            db.on.armor = (db.on.sunder ~= false) or (db.on.expose ~= false)
        end
        db.on.sunder, db.on.expose = nil, nil
        db.size = db.size or DEFAULT_SIZE
        if db.locked == nil then db.locked = true end
        if db.showMissing == nil then db.showMissing = true end
        if db.byGroup == nil then db.byGroup = true end
        if db.alwaysShow == nil then db.alwaysShow = false end
        db.group = db.group or "any"
        db.units = db.units or "all"
        ReadOwnTalents() -- before the first layout (Build)
        C_Timer.After(5, ReadOwnTalents) -- the talents may load after login
        Build()
        BuildPanel()
        Refresh()
        C_Timer.NewTicker(2, InspectStep)
        return
    end
    if not db or not bar then return end -- an event before PLAYER_LOGIN
    if event == "PLAYER_TARGET_CHANGED" then
        Retarget()
        if TestRetarget then TestRetarget() end
    end
    if event == "GROUP_ROSTER_UPDATE" then
        -- Fires often in a raid; lay out again only when the classes change.
        if pendingLayout or ClassKey(GroupClasses()) ~= lastClassKey then Layout() end
    elseif event == "PLAYER_REGEN_ENABLED" and pendingLayout then
        Layout()
    end
    if event == "UNIT_FACTION" and unit ~= "target" then return end
    Refresh()
end)

----------------------------------------------------------------------------
-- Diagnostics: /rdw test (a test row) and /rdw debug (the spots' state)
----------------------------------------------------------------------------

-- Three test containers on the target, side by side, to tell what the game
-- refuses: 1 = any debuff from anyone, 2 = any debuff of yours,
-- 3 = the tracked debuffs from anyone (the addon's own filter).
local testRow
local function TestRow()
    if testRow then
        testRow:SetShown(not testRow:IsShown())
        if testRow:IsShown() then for _, c in ipairs(testRow.cs) do PointAtTarget(c) end end
        Print("test row " .. (testRow:IsShown() and "shown." or "hidden."))
        return
    end
    if InCombatLockdown() then Print("not in combat.") return end
    local all = {}
    for _, d in ipairs(DEBUFFS) do for _, id in ipairs(d.ids) do all[id] = true end end
    testRow = CreateFrame("Frame", nil, UIParent)
    testRow:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
    testRow:SetSize(3 * 120, 60)
    testRow:SetFrameStrata("HIGH")
    testRow.cs = {}
    local cases = {
        { "1: anyone, any", "HARMFUL", nil },
        { "2: yours, any", "HARMFUL|PLAYER", { isFromPlayerOrPlayerPet = true } },
        { "3: anyone, tracked", "HARMFUL", { includeSpellIDs = all } },
    }
    for i, case in ipairs(cases) do
        local x = (i - 1) * 120
        local label = testRow:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("TOPLEFT", testRow, "TOPLEFT", x, 0)
        label:SetText(case[1])
        local holder = CreateFrame("Frame", nil, testRow)
        holder:SetPoint("TOPLEFT", testRow, "TOPLEFT", x, -14)
        holder:SetSize(110, 44)
        local bg = holder:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(holder)
        bg:SetColorTexture(0.2, 0, 0, 0.5)
        local ok, err = pcall(function()
            local c = CreateFrame("AuraContainer", nil, holder, "CustomAuraContainerTemplate")
            c:EnableMouse(false)
            c:SetUnit("none")
            c:SetFrameLevel(holder:GetFrameLevel() + 2)
            c:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
            c:SetSize(110, 44)
            c:SetFlowLayoutAnchorPoint("TOPLEFT")
            c:SetFlowLayoutGrowthDirection(1, -1)
            c:SetFlowLayoutAxis(0)
            local opts = {
                maxFrameCount = 6, sortMethod = 5, sortDirection = 0,
                layout = { elementWidth = 20, elementHeight = 20, elementSpacing = 2, lineSpacing = 2, groupSpacing = 0 },
                initializeFrame = function(slot)
                    local ok, err = pcall(DressSlot, slot, 20)
                    if not ok then Print("test " .. i .. ": couldn't dress an icon (" .. tostring(err) .. ").") end
                end,
            }
            if case[3] then opts.candidateFilters = case[3] end
            c:AddAuraGroup("rdwtest" .. i, case[2], opts)
            PointAtTarget(c)
            testRow.cs[#testRow.cs + 1] = c
        end)
        if not ok then Print("test " .. i .. " refused: " .. tostring(err)) end
    end
    Print("test row shown above the centre. Target a mob with debuffs; /rdw test again hides it.")
end

-- (called from the event handler, defined above this block)
TestRetarget = function()
    if testRow and testRow:IsShown() then
        for _, c in ipairs(testRow.cs) do PointAtTarget(c) end
    end
end

local function Debug()
    Print(("failed=%s locked=%s byGroup=%s classes=%s alpha=%.2f"):format(
        tostring(failed), tostring(db.locked), tostring(db.byGroup), tostring(lastClassKey), bar:GetAlpha()))
    local keys = {}
    for key in pairs(spots) do keys[#keys + 1] = key end
    table.sort(keys)
    for _, key in ipairs(keys) do
        local s = spots[key]
        local parts = {}
        for i, c in ipairs(s.active) do
            local kids, shownKids = 0, 0
            for _, k in ipairs({ c:GetChildren() }) do
                kids = kids + 1
                if k:IsShown() then shownKids = shownKids + 1 end
            end
            parts[i] = ("container %d %s, slots %d (%d shown)"):format(
                i, c:IsShown() and "shown" or "hidden", kids, shownKids)
        end
        print(("  %s: spot %s, width %d; %s"):format(
            key, s.f:IsShown() and "shown" or "hidden",
            math.floor(s.f:GetWidth() + 0.5), #parts > 0 and table.concat(parts, "; ") or "no container"))
    end
    -- Druids and Demoralizing Roar: role, Thick Hide (talents), counted or not.
    local units = GroupUnits()
    if #units == 0 then units = { "player" } else table.insert(units, 1, "player") end
    for _, unit in ipairs(units) do
        if UnitExists(unit) and IsDruid(unit) and (unit == "player" or not UnitIsUnit(unit, "player")) then
            local guid = Plain(UnitGUID(unit))
            local rank
            if UnitIsUnit(unit, "player") then rank = playerThick else rank = guid and thickHide[guid] end
            local ok, role = pcall(UnitGroupRolesAssigned, unit)
            print(("  druid %s: role %s, Thick Hide %s -> roar %s"):format(
                Plain(UnitName(unit)) or unit, ok and tostring(Plain(role)) or "?",
                rank ~= nil and tostring(rank) or (guid and unreadable[guid] and "unreadable" or "not read yet"),
                RoarDruid(unit) and "yes" or "no"))
        end
    end
end

SLASH_RAIDDEBUFFWATCH1 = "/rdw"
SlashCmdList.RAIDDEBUFFWATCH = function(msg)
    if not db then return end
    msg = strtrim(msg or ""):lower()
    if msg == "test" then
        TestRow()
    elseif msg == "debug" then
        Debug()
    elseif msg == "lock" then
        SetLocked(not db.locked)
        Print(db.locked and "locked." or "unlocked: drag the row, then /rdw lock.")
    else
        OpenOptions()
    end
end
