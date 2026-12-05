local ADDON, ns = ...

local MAX_NAME = 16
local MAX_BODY = 255
local DEFAULT_ICON = 134400 -- question mark: lets #showtooltip pick the icon
local ROW_H = 36
local LIST_W = 230
local CUSTOM = "CUSTOM"
local EMOTE_LIST = "EMOTE_LIST" -- info page, no macros

local db
local frame
local ui = {}
local rows = {}
local catButtons = {}
local state = { cat = nil, entry = nil, entryCat = nil, search = "" }

local RefreshList, RefreshDetail, Select

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function Trim(s) return ((s or ""):match("^%s*(.-)%s*$")) end

local function Status(msg, r, g, b)
	if ui.status then
		ui.status:SetText(msg or "")
		ui.status:SetTextColor(r or 1, g or 0.82, b or 0)
	end
end
local function Err(msg) Status(msg, 1, 0.3, 0.3) end
local function Ok(msg) Status(msg, 0.3, 1, 0.3) end

-- Table of contents. A category with `parent` is a sub-chapter; the Emote List info page
-- is the last sub-chapter of Emotes.
local catList
local function Categories()
	if catList then return catList end
	catList = {}
	local lastEmote
	for _, c in ipairs(ns.categories) do
		catList[#catList + 1] = c
		if c.key == "EMOTES" or c.parent == "EMOTES" then lastEmote = #catList end
	end
	table.insert(catList, lastEmote + 1, { key = EMOTE_LIST, label = "Emote List", parent = "EMOTES" })
	catList[#catList + 1] = { key = CUSTOM, label = "My Macros" }
	return catList
end

local function CatInfo(key)
	for _, c in ipairs(Categories()) do if c.key == key then return c end end
end

local function CatLabel(key)
	local c = CatInfo(key)
	return c and c.label or key
end

local function HasChildren(key)
	for _, c in ipairs(Categories()) do if c.parent == key then return true end end
end

local function CatColor(key)
	local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[key]
	if c then return c.r, c.g, c.b end
	if key == CUSTOM then return 0.4, 0.8, 1 end
	return 1, 0.82, 0
end

local function EntriesFor(key)
	if key == CUSTOM then return db.custom end
	return ns.macros[key] or {}
end

local function VisibleEntries()
	local out = {}
	local q = state.search:lower()
	if q ~= "" then
		for _, c in ipairs(Categories()) do
			for _, e in ipairs(EntriesFor(c.key)) do
				local hay = (e.name .. " " .. (e.desc or "") .. " " .. e.body):lower()
				if hay:find(q, 1, true) then out[#out + 1] = { e = e, cat = c.key } end
			end
		end
	elseif HasChildren(state.cat) then
		-- A chapter shows all of its sub-chapters' macros, in order.
		for _, c in ipairs(Categories()) do
			if c.parent == state.cat then
				for _, e in ipairs(EntriesFor(c.key)) do out[#out + 1] = { e = e, cat = c.key } end
			end
		end
	else
		for _, e in ipairs(EntriesFor(state.cat)) do out[#out + 1] = { e = e, cat = state.cat } end
	end
	return out
end

local function MacroLimits()
	return MAX_ACCOUNT_MACROS or 120, MAX_CHARACTER_MACROS or 18
end

---------------------------------------------------------------------------
-- Icons
---------------------------------------------------------------------------
local function TryCall(fn, ...)
	if not fn then return end
	local ok, v = pcall(fn, ...)
	if ok then return v end
end

local function SpellTextureByID(id)
	return TryCall(C_Spell and C_Spell.GetSpellTexture, id) or TryCall(GetSpellTexture, id)
end

local function ItemTextureByID(id)
	return TryCall(C_Item and C_Item.GetItemIconByID, id) or TryCall(GetItemIcon, id)
end

-- Icon for a spell/item name. Known spells first (by name), then the ID tables, which work
-- for any class's spells and for items you aren't carrying.
local function TextureForAction(name)
	if not name or name == "" then return end
	local slot = tonumber(name)
	if slot then return GetInventoryItemTexture("player", slot) end
	local tex = TryCall(C_Spell and C_Spell.GetSpellTexture, name) or TryCall(GetSpellTexture, name)
	if tex then return tex end
	local id = ns.spellIDs[name]
	if id then tex = SpellTextureByID(id) if tex then return tex end end
	id = ns.itemIDs[name]
	if id then tex = ItemTextureByID(id) if tex then return tex end end
	return TryCall(C_Item and C_Item.GetItemIconByID, name) or TryCall(GetItemIcon, name)
end

local function CleanAction(s)
	s = Trim(s)
	s = s:gsub("^!", ""):gsub("%(%)$", ""):gsub("%(Rank %d+%)$", "")
	return Trim(s)
end

-- Every spell/item the macro mentions, most important first: the #showtooltip argument,
-- then each option of each /cast, /use and /castsequence line.
local function Actions(body)
	local list = {}
	local tip = body:match("#showtooltip[ \t]+([^\n]+)")
	if tip and Trim(tip) ~= "" then list[#list + 1] = CleanAction(tip) end
	for line in body:gmatch("[^\n]+") do
		local cmd, rest = line:match("^%s*/(%a+)%s+(.*)$")
		cmd = cmd and cmd:lower()
		if cmd == "cast" or cmd == "use" or cmd == "castsequence" then
			rest = rest:gsub("%b[]", ""):gsub("reset=%S+", "")
			for part in rest:gmatch("[^;,]+") do
				part = CleanAction(part)
				if part ~= "" then list[#list + 1] = part end
			end
		end
	end
	return list
end

-- The icon a macro should wear: its primary spell (only while the text is unedited),
-- else the first spell/item in the text that has an icon, else the entry's own icon.
local function ResolveIcon(body, entry)
	body = body or ""
	if entry and entry.primary and body == entry.body then
		local tex = TextureForAction(entry.primary)
		if tex then return tex end
	end
	for _, name in ipairs(Actions(body)) do
		local tex = TextureForAction(name)
		if tex then return tex end
	end
	if entry and entry.iconItem then
		local tex = ItemTextureByID(entry.iconItem)
		if tex then return tex end
	end
	if entry and entry.icon then
		if type(entry.icon) == "number" then return SpellTextureByID(entry.icon) end
		return entry.icon
	end
end

local function DisplayIcon(body, entry)
	return ResolveIcon(body, entry) or DEFAULT_ICON
end

-- Created macros get a fixed icon (a file ID), so the action bar never shows a question mark.
local function CreateIcon(body, entry)
	local tex = ResolveIcon(body, entry)
	if type(tex) == "number" then return tex end
	if type(tex) == "string" then
		local id = TryCall(GetFileIDFromPath, tex)
		if id then return id end
		local short = tex:match("[Ii]cons\\(.+)$")
		if short then return short end
	end
	return DEFAULT_ICON
end

---------------------------------------------------------------------------
-- Actions
---------------------------------------------------------------------------
local function CurrentName() return Trim(ui.nameBox:GetText()) end
local function CurrentBody() return ui.bodyBox:GetText() or "" end

local function Validate()
	local name, body = CurrentName(), CurrentBody()
	if name == "" then Err("Give the macro a name first.") return end
	if #name > MAX_NAME then Err("Name is too long (16 characters max).") return end
	if Trim(body) == "" then Err("The macro text is empty.") return end
	if #body > MAX_BODY then Err("Macro text is too long (" .. #body .. "/" .. MAX_BODY .. ").") return end
	return name, body
end

local function PickUp(index)
	if InCombatLockdown() then return end
	ClearCursor()
	PickupMacro(index)
end

local function DoCreate(perChar, force)
	if InCombatLockdown() then Err("Macros can't be created in combat.") return end
	local name, body = Validate()
	if not name then return end

	local existing = GetMacroIndexByName(name) or 0
	if existing > 0 and not force then
		StaticPopup_Show("MACROBOOK_OVERWRITE", name, nil, { perChar = perChar })
		return
	end

	local icon = CreateIcon(body, state.entry)
	local index
	if existing > 0 then
		index = EditMacro(existing, name, icon, body)
	else
		local numAcc, numChar = GetNumMacros()
		local maxAcc, maxChar = MacroLimits()
		if perChar and numChar >= maxChar then Err("Your character macro slots are full (" .. numChar .. "/" .. maxChar .. ").") return end
		if not perChar and numAcc >= maxAcc then Err("Your account macro slots are full (" .. numAcc .. "/" .. maxAcc .. ").") return end
		index = CreateMacro(name, icon, body, perChar)
	end

	if index and index > 0 then
		PickUp(index)
		Ok((existing > 0 and "Updated" or "Created") .. " \"" .. name .. "\". It's on your cursor: drop it on an action bar.")
	else
		Err("Couldn't create the macro.")
	end
	RefreshDetail()
end

local function DoPickUp()
	if InCombatLockdown() then Err("Can't pick up macros in combat.") return end
	local index = GetMacroIndexByName(CurrentName()) or 0
	if index > 0 then
		PickUp(index)
		Ok("Picked up \"" .. CurrentName() .. "\". Drop it on an action bar.")
	else
		Err("You don't have a macro with that name yet. Create it first.")
	end
end

-- Drag straight from the book: uses your existing macro of that name if you have one,
-- otherwise creates it (account slot first, character slot if the account ones are full).
local function DragOut(name, body, entry)
	if InCombatLockdown() then Err("Macros can't be created or picked up in combat.") return end
	name = Trim(name)
	if name == "" or Trim(body) == "" or #name > MAX_NAME or #body > MAX_BODY then
		Err("This macro needs a name and text (255 characters max) before you can drag it.")
		return
	end

	local index = GetMacroIndexByName(name) or 0
	local msg
	if index > 0 then
		msg = "Picked up your existing \"" .. name .. "\". Drop it on an action bar."
	else
		local numAcc, numChar = GetNumMacros()
		local maxAcc, maxChar = MacroLimits()
		local perChar
		if numAcc < maxAcc then perChar = false
		elseif numChar < maxChar then perChar = true
		else Err("All your macro slots are full.") return end
		index = CreateMacro(name, CreateIcon(body, entry), body, perChar) or 0
		if index <= 0 then Err("Couldn't create the macro.") return end
		msg = "Created \"" .. name .. "\" (" .. (perChar and "character" or "account") .. "). Drop it on an action bar."
	end
	PickUp(index)
	Ok(msg)
	RefreshDetail()
end

local function FindCustom(name)
	for i, e in ipairs(db.custom) do if e.name == name then return i, e end end
end

local function DoSave()
	local name, body = Validate()
	if not name then return end
	local _, e = FindCustom(name)
	if e then
		e.body = body
	else
		local desc = "My macro."
		if state.entry and state.entryCat ~= CUSTOM and state.entryCat then
			desc = "Based on " .. state.entry.name .. " (" .. CatLabel(state.entryCat) .. ")."
		end
		e = { name = name, desc = desc, body = body }
		table.insert(db.custom, e)
		table.sort(db.custom, function(a, b) return a.name:lower() < b.name:lower() end)
	end
	ui.search:SetText("")
	state.cat = CUSTOM
	Select({ e = e, cat = CUSTOM })
	Ok("Saved \"" .. name .. "\" to My Macros.")
end

local function DoDelete(force)
	if state.entryCat ~= CUSTOM or not state.entry then return end
	if not force then
		StaticPopup_Show("MACROBOOK_DELETE", state.entry.name)
		return
	end
	for i, e in ipairs(db.custom) do
		if e == state.entry then table.remove(db.custom, i) break end
	end
	Ok("Removed it from My Macros. (Macros already created in game are untouched.)")
	Select(nil)
end

local function DoNew()
	ui.search:SetText("")
	state.cat = CUSTOM
	Select(nil)
	ui.nameBox:SetText("")
	ui.bodyBox:SetText("#showtooltip\n")
	ui.desc:SetText("A new macro. Write it here, then Create it or Save it to My Macros.")
	ui.nameBox:SetFocus()
	RefreshDetail()
end

local function DoReset()
	if state.entry then
		ui.nameBox:SetText(state.entry.name)
		ui.bodyBox:SetText(state.entry.body)
		Status("")
	end
end

StaticPopupDialogs["MACROBOOK_OVERWRITE"] = {
	text = "You already have a macro named \"%s\".\nReplace its text with this one?",
	button1 = YES or "Yes",
	button2 = NO or "No",
	OnAccept = function(_, data) DoCreate(data and data.perChar, true) end,
	timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}
StaticPopupDialogs["MACROBOOK_DELETE"] = {
	text = "Remove \"%s\" from My Macros?",
	button1 = YES or "Yes",
	button2 = NO or "No",
	OnAccept = function() DoDelete(true) end,
	timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

---------------------------------------------------------------------------
-- List
---------------------------------------------------------------------------
local function RowOnEnter(self)
	local e = self.item and self.item.e
	if not e then return end
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:AddLine(e.name, 1, 0.82, 0)
	if e.desc and e.desc ~= "" then GameTooltip:AddLine(e.desc, 1, 1, 1, true) end
	GameTooltip:AddLine(" ")
	for line in e.body:gmatch("[^\n]+") do GameTooltip:AddLine(line, 0.6, 0.9, 1, true) end
	GameTooltip:AddLine(" ")
	GameTooltip:AddLine("Drag onto an action bar to use it.", 0.5, 1, 0.5)
	GameTooltip:Show()
end

local function GetRow(i)
	if rows[i] then return rows[i] end
	local r = CreateFrame("Button", nil, ui.listChild)
	r:SetHeight(ROW_H)
	r:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
	r:SetPoint("RIGHT", ui.listChild, "RIGHT", 0, 0)

	r.sel = r:CreateTexture(nil, "BACKGROUND")
	r.sel:SetAllPoints()
	r.sel:SetColorTexture(1, 0.82, 0, 0.18)
	r.sel:Hide()
	r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")

	r.icon = r:CreateTexture(nil, "ARTWORK")
	r.icon:SetSize(28, 28)
	r.icon:SetPoint("LEFT", 4, 0)

	r.name = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 6, -1)
	r.name:SetPoint("RIGHT", -4, 0)
	r.name:SetJustifyH("LEFT")
	r.name:SetWordWrap(false)

	r.sub = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	r.sub:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 6, 1)
	r.sub:SetPoint("RIGHT", -4, 0)
	r.sub:SetJustifyH("LEFT")
	r.sub:SetWordWrap(false)
	r.sub:SetTextColor(0.7, 0.7, 0.7)

	r:SetScript("OnClick", function(self) Select(self.item) end)
	r:RegisterForDrag("LeftButton")
	r:SetScript("OnDragStart", function(self)
		local it = self.item
		if not it then return end
		GameTooltip:Hide()
		-- Drag what's shown in the editor if you've been editing this one, else the book's version.
		if state.entry == it.e then
			DragOut(CurrentName(), CurrentBody(), it.e)
		else
			DragOut(it.e.name, it.e.body, it.e)
		end
	end)
	r:SetScript("OnEnter", RowOnEnter)
	r:SetScript("OnLeave", function() GameTooltip:Hide() end)
	rows[i] = r
	return r
end

function RefreshList()
	if not frame then return end
	local items = VisibleEntries()
	for i, it in ipairs(items) do
		local r = GetRow(i)
		r.item = it
		r.icon:SetTexture(DisplayIcon(it.e.body, it.e))
		r.name:SetText(it.e.name)
		local sub = it.e.desc or ""
		if state.search ~= "" or it.cat ~= state.cat then
			local cr, cg, cb = CatColor(it.cat)
			sub = string.format("|cff%02x%02x%02x%s|r  %s", cr * 255, cg * 255, cb * 255, CatLabel(it.cat), sub)
		end
		r.sub:SetText(sub)
		r.sel:SetShown(state.entry == it.e)
		r:Show()
	end
	for i = #items + 1, #rows do rows[i]:Hide() end
	ui.listChild:SetHeight(math.max(1, #items * ROW_H))

	if #items == 0 then
		if state.search ~= "" then
			ui.empty:SetText("No macros match your search.")
		elseif state.cat == CUSTOM then
			ui.empty:SetText("No saved macros yet.\n\nPick any macro, change it however you like, and click \"Save to My Macros\". Or click \"New Macro\".")
		else
			ui.empty:SetText("Nothing here.")
		end
		ui.empty:Show()
	else
		ui.empty:Hide()
	end

	-- Table of contents: sub-chapters show only while their chapter (or one of them) is open.
	local cur = CatInfo(state.cat)
	local open = not state.folded and cur and (cur.parent or cur.key)
	local y = -62
	for _, b in ipairs(catButtons) do
		-- While folded, the chapter stays highlighted if one of its sub-chapters is the current page.
		b.sel:SetShown(state.search == "" and (b.key == state.cat or (state.folded and cur and cur.parent == b.key)))
		if b.parent and b.parent ~= open then
			b:Hide()
		else
			b:ClearAllPoints()
			b:SetPoint("TOPLEFT", b.parent and 28 or 14, y)
			b:Show()
			y = y - (b.parent and 20 or 24)
		end
		if b.hasKids then
			b.text:SetText(b.label .. (b.key == open and "  |cffaaaaaa-|r" or "  |cffaaaaaa+|r"))
		end
	end
	ui.newBtn:ClearAllPoints()
	ui.newBtn:SetPoint("TOPLEFT", 14, y - 8)

	-- The Emote List page replaces the list and editor (a search brings them back).
	local info = state.cat == EMOTE_LIST and state.search == ""
	ui.info:SetShown(info)
	for _, w in ipairs(ui.mainWidgets) do w:SetShown(not info) end
end

---------------------------------------------------------------------------
-- Detail
---------------------------------------------------------------------------
function RefreshDetail()
	if not frame then return end
	local name, body = CurrentName(), CurrentBody()
	ui.icon:SetTexture(DisplayIcon(body, state.entry))

	local n = #body
	ui.count:SetText(n .. "/" .. MAX_BODY)
	if n > MAX_BODY then ui.count:SetTextColor(1, 0.3, 0.3) else ui.count:SetTextColor(0.7, 0.7, 0.7) end

	local has = name ~= "" and Trim(body) ~= ""
	local exists = name ~= "" and (GetMacroIndexByName(name) or 0) > 0
	ui.createAcc:SetEnabled(has)
	ui.createChar:SetEnabled(has)
	ui.save:SetEnabled(has)
	ui.pickup:SetEnabled(exists)
	ui.reset:SetEnabled(state.entry ~= nil)
	ui.delete:SetEnabled(state.entryCat == CUSTOM and state.entry ~= nil)
	ui.existsNote:SetText(exists and "|cffffd100You already have a macro with this name.|r" or "")

	local numAcc, numChar = GetNumMacros()
	local maxAcc, maxChar = MacroLimits()
	ui.slots:SetFormattedText("Macro slots - account: %d/%d   character: %d/%d", numAcc or 0, maxAcc, numChar or 0, maxChar)
end

function Select(it)
	state.entry = it and it.e
	state.entryCat = it and it.cat
	ui.nameBox:SetText(it and it.e.name or "")
	ui.bodyBox:SetText(it and it.e.body or "")
	ui.bodyScroll:SetVerticalScroll(0)
	ui.desc:SetText(it and (it.e.desc or "") or "Pick a macro from the list.")
	Status("")
	RefreshList()
	RefreshDetail()
end

local function SelectCategory(key)
	-- Clicking an open chapter (Emotes) again folds its sub-chapters away; once more unfolds them.
	local cur = CatInfo(state.cat)
	if HasChildren(key) and cur and (cur.key == key or cur.parent == key) and state.search == "" then
		state.folded = not state.folded
		RefreshList()
		return
	end
	state.folded = false
	state.cat = key
	db.lastCat = key
	if ui.search:GetText() ~= "" then ui.search:SetText("") end
	state.search = ""
	local items = VisibleEntries()
	Select(items[1])
end

---------------------------------------------------------------------------
-- Frame
---------------------------------------------------------------------------
local function Button(parent, text, w, onClick, tip)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetSize(w, 22)
	b:SetText(text)
	b:SetScript("OnClick", onClick)
	if tip then
		b:SetMotionScriptsWhileDisabled(true)
		b:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(text, 1, 1, 1)
			GameTooltip:AddLine(tip, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	end
	return b
end

local function BuildFrame()
	frame = CreateFrame("Frame", "MacroBookFrame", UIParent, "BasicFrameTemplateWithInset")
	frame:SetSize(780, 620)
	frame:SetFrameStrata("DIALOG")
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local p, _, rp, x, y = self:GetPoint()
		db.pos = { p, rp, x, y }
	end)
	if db.pos then
		frame:SetPoint(db.pos[1], UIParent, db.pos[2], db.pos[3], db.pos[4])
	else
		frame:SetPoint("CENTER")
	end
	tinsert(UISpecialFrames, "MacroBookFrame")

	local title = frame.TitleText or frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	if not frame.TitleText then title:SetPoint("TOP", 0, -5) end
	title:SetText("Macro Book")

	-- Search -------------------------------------------------------------
	local search = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
	search:SetSize(146, 20)
	search:SetPoint("TOPLEFT", 20, -32)
	search:SetAutoFocus(false)
	search.hint = search:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	search.hint:SetPoint("LEFT", 2, 0)
	search.hint:SetText("Search all macros")
	search:SetScript("OnTextChanged", function(self)
		local t = self:GetText()
		self.hint:SetShown(t == "")
		state.search = Trim(t)
		RefreshList()
	end)
	search:SetScript("OnEscapePressed", function(self) self:SetText("") self:ClearFocus() end)
	search:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	ui.search = search

	-- Categories ---------------------------------------------------------
	local myClass = select(2, UnitClass("player"))
	for _, c in ipairs(Categories()) do
		local b = CreateFrame("Button", nil, frame)
		if c.parent then b:SetSize(138, 18) else b:SetSize(152, 22) end
		b.key = c.key
		b.parent = c.parent
		b.label = c.label
		b.hasKids = HasChildren(c.key)
		b.sel = b:CreateTexture(nil, "BACKGROUND")
		b.sel:SetAllPoints()
		b.sel:SetColorTexture(1, 1, 1, 0.12)
		b.sel:Hide()
		b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
		local fs = b:CreateFontString(nil, "OVERLAY", c.parent and "GameFontHighlightSmall" or "GameFontNormal")
		fs:SetPoint("LEFT", 8, 0)
		fs:SetText(c.label .. (c.key == myClass and "  |cffaaaaaa(you)|r" or ""))
		if not c.parent then fs:SetTextColor(CatColor(c.key)) end
		b.text = fs
		b:SetScript("OnClick", function() SelectCategory(c.key) end)
		catButtons[#catButtons + 1] = b
	end

	ui.newBtn = Button(frame, "New Macro", 152, DoNew, "Start a blank macro of your own.")

	-- List ---------------------------------------------------------------
	local listBg = CreateFrame("Frame", nil, frame, "BackdropTemplate")
	listBg:SetPoint("TOPLEFT", 176, -30)
	listBg:SetSize(LIST_W + 30, 532)
	listBg:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12,
		insets = { left = 3, right = 3, top = 3, bottom = 3 } })
	listBg:SetBackdropColor(0, 0, 0, 0.4)
	listBg:SetBackdropBorderColor(0.5, 0.5, 0.5, 0.8)

	local scroll = CreateFrame("ScrollFrame", "MacroBookListScroll", listBg, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", 4, -4)
	scroll:SetPoint("BOTTOMRIGHT", -26, 4)
	local child = CreateFrame("Frame", nil, scroll)
	child:SetSize(LIST_W, 1)
	scroll:SetScrollChild(child)
	ui.listChild = child

	ui.empty = listBg:CreateFontString(nil, "OVERLAY", "GameFontDisable")
	ui.empty:SetPoint("TOPLEFT", 14, -20)
	ui.empty:SetWidth(LIST_W - 20)
	ui.empty:SetJustifyH("LEFT")

	-- Detail -------------------------------------------------------------
	local X = 448
	local W = 316

	local iconBtn = CreateFrame("Button", nil, frame)
	iconBtn:SetSize(40, 40)
	iconBtn:SetPoint("TOPLEFT", X, -34)
	iconBtn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	iconBtn:RegisterForDrag("LeftButton")
	local function dragDetail()
		GameTooltip:Hide()
		DragOut(CurrentName(), CurrentBody(), state.entry)
	end
	iconBtn:SetScript("OnDragStart", dragDetail)
	iconBtn:SetScript("OnClick", dragDetail)
	iconBtn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine("Drag me onto an action bar", 1, 1, 1)
		GameTooltip:AddLine("Uses your macro with this name if you have one; otherwise creates it first.", nil, nil, nil, true)
		GameTooltip:Show()
	end)
	iconBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
	ui.icon = iconBtn:CreateTexture(nil, "ARTWORK")
	ui.icon:SetAllPoints()

	local nameLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	nameLabel:SetPoint("TOPLEFT", ui.icon, "TOPRIGHT", 12, 0)
	nameLabel:SetText("Macro name")

	local nameBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
	nameBox:SetSize(200, 20)
	nameBox:SetPoint("TOPLEFT", nameLabel, "BOTTOMLEFT", 4, -2)
	nameBox:SetAutoFocus(false)
	nameBox:SetMaxLetters(MAX_NAME)
	nameBox:SetScript("OnTextChanged", function() RefreshDetail() end)
	nameBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	nameBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	nameBox:SetScript("OnTabPressed", function() ui.bodyBox:SetFocus() end)
	ui.nameBox = nameBox

	ui.desc = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	ui.desc:SetPoint("TOPLEFT", X, -84)
	ui.desc:SetSize(W, 44)
	ui.desc:SetJustifyH("LEFT")
	ui.desc:SetJustifyV("TOP")

	local bodyBg = CreateFrame("Frame", nil, frame, "BackdropTemplate")
	bodyBg:SetPoint("TOPLEFT", X, -132)
	bodyBg:SetSize(W, 190)
	bodyBg:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12,
		insets = { left = 3, right = 3, top = 3, bottom = 3 } })
	bodyBg:SetBackdropColor(0, 0, 0, 0.7)
	bodyBg:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)

	local bodyScroll = CreateFrame("ScrollFrame", "MacroBookBodyScroll", bodyBg, "UIPanelScrollFrameTemplate")
	bodyScroll:SetPoint("TOPLEFT", 8, -8)
	bodyScroll:SetPoint("BOTTOMRIGHT", -28, 8)
	ui.bodyScroll = bodyScroll

	local bodyBox = CreateFrame("EditBox", nil, bodyScroll)
	bodyBox:SetMultiLine(true)
	bodyBox:SetAutoFocus(false)
	bodyBox:SetFontObject(ChatFontNormal)
	bodyBox:SetWidth(W - 40)
	bodyBox:SetHeight(170)
	bodyBox:SetMaxBytes(MAX_BODY + 1)
	bodyBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	bodyBox:SetScript("OnTextChanged", function() RefreshDetail() end)
	bodyBox:SetScript("OnCursorChanged", function(_, _, y, _, h)
		local top, height = bodyScroll:GetVerticalScroll(), bodyScroll:GetHeight()
		y = -y
		if y < top then bodyScroll:SetVerticalScroll(y)
		elseif y + h > top + height then bodyScroll:SetVerticalScroll(y + h - height) end
	end)
	bodyScroll:SetScrollChild(bodyBox)
	bodyBg:EnableMouse(true)
	bodyBg:SetScript("OnMouseDown", function() bodyBox:SetFocus() end)
	ui.bodyBox = bodyBox

	local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	hint:SetPoint("TOPLEFT", bodyBg, "BOTTOMLEFT", 2, -4)
	hint:SetText("Edit freely before creating.")
	ui.count = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	ui.count:SetPoint("TOPRIGHT", bodyBg, "BOTTOMRIGHT", -2, -4)

	ui.existsNote = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	ui.existsNote:SetPoint("TOPLEFT", bodyBg, "BOTTOMLEFT", 2, -18)

	local half = (W - 6) / 2
	ui.createAcc = Button(frame, "Create (Account)", half, function() DoCreate(false) end,
		"Create it as a General macro, shared by all your characters. It lands on your cursor so you can drop it on a bar.")
	ui.createAcc:SetPoint("TOPLEFT", bodyBg, "BOTTOMLEFT", 0, -38)
	ui.createChar = Button(frame, "Create (Character)", half, function() DoCreate(true) end,
		"Create it as a macro for this character only. It lands on your cursor so you can drop it on a bar.")
	ui.createChar:SetPoint("LEFT", ui.createAcc, "RIGHT", 6, 0)

	ui.save = Button(frame, "Save to My Macros", half, DoSave,
		"Keep your edited version in the book's My Macros page.")
	ui.save:SetPoint("TOPLEFT", ui.createAcc, "BOTTOMLEFT", 0, -6)
	ui.pickup = Button(frame, "Pick Up", half, DoPickUp,
		"Put your existing macro with this name on the cursor.")
	ui.pickup:SetPoint("LEFT", ui.save, "RIGHT", 6, 0)

	ui.reset = Button(frame, "Reset", half, DoReset, "Undo your edits to this macro.")
	ui.reset:SetPoint("TOPLEFT", ui.save, "BOTTOMLEFT", 0, -6)
	ui.delete = Button(frame, "Delete", half, function() DoDelete(false) end,
		"Remove this macro from My Macros.")
	ui.delete:SetPoint("LEFT", ui.reset, "RIGHT", 6, 0)

	ui.mainWidgets = { listBg, iconBtn, nameLabel, nameBox, ui.desc, bodyBg, hint, ui.count, ui.existsNote,
		ui.createAcc, ui.createChar, ui.save, ui.pickup, ui.reset, ui.delete }

	-- Emote List info page -------------------------------------------------
	local S = ns.Style
	local info = S.Box(frame)
	info:SetPoint("TOPLEFT", 176, -30)
	info:SetSize(766 - 176, 532)
	info:Hide()
	ui.info = info

	local infoScroll, infoChild = S.Scroll(info, "MacroBookEmoteListScroll")
	infoScroll:SetPoint("TOPLEFT", 12, -10)
	infoScroll:SetPoint("BOTTOMRIGHT", -30, 10)
	local TW = 766 - 176 - 50
	infoChild:SetWidth(TW)

	local y = 0
	local function AddText(font, text, gap)
		local fs = infoChild:CreateFontString(nil, "OVERLAY", font)
		fs:SetPoint("TOPLEFT", 0, -y)
		fs:SetWidth(TW)
		fs:SetJustifyH("LEFT")
		fs:SetText(text)
		y = y + fs:GetStringHeight() + (gap or 0)
		return fs
	end
	AddText("GameFontNormalLarge", "More emotes", 6)
	AddText("GameFontHighlight", "Emotes that don't have a macro in the book. Type any of them in chat, or click New Macro and put one in. Most target whoever you have selected.", 14)
	for _, g in ipairs(ns.emoteList or {}) do
		AddText("GameFontNormal", g.title, 4)
		AddText("GameFontHighlight", g.list, 14)
	end
	infoChild:SetHeight(math.max(1, y))

	-- Footer -------------------------------------------------------------
	ui.slots =frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	ui.slots:SetPoint("BOTTOMLEFT", 18, 32)
	ui.status = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	ui.status:SetPoint("BOTTOMLEFT", 300, 32)
	ui.status:SetPoint("BOTTOMRIGHT", -18, 32)
	ns.Style.Feedback(frame, "Macro Book", 12)
	ui.status:SetJustifyH("RIGHT")

	frame:SetScript("OnShow", function() RefreshDetail() end)
	frame:Hide()

	local start = db.lastCat or myClass
	if not CatInfo(start) then start = "GENERAL" end
	SelectCategory(start)
end

local function Toggle()
	if not db then return end
	if not frame then BuildFrame() end
	frame:SetShown(not frame:IsShown())
end
MacroBook_Toggle = Toggle

---------------------------------------------------------------------------
-- Button on Blizzard's macro window
---------------------------------------------------------------------------
local function AddMacroFrameButton()
	if ui.macroBtn or not MacroFrame then return end
	local b = CreateFrame("Button", nil, MacroFrame, "UIPanelButtonTemplate")
	b:SetSize(100, 22)
	b:SetText("Macro Book")
	b:SetPoint("TOPLEFT", MacroFrame, "TOPRIGHT", 4, -28)
	b:SetScript("OnClick", Toggle)
	ui.macroBtn = b
end

local function IsLoaded(name)
	if C_AddOns and C_AddOns.IsAddOnLoaded then return C_AddOns.IsAddOnLoaded(name) end
	return IsAddOnLoaded and IsAddOnLoaded(name)
end

---------------------------------------------------------------------------
-- Events / slash
---------------------------------------------------------------------------
-- Page in Esc > Options > AddOns that opens the book.
local function CreateLauncher()
	if ui.launcher then return end
	ui.launcher = ns.Style.LauncherPanel("Macro Book",
		"A book of ready-made macros. Pick one, tweak it if you like, and create it with one click. "
			.. "There's also a Macro Book button on Blizzard's macro window.",
		"Open Macro Book",
		function() if not (frame and frame:IsShown()) then Toggle() end end, {
			{ "/mbook", "open or close the book" },
			{ "/macrobook", "the same, spelled out" },
		})
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("UPDATE_MACROS")
ev:SetScript("OnEvent", function(_, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 == ADDON then
			MacroBookDB = MacroBookDB or {}
			db = MacroBookDB
			db.custom = db.custom or {}
			pcall(CreateLauncher)
			if IsLoaded("Blizzard_MacroUI") then AddMacroFrameButton() end
		elseif arg1 == "Blizzard_MacroUI" then
			AddMacroFrameButton()
		end
	elseif event == "UPDATE_MACROS" then
		if frame and frame:IsShown() then RefreshDetail() end
	end
end)

SLASH_MACROBOOK1 = "/macrobook"
SLASH_MACROBOOK2 = "/mbook"
SlashCmdList.MACROBOOK = Toggle
