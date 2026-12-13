# Gacha Legends — Studio validation checklist

This checklist is for the separate Roblox Studio installation conversation.
It is a test plan, not evidence that any script has already been tested.

## Before installing

1. Use a separate test experience/universe, not the live game's universe.
2. The existing PlayerData module uses the `StellarOdyssey_V4` DataStore and
   contains one-time test-profile migrations. A separate universe prevents
   Studio testing from touching live player profiles.
3. Keep one shared `ServerScriptService.StellarServer.PlayerData` ModuleScript.
   SummonServer and CharactersServer must require that exact same instance.
4. Install the protected StellarOdyssey compatibility package before the new UI.
5. Do not manually create remotes that the server scripts already create.

## Install order

1. ReplicatedStorage > StellarOdyssey modules.
2. ServerScriptService > StellarServer modules and scripts.
3. StarterGui > CharactersGui, SummonGui and ShopGui.
4. ReplicatedStorage > GachaLegendsUI and all child modules.
5. StarterPlayer > StarterPlayerScripts > Main.

Follow the exact hierarchy in [UI/README.md](README.md).

## Server checks

- [ ] PlayerData loads without DataStore errors in the test universe.
- [ ] CharactersServer starts and creates GetCharacterData and CharacterAction.
- [ ] SummonServer starts and creates GetSummonData, SummonRequest and OpenSummon.
- [ ] No duplicate PlayerData ModuleScripts exist under StellarServer.
- [ ] No duplicate RemoteFunctions or RemoteEvents were manually created.

## Shared navigation and Home

- [ ] GachaLegendsGui appears once and remains after character respawn.
- [ ] Home screen renders without Output errors.
- [ ] Sidebar buttons select the correct destination.
- [ ] The sidebar becomes compact when the viewport is narrowed.
- [ ] Quick Access cards route to the correct destination.
- [ ] Unimplemented destinations show the development placeholder.
- [ ] No unrelated ScreenGui is hidden or destroyed.

## Protected interfaces

- [ ] Characters opens from the shared navigation.
- [ ] Characters close button returns to Home.
- [ ] The standalone character launcher is hidden on initial load.
- [ ] The C key still opens the character archive as a fallback.
- [ ] Summon opens from the shared navigation.
- [ ] Summon banner selection, currency/ticket selection, pity, history and reveal flow remain unchanged.
- [ ] Summon close button returns to Home when opened from navigation.
- [ ] Summon still opens from the existing world interaction.
- [ ] Shop opens from navigation and closes back to Home.
- [ ] Shop opened from the Summon interface still works.

## Game Modes and Enchantment

- [ ] Game Modes lists the configured modes and displays their design notes.
- [ ] Modes without server implementations do not show a working Play/Queue action.
- [ ] Dungeon and Raid notes match the design reference; no matchmaking is invoked.
- [ ] Enchantment displays Oro and the 350-reroll legendary pity note.
- [ ] Legacy trait effects are visibly labelled as unconfirmed for Gacha Legends.
- [ ] Enchantment does not reroll, spend currency or assign traits.

## Inventory, Armory and Progression

- [ ] Inventory reads the existing Inventory and Currencies fields.
- [ ] Inventory category filters update the displayed list.
- [ ] Armory reads owned weapons, copies, rank, ascension and equipped character.
- [ ] Armory rarity filters work.
- [ ] Progression reads owned character and weapon progression.
- [ ] Progression buttons open Characters and Armory.
- [ ] If GetCharacterData is unavailable, each screen shows an error/empty state instead of fake values.
- [ ] These screens do not spend currency, grant items, equip weapons or upgrade data.

## Final checks

- [ ] Test at desktop width and a narrower viewport.
- [ ] Test after respawning.
- [ ] Confirm Character, Summon and Shop ScreenGuis render above the shared shell.
- [ ] Check the client and server Output windows.
- [ ] Capture screenshots and copy the complete error text before requesting fixes.

Do not test real purchases: the Shop purchase catalog and server purchase flow
are not implemented yet.
