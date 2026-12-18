# Notice

LibForeverProfessions' data is made from the sources below by dLootTable's build
(https://github.com/Danpiel/dLootTable, `tools/build_data.py --no-questie --export-professions`) and
this repository's `tools/make_data.py`. Each value in it comes from at least one of them.

## Sources

- **World of Warcraft: Forever's client tables** (SkillLine, SkillLineAbility, Spell, SpellName,
  SpellEffect, SpellReagents, SpellEquippedItems, ItemEffect, ItemSparse, ItemSet and others), read
  through wago.tools (https://wago.tools), and **the game server's hotfixes** to its items and to the
  recipes' reagents, read from the hotfix caches raidbots verifies and keeps
  (https://www.raidbots.com/api/dbcache/verified): the professions and their recipes, what each needs
  and makes, the skill to learn it and at which it turns yellow and grey, the items that teach
  recipes, the names in every language. The names and the game's data are Blizzard Entertainment's. A
  recipe item Forever's client has no row of (Season of Discovery's schematics, among others) gives
  the skill its recipe is learnt at from **Classic Era's client tables** (ItemSparse), read the same
  way.
- **EG Link** output for WoW Forever (https://github.com/JIVESCORP/eg-link-output-wowf): which recipes
  trainers teach, at what skill and for how much, who the trainers are; what vendors sell and ask;
  what players saw the recipe items drop from and how often (the chances); the creatures' and
  objects' names and where players saw them; the quests that reward recipe items. Data from Efficient
  Games (https://efficient.games), licensed under CC BY 4.0
  (https://creativecommons.org/licenses/by/4.0/). Changed: combined per recipe with the sources here,
  filtered, rounded.
- **Chain Reaction's players** (the guild Chain Reaction, https://cr.danpiel.net): what they saw in
  WoW Forever themselves, recorded by the addon Chain Reaction Companion
  (https://github.com/Danpiel/ChainReactionCompanion) and gathered by CR Sidekick
  (https://github.com/Danpiel/cr-sidekick) into the guild site's staging database, whose merged export
  (https://cr.danpiel.net/api/gamedata/export.tar.gz) the build reads beside EG Link's: the trainers,
  what they teach, at what skill and for how much, the vendors and what they sell, the recipes'
  reagents and colours as the profession window showed them, and what recipe items were seen to drop
  from.
  Only WoW Forever's (its client builds and realms). Their own observations, given under the MIT
  licence. Changed: combined with the sources here, filtered, rounded.
- **AllTheThings**' WoW Forever database (https://github.com/ATTWoWAddon/AllTheThings,
  `.contrib/.db/forever`): the vendors that sell recipe items, the quests: who gives them and their
  side. MIT licence:

      Copyright (c) 2026 AllTheThings WoW Addon

      Permission is hereby granted, free of charge, to any person obtaining a copy
      of this software and associated documentation files (the "Software"), to deal
      in the Software without restriction, including without limitation the rights
      to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
      copies of the Software, and to permit persons to whom the Software is
      furnished to do so, subject to the following conditions:

      The above copyright notice and this permission notice shall be included in all
      copies or substantial portions of the Software.

      THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
      IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
      FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
      AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
      LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
      OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
      SOFTWARE.

## Not used

- Private-server emulators' databases and what is made from them: CMaNGOS, VMaNGOS, TrinityCore
  (ForeverTDB), and so pfQuest's database and forever-db, which carry their values.
- Wowhead, its copies and other fan sites; QuestieDB's traces (no licence).
