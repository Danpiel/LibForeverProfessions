-- LibForeverProfessions' tests: the library and its data over a stand-in of the game's API, in a
-- client language, and embedded in several addons at once (an older, the same and a newer copy).
--
--   lua5.1 tests/run.lua [locale]      (enUS by default; ruRU checks the names in Russian)
local locale = arg[1] or "enUS"
local root = (arg[0]:match("^(.*)[/\\]tests[/\\][^/\\]*$") or ".") .. "/"

local failures = 0
local function Check(ok, what)
	if not ok then
		failures = failures + 1
		print("FAIL " .. what)
	end
end

local function Read(path)
	local f = assert(io.open(root .. path, "rb"))
	local text = f:read("*a")
	f:close()
	return text
end

-- the game's API the library uses (a spell the client knows, in its language)
local SPELLS = { [2329] = { enUS = "Elixir of Minor Strength", ruRU = "Малый эликсир силы" } }
strmatch = string.match
function GetLocale()
	return locale
end
C_Spell = {
	GetSpellName = function(id)
		local s = SPELLS[id]
		return s and (s[locale] or s.enUS)
	end,
}

local function Run(path, source)
	local chunk = assert(loadstring(source or Read(path), "@" .. path))
	chunk("SomeAddon", {})
end

-- the toc: LibStub, then lib.xml's scripts in their order
local toc = Read("LibForeverProfessions.toc")
Check(("\n" .. toc):find("\n## Interface: 16001\n", 1, true), "the toc is WoW Forever's (Interface 16001)")
local files = {}
for line in toc:gmatch("[^\n]+") do
	if not line:find("^#") and line:find("%S") then
		files[#files + 1] = line:gsub("\\", "/")
	end
end
Check(files[1] == "LibStub/LibStub.lua" and files[2] == "lib.xml" and #files == 2, "the toc loads LibStub, then lib.xml")
local scripts = {}
for f in Read("lib.xml"):gmatch('<Script file="([^"]+)"/>') do
	scripts[#scripts + 1] = (f:gsub("\\", "/"))
end
Check(scripts[1] == "LibForeverProfessions.lua" and scripts[#scripts] == "Loaded.lua", "lib.xml: the library first, Loaded.lua last")

Run("LibStub/LibStub.lua")
for _, f in ipairs(scripts) do
	Run(f)
end
local LFP = LibStub("LibForeverProfessions-1.0")

-- the version: the toc's, and LibStub's minor made of it (YYYY.MM.DD[.N] -> YYYYMMDDNN)
local MINOR = tonumber(Read("LibForeverProfessions.lua"):match('"LibForeverProfessions%-1%.0", (%d+)'))
local version = toc:match("\n## Version: ([^\n]+)\n")
Check(LFP.version == version, "the library's version is the toc's: " .. tostring(LFP.version))
local y, m, d, n = version:match("^(%d%d%d%d)%.(%d%d)%.(%d%d)%.?(%d*)$")
Check(y and MINOR == tonumber(y .. m .. d) * 100 + (tonumber(n) or 1), "LibStub's minor is the version's: " .. tostring(MINOR))
Check(select(2, LibStub("LibForeverProfessions-1.0")) == MINOR, "LibStub has that minor")
Check(LFP.loading == nil, "the data is loaded and the loading is over")

-- the data
local professions = LFP:GetProfessions()
Check(#professions == 9, "nine professions with recipes: " .. #professions)
Check(type(LFP.build) == "string" and LFP.build:find("^1%.60%."), "the client build it was made from: " .. tostring(LFP.build))
local SLOTS = { INVTYPE_WEAPON = true, INVTYPE_2HWEAPON = true, INVTYPE_RANGED = true, INVTYPE_SHIELD = true }
local recipes, spells, reagentRows, trainer, priced, taught = 0, {}, 0, 0, 0, 0
for _, prof in ipairs(professions) do
	local where = prof.name or "?"
	Check(type(prof.id) == "number" and type(prof.name) == "string" and type(prof.icon) == "number", "a profession's ID, name and icon: " .. where)
	Check(type(prof.trainers) == "table" and #prof.trainers > 0, "its trainers: " .. where)
	for _, npc in ipairs(prof.trainers) do
		Check(LFP:GetNPC(npc) ~= nil, ("a trainer with a name: %s, %d"):format(where, npc))
	end
	Check(#prof.recipes > 10, "it has recipes: " .. where)
	local last = 0
	for _, r in ipairs(prof.recipes) do
		local who = where .. ", " .. tostring(r.name)
		Check(type(r.spell) == "number" and type(r.name) == "string" and r.name ~= "" and type(r.skill) == "number", "a recipe's spell, name and skill: " .. who)
		Check(r.skill >= last, "recipes in skill order: " .. who)
		last = r.skill
		Check(not spells[r.spell], "a spell is one recipe: " .. who)
		spells[r.spell] = true
		Check(not r.yellow or not r.grey or r.yellow <= r.grey, "yellow before grey: " .. who)
		Check(r.item or not r.made, "only an item is made in numbers: " .. who)
		Check(not r.slot or (not r.item and (r.slot:find("^INVTYPE_") or SLOTS[r.slot])), "an enchantment's slot: " .. who)
		local reagents = r.reagents or {}
		Check(#reagents % 2 == 0, "reagents are item, count pairs: " .. who)
		for i = 1, #reagents, 2 do
			Check(reagents[i] > 0 and reagents[i + 1] > 0 and reagents[i + 1] % 1 == 0, "a reagent row: " .. who)
			reagentRows = reagentRows + 1
		end
		if r.trainer then
			trainer = trainer + 1
			priced = priced + (r.trainer > 0 and 1 or 0)
		end
		if r.recipeItem then
			taught = taught + 1
		end
		recipes = recipes + 1
	end
end
Check(recipes >= 2000 and reagentRows >= 5000, ("recipes %d, reagent rows %d"):format(recipes, reagentRows))
Check(trainer >= 300 and priced >= trainer * 0.9, ("taught by trainers %d, their price known %d"):format(trainer, priced))
Check(taught >= 1000, "taught by recipe items: " .. taught)
local sourced, creatures, unnamed = 0, 0, 0
for item, list in pairs(LFP.sources) do
	sourced = sourced + 1
	Check(LFP:GetRecipeTaughtBy(item) ~= nil, "a source for an item that teaches a recipe: " .. item)
	for _, s in ipairs(list) do
		local kind = s[1]
		Check(kind == "v" or kind == "q" or kind == "d" or kind == "o" or kind == "w", "a source's kind: " .. item)
		if kind == "v" or kind == "d" then
			-- (a few vendors only AllTheThings lists, whose names no player's cache had: the game names them)
			creatures = creatures + 1
			unnamed = unnamed + (LFP:GetNPC(s[2]) and 0 or 1)
		elseif kind == "q" then
			Check(LFP:GetQuest(s[2]) and LFP:GetQuest(s[2]).title, ("a quest named: %d, %d"):format(item, s[2]))
		end
		-- (no chance below 0: no classic table, no private-server emulator's data)
		Check(not s[3] or s[3] >= 0 and s[3] <= 100, "a chance: " .. item)
	end
end
Check(sourced >= 800, "recipe items with a known source: " .. sourced)
-- the dungeons' and raids' loot: what their bosses share, what their other creatures drop
local common = 0
for item, list in pairs(LFP.recipeInstances) do
	common = common + 1
	Check(LFP:GetRecipeTaughtBy(item) ~= nil, "an instance's loot that teaches a recipe: " .. item)
	for _, s in ipairs(list) do
		Check(LFP.instances[s[1]] ~= nil and (s[2] == "shared" or s[2] == "trash"), "the instance, and whose loot: " .. item)
	end
end
Check(common >= 40, "recipe items the instances' bosses share or their trash drops: " .. common)
for key, inst in pairs(LFP.instances) do
	Check(inst.key == key and type(inst.map) == "number" and type(inst.name) == "string", "an instance's map and name: " .. key)
end
for id, rec in pairs(LFP.npcs) do
	Check(not rec.instance or LFP.instances[rec.instance] and not rec[2], "a creature inside an instance: no place outside: " .. id)
end
-- the drops: those with a chance before those without
for item, list in pairs(LFP.sources) do
	local unknown = false
	for _, s in ipairs(list) do
		if s[1] == "d" or s[1] == "o" then
			Check(not (unknown and s[3] > 0), "a chance known before one that isn't: " .. item)
			unknown = unknown or s[3] == 0
		end
	end
end
Check(unnamed <= creatures * 0.03, ("creatures with no name: %d of %d"):format(unnamed, creatures))

-- looking things up
local alchemy = LFP:GetProfession(171)
Check(alchemy and alchemy.name == "Alchemy", "a profession by its skill line")
local str, prof = LFP:GetRecipe(2329)
Check(str and str.name == "Elixir of Minor Strength" and prof == alchemy, "a recipe by its spell, and its profession")
Check(LFP:GetProfessionOf(str) == alchemy, "a recipe's profession")
Check(str.item == 2454 and str.skill == 15 and str.trainer and str.trainer > 0, "what it makes, at what skill, its trainer's price")
local made = LFP:GetRecipesForItem(2454)
Check(made and made[1] == str, "the recipes that make an item")
Check(LFP:GetRecipesForItem(1) == nil and LFP:GetRecipe(1) == nil, "nothing for an unknown item or spell")
local agi, agiProf = LFP:GetRecipeTaughtBy(2553)
Check(agi and agi.spell == 3230 and agiProf == alchemy, "the recipe an item teaches")
local using = LFP:GetRecipesUsingReagent(2447)
Check(using and #using >= 10, "the recipes that need a reagent (Peacebloom): " .. (using and #using or 0))
local cloak = LFP:GetRecipesByName("runecloth cloak")
Check(#cloak == 1 and cloak[1].item == 13860, "a recipe by its English name, any case")
Check(#LFP:GetRecipesByName("Runecloth Cloak", 171) == 0 and #LFP:GetRecipesByName("Runecloth Cloak", 197) == 1, "of one profession")
-- the skill to learn it, though the client's abilities mostly say 1: the recipe item's (Classic Era's for
-- a schematic Forever's client has no row of), the trainer's, else the yellow skill; 1 only when learnt
-- with the profession
Check(LFP:GetRecipe(3295).skill == 100, "a recipe item's skill (Plans: Deadly Bronze Poniard)")
Check(LFP:GetRecipe(13240).skill == 205, "Classic Era's recipe item (Schematic: Goblin Mortar)")
Check(LFP:GetRecipe(1244645).skill == LFP:GetRecipe(1244645).yellow, "nothing says: the yellow skill")
Check(LFP:GetRecipe(3275).skill == 1 and LFP:GetRecipe(3275).auto, "Linen Bandage: learnt with First Aid, at 1")
local ones = 0
for _, prof in ipairs(LFP:GetProfessions()) do
	for _, r in ipairs(prof.recipes) do
		if r.skill <= 1 and not r.auto then ones = ones + 1 end
	end
end
Check(ones <= 10, "recipes learnt at 1 though not with the profession: " .. ones)
local bracer = LFP:GetRecipesByName("Enchant Bracer - Stamina")[1]
Check(bracer and not bracer.item and bracer.slot == "INVTYPE_WRIST", "an enchantment: no item, its slot")

-- enchantments: the ID item links carry, SpellItemEnchantment's effects and what they give
local function CheckEnchant(e, who)
	Check(type(e.enchant) == "number" and e.enchant > 0, "an enchantment's ID: " .. who)
	-- (none where the game has no row of it: the release check stops on that)
	Check(e.effects == nil or type(e.effects) == "table" and #e.effects > 0, "its effects: " .. who)
	for _, ef in ipairs(e.effects or {}) do
		Check(#ef == 3 and ef[1] > 0 and ef[2] % 1 == 0 and ef[3] % 1 == 0, "an effect: kind, argument, points: " .. who)
	end
	for key, n in pairs(e.amounts or {}) do
		Check(type(key) == "string" and type(n) == "number" and n ~= 0, "an amount: " .. who)
	end
end
local enchants, withAmounts = 0, 0
for _, prof in ipairs(professions) do
	for _, r in ipairs(prof.recipes) do
		if r.slot then
			CheckEnchant(r, r.name)
			enchants = enchants + 1
			withAmounts = withAmounts + (next(r.amounts or {}) and 1 or 0)
		end
		Check(not r.enchant or r.slot, "an enchantment has a slot: " .. r.name)
	end
end
Check(enchants >= 150 and withAmounts >= enchants * 0.8, ("enchanting recipes %d, with amounts %d"):format(enchants, withAmounts))
local superior = LFP:GetRecipe(20010)
Check(superior.enchant == 1885 and superior.amounts and superior.amounts.str == 9, "Enchant Bracer - Superior Strength: enchantment 1885, +9 Strength")
Check(LFP:GetRecipe(20034).enchant == 1900 and not LFP:GetRecipe(20034).amounts, "Crusader: enchantment 1900, a proc and no amounts")
local allStats = LFP:GetRecipe(20025).amounts
Check(allStats and allStats.str == 4 and allStats.agi == 4 and allStats.sta == 4 and allStats.int == 4 and allStats.spi == 4, "Greater Stats: +4 to each stat")
local spellPower = LFP:GetRecipe(22749).amounts
Check(spellPower and spellPower.sp == 30 and spellPower.heal == 30, "Spell Power: +30 spell damage and healing")
local enchantItems = 0
for item, e in pairs(LFP.enchantItems) do
	enchantItems = enchantItems + 1
	CheckEnchant(e, "item " .. item)
	Check(LFP:GetItemEnchant(item) == e and type(e.spell) == "number", "an enchantment item and its spell: " .. item)
	for _, slot in ipairs(e.slots or {}) do
		Check(slot:find("^INVTYPE_"), "an enchantment item's slot: " .. item)
	end
end
Check(enchantItems >= 30, "items that put an enchantment on: " .. enchantItems)
local kit = LFP:GetItemEnchant(15564)
Check(kit and kit.amounts.armor == 40 and kit.amounts.sta == 5 and #kit.slots == 4 and kit.level == 40, "Rugged Armor Kit: +40 armor, +5 stamina, on four slots, level 40")
local kitRecipes = LFP:GetRecipesForItem(15564)
Check(kitRecipes and kitRecipes[1] and LFP:GetProfessionOf(kitRecipes[1]).id == 165, "an armor kit: Leatherworking makes it")
local focus = LFP:GetItemEnchant(18330)
Check(focus and focus.slots[1] == "INVTYPE_HEAD" and focus.slots[2] == "INVTYPE_LEGS" and focus.amounts.sp == 8, "Arcanum of Focus: head or legs, +8 spell damage")
Check(LFP:GetItemEnchant(2454) == nil and LFP:GetItemEnchant(16246) == nil, "no enchantment for other items, nor a formula")

local items, counts = {}, {}
for item, count in LFP:IterateReagents(str) do
	items[#items + 1] = item
	counts[#counts + 1] = count
end
Check(#items * 2 == #str.reagents and items[1] == str.reagents[1] and counts[1] == str.reagents[2], "IterateReagents gives each reagent in order")
local none = 0
for _ in LFP:IterateReagents(nil) do
	none = none + 1
end
Check(none == 0, "IterateReagents(nil) gives nothing")

-- skill colors: orange from the skill to learn it, yellow, green half way, grey
local o, ye, g, gr = LFP:GetSkillColors(str)
Check(o == 15 and ye == 55 and gr == 95 and g == 75, ("skill colors: %s %s %s %s"):format(tostring(o), tostring(ye), tostring(g), tostring(gr)))
Check(LFP:GetRecipeColor(str, 1) == "red" and LFP:GetRecipeColor(str, 15) == "orange" and LFP:GetRecipeColor(str, 55) == "yellow"
	and LFP:GetRecipeColor(str, 75) == "green" and LFP:GetRecipeColor(str, 95) == "grey" and LFP:GetRecipeColor(str, 300) == "grey",
	"a recipe's color at each skill")
Check(LFP:GetRecipeColor({ skill = 1 }, 10) == nil, "no color where the game doesn't say")

-- where it's learnt
local src = LFP:GetRecipeSources(str)
Check(src[1] and src[1].kind == "trainer" and src[1].cost == str.trainer and src[1].trainers == alchemy.trainers, "a trainer, its price and the trainers")
local bandage = LFP:GetRecipe(3275)
Check(LFP:GetRecipeSources(bandage)[1].kind == "auto", "learnt with the skill")
local stew = LFP:GetRecipeTaughtBy(728)
local stewSources = LFP:GetRecipeSources(stew)
local vendor, quest
for _, s in ipairs(stewSources) do
	Check(s.recipeItem == 728, "a recipe item's source names the item")
	vendor = vendor or s.kind == "vendor" and s
	quest = quest or s.kind == "quest" and s
end
Check(vendor and vendor.npc == 340 and vendor.name == "Kendor Kabonka" and vendor.place and vendor.place.uiMap == 1453, "a vendor, its name and place")
Check(quest and quest.quest == 38 and quest.name == "Westfall Stew" and quest.side == 1 and quest.giver == "n235", "a quest, its title, side and giver")
local drop
for item, list in pairs(LFP.sources) do
	for _, s in ipairs(list) do
		if s[1] == "d" and s[3] and s[3] > 0 then
			drop = drop or { item, s }
		end
	end
end
local dropSource
for _, s in ipairs(LFP:GetRecipeSources(LFP:GetRecipeTaughtBy(drop[1]))) do
	if s.kind == "drop" and s.npc == drop[2][2] then
		dropSource = s
	end
end
Check(dropSource and dropSource.chance == drop[2][3], "a drop and its chance")
-- a creature inside an instance drops one, and an instance's common loot, each with its instance
local inside, commonLoot
for _, p in ipairs(professions) do
	for _, r in ipairs(p.recipes) do
		for _, s in ipairs(LFP:GetRecipeSources(r)) do
			inside = inside or s.kind == "drop" and s.instance and s
			commonLoot = commonLoot or s.kind == "instance" and s
		end
	end
end
Check(inside and inside.name and not inside.place and type(inside.instance.map) == "number", "a creature inside an instance drops one")
Check(commonLoot and commonLoot.instance.name and commonLoot.recipeItem and (commonLoot.loot == "shared" or commonLoot.loot == "trash"), "an instance's common loot")
local rfc = LFP.instances["389:798"] or LFP.instances["36:799"]
Check(not rfc or LFP:GetInstanceName(rfc) == (LFP.names.instance and LFP.names.instance[rfc.key] or rfc.name), "an instance's name")
Check(LFP:GetInstanceName({ key = "0", name = "Nowhere" }) == "Nowhere", "an instance the game doesn't name: English")
Check(LFP:GetVendorPrice(3371) and LFP:GetVendorPrice(3371) > 0 and LFP:GetVendorPrice(1) == nil, "a reagent's vendor price")
local name, uiMap, x = LFP:GetNPC(340)
Check(name == "Kendor Kabonka" and uiMap == 1453 and x > 0, "a creature's name and place")
local set
for _, p in ipairs(professions) do
	for _, r in ipairs(p.recipes) do
		set = set or r.set
	end
end
Check(set and type(LFP:GetSetName(set)) == "string", "a crafted set's name")

-- names in the player's language
if locale == "ruRU" then
	Check(LFP:GetProfessionName(alchemy) == "Алхимия", "a profession's name in Russian: " .. LFP:GetProfessionName(alchemy))
	Check(LFP:GetRecipeName(str) == "Малый эликсир силы", "a recipe's name in Russian, the game's")
elseif locale == "enUS" then
	Check(LFP:GetProfessionName(alchemy) == "Alchemy", "English names")
end
Check(LFP:GetRecipeName(cloak[1]) == "Runecloth Cloak", "a recipe the game doesn't name: its English name")

-- embedded in other addons too: a copy loaded later replaces the data only when it is newer
local source = Read("LibForeverProfessions.lua")
local function Copy(minor, fake)
	Run("LibForeverProfessions.lua", (source:gsub('("LibForeverProfessions%-1%.0", )%d+', "%1" .. minor)))
	Run("Data/Fake.lua", [[
		local lib = LibStub and LibStub("LibForeverProfessions-1.0", true)
		if not (lib and lib.loading) then return end
		lib.professions = { { id = 171, name = "]] .. fake .. [[", icon = 1, trainers = {}, recipes = {
			{ spell = 2329, name = "]] .. fake .. [[ recipe", skill = 1 } } } }
	]])
	Run("Loaded.lua")
end
Copy(MINOR - 1, "Older")
Check(LFP:GetRecipe(2329) == str and #LFP:GetProfessions() == #professions, "an older copy loaded later: the data stays")
Copy(MINOR, "Same")
Check(LFP:GetRecipe(2329) == str, "the same copy again: the data stays")
Copy(MINOR + 1, "Newer")
local newer = LFP:GetRecipe(2329)
Check(newer and newer.name == "Newer recipe" and #LFP:GetProfessions() == 1, "a newer copy: its data, looked up afresh")
Check(LibStub("LibForeverProfessions-1.0") == LFP and LFP.loading == nil, "the same library table, done loading")

print(("%s: %d professions, %d recipes, %d reagent rows, %d recipe items with a source"):format(locale, #professions, recipes, reagentRows, sourced))
if failures > 0 then
	print(failures .. " failed")
	os.exit(1)
end
print("ok")
