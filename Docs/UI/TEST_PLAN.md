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

Follow the exact hierarchy in [UI installation guide](README.md).

## Server checks

- [ ] PlayerData loads without DataStore errors in the test universe.
- [ ] CharactersServer starts and creates GetCharacterData and CharacterAction.
- [ ] SummonServer starts and creates GetSummonData, SummonRequest and OpenSummon.
- [ ] No duplicate PlayerData ModuleScripts exist under StellarServer.
- [ ] No duplicate RemoteFunctions or RemoteEvents were manually created.

## Shared navigation and Home

- [ ] GachaLegendsGui appears once and remains after character respawn.
- [ ] The phone hub appears centered over the live world; it is the only launcher and does not become a full-screen Home page.
- [ ] No generic Main landing panel, global sidebar or global application header appears behind destination screens.
- [ ] Phone app grid displays Characters, Summon, Shop, Missions, Battle Pass, Game Modes, Enchantment, Guild, Index, Raids, Events, Profile, Settings and Codes.
- [ ] Selecting a full application closes the phone and opens that destination's own screen instance or protected legacy ScreenGui directly over the game.
- [ ] Switching between destinations closes the previous destination panel before opening the next; no generic shared Main panel is shown.
- [ ] The floating PHONE button reopens the phone from an application/gameplay view.
- [ ] Closing the phone hides it but leaves the floating PHONE button available.
- [ ] Codes opens an internal panel while the phone remains visible; closing Codes returns to the app grid.
- [ ] Codes input does not claim a code was redeemed; it clearly reports that the secure redemption service is not connected.
- [ ] Phone sizing remains usable at desktop and narrow viewport sizes; the app grid scrolls when needed.
- [ ] The later physical Lobby terminal integration can call the same navigation route without creating duplicate screen controllers.
- [ ] Unimplemented destinations show the development placeholder.
- [ ] There is no duplicate Inventory button or separate troop Inventory screen.
- [ ] Characters remains the owner of roster, weapons, stats, upgrades and ascensions.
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

## Guild, Missions, Battle Pass, Index, Profile and Settings

- [ ] Each destination opens its own page-specific design/status screen.
- [ ] BattlePassTerminal, MissionBoard, GuildTerminal, IndexTerminal, ProfileTerminal, CharactersTerminal and SummonTerminal route to the matching screen.
- [ ] ModeElevator opens Game Modes after the player enters the Play zone.
- [ ] Guild and clan data are not fabricated; currencies remain marked pending.
- [ ] Mission pages do not grant rewards or display invented tasks.
- [ ] Battle Pass shows the prepared 100-level global F2P/P2W reward catalog.
- [ ] Guild-related pass is identified as a separate 50-level design; clan track remains pending.
- [ ] Index categories show catalog-pending states until data is connected.
- [ ] Profile does not invent player statistics or owned nametags.
- [ ] Settings does not save preferences until settings persistence is implemented.

## Game Modes and Enchantment

- [ ] Game Modes lists configured modes and displays their design notes.
- [ ] Modes without server implementations do not show a working Play/Queue action.
- [ ] Dungeon and Raid notes match the verified Gacha Legends design references.
- [ ] Enchantment displays Oro and the 350-reroll legendary pity note.
- [ ] Legacy trait effects are visibly labelled as unconfirmed for Gacha Legends.
- [ ] Enchantment does not reroll, spend currency or assign traits.

## Missions and Battle Pass progression

- [ ] Install MissionService and MissionServer under the existing ServerScriptService > StellarServer folder.
- [ ] Confirm MissionServer creates GachaLegendsUI/Remotes/GetMissionState, ClaimMission and MissionStateUpdated exactly once.
- [ ] Confirm the service uses the existing StellarServer.PlayerData module and StellarOdyssey_V4 DataStore; no second store exists.
- [ ] Load an existing test profile and verify MissionState and BattlePass are added without changing currencies, pity, summon history, characters or weapons.
- [ ] Verify the configured SEASON_001_TEST starts at Unix 1797207316 (2026-12-14 00:15:16 UTC) and is active during the test window.
- [ ] In an isolated test configuration, verify StartUnix = 0 keeps claims and XP awards disabled with SeasonNotConfigured.
- [ ] Before live-season testing, set a unique season ID and the approved Unix start timestamp in UTC.
- [ ] Verify the daily period changes at exactly 00:00 UTC (18:00 on the previous day in central Mexico, UTC-6).
- [ ] Verify the season lasts 45 days and ends at the configured timestamp.
- [ ] Verify six seven-day weekly periods are active from the season start and no new weekly set opens during the final three days.
- [ ] Verify daily missions total 2,000 XP plus the 800 XP all-dailies bonus.
- [ ] Verify match completion awards 200 XP for each server-confirmed match, capped at four rewarded matches per UTC day.
- [ ] Verify duplicate server match IDs are rejected and victory is not required.
- [ ] Verify weekly missions total 8,000 XP per counted period and season milestones total 6,000 XP.
- [ ] Verify the maximum planned season reward is 216,000 XP and the Battle Pass cap is exactly 215,028 XP.
- [ ] Verify RecordProgress accepts only configured objective types and positive bounded amounts.
- [ ] Verify LocalScripts have no remote or API that can submit mission progress.
- [ ] Verify incomplete missions cannot be claimed and completed missions can be claimed only once.
- [ ] Verify the daily completion bonus requires all three daily mission claims.
- [ ] Force a DataStore save failure and verify mission claims/match XP roll back in memory.
- [ ] Verify mission progress survives autosave, leaving and rejoining.
- [ ] Verify MissionStateUpdated refreshes the Missions and Battle Pass screens without rebuilding the whole UI.
- [ ] Verify BattlePassScreen displays the actual level, total BP EXP and in-level progress.
- [ ] Verify BP EXP stops at level 100 and does not exceed 215,028.
- [ ] Verify premium ownership cannot be set by a client and remains false until a trusted purchase service is connected.
- [ ] Verify Battle Pass reward claims remain disabled until real reward keys and grant adapters are configured.
- [ ] Connect the actual gameplay server controllers to RecordProgress for deployments, enemy defeats, cleared waves and unit upgrades.
- [ ] Connect the actual match controller to RecordMatchCompletion only after server-confirmed match completion.
- [ ] Guild and Clan mission rewards remain disabled until their currencies and rules are approved.

## Final checks

- [ ] Test at desktop width and a narrower viewport.
- [ ] Test after respawning.
- [ ] Confirm Character, Summon and Shop ScreenGuis render above the shared shell.
- [ ] Check the client and server Output windows.
- [ ] Capture screenshots and copy the complete error text before requesting fixes.

Do not test real purchases: the Shop purchase catalog and server purchase flow
are not implemented yet.

## Battle Pass

- [ ] BattlePassScreen loads from the shared screen registry.
- [ ] F2P and P2W tabs switch between their independent 100-level catalogs.
- [ ] F2P totals display 50,000 Oro and 6,400 Azuras.
- [ ] P2W totals display 150,000 Oro and 12,800 Azuras.
- [ ] F2P contains five UA unit+weapon bundles, one UB bundle, two Weapon Tokens and two Unit Tokens.
- [ ] P2W contains two UA unit+weapon bundles, six UB bundles, one Weapon Token, one Unit Token and one Ultimate Skin.
- [ ] F2P level 100 contains Unit B and its matching weapon.
- [ ] P2W level 100 contains the Ultimate Skin.
- [ ] Battle Pass level rewards remain unclaimable until real reward asset keys, grant adapters and premium entitlement validation are implemented.