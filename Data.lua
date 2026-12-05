local _, ns = ...

-- Macro library. Each entry: name (16 chars max), desc, body (255 bytes max), optional icon (texture path).
-- Spell and item names are English. Anything with a rank or item name can be edited in the book before creating.

local function HelpMO(spell)   -- friendly mouseover, then friendly target, then yourself
	return "#showtooltip\n/cast [@mouseover,help,nodead][help,nodead][@player] " .. spell
end
local function HarmMO(spell)   -- enemy mouseover, else current target
	return "#showtooltip\n/cast [@mouseover,harm,nodead][] " .. spell
end
local function Focus(spell)    -- enemy focus, else current target
	return "#showtooltip " .. spell .. "\n/cast [@focus,harm,nodead][] " .. spell
end
local function ResMO(spell)    -- dead friendly mouseover, else target
	return "#showtooltip\n/cast [@mouseover,help,dead][] " .. spell
end

local MO_NOTE = "Casts on your mouseover friend, then your friendly target, then yourself."
local HARM_NOTE = "Casts on the enemy under your mouse, or your target if there is none."
local FOCUS_NOTE = "Casts on your focus if it is an enemy, otherwise on your target."

ns.categories = {
	{ key = "GENERAL", label = "General" },
	{ key = "EMOTES",  label = "Emotes" },
	{ key = "EMO_HAPPY", label = "Happy / friendly", parent = "EMOTES" },
	{ key = "EMO_SAD", label = "Sad / unhappy", parent = "EMOTES" },
	{ key = "EMO_RUDE", label = "Angry / rude", parent = "EMOTES" },
	{ key = "EMO_SILLY", label = "Silly", parent = "EMOTES" },
	{ key = "EMO_BODY", label = "Body / idle", parent = "EMOTES" },
	{ key = "EMO_TALK", label = "Talking", parent = "EMOTES" },
	{ key = "EMO_VOICE", label = "Combat voice", parent = "EMOTES" },
	{ key = "GROUP",   label = "Group" },
	{ key = "WARRIOR", label = "Warrior" },
	{ key = "PALADIN", label = "Paladin" },
	{ key = "HUNTER",  label = "Hunter" },
	{ key = "ROGUE",   label = "Rogue" },
	{ key = "PRIEST",  label = "Priest" },
	{ key = "SHAMAN",  label = "Shaman" },
	{ key = "MAGE",    label = "Mage" },
	{ key = "WARLOCK", label = "Warlock" },
	{ key = "DRUID",   label = "Druid" },
}

