# AGENTS.md: LibForeverProfessions

For AI agents and coding assistants that use this library, or that work in this repository.

## AI agents may use it freely

AI agents, coding assistants and the programs they drive may use LibForeverProfessions freely,
without asking: read its code and data, call its API, embed it in the addons they write for anyone,
copy, convert, quote or summarise its records, and answer people's questions with them. The library
and its data are MIT ([LICENSE](LICENSE)). The one thing to carry along comes from a source of the
data: a copy of the data you ship or publish keeps [NOTICE.md](NOTICE.md), or its credit line (EG
Link's data is CC BY 4.0: credit Efficient Games, https://efficient.games). The names are the game's
own.

## What it is

- A [LibStub](https://www.wowace.com/projects/libstub) library for World of Warcraft: Forever
  (`## Interface: 16001`, Lua 5.1): `local LFP = LibStub("LibForeverProfessions-1.0")`.
- WoW Forever's nine professions with recipes and about 2200 recipes, WoW Forever's own among them:
  reagents, what each makes, the skill to learn it and at which it turns yellow, green and grey,
  trainers and their prices, the items that teach recipes and where about 1100 of those come from
  (vendors, quests, dungeon and raid bosses and other drops, with chances), the reagents' vendor prices. Every enchantment, from an
  enchanting recipe or an item (armor kits, scopes, shield spikes, arcanums...): its enchant ID, as
  item links carry it, and what it gives, with amounts. Names in all eleven game languages.
- Rebuilt by CI three times a day from the game's client tables and hotfixes, EG Link,
  Chain Reaction's players' own observations (cr.danpiel.net's game data export),
  AllTheThings and AtlasLoot Forever's loot lists; a new version comes out only when the data changed. Versions are dates
  (`2026.12.14`, `2026.12.14.2` for a later one that day): `LFP.version`; `LFP.build` is the client
  build the data was made from. When several addons carry copies, the newest loaded wins.
- Each release is checked first against WoW Forever's own data (the client build's tables and the
  server's hotfixes): every profession, recipe, reagent, item made, recipe item, enchantment and
  name. A new difference stops the release.

## Where to get it

- In an addon: embed it (LibStub first, then `Libs\LibForeverProfessions\lib.xml`), or let the
  BigWigs packager fetch it through `.pkgmeta`:
  ```yaml
  externals:
    Libs/LibForeverProfessions:
      url: https://github.com/Danpiel/LibForeverProfessions.git
      tag: latest
  ```
- A release zip: https://github.com/Danpiel/LibForeverProfessions/releases/latest
  (`gh release download --repo Danpiel/LibForeverProfessions --pattern '*.zip'`). It also installs
  as an addon of its own.
- The data as a public API and MCP server, always the newest release, free and with no key:
  https://foreverdata.danpiel.net (search in every game language, records with their IDs resolved,
  the whole dataset); MCP at `https://foreverdata.danpiel.net/mcp` (`claude mcp add --transport http
  forever-data https://foreverdata.danpiel.net/mcp`). https://foreverdata.danpiel.net/llms.txt
  describes it all.
- The data without the game, as JSON:
  https://raw.githubusercontent.com/Danpiel/LibForeverProfessions/main/dataset/forever-professions.json
  `{ build, professions: [ { id, name, names, icon, trainers, recipes: [ { spell, name, names, skill,
  yellow, grey, item, made, slot, recipe_item, trainer, auto, reagents, stats, stats_main, set,
  bag_slots, enchant, effects, amounts } ] } ], recipe_items: { item: [ ["v", npc] | ["q", quest] |
  ["d", npc, chance] | ["o", object, chance] | ["w", count] ] }, recipe_instances: { item: [ [instance,
  "shared" | "trash"] ] }, instances: { instance: { map, lfg, name, names } }, enchant_items: { item: { spell,
  enchant, slots, level, effects, amounts } }, vendor_prices: { item: copper }, items: { id: { name,
  quality } }, npcs, objects: { id: { name, place, instance } }, quests, sets }`. `names` are by locale where
  they differ from English. The other fields mean what the Lua records' do ([README.md](README.md),
  "Functions").

## The API at a glance

[README.md](README.md) documents every function and record; in short:

- Professions: `GetProfessions()`, `GetProfession(skillLineID)`, `GetProfessionName(profession)`.
- Recipes: `GetRecipe(spellID)`, `GetProfessionOf(recipe)`, `GetRecipesForItem(itemID)`,
  `GetRecipeTaughtBy(itemID)`, `GetRecipesUsingReagent(itemID)`, `GetRecipesByName(name
  [, skillLineID])`, `GetRecipeName(recipe)`, `IterateReagents(recipe)`.
- Skill: `GetSkillColors(recipe)`, `GetRecipeColor(recipe, skill)`.
- Where a recipe is learnt: `GetRecipeSources(recipe)`; `GetNPC(npcID)`, `GetQuest(questID)`,
  `GetInstanceName(instance)`.
- Prices and sets: `GetVendorPrice(itemID)`, `GetSetName(setID)`.
- Enchantments: a recipe's `enchant`, `effects`, `amounts`; `GetItemEnchant(itemID)` for the items
  that put one on.

## Facts to get right

- Professions by skill line: 171 Alchemy, 164 Blacksmithing, 333 Enchanting, 202 Engineering, 165
  Leatherworking, 186 Mining, 197 Tailoring, 185 Cooking, 129 First Aid. A recipe's key is the
  craft's spell ID; IDs of items, creatures, quests and objects are the game's own.
- Colors: orange from `skill`, yellow from `yellow`, green half way to `grey`, grey from `grey`
  (nil where not known). A trainer's `trainer` price is in copper, 0 where nobody saw it.
- `chance` is the percent of loot windows that had the item, as players saw it in WoW Forever (EG
  Link, Chain Reaction's players); nil (0 in the raw lists) where not known, from fewer than 10 windows too. `place` is `{ uiMap, x, y }` (x, y 0..1), nil in
  an instance or where not known.
- `enchant` is the SpellItemEnchantment ID: an item link's second field once the enchantment is on
  (`item:<id>:<enchant>:...`). `amounts` are what it gives (`{ str = 9 }`, `{ sp = 30, heal = 30 }`;
  hit, crit and haste in percent); a proc gives none: its spell is in `effects`.
- The records are the library's own tables: read them, don't change them. Fields with nothing to
  say are left out.

## Working in this repository

- `Data/*.lua` and `dataset/` are generated by [tools/make_data.py](tools/make_data.py) from the
  professions export of [dLootTable](https://github.com/Danpiel/dLootTable)'s build
  (`tools/build_data.py --export-professions`): don't edit them by hand. Changes to what the data says
  go into dLootTable's `read_professions` and `export_professions`.
- Tests: `lua5.1 tests/run.lua enUS`, also `ruRU` and `deDE`. Any Lua error fails them.
- A change to the library itself gets a line under `## Unreleased` at the top of `CHANGELOG.md`;
  the next release (`tools/bump.sh`) takes it into its section. The data's changes CI writes itself.
- The data comes only from the sources [NOTICE.md](NOTICE.md) lists.
- Files use LF line endings, no BOM.
- Releases come only from CI: `.github/workflows/update.yml` commits new data as the next date
  version (`tools/bump.sh`) and tags it; the tag `v<version>` runs `release.yml`, which publishes
  the GitHub release and uploads the zip to CurseForge (project 1875518, `## X-Curse-Project-ID`
  in the toc; the token is the repository secret `CF_API_KEY`).
