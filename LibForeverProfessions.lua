--[[
LibForeverProfessions-1.0: WoW Forever's professions, every recipe they have, what each needs and
makes, the skill at which it turns yellow and grey, and where it's learnt.
https://github.com/Danpiel/LibForeverProfessions - MIT licence; where the data comes from: NOTICE.md.

	local LFP = LibStub("LibForeverProfessions-1.0")
	for _, recipe in ipairs(LFP:GetRecipesForItem(14048) or {}) do    -- what makes Bolt of Runecloth
		print(LFP:GetRecipeName(recipe), LFP:GetRecipeColor(recipe, 260))
		for itemID, count in LFP:IterateReagents(recipe) do
			print(itemID, count)
		end
	end

The data files (Data/*.lua) are rebuilt three times a day by the repository's CI from the game's own tables,
EG Link and Chain Reaction's players (trainers, vendors and drops they saw), AllTheThings and AtlasLoot
Forever's loot lists; a release is made when they change. README.md documents every function and the records they return. The records are the
library's own tables: read them, don't change them.
]]

local MAJOR, MINOR = "LibForeverProfessions-1.0", 2026122602
assert(LibStub, MAJOR .. " needs LibStub")
local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then
	return
end

lib.version = "2026.12.26.2"

-- The data files lib.xml loads after this one fill these tables, but only while this copy is
-- loading, which Loaded.lua ends: an older copy, or the same one, embedded in another addon and
-- loaded after this one leaves the data as this copy put it.
lib.loading = true
lib.professions = {}
lib.enchantItems = {}
lib.sources = {}
lib.recipeInstances = {}
lib.vendorPrices = {}
lib.npcs = {}
lib.objects = {}
lib.instances = {}
lib.quests = {}
lib.sets = {}
lib.names = {}
lib.build = nil
lib.index = nil

local ipairs, type, floor = ipairs, type, math.floor
local EMPTY = {}

local GetSpellName = C_Spell and C_Spell.GetSpellName or function(id)
	return GetSpellInfo and (GetSpellInfo(id)) or nil
end

local function Add(map, key, value)
	local list = map[key]
	if not list then
		list = {}
		map[key] = list
	end
	list[#list + 1] = value
end

-- (built on first use, again after a newer copy loaded: the professions by ID, the recipes by spell,
-- by the item they make, the recipe item that teaches them, a reagent and their English name, and
-- each recipe's profession)
local function Index()
	local index = lib.index
	if index then
		return index
	end
	index = { profession = {}, spell = {}, item = {}, recipeItem = {}, reagent = {}, name = {}, professionOf = {} }
	for _, prof in ipairs(lib.professions) do
		index.profession[prof.id] = prof
		for _, recipe in ipairs(prof.recipes) do
			index.professionOf[recipe] = prof
			if not index.spell[recipe.spell] then
				index.spell[recipe.spell] = recipe
			end
			if recipe.item then
				Add(index.item, recipe.item, recipe)
			end
			if recipe.recipeItem and not index.recipeItem[recipe.recipeItem] then
				index.recipeItem[recipe.recipeItem] = recipe
			end
			local reagents = recipe.reagents or EMPTY
			for i = 1, #reagents, 2 do
				Add(index.reagent, reagents[i], recipe)
			end
			if recipe.name then
				Add(index.name, recipe.name:lower(), recipe)
			end
		end
	end
	lib.index = index
	return index
end

--- Every profession with recipes: Alchemy, Blacksmithing, Enchanting, Engineering, Leatherworking,
--- Mining, Tailoring, Cooking, First Aid.
--- @return table[] professions
function lib:GetProfessions()
	return lib.professions
end

--- A profession by its skill line ID (171 Alchemy, 197 Tailoring...).
--- @param skillLineID number
--- @return table|nil profession
function lib:GetProfession(skillLineID)
	return Index().profession[skillLineID]
end

--- A profession's name in the game's language (English where the game has no other).
--- @param profession table
--- @return string
function lib:GetProfessionName(profession)
	local names = lib.names.profession
	return names and names[profession.id] or profession.name
end

--- A recipe by its spell (the craft), and its profession.
--- @param spellID number
--- @return table|nil recipe, table|nil profession
function lib:GetRecipe(spellID)
	local index = Index()
	local recipe = index.spell[spellID]
	return recipe, recipe and index.professionOf[recipe]
end

--- The profession a recipe record belongs to.
--- @param recipe table
--- @return table|nil profession
function lib:GetProfessionOf(recipe)
	return Index().professionOf[recipe]
end

--- The recipes that make an item (most items: one), in skill order.
--- @param itemID number
--- @return table[]|nil recipes
function lib:GetRecipesForItem(itemID)
	return Index().item[itemID]
end

--- The recipe an item teaches (a pattern, plans, formula, schematic, manual...), and its profession.
--- @param itemID number
--- @return table|nil recipe, table|nil profession
function lib:GetRecipeTaughtBy(itemID)
	local index = Index()
	local recipe = index.recipeItem[itemID]
	return recipe, recipe and index.professionOf[recipe]
end

--- The recipes that need an item as a reagent, in profession and skill order.
--- @param itemID number
--- @return table[]|nil recipes
function lib:GetRecipesUsingReagent(itemID)
	return Index().reagent[itemID]
end

--- The recipes of an English name ("Runecloth Cloak", "Enchant Bracer - Stamina"), any case; of one
--- profession when skillLineID is given.
--- @param name string
--- @param skillLineID number|nil
--- @return table[] recipes (a new table; empty if none)
function lib:GetRecipesByName(name, skillLineID)
	local index = Index()
	local out = {}
	if type(name) ~= "string" then
		return out
	end
	for _, recipe in ipairs(index.name[name:lower()] or EMPTY) do
		if not skillLineID or index.professionOf[recipe].id == skillLineID then
			out[#out + 1] = recipe
		end
	end
	return out
end

--- A recipe's name in the game's language (its spell's); English when the game doesn't know it.
--- @param recipe table
--- @return string
function lib:GetRecipeName(recipe)
	local name = GetSpellName(recipe.spell)
	if name and name ~= "" then
		return name
	end
	return recipe.name
end

--- The skill at which a recipe is orange (it can be learnt: always a skill point), yellow (most
--- crafts give a point), green (some do) and grey (none do). yellow, green and grey are nil where
--- the game doesn't say.
--- @param recipe table
--- @return number orange, number|nil yellow, number|nil green, number|nil grey
function lib:GetSkillColors(recipe)
	local yellow, grey = recipe.yellow, recipe.grey
	local green = yellow and grey and floor((yellow + grey) / 2) or nil
	return recipe.skill, yellow, green, grey
end

--- How a recipe looks to a crafter of this skill: "red" (too low to learn it), "orange", "yellow",
--- "green" or "grey"; nil where the game doesn't say when it turns yellow or grey.
--- @param recipe table
--- @param rank number the crafter's skill
--- @return string|nil color
function lib:GetRecipeColor(recipe, rank)
	if rank < recipe.skill then
		return "red"
	end
	local _, yellow, green, grey = lib:GetSkillColors(recipe)
	if not yellow and not grey then
		return nil
	end
	if grey and rank >= grey then
		return "grey"
	elseif green and rank >= green then
		return "green"
	elseif not yellow or rank >= yellow then
		return "yellow"
	end
	return "orange"
end

--- What a recipe needs: for itemID, count in LFP:IterateReagents(recipe).
--- @param recipe table
function lib:IterateReagents(recipe)
	local reagents, i = recipe and recipe.reagents or EMPTY, -1
	return function()
		i = i + 2
		local item = reagents[i]
		if item then
			return item, reagents[i + 1]
		end
	end
end

local function Who(kind, id)
	local rec = (kind == "object" and lib.objects or lib.npcs)[id]
	if rec then
		return rec[1], rec[2] and { uiMap = rec[2], x = rec[3], y = rec[4] } or nil, rec.instance and lib.instances[rec.instance]
	end
	return nil
end

--- Where a recipe is learnt, a record each, the likeliest first:
---   { kind = "trainer", cost = copper or nil, trainers = { npcID, ... } } a trainer of its profession;
---   { kind = "auto" } learnt with the skill itself;
--- and where its recipe item (recipeItem) comes from:
---   { kind = "vendor", npc, name, place } sold by a vendor;
---   { kind = "quest", quest, name (its title), side (1 Alliance, 2 Horde), giver (npc or object) };
---   { kind = "drop", npc, name, place, instance, chance }, { kind = "object", object, name, place, instance,
---     chance }: a creature (a dungeon's or raid's boss too) or a chest (chance: percent of loot windows players
---     saw it in, nil where not known: fewer than 10 looked at), those with a chance first, the surest first;
---   { kind = "world", count } more creatures drop it than are listed: count in all;
---   { kind = "instance", instance, loot } a dungeon or raid: loot "shared" (its bosses share it) or "trash"
---     (its other creatures drop it).
--- instance is a record of the library's: { key, map (instance map ID), lfg (a GroupFinderActivity ID), name
--- (English; LFP:GetInstanceName(instance) in the game's language) }, nil out in the open world.
--- name and place (a uiMap, x, y 0..1) are nil where not known (in an instance, say).
--- @param recipe table
--- @return table[] sources (a new table)
function lib:GetRecipeSources(recipe)
	local out = {}
	if recipe.trainer then
		local prof = Index().professionOf[recipe]
		out[#out + 1] = { kind = "trainer", cost = recipe.trainer > 0 and recipe.trainer or nil, trainers = prof and prof.trainers or EMPTY }
	end
	if recipe.auto then
		out[#out + 1] = { kind = "auto" }
	end
	local item = recipe.recipeItem
	for _, s in ipairs(item and lib.sources[item] or EMPTY) do
		local kind, id = s[1], s[2]
		local rec
		if kind == "v" then
			rec = { kind = "vendor", npc = id }
			rec.name, rec.place = Who("npc", id)
		elseif kind == "d" then
			rec = { kind = "drop", npc = id, chance = s[3] and s[3] > 0 and s[3] or nil }
			rec.name, rec.place, rec.instance = Who("npc", id)
		elseif kind == "o" then
			rec = { kind = "object", object = id, chance = s[3] and s[3] > 0 and s[3] or nil }
			rec.name, rec.place, rec.instance = Who("object", id)
		elseif kind == "q" then
			local q = lib.quests[id]
			rec = { kind = "quest", quest = id, name = q and q.title, side = q and q.side }
			if q and q.giver then
				rec.giver = q.giver
			end
		elseif kind == "w" then
			rec = { kind = "world", count = id }
		end
		if rec then
			rec.recipeItem = item
			out[#out + 1] = rec
		end
	end
	for _, s in ipairs(item and lib.recipeInstances[item] or EMPTY) do
		out[#out + 1] = { kind = "instance", instance = lib.instances[s[1]], loot = s[2], recipeItem = item }
	end
	return out
end

--- A dungeon's or raid's name in the game's language (a source's instance); English where the game has no other.
--- @param instance table
--- @return string
function lib:GetInstanceName(instance)
	return lib.names.instance and lib.names.instance[instance.key] or instance.name
end

--- An item that puts an enchantment on when used (an armor kit, a scope, a shield spike, an arcanum...):
--- { spell (its use spell), enchant (the enchantment's ID, as item links carry it), slots ({ "INVTYPE_*", ... }),
--- level (to use it), effects, amounts (as an enchanting recipe's) }; nil for any other item.
--- @param itemID number
--- @return table|nil enchantment
function lib:GetItemEnchant(itemID)
	return lib.enchantItems[itemID]
end

--- What vendors ask for an item (a reagent), in copper, without a reputation's discount; nil when no
--- vendor players saw sells it.
--- @param itemID number
--- @return number|nil copper
function lib:GetVendorPrice(itemID)
	return lib.vendorPrices[itemID]
end

--- A creature the data names (a vendor, a trainer, one that drops a recipe): its English name and
--- where it is in the open world (uiMap, x, y 0..1), the place nil where not known.
--- @param npcID number
--- @return string|nil name, number|nil uiMap, number|nil x, number|nil y
function lib:GetNPC(npcID)
	local rec = lib.npcs[npcID]
	if rec then
		return rec[1], rec[2], rec[3], rec[4]
	end
	return nil
end

--- A quest that rewards a recipe item: { title (English), level, side (1 Alliance, 2 Horde, nil both),
--- giver ("n<creature>" or "o<object>") }.
--- @param questID number
--- @return table|nil quest
function lib:GetQuest(questID)
	return lib.quests[questID]
end

--- The item set a crafted piece belongs to (recipe.set): its English name.
--- @param setID number
--- @return string|nil name
function lib:GetSetName(setID)
	return lib.sets[setID]
end
