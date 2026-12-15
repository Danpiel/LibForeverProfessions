# Changelog

## Unreleased

- Enchantments with their IDs and amounts: every enchanting recipe now has `enchant`, the ID an
  item link carries once the enchantment is on, its `effects` as the game's SpellItemEnchantment row
  has them, and `amounts`, what it gives (`{ str = 9 }`; the spell it casts while worn counted in).
  `LFP:GetItemEnchant(itemID)` (the dataset's `enchant_items`) has the same for the 49 items that put
  an enchantment on: armor kits, scopes, shield spikes, the weapon chain and counterweight, arcanums,
  the Argent Dawn's mantles, with the slots each goes on. The release check covers them too.

## 2026.12.14.2

- Recipe items with a source found: 12.
- Recipe items' sources and chances updated from players' data: 47.
- Checked against WoW Forever's own data (client build 1.60.1.71346 and the server's hotfixes): 12248 item references, 33 item sets, 4128 items, 9 professions, 2228 recipes; everything matches.

## 2026.12.14

- First data: 9 professions, 2228 recipes, 967 recipe items with a known source (client build 1.60.1.71346).