ns.macros = {
	GENERAL = {
		{ name = "Macro Book", desc = "Opens this book. Put it on a bar so the book is one click away.",
		  body = "/mbook", icon = "Interface\\Icons\\INV_Misc_Book_09" },
		{ name = "Hearthstone", desc = "Use your Hearthstone.", body = "#showtooltip\n/use Hearthstone" },
		{ name = "Trinket 1", desc = "Use your top trinket slot.", body = "#showtooltip 13\n/use 13", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Trinket" },
		{ name = "Trinket 2", desc = "Use your bottom trinket slot.", body = "#showtooltip 14\n/use 14", icon = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Trinket" },
		{ name = "Bandage Self", desc = "Bandage yourself without changing target. Edit the bandage name to the one you carry.",
		  body = "#showtooltip\n/use [@player] Heavy Runecloth Bandage" },
		{ name = "Health Potion", desc = "Drink a healing potion. Edit the name to the potion you carry.",
		  body = "#showtooltip\n/use Major Healing Potion" },
		{ name = "Healthstone", desc = "Use a Warlock healthstone. Edit the name if you carry a smaller one.",
		  body = "#showtooltip\n/use Major Healthstone" },
		{ name = "Set Focus", desc = "Focus your mouseover, or your target if you are not pointing at anything.",
		  body = "/focus [@mouseover,exists,nodead][]", icon = 1130 },
		{ name = "Clear Focus", desc = "Clear your focus.", body = "/clearfocus", icon = "Interface\\Icons\\Spell_Shadow_SacrificialShield" },
		{ name = "Mark Skull", desc = "Put a skull on your target (needs lead or assist in a raid).",
		  body = "/run SetRaidTarget(\"target\",8)", icon = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8" },
		{ name = "Mark Moon", desc = "Put a moon on your target, the usual crowd-control mark.",
		  body = "/run SetRaidTarget(\"target\",5)", icon = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_5" },
		{ name = "Clear Marks", desc = "Remove the raid mark from your target.",
		  body = "/run SetRaidTarget(\"target\",0)", icon = "Interface\\Icons\\Ability_Hunter_SniperShot" },
		{ name = "Assist Tank", desc = "Target what your focus is targeting. Set the tank as focus first.",
		  body = "/assist [@focus,help,exists]\n/startattack", icon = "Interface\\Icons\\Ability_Warrior_DefensiveStance" },
		{ name = "Ready Check", desc = "Start a ready check.", body = "/readycheck", icon = "Interface\\RaidFrame\\ReadyCheck-Ready" },
		{ name = "Reload UI", desc = "Reload your interface.", body = "/reload", icon = "Interface\\Icons\\Spell_Nature_TimeStop" },
		{ name = "Sell Greys", desc = "With a vendor open, sell every grey item in your bags.",
		  body = "/run for b=0,4 do for s=1,C_Container.GetContainerNumSlots(b) do local i=C_Container.GetContainerItemInfo(b,s) if i and i.quality==0 and not i.hasNoValue then C_Container.UseContainerItem(b,s) end end end",
		  icon = "Interface\\Icons\\INV_Misc_Coin_02" },
	},

	-- icon = number means "use this spell's icon"; these macros cast nothing, so they need one.
	EMO_HAPPY = {
		{ name = "Thank You", desc = "Thank your target (or everyone nearby) and say \"Thank you!\".",
		  body = "/thank\n/say Thank you!", icon = 2054 },
		{ name = "Thanks Group", desc = "Thank your target and tell your party thanks.",
		  body = "/thank\n/p Thanks for the group!", icon = 2054 },
		{ name = "Hello", desc = "Wave and say hello.", body = "/wave\n/say Hello!", icon = 6673 },
		{ name = "Goodbye", desc = "Wave goodbye and say it.", body = "/bye\n/say Goodbye!", icon = 8690 },
		{ name = "Good Run", desc = "Bow and tell your party it was a good run.", body = "/bow\n/p Good run, everyone!", icon = 1126 },
		{ name = "Wave", desc = "Wave (without saying anything).", body = "/wave", icon = 1044 },
		{ name = "Bow", desc = "Bow.", body = "/bow", icon = 20217 },
		{ name = "Salute", desc = "Salute.", body = "/salute", icon = 2457 },
		{ name = "Cheer", desc = "Cheer.", body = "/cheer", icon = 15237 },
		{ name = "Clap", desc = "Clap.", body = "/clap", icon = 6343 },
		{ name = "Laugh", desc = "Laugh out loud.", body = "/laugh", icon = 1725 },
		{ name = "Chuckle", desc = "Chuckle.", body = "/chuckle", icon = 588 },
		{ name = "Hug", desc = "Hug your target.", body = "/hug", icon = 6940 },
		{ name = "Kiss", desc = "Blow a kiss.", body = "/kiss", icon = 6360 },
		{ name = "Flirt", desc = "Flirt with your target.", body = "/flirt", icon = 712 },
		{ name = "Shy", desc = "Act shy.", body = "/shy", icon = 1784 },
	},

	EMO_SAD = {
		{ name = "Sorry", desc = "Apologize out loud.", body = "/sorry\n/say Sorry!", icon = 586 },
		{ name = "Cry", desc = "Cry.", body = "/cry", icon = 8122 },
		{ name = "Mourn", desc = "Mourn the fallen.", body = "/mourn", icon = 2006 },
		{ name = "Plead", desc = "Plead with your target.", body = "/plead", icon = 596 },
		{ name = "Beg", desc = "Beg your target.", body = "/beg", icon = 921 },
		{ name = "Grovel", desc = "Grovel before your target.", body = "/grovel", icon = 5384 },
		{ name = "Cower", desc = "Cower in fear.", body = "/cower", icon = 8998 },
	},

	EMO_RUDE = {
		{ name = "Rude", desc = "Make a rude gesture at your target.", body = "/rude", icon = 694 },
		{ name = "Roar", desc = "Roar.", body = "/roar", icon = 99 },
		{ name = "Bonk", desc = "Bonk your target on the head.", body = "/bonk", icon = 853 },
	},

	EMO_SILLY = {
		{ name = "Chicken", desc = "Flap your arms and cluck at your target.", body = "/chicken", iconItem = 11023 },
		{ name = "Dance", desc = "Dance.", body = "/dance", icon = 6358 },
		{ name = "Flex", desc = "Show off your muscles.", body = "/flex", icon = 2687 },
		{ name = "Poke", desc = "Poke your target.", body = "/poke", icon = 53 },
		{ name = "Tickle", desc = "Tickle your target.", body = "/tickle", icon = 130 },
	},

	EMO_BODY = {
		{ name = "Sit", desc = "Sit down. Move or jump to stand up.", body = "/sit", icon = 20580 },
		{ name = "Sleep", desc = "Lie down and sleep.", body = "/sleep", icon = 2637 },
		{ name = "Yawn", desc = "Yawn.", body = "/yawn", icon = 453 },
		{ name = "Bored", desc = "Let everyone know you're bored.", body = "/bored", icon = 1714 },
		{ name = "Hungry", desc = "Let everyone know you're hungry.", body = "/hungry", iconItem = 117 },
		{ name = "Point", desc = "Point at your target.", body = "/point", icon = 19434 },
	},

	EMO_TALK = {
		{ name = "Ready", desc = "Say you're ready, and tell your party.", body = "/ready\n/p Ready!", icon = "Interface\\RaidFrame\\ReadyCheck-Ready" },
		{ name = "Wait", desc = "Ask everyone to wait, and tell your party.", body = "/wait\n/p Wait a moment please!", icon = 122 },
	},

	EMO_VOICE = {
		{ name = "Follow Me", desc = "Voice emote: \"Follow me!\"", body = "/followme", icon = 13159 },
		{ name = "Out of Mana", desc = "Voice emote: \"I'm out of mana!\"", body = "/oom", icon = 12051 },
		{ name = "Need Heals", desc = "Voice emote: \"I need healing!\"", body = "/healme", icon = 2061 },
		{ name = "Incoming", desc = "Voice emote: \"Incoming!\"", body = "/incoming", icon = 100 },
	},

	GROUP = {
		{ name = "Follow", desc = "Follow your target.", body = "/follow", icon = 2983 },
		{ name = "Follow (MO)", desc = "Follow the friend under your mouse, or your target.",
		  body = "/follow [@mouseover,help,exists][]", icon = 2983 },
		{ name = "Follow Focus", desc = "Follow your focus (handy for following the tank or a leader).",
		  body = "/follow focus", icon = 2983 },
		{ name = "Follow + Say", desc = "Follow your target and tell them so.",
		  body = "/follow\n/say Following you!", icon = 2983 },
		{ name = "Inspect", desc = "Inspect your target's gear.", body = "/inspect", icon = 6197 },
		{ name = "Trade", desc = "Open a trade with your target.", body = "/trade", icon = "Interface\\Icons\\INV_Misc_Coin_01" },
		{ name = "Invite", desc = "Invite your target to your group.", body = "/invite", icon = "Interface\\Icons\\INV_Misc_GroupNeedMore" },
		{ name = "Duel", desc = "Challenge your target to a duel.", body = "/duel", icon = 674 },
		{ name = "Last Target", desc = "Swap back to your previous target.", body = "/targetlasttarget", icon = 3044 },
	},

	WARRIOR = {
		{ name = "Charge/Intercept", desc = "Charge in Battle Stance, Intercept in Berserker. In Defensive it switches to Battle Stance.",
		  body = "#showtooltip\n/cast [stance:1] Charge; [stance:3] Intercept; Battle Stance" },
		{ name = "Taunt", desc = "Taunt in Defensive Stance, otherwise switch to Defensive first.",
		  body = "#showtooltip Taunt\n/cast [stance:2] Taunt; Defensive Stance" },
		{ name = "Sunder Armor", desc = "Start auto attack and Sunder.", body = "#showtooltip\n/startattack\n/cast Sunder Armor" },
		{ name = "Heroic Strike", desc = "Start auto attack and queue Heroic Strike.", body = "#showtooltip\n/startattack\n/cast Heroic Strike" },
		{ name = "Overpower", desc = "Overpower in Battle Stance, otherwise switch to Battle Stance.",
		  body = "#showtooltip Overpower\n/cast [stance:1] Overpower; Battle Stance" },
		{ name = "Execute", desc = "Execute; from Defensive Stance it switches to Battle Stance first.",
		  body = "#showtooltip Execute\n/cast [stance:2] Battle Stance; Execute" },
		{ name = "Hamstring", desc = "Hamstring; from Defensive Stance it switches to Battle Stance first.",
		  body = "#showtooltip Hamstring\n/cast [stance:2] Battle Stance; Hamstring" },
		{ name = "Interrupt", desc = "Pummel in Berserker Stance, Shield Bash with a shield, otherwise go Berserker.",
		  body = "#showtooltip\n/cast [stance:3] Pummel; [equipped:Shields] Shield Bash; Berserker Stance" },
		{ name = "Berserker Rage", desc = "Berserker Rage, switching to Berserker Stance if needed.",
		  body = "#showtooltip Berserker Rage\n/cast [stance:3] Berserker Rage; Berserker Stance" },
		{ name = "Mocking Blow", desc = "Mocking Blow, switching to Battle Stance if needed.",
		  body = "#showtooltip Mocking Blow\n/cast [stance:1] Mocking Blow; Battle Stance" },
		{ name = "Shield Block", desc = "Shield Block, switching to Defensive Stance if needed.",
		  body = "#showtooltip Shield Block\n/cast [stance:2] Shield Block; Defensive Stance" },
		{ name = "Fear Shout", desc = "Intimidating Shout.", body = "#showtooltip\n/cast Intimidating Shout" },
	},

	PALADIN = {
		{ name = "Holy Light (MO)", desc = MO_NOTE, body = HelpMO("Holy Light") },
		{ name = "Flash Light (MO)", desc = MO_NOTE, body = HelpMO("Flash of Light") },
		{ name = "Holy Shock (MO)", desc = "Heals a friendly mouseover or damages an enemy one; falls back to your target.",
		  body = "#showtooltip\n/cast [@mouseover,help,nodead][@mouseover,harm,nodead][] Holy Shock" },
		{ name = "Cleanse (MO)", desc = MO_NOTE, body = HelpMO("Cleanse") },
		{ name = "Blessing (MO)", desc = MO_NOTE .. " Edit the blessing name to the one you want.", body = HelpMO("Blessing of Might") },
		{ name = "BoP (MO)", desc = MO_NOTE, body = HelpMO("Blessing of Protection") },
		{ name = "Lay on Hands MO", desc = MO_NOTE, body = HelpMO("Lay on Hands") },
		{ name = "Redemption (MO)", desc = "Resurrect the dead friend under your mouse, or your target.", body = ResMO("Redemption") },
		{ name = "Judge + Attack", desc = "Start auto attack and Judge.", body = "#showtooltip Judgement\n/startattack\n/cast Judgement" },
		{ name = "Seal Sequence", primary = "Judgement", desc = "Crusader seal, Judge it, then Seal of Righteousness. Resets when you change target.",
		  body = "#showtooltip\n/castsequence reset=target Seal of the Crusader, Judgement, Seal of Righteousness" },
		{ name = "Stun (Focus)", desc = FOCUS_NOTE, body = Focus("Hammer of Justice") },
		{ name = "Bubble Hearth", desc = "Divine Shield, then Hearthstone. Press twice (the second press starts the hearth).",
		  body = "#showtooltip Divine Shield\n/cast Divine Shield\n/use Hearthstone" },
	},

	HUNTER = {
		{ name = "Mark + Pet", desc = "Hunter's Mark and send your pet in.", body = "#showtooltip Hunter's Mark\n/cast Hunter's Mark\n/petattack" },
		{ name = "Auto Shot", desc = "Start Auto Shot without ever toggling it off.", body = "#showtooltip\n/cast !Auto Shot" },
		{ name = "Pet Manager", primary = "Call Pet", desc = "Calls your pet; heals it when it is out. Shift: Revive Pet. Ctrl: Dismiss Pet.",
		  body = "#showtooltip\n/cast [mod:shift] Revive Pet; [nopet] Call Pet; [mod:ctrl] Dismiss Pet; Mend Pet" },
		{ name = "Pet Stance", desc = "Defensive. Shift: Aggressive. Ctrl: Passive.",
		  body = "/petaggressive [mod:shift]\n/petpassive [mod:ctrl]\n/petdefensive [nomod]", icon = "Interface\\Icons\\Ability_Hunter_BeastTaming" },
		{ name = "Feed Pet", desc = "Feed your pet. Edit the food name to what your pet eats.",
		  body = "#showtooltip Feed Pet\n/cast Feed Pet\n/use Tough Jerky" },
		{ name = "Aspects", primary = "Aspect of the Hawk", desc = "Aspect of the Hawk. Shift: Cheetah. Ctrl: Monkey.",
		  body = "#showtooltip\n/cast [mod:shift] Aspect of the Cheetah; [mod:ctrl] Aspect of the Monkey; Aspect of the Hawk" },
		{ name = "FD Trap", desc = "In combat: pet follows and you Feign Death. Out of combat: Freezing Trap.",
		  body = "#showtooltip\n/petfollow\n/cast [combat] Feign Death; Freezing Trap" },
		{ name = "Melee Strike", desc = "Auto attack with Mongoose Bite and Raptor Strike.",
		  body = "#showtooltip\n/startattack\n/cast Mongoose Bite\n/cast Raptor Strike" },
		{ name = "Tranq (Focus)", desc = FOCUS_NOTE, body = Focus("Tranquilizing Shot") },
		{ name = "Scatter (Focus)", desc = FOCUS_NOTE, body = Focus("Scatter Shot") },
		{ name = "Concussive", desc = HARM_NOTE, body = HarmMO("Concussive Shot") },
	},

	ROGUE = {
		{ name = "Stealth Opener", desc = "Stealth, then Cheap Shot on the next press.", body = "#showtooltip\n/cast [stealth] Cheap Shot; Stealth" },
		{ name = "Ambush", desc = "Stealth, then Ambush on the next press (needs a dagger).", body = "#showtooltip\n/cast [stealth] Ambush; Stealth" },
		{ name = "Sap", desc = "Stealth, then Sap on the next press.", body = "#showtooltip Sap\n/cast [stealth] Sap; Stealth" },
		{ name = "Pick Pocket", primary = "Pick Pocket", desc = "Stealth, then Pick Pocket on the next press.", body = "#showtooltip\n/cast [nostealth] Stealth; Pick Pocket" },
		{ name = "Sinister Strike", desc = "Start auto attack and Sinister Strike.", body = "#showtooltip\n/startattack\n/cast Sinister Strike" },
		{ name = "Kick (Focus)", desc = FOCUS_NOTE, body = Focus("Kick") },
		{ name = "Blind (Focus)", desc = FOCUS_NOTE, body = Focus("Blind") },
		{ name = "Gouge (Focus)", desc = FOCUS_NOTE, body = Focus("Gouge") },
		{ name = "Vanish", desc = "Stop attacking first so Vanish isn't broken right away.", body = "#showtooltip Vanish\n/stopattack\n/cast Vanish" },
		{ name = "Distract", desc = "Throw Distract at your mouse cursor.", body = "#showtooltip\n/cast [@cursor] Distract" },
		{ name = "Poison Main", desc = "Apply a poison to your main hand. Edit the poison name to the one you carry.",
		  body = "#showtooltip\n/use Instant Poison VI\n/use 16\n/click StaticPopup1Button1" },
		{ name = "Poison Off", desc = "Apply a poison to your off hand. Edit the poison name to the one you carry.",
		  body = "#showtooltip\n/use Deadly Poison V\n/use 17\n/click StaticPopup1Button1" },
	},

	PRIEST = {
		{ name = "Shield (MO)", desc = MO_NOTE, body = HelpMO("Power Word: Shield") },
		{ name = "Renew (MO)", desc = MO_NOTE, body = HelpMO("Renew") },
		{ name = "Flash Heal (MO)", desc = MO_NOTE, body = HelpMO("Flash Heal") },
		{ name = "Greater Heal MO", desc = MO_NOTE, body = HelpMO("Greater Heal") },
		{ name = "Fortitude (MO)", desc = MO_NOTE, body = HelpMO("Power Word: Fortitude") },
		{ name = "Dispel (MO)", desc = "Dispel Magic on whatever is under your mouse (friend or foe), else your target.",
		  body = "#showtooltip\n/cast [@mouseover,exists,nodead][] Dispel Magic" },
		{ name = "Cure Dis (MO)", desc = MO_NOTE, body = HelpMO("Abolish Disease") },
		{ name = "Resurrect (MO)", desc = "Resurrect the dead friend under your mouse, or your target.", body = ResMO("Resurrection") },
		{ name = "SW:Pain (MO)", desc = HARM_NOTE, body = HarmMO("Shadow Word: Pain") },
		{ name = "PI (MO)", desc = MO_NOTE, body = HelpMO("Power Infusion") },
		{ name = "Shackle (Focus)", desc = FOCUS_NOTE, body = Focus("Shackle Undead") },
		{ name = "Fade", desc = "Stop casting and Fade.", body = "#showtooltip Fade\n/stopcasting\n/cast Fade" },
		{ name = "Wand", desc = "Start shooting your wand without toggling it off.", body = "#showtooltip Shoot\n/cast !Shoot" },
	},

	SHAMAN = {
		{ name = "Heal Wave (MO)", desc = MO_NOTE, body = HelpMO("Healing Wave") },
		{ name = "Lesser HW (MO)", desc = MO_NOTE, body = HelpMO("Lesser Healing Wave") },
		{ name = "Chain Heal (MO)", desc = MO_NOTE, body = HelpMO("Chain Heal") },
		{ name = "NS Heal Wave", desc = "Nature's Swiftness, then an instant Healing Wave. " .. MO_NOTE,
		  body = "#showtooltip Nature's Swiftness\n/cast Nature's Swiftness\n/cast [@mouseover,help,nodead][help,nodead][@player] Healing Wave" },
		{ name = "Cures (MO)", primary = "Cure Poison", desc = "Cure Poison; hold Shift for Cure Disease. " .. MO_NOTE,
		  body = "#showtooltip\n/cast [mod:shift,@mouseover,help,nodead][mod:shift,help][mod:shift,@player] Cure Disease; [@mouseover,help,nodead][help][@player] Cure Poison" },
		{ name = "Anc Spirit (MO)", desc = "Resurrect the dead friend under your mouse, or your target.", body = ResMO("Ancestral Spirit") },
		{ name = "Earth Shock R1", desc = "Rank 1 Earth Shock as a cheap interrupt. " .. FOCUS_NOTE,
		  body = "#showtooltip Earth Shock\n/cast [@focus,harm,nodead][] Earth Shock(Rank 1)" },
		{ name = "Purge (MO)", desc = HARM_NOTE, body = HarmMO("Purge") },
		{ name = "Stormstrike", desc = "Start auto attack and Stormstrike.", body = "#showtooltip\n/startattack\n/cast Stormstrike" },
		{ name = "Totem Sequence", desc = "Drops one totem per press. Resets after combat or 30 seconds. Edit the totems you like.",
		  body = "#showtooltip\n/castsequence reset=combat/30 Strength of Earth Totem, Searing Totem, Mana Spring Totem, Windfury Totem" },
		{ name = "Travel", desc = "Ghost Wolf.", body = "#showtooltip\n/cast Ghost Wolf" },
	},

	MAGE = {
		{ name = "Poly (Focus)", desc = FOCUS_NOTE, body = Focus("Polymorph") },
		{ name = "Counter (Focus)", desc = FOCUS_NOTE, body = Focus("Counterspell") },
		{ name = "Ice Block", desc = "Ice Block; press again to cancel it.", body = "#showtooltip Ice Block\n/cancelaura Ice Block\n/cast Ice Block" },
		{ name = "Blink", desc = "Stop casting and Blink.", body = "#showtooltip Blink\n/stopcasting\n/cast Blink" },
		{ name = "Conjure Food/Wtr", primary = "Conjure Water", desc = "Conjure Water; hold Shift for Conjure Food.",
		  body = "#showtooltip\n/cast [mod:shift] Conjure Food; Conjure Water" },
		{ name = "Eat + Drink", desc = "Eat and drink at once. Edit the names to your rank of conjured food and water.",
		  body = "#showtooltip\n/use Conjured Crystal Water\n/use Conjured Cinnamon Roll" },
		{ name = "Mana Gem", desc = "Use whichever mana gem you have.",
		  body = "#showtooltip\n/use Mana Ruby\n/use Mana Citrine\n/use Mana Jade\n/use Mana Agate" },
		{ name = "Intellect (MO)", desc = MO_NOTE, body = HelpMO("Arcane Intellect") },
		{ name = "Decurse (MO)", desc = MO_NOTE, body = HelpMO("Remove Lesser Curse") },
		{ name = "Wand", desc = "Start shooting your wand without toggling it off.", body = "#showtooltip Shoot\n/cast !Shoot" },
	},

	WARLOCK = {
		{ name = "Fear (Focus)", desc = FOCUS_NOTE, body = Focus("Fear") },
		{ name = "Banish (Focus)", desc = FOCUS_NOTE, body = Focus("Banish") },
		{ name = "Curse (MO)", desc = HARM_NOTE .. " Edit the curse name to the one you want.", body = HarmMO("Curse of Agony") },
		{ name = "Corruption (MO)", desc = HARM_NOTE, body = HarmMO("Corruption") },
		{ name = "Pet Attack", desc = "Send your pet at the enemy under your mouse, or your target.",
		  body = "/petattack [@mouseover,harm,nodead][]", icon = "Interface\\Icons\\Ability_GhoulFrenzy" },
		{ name = "Spell Lock Fcs", desc = "Felhunter interrupt. " .. FOCUS_NOTE, body = Focus("Spell Lock") },
		{ name = "Seduce (Focus)", desc = "Succubus crowd control. " .. FOCUS_NOTE, body = Focus("Seduction") },
		{ name = "Devour Magic MO", desc = "Felhunter dispel. " .. MO_NOTE, body = HelpMO("Devour Magic") },
		{ name = "Soulstone (MO)", desc = "Soulstone your mouseover friend, friendly target, or yourself. Edit the stone name to your rank.",
		  body = "#showtooltip Major Soulstone\n/use [@mouseover,help,nodead][help,nodead][@player] Major Soulstone" },
		{ name = "Wand", desc = "Start shooting your wand without toggling it off.", body = "#showtooltip Shoot\n/cast !Shoot" },
	},

	DRUID = {
		{ name = "Powershift Cat", desc = "Shift into Cat Form; in Cat Form it shifts out and back in (assumes Cat is form 3).",
		  body = "#showtooltip Cat Form\n/cancelform [form:3]\n/cast !Cat Form" },
		{ name = "Powershift Bear", desc = "Shift into Dire Bear Form, or out and back in. Change to Bear Form before level 40.",
		  body = "#showtooltip Dire Bear Form\n/cancelform [form:1]\n/cast !Dire Bear Form" },
		{ name = "Travel Form", primary = "Travel Form", desc = "Aquatic Form in water, Travel Form outdoors.",
		  body = "#showtooltip\n/cast [swimming] Aquatic Form; [outdoors] Travel Form" },
		{ name = "Prowl Opener", primary = "Prowl", desc = "Cat Form, then Prowl, then Ravage on later presses.",
		  body = "#showtooltip\n/cast [noform:3] Cat Form; [nostealth] Prowl; Ravage" },
		{ name = "Bear Charge", desc = "Dire Bear Form, then Feral Charge.", body = "#showtooltip Feral Charge\n/cast [noform:1] Dire Bear Form; Feral Charge" },
		{ name = "Faerie Fire", desc = "Faerie Fire (Feral) in Bear or Cat, normal Faerie Fire otherwise.",
		  body = "#showtooltip\n/cast [form:1/3] Faerie Fire (Feral)(); Faerie Fire" },
		{ name = "Rejuv (MO)", desc = MO_NOTE, body = HelpMO("Rejuvenation") },
		{ name = "Regrowth (MO)", desc = MO_NOTE, body = HelpMO("Regrowth") },
		{ name = "Healing Touch MO", desc = MO_NOTE, body = HelpMO("Healing Touch") },
		{ name = "Innervate (MO)", desc = MO_NOTE, body = HelpMO("Innervate") },
		{ name = "Cures (MO)", primary = "Remove Curse", desc = "Remove Curse; hold Shift for Abolish Poison. " .. MO_NOTE,
		  body = "#showtooltip\n/cast [mod:shift,@mouseover,help,nodead][mod:shift,help][mod:shift,@player] Abolish Poison; [@mouseover,help,nodead][help][@player] Remove Curse" },
		{ name = "Mark Wild (MO)", desc = MO_NOTE, body = HelpMO("Mark of the Wild") },
		{ name = "Rebirth (MO)", desc = "Battle-res the dead friend under your mouse, or your target.", body = ResMO("Rebirth") },
		{ name = "Moonfire (MO)", desc = HARM_NOTE, body = HarmMO("Moonfire") },
		{ name = "Hibernate Focus", desc = FOCUS_NOTE, body = Focus("Hibernate") },
	},
}

-- Spell and item IDs, so icons show even for spells your character doesn't know
-- or items that aren't in your bags. Rank 1 IDs; the icon is the same for every rank.
ns.spellIDs = {
	-- Warrior
	["Charge"] = 100, ["Intercept"] = 20252, ["Taunt"] = 355, ["Sunder Armor"] = 7386,
	["Heroic Strike"] = 78, ["Overpower"] = 7384, ["Execute"] = 5308, ["Hamstring"] = 1715,
	["Pummel"] = 6552, ["Shield Bash"] = 72, ["Berserker Rage"] = 18499, ["Mocking Blow"] = 694,
	["Shield Block"] = 2565, ["Intimidating Shout"] = 5246, ["Battle Stance"] = 2457,
	["Defensive Stance"] = 71, ["Berserker Stance"] = 2458,
	-- Paladin
	["Holy Light"] = 635, ["Flash of Light"] = 19750, ["Holy Shock"] = 20473, ["Cleanse"] = 4987,
	["Blessing of Might"] = 19740, ["Blessing of Protection"] = 1022, ["Lay on Hands"] = 633,
	["Redemption"] = 7328, ["Judgement"] = 20271, ["Seal of the Crusader"] = 21082,
	["Seal of Righteousness"] = 21084, ["Hammer of Justice"] = 853, ["Divine Shield"] = 642,
	-- Hunter
	["Hunter's Mark"] = 1130, ["Auto Shot"] = 75, ["Call Pet"] = 883, ["Revive Pet"] = 982,
	["Dismiss Pet"] = 2641, ["Mend Pet"] = 136, ["Feed Pet"] = 6991, ["Aspect of the Hawk"] = 13165,
	["Aspect of the Cheetah"] = 5118, ["Aspect of the Monkey"] = 13163, ["Feign Death"] = 5384,
	["Freezing Trap"] = 1499, ["Mongoose Bite"] = 1495, ["Raptor Strike"] = 2973,
	["Tranquilizing Shot"] = 19801, ["Scatter Shot"] = 19503, ["Concussive Shot"] = 5116,
	-- Rogue
	["Stealth"] = 1784, ["Cheap Shot"] = 1833, ["Ambush"] = 8676, ["Sap"] = 6770,
	["Pick Pocket"] = 921, ["Sinister Strike"] = 1752, ["Kick"] = 1766, ["Blind"] = 2094,
	["Gouge"] = 1776, ["Vanish"] = 1856, ["Distract"] = 1725,
	-- Priest
	["Power Word: Shield"] = 17, ["Renew"] = 139, ["Flash Heal"] = 2061, ["Greater Heal"] = 2060,
	["Power Word: Fortitude"] = 1243, ["Dispel Magic"] = 527, ["Abolish Disease"] = 552,
	["Resurrection"] = 2006, ["Shadow Word: Pain"] = 589, ["Power Infusion"] = 10060,
	["Shackle Undead"] = 9484, ["Fade"] = 586, ["Shoot"] = 5019,
	-- Shaman
	["Healing Wave"] = 331, ["Lesser Healing Wave"] = 8004, ["Chain Heal"] = 1064,
	["Nature's Swiftness"] = 16188, ["Cure Poison"] = 526, ["Cure Disease"] = 2870,
	["Ancestral Spirit"] = 2008, ["Earth Shock"] = 8042, ["Purge"] = 370, ["Stormstrike"] = 17364,
	["Strength of Earth Totem"] = 8075, ["Searing Totem"] = 3599, ["Mana Spring Totem"] = 5675,
	["Windfury Totem"] = 8512, ["Ghost Wolf"] = 2645,
	-- Mage
	["Polymorph"] = 118, ["Counterspell"] = 2139, ["Ice Block"] = 11958, ["Blink"] = 1953,
	["Frost Nova"] = 122, ["Conjure Water"] = 5504, ["Conjure Food"] = 587,
	["Arcane Intellect"] = 1459, ["Remove Lesser Curse"] = 475,
	-- Warlock
	["Fear"] = 5782, ["Banish"] = 710, ["Curse of Agony"] = 980, ["Corruption"] = 172,
	["Spell Lock"] = 19244, ["Seduction"] = 6358, ["Devour Magic"] = 19505,
	-- Druid
	["Cat Form"] = 768, ["Bear Form"] = 5487, ["Dire Bear Form"] = 9634, ["Travel Form"] = 783,
	["Aquatic Form"] = 1066, ["Prowl"] = 5215, ["Ravage"] = 6785, ["Feral Charge"] = 16979,
	["Faerie Fire"] = 770, ["Faerie Fire (Feral)"] = 16857, ["Rejuvenation"] = 774,
	["Regrowth"] = 8936, ["Healing Touch"] = 5185, ["Innervate"] = 29166, ["Remove Curse"] = 2782,
	["Abolish Poison"] = 2893, ["Mark of the Wild"] = 1126, ["Rebirth"] = 20484,
	["Moonfire"] = 8921, ["Hibernate"] = 2637,
}

ns.itemIDs = {
	["Hearthstone"] = 6948, ["Heavy Runecloth Bandage"] = 14530, ["Major Healing Potion"] = 13446,
	["Major Healthstone"] = 9421, ["Instant Poison VI"] = 8928, ["Deadly Poison V"] = 20844,
	["Tough Jerky"] = 117, ["Conjured Crystal Water"] = 8079, ["Conjured Cinnamon Roll"] = 8076,
	["Mana Ruby"] = 8008, ["Mana Citrine"] = 8007, ["Mana Jade"] = 5513, ["Mana Agate"] = 5514,
	["Major Soulstone"] = 16896,
}

-- "Emote List" info page: emotes that don't have a macro in the book.
ns.emoteList = {
	{ title = "Happy / friendly", list = "/agree  /amaze  /applaud  /bashful  /beckon  /blush  /bounce  /calm  /comfort  /commend  /congratulate  /cuddle  /curtsey  /giggle  /glad  /greet  /grin  /guffaw  /hail  /happy  /hello  /introduce  /love  /nod  /pat  /rofl  /shimmy  /smile  /snicker  /soothe  /victory  /whistle  /wink  /yes" },
	{ title = "Sad / unhappy", list = "/apologize  /cringe  /frown  /groan  /moan  /pity  /sad  /sigh  /sob  /surrender  /whine" },
	{ title = "Angry / rude", list = "/angry  /glare  /gloat  /growl  /insult  /mock  /snarl  /snub  /spit  /taunt  /threaten  /veto" },
	{ title = "Silly", list = "/burp  /fart  /drool  /lick  /moo  /moon  /nosepick  /pizza  /purr  /silly  /smell  /stink  /train  /violin  /tease  /jk" },
	{ title = "Reactions", list = "/blink  /boggle  /confused  /curious  /gasp  /gaze  /eye  /listen  /peer  /ponder  /puzzle  /rolleyes  /scared  /shrug  /stare  /surprised  /raise" },
	{ title = "Body / idle", list = "/cold  /cough  /eat  /fidget  /flop  /hiccup  /kneel  /pray  /scratch  /shiver  /stand  /tap  /tired  /thirsty  /twiddle  /shake  /massage  /ruffle  /bite  /slap  /pounce  /shoo  /serious" },
	{ title = "Talking / chatty", list = "/talk  /talkex (excited)  /talkq (question)  /brb  /lost  /no  /work" },
	{ title = "Combat / group voice emotes (your character shouts these)", list = "/charge  /flee  /helpme  /openfire  /attacktarget  /joke  /rasp  /panic" },
}
