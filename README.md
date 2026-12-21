# LibForeverProfessions

A library for World of Warcraft: Forever addons: the game's professions and every recipe they
have, what each needs and makes, the skill to learn it and at which it turns yellow, green
and grey, and where it's learnt (a trainer and the price, or the recipe item and the vendors,
quests and creatures it comes from). Free to use in any addon and by AI agents (MIT), updated
three times a day by CI as the game and its players' data change.

- **What's in it:** the nine professions with recipes (Alchemy, Blacksmithing, Enchanting,
  Engineering, Leatherworking, Mining, Tailoring, Cooking, First Aid), about 2200 recipes with WoW
  Forever's own, their reagents, trainers' prices, the items that teach them and where about 1100 of
  those come from, dungeon and raid bosses included; the reagents' vendor prices; for every enchantment, from an enchanting recipe or
  an item (armor kits, scopes, shield spikes, arcanums...), the enchant ID item links carry and what
  it gives, with amounts; the professions' names in all eleven of the game's languages (the
  recipes' come from the game itself).
- **Where it comes from:** the game itself (its client tables and its server's hotfixes), EG Link
  (what players saw trainers teach and vendors sell, and what dropped), Chain Reaction's players
  (trainers, vendors and recipes as the game showed them, recorded in game and gathered at
  cr.danpiel.net), AllTheThings (vendors, quests and which boss drops what) and, where those have
  nothing of an instance's loot, AtlasLoot Forever's loot lists and a few hand-checked facts (the facts
  only, credited). No data from private-server emulators (CMaNGOS, VMaNGOS, TrinityCore), Wowhead or
  QuestieDB: see [NOTICE.md](NOTICE.md).
- **How fresh:** [a workflow](.github/workflows/update.yml) rebuilds the data three times a day
  (13:07, 21:07 and 5:07 UTC) and releases a new version when anything changed. Versions are dates
  (`2026.12.14`, `2026.12.14.2` for a second one that day).
- **Checked against the game:** before a release, every profession, recipe, reagent, item made,
  recipe item, enchantment and name in the data is checked against WoW Forever's own data: the
  client build's tables and the server's hotfixes
  ([verify_export.py](https://github.com/Danpiel/dLootTable/blob/main/tools/verify_export.py)). A
  difference the last release didn't have stops the release, and the release notes say the check
  passed.

The data is also in [dataset/forever-professions.json](dataset/forever-professions.json), for programs
other than addons: with the recipes' names in every language and the items' English names and
qualities. Its `enchant_items` are `LFP.enchantItems`, by item ID.

**Public API and MCP server.** The same data, always its newest release, is open to everybody at
**[foreverdata.danpiel.net](https://foreverdata.danpiel.net)**: people, programs and AI agents, with no key
or sign-up. It has a JSON API (search by name in every game language, a profession's recipes that still give points at a skill, a recipe's reagents and where it
is learnt...),
the whole dataset as JSON, and an MCP server for AI assistants:

```
claude mcp add --transport http forever-data https://foreverdata.danpiel.net/mcp
```

A new release reaches it within minutes. Its front page has the documentation, the limits and the credit
line to keep.

## Using it

LibForeverProfessions is a [LibStub](https://www.wowace.com/projects/libstub) library. Embed it in
your addon, LibStub first:

```
## Interface: 16001
Libs\LibStub\LibStub.lua
Libs\LibForeverProfessions\lib.xml
```

With the BigWigs packager, through `.pkgmeta` (a release tag, or `main` for the newest data):

```yaml
externals:
  Libs/LibForeverProfessions:
    url: https://github.com/Danpiel/LibForeverProfessions.git
    tag: latest
```

Or copy the `LibForeverProfessions` folder from a
[release](https://github.com/Danpiel/LibForeverProfessions/releases) zip. The zip also works as an
addon of its own (`Interface\AddOns\LibForeverProfessions`). When several addons carry copies, the
newest one loaded wins: its data is the one everybody sees. Every release
is on [CurseForge](https://www.curseforge.com/wow/addons/libforeverprofessions) too.

```lua
local LFP = LibStub("LibForeverProfessions-1.0")

-- what makes an item, and what that needs
for _, recipe in ipairs(LFP:GetRecipesForItem(13860) or {}) do      -- Runecloth Cloak
	local prof = LFP:GetProfessionOf(recipe)
	print(LFP:GetRecipeName(recipe), LFP:GetProfessionName(prof), recipe.skill)
	for itemID, count in LFP:IterateReagents(recipe) do
		print(count, itemID, LFP:GetVendorPrice(itemID))
	end
end

-- a recipe item in a tooltip: what it teaches, how it looks to the player, where it comes from
local recipe, prof = LFP:GetRecipeTaughtBy(14472)
if recipe then
	print(LFP:GetRecipeName(recipe), LFP:GetRecipeColor(recipe, 250))      -- "yellow"
	for _, source in ipairs(LFP:GetRecipeSources(recipe)) do
		print(source.kind, source.name, source.chance)
	end
end
```

## Functions

| Function | Returns |
|---|---|
| `LFP:GetProfessions()` | every profession record |
| `LFP:GetProfession(skillLineID)` | a profession by its skill line (171 Alchemy, 164 Blacksmithing, 333 Enchanting, 202 Engineering, 165 Leatherworking, 186 Mining, 197 Tailoring, 185 Cooking, 129 First Aid) |
| `LFP:GetProfessionName(profession)` | its name in the game's language |
| `LFP:GetRecipe(spellID)` | recipe, profession: a recipe by its spell (the craft) |
| `LFP:GetProfessionOf(recipe)` | the profession a recipe record is in |
| `LFP:GetRecipesForItem(itemID)` | the recipes that make an item, or nil |
| `LFP:GetRecipeTaughtBy(itemID)` | recipe, profession: the recipe a pattern, plans, formula... teaches |
| `LFP:GetRecipesUsingReagent(itemID)` | the recipes that need an item, or nil |
| `LFP:GetRecipesByName(name [, skillLineID])` | the recipes of an English name, any case (a new table) |
| `LFP:GetRecipeName(recipe)` | its name in the game's language (the spell's) |
| `LFP:GetSkillColors(recipe)` | orange, yellow, green, grey: the skill at which it is each (yellow, green, grey nil where not known) |
| `LFP:GetRecipeColor(recipe, skill)` | `"red"` (too low to learn it), `"orange"`, `"yellow"`, `"green"` or `"grey"` for a crafter of that skill; nil where not known |
| `LFP:IterateReagents(recipe)` | iterator: `itemID, count` |
| `LFP:GetRecipeSources(recipe)` | where it's learnt, a record each (a new table; below) |
| `LFP:GetInstanceName(instance)` | a source's dungeon or raid, its name in the game's language |
| `LFP:GetVendorPrice(itemID)` | what vendors ask for a reagent, in copper, or nil |
| `LFP:GetNPC(npcID)` | name, uiMap, x, y: a creature the data names (a trainer, vendor, one that drops a recipe) |
| `LFP:GetQuest(questID)` | a quest that rewards a recipe item: `{ title, level, side, giver }` |
| `LFP:GetItemEnchant(itemID)` | an item that puts an enchantment on (an armor kit, a scope, a shield spike, an arcanum...): its record (below), or nil |
| `LFP:GetSetName(setID)` | the English name of a crafted piece's item set |
| `LFP.version`, `LFP.build` | the library's version, the client build its data was made from |

The records are the library's own tables: read them, don't change them. Fields that have nothing to
say are left out.

**Profession:** `id` (SkillLine), `name` (English), `icon` (a file ID), `trainers` (creatures players
saw teach its crafts; `LFP:GetNPC` names and places them), `recipes` (in skill order).

**Recipe:** `spell` (the craft's spell ID), `name` (English), `skill` (to learn it: orange from here;
what its trainer or recipe item asks, as the client's own tables mostly say 1; where neither is known
and it isn't learnt with the profession, the skill it turns yellow at),
`yellow`, `grey` (the skill at which it turns yellow, grey; green is half way), `item` (what it makes;
none for an enchantment), `made` (how many one craft makes, when more than one), `slot` (where an
enchantment goes, as `INVTYPE_*`: `INVTYPE_WEAPON` any weapon, `INVTYPE_2HWEAPON` two-handed ones),
`recipeItem` (the item that teaches it), `trainer` (a trainer teaches it: the price in copper, 0 where
nobody saw it), `auto` (learnt with the profession itself), `reagents` (`{ item, count, item, count,
... }`), `stats` (what it raises, biggest first, as dLootTable groups recipes: `"str"`, `"agi"`,
`"sta"`, `"int"`, `"spi"`, `"sp"`, `"heal"`, `"ap"`, `"hit"`, `"crit"`, `"hp"`, `"mp"`, `"armor"`,
`"res_fire"`..., `"weapon"`, `"water"`, `"cure"`, `"skill"`, `"speed"`...), `statsMain` (how many of
them, first, it's made for, when not all), `set` (the item set a piece belongs to), `bagSlots` (a
bag's slots); an enchantment's `enchant`, `effects` and `amounts` (below).

**Enchantment** (on a recipe with a `slot`, and on an item's record): `enchant` (its
SpellItemEnchantment ID: what an item link carries once it's on, `item:<id>:<enchant>:...`),
`effects` (the game's own row for it: `{ { kind, arg, points }, ... }`, kind 1 a proc (arg: the spell
it casts), 2 weapon damage, 3 a spell while worn (arg: the spell; most of WoW Forever's enchantments
are this, their amounts in the spell), 4 a resistance (arg: 0 armor, 1 holy .. 6 arcane), 5 a stat
(arg: the game's ItemStat), 7 a use spell), `amounts` (what it gives, `{ key = amount }`: the effects
and the auras of the spell it casts while worn, added up; a proc, a use spell, an immunity are no
amount and are left out, so a proc alone has no `amounts`). The keys:

- `str`, `agi`, `sta`, `int`, `spi`; `health`, `mana` (more of the most);
- `armor`; `res_holy`, `res_fire`, `res_nature`, `res_frost`, `res_shadow`, `res_arcane`;
- `ap`, `rap` (melee and ranged attack power; "attack power" gives both); `sp` (spell damage, every
  school), `sp_fire`... (one school's); `heal` (healing: a "spell power" enchantment gives `sp` and
  `heal`, a healing one more `heal` than `sp`); `mp5` (mana every 5 seconds);
- `hit`, `crit` (percent, melee and ranged); `spell_hit`, `spell_crit` (percent, spells); `haste`,
  `ranged_haste`, `spell_haste` (percent faster attacks, shots, casts);
- `defense` (defense skill); `dodge`, `parry`, `block` (percent); `block_value`;
- `weapon` (damage on the weapon's hits); `slay_beast`, `slay_elemental`... (damage to that kind of
  creature); `thorns` (damage to each attacker that hits);
- `speed`, `mount_speed` (percent faster on foot, mounted); `threat` (percent, less when below 0);
  `stealth`; `skill_<skill line>` (`skill_182` Herbalism, `skill_186` Mining, `skill_356` Fishing,
  `skill_393` Skinning).

**Enchantment item** (`LFP:GetItemEnchant(itemID)`, all of them in `LFP.enchantItems[itemID]`): the
items a profession makes (`LFP:GetRecipesForItem`) or players can get (a vendor, a quest, a drop)
that put an enchantment on when used: `spell` (the item's use spell), `enchant`, `slots` (`{
"INVTYPE_CHEST", "INVTYPE_LEGS", ... }`: every slot it goes on, as `slot` names them), `level` (to
use it), `effects`, `amounts`.

**Sources** (`LFP:GetRecipeSources`), the likeliest first:
- `{ kind = "trainer", cost, trainers }`: a trainer of its profession; `cost` in copper (nil where not
  known), `trainers` the profession's;
- `{ kind = "auto" }`: learnt with the profession;
- and where its recipe item (`recipeItem`, on each of these) comes from: `{ kind = "vendor", npc,
  name, place }`, `{ kind = "quest", quest, name, side, giver }`, `{ kind = "drop", npc, name, place,
  instance, chance }` (a creature: out in the world, or a dungeon's or raid's boss, rare or trash),
  `{ kind = "object", object, name, place, instance, chance }` (a chest), `{ kind = "world", count }`
  (more creatures drop it than are listed: how many in all), `{ kind = "instance", instance, loot }` (a
  dungeon or raid: `loot` is `"shared"`, its bosses share it, or `"trash"`, its other creatures drop it).

The drops and chests with a chance come first, the surest first (by how sure a high chance is: one drop
in one kill isn't 100%). `instance` is a record of the library's, `{ key, map, lfg, name }`: the
instance map ID, a wing's GroupFinderActivity ID, the English name (`LFP:GetInstanceName(instance)`: in
the game's language); nil out in the open world. The instances' loot is as LibForeverLoot has it, which
also has the chances of what bosses share and trash drops.

`chance` is the percent of loot windows that had the item, as players saw it in WoW Forever (EG
Link, Chain Reaction's players), nil where not known: fewer than 10 windows looked at. `place` is `{ uiMap, x, y }` (x, y 0..1), nil in an instance or where not
known; `name` is English, nil for the few vendors no player's game cache named (ask the game). The
raw lists are `LFP.sources[recipeItem]`: `{ "v", npc }`, `{ "q", quest }`, `{ "d", npc, chance }`,
`{ "o", object, chance }`, `{ "w", count }` (chance 0 where not known), and
`LFP.recipeInstances[recipeItem]`: `{ instance key, "shared" or "trash" }`.

## The data

[tools/make_data.py](tools/make_data.py) makes `Data/*.lua` and `dataset/forever-professions.json`
from the professions export of [dLootTable](https://github.com/Danpiel/dLootTable)'s build, run
without QuestieDB's traces and the emulators' data:

```
python3 tools/read_hotfixes.py --raidbots              # in dLootTable: the server's newest hotfixes
python3 tools/build_data.py --cache cache --no-questie --no-needroll \
    --atlasloot tools/atlasloot.json --export-professions professions.json
python3 tools/make_data.py professions.json            # here
lua5.1 tests/run.lua enUS
```

It stops without writing anything when a profession or more than a tenth of the recipes went missing
since the last data (sources that failed take recipes away far more often than the game does);
`--allow-loss` (the workflow's `allow_loss` input) writes it all the same, when the loss is meant.

The workflow then checks the data against WoW Forever's own tables, as you can by hand:

```
python3 ../dLootTable/tools/verify_export.py professions dataset/forever-professions.json --cache ../dLootTable/cache
```

A difference the last release didn't have stops the release; the workflow's `allow_differences`
input releases it all the same.

Changes to what the data says (which recipes count, where they come from) go into dLootTable's
`tools/build_data.py`, which builds this library's data and dLootTable's own. A change to the library
itself is noted by hand under `## Unreleased` at the top of [CHANGELOG.md](CHANGELOG.md); the next
release ([tools/bump.sh](tools/bump.sh)) takes it into its own section, before what changed in the data.

## For AI agents

AI agents and coding assistants may use this library freely, with no need to ask: read it, call it,
embed it in the addons they write, and use its data (the JSON in `dataset/` too) to answer
questions or build other things. [AGENTS.md](AGENTS.md) is written for them: what's in the library,
where to get it, its API at a glance and the facts to get right. The same data is served at
https://foreverdata.danpiel.net too, as a JSON API and an MCP server
(`https://foreverdata.danpiel.net/mcp`), free and with no key.

## Licence

The library and its data: MIT ([LICENSE](LICENSE)). The data is built from EG Link's, which is
CC BY 4.0: keep [NOTICE.md](NOTICE.md) (or its credit line) with it when you ship it. The names are
the game's own.
