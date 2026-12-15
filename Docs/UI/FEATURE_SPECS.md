# Gacha Legends — feature specifications from the project board

This document consolidates cards verified to belong to the **GACHA LEGENDS**
board. Cards from the separate **ANIME LEGENDS (REWORK)** board are not treated
as current Gacha Legends rules. This document is a design reference, not a
claim that the listed systems are implemented.

## 1. Lobby areas

The current Gacha Legends board describes the Lobby as the place where players
wait for matches and access shops, troops and game systems.

| Zone | Purpose confirmed in the Gacha Legends board |
| --- | --- |
| Enchantment | Benefits for troops; potions, elixirs and traits; Oro is named as currency |
| Armory | Character weapons and equipment for Beta troops |
| Index | Information about characters, enemies, maps, objects and gems |
| Guild | Individual and clan sections, missions, shops, milestones and rewards |
| Codes | Redeem game codes |
| Sewing | Buy troop skins with Oro |
| Play | Choose a game mode |
| Troop Inventory | Equip troop accessories, skins, weapons and attacks |
| Coordinated Attacks / Laboratory | Fusion troops and fusion attacks |
| Evolutions / Ascensions / Laboratory | Unlock new forms and increase base stats |
| Milestones | Rewards for reaching player levels |
| AFK | Earn Azuras, rerolls and Oro; listed chances improve with VIP/Premium |

The Lobby card also describes selling items and enemy drops for rerolls, Oro,
Azuras, credits or guild currency. Daily and weekly rewards, guild/clan shops,
individual milestones and global milestones are also part of the Lobby plan.

### Current Lobby integration gaps

- `LobbySystem` currently teleports through physical ProximityPrompts.
- Its config has separate `Traits` and `Enchantment` zones, while the current
  Gacha Legends board groups traits inside Enchantment. Confirm whether these
  are separate rooms or one combined zone before changing the config.
- The current LobbyConfig has no dedicated Armory interaction zone.
- Character weapons remain inside Characters. A separate Armory is only a
  future possibility for Beta troop equipment, not a duplicate character weapon screen.
- The current Lobby teleport system has no UI-driven teleport API. Do not call
  the server's local teleport function from a LocalScript.

## 2. Enchantment and traits

The current Gacha Legends board confirms:

- Enchantment grants benefits to troops.
- Potions, elixirs and traits are offered in this zone.
- Oro is the named currency.
- Legendary trait pity is listed as 350 rerolls.

The current Gacha Legends Enchantment card has no trait-by-trait effect table.
A separate legacy board named **ANIME LEGENDS (REWORK)** contains a larger
trait list and percentage effects. Those values are kept only as a clearly
labelled legacy reference in the UI; they are not approved Gacha Legends
gameplay values and must not be used for calculations or reroll rewards.

The live Enchantment system still needs confirmed trait names/effects,
eligibility, stacking, reroll costs, lock rules, assignment behavior and
server-side pity persistence.

## 3. Inventory and currencies

The Gacha Legends board has a dedicated `Inventario de tropa` card. The
described scope is to equip troop accessories, skins, weapons and attacks.
The complete item taxonomy and server data contract are still pending.

The current PlayerData currency fields are:

- Azuras
- Oro
- Astralitas
- Stardust
- PremiumStardust
- GoldenTicket
- BlueTicket

The current Gacha Legends board additionally mentions these economy values:

| Currency / value | Intended use described |
| --- | --- |
| Guild points | Progress individual guild missions and guild Battle Pass |
| Fichas | Guild shop currency in the guild-zone description |
| Eris | Also described as guild currency in the same overview |
| Seals | Extra currency from clan missions for clan progression/shop |
| Rerolls | Enchantment and item-sale rewards |
| Credits | Listed as one possible value when selling items |
| Azuras and Oro | Mission rewards and item-sale values |

The board uses both “Eris” and “Fichas” for guild currency. It also mentions
Seals as the extra clan-mission currency, but later describes Fichas as the
clan-shop currency. This needs clarification before adding fields to PlayerData.

The existing PlayerData schema does not contain every guild value above.
Additions require a reviewed data migration; do not silently add or rename
currency fields in the current DataStore.

## 4. Armory and cosmetics

- Armory covers weapons for characters and equipment for Beta troops.
- Character weapons and their upgrades remain inside Characters. A future
  Armory screen may cover only Beta troop equipment if that system is defined.
- The Sewing zone sells troop skins for Oro.
- The Gacha Legends skin-shop card describes a crate system with 3★, 4★ and 5★
  skin rarities.
- The existing SkinGrantService accepts only server-authorized Event or Reward
  grants. It is not a purchase service.
- Crate prices, item pools, odds, duplicate handling and purchase validation
  are not specified and must not be invented.

## 5. Guild, missions and Battle Pass

The Gacha Legends board describes two Guild sections: individual progression
and clan progression.

- Individual guild missions grant guild points, Fichas, Azuras and Oro, plus
  selected rewards such as rerolls, skins or enemy Echo Medals.
- Eris is separately described as a guild currency.
- Clan missions grant an extra currency called Seals and add points to the clan.
- A guild-related individual Battle Pass is described as 50 levels, progressed
  with guild mission points and reset at the end of a season.
- A clan Battle Pass is described as a similar track with better rewards.
- A separate core-game Battle Pass card describes an individual 100-level
  track using BP EXP from missions, with a 30-day version reset.
- The current working project direction from earlier planning is a 100-level
  pass refreshed every 1.5 months. Treat that duration as provisional until
  the board and current reward plan are reconciled; do not hard-code a timer.
- The full reward tables, BP EXP formulas and clan progression rules are not
  present in the reviewed Gacha Legends cards.

Missions should grant BP EXP, guild points or clan points only after a
server-owned mission catalog, progress rules and reward table are defined.

## 6. Game modes

The planned menu includes Story/History, Normal, Raids, Legend, Infinite,
Endless, Almighty, Dungeons, Chaos, O'Clock, Ranked/PvP, Events and AFK.
Only Dungeons and Raids have detailed mechanics in the verified Gacha Legends
cards. Other mode names remain planned destinations until their rules exist.

### Dungeons — confirmed design notes

- PvE tactical exploration through 12 connected rooms per run.
- Branching paths include safer routes and dangerous routes with better rewards.
- Rooms can contain combat, traps, events, treasure or bosses.
- There are no traditional waves; the player's units represent their survival.
- If all units are defeated, the run ends.
- Temporary perks can affect enemies, the map or gameplay and are removed when
  advancing to the next room.
- Bosses drop Dungeon Keys that unlock new paths, special rooms and final bosses.
- Every three rooms, players reach a safe rest area with a traveling merchant.
  Services include buying items/potions/relics, healing units and changing
  formations or team strategy.
- A complete run is estimated at 30–60 minutes.
- Possible rewards include Oro, exclusive Dungeon units, reroll tokens, EXP
  bottles, special Cores, evolution materials, Phantom materials, Echo Medals,
  upgrade items and forging materials.
- Chests earned during the run are opened in the Lobby.

These are design notes, not implemented server behavior.

### Raids — confirmed design notes

Raids are special missions with unique mechanics, objectives, enemies, dynamic
events and specialized rewards. Listed objective examples:

- Defend multiple objectives.
- Eliminate specific enemies.
- Protect artifacts.
- Escort units.
- Activate mechanisms.
- Close portals.
- Recover resources.
- Survive for a set duration.

Individual raid rules, maps, rewards and matchmaking still need server-side
definitions.

## 7. Progression, Index and profile

Character-specific upgrades and ascensions remain inside Characters. A separate Progression destination should only be created for systems that do not duplicate those character functions.



- Index is intended to document characters, enemies, maps, objects and gems.
- Profile customization and player statistics were previously discussed as
  profile features.
- Nametags and editable profile elements remain planned.
- Do not display invented statistics; connect only fields that exist in
  authoritative player data.

## 8. Conflicts to resolve before server implementation

1. Guild currency naming: Eris versus Fichas.
2. Clan shop currency: Seals from clan missions versus Fichas in the clan-shop
   description.
3. Global individual Battle Pass reset: current board says 30 days; earlier
   project planning says 1.5 months.
4. Guild-related Battle Pass has 50 levels; the separate global individual
   Battle Pass is described as 100 levels.
5. Traits: current Gacha Legends board confirms a 350-reroll legendary pity but
   does not confirm the legacy trait effect table.
6. Traits and Enchantment: separate LobbyConfig zones versus one combined
   Enchantment zone in the current board.
7. Shop crates: prices, pools, odds, duplicate handling and purchase validation.
8. Non-Dungeon / non-Raid modes: full rules, matchmaking, party size, rewards
   and win/loss conditions.

## Verified Gacha Legends board references

- [ZONAS INFO GENERAL](https://trello.com/c/eoU8RHtn/27-zonas-info-general)
- [ENCHANTMENT](https://trello.com/c/64MHw9VU/43-enchantment)
- [DUNGEONS MODE](https://trello.com/c/Ts2Ep6f1/50-%F0%9F%8F%B0-dugeons-mode)
- [RAIDS](https://trello.com/c/E7fSu56X/55-%E2%9A%94%EF%B8%8F-raids)
- [BATTLEPASS](https://trello.com/c/ebMTk7Y0/30-battlepass)
- [INVENTARIO DE TROPA](https://trello.com/c/s3vAoMum/45-inventario-de-tropa) — mapped to Characters; no duplicate Inventory screen.
- [INDEX](https://trello.com/c/WDre1QZq/86-index)
- [SHOP — skin crates](https://trello.com/c/9TCtvBiJ/95-informacion-general-de-la-putisima-tienda)

Legacy trait-effect reference from the separate Anime Legends (Rework) board is
not an approved Gacha Legends source and is intentionally excluded from this
verified-reference list.

### Approved individual Battle Pass reward catalog

The current individual Battle Pass catalog is defined in
`UI/Config/BattlePassConfig.luau` and displayed by
`UI/Screens/BattlePassScreen.luau`. It has 100 levels in two separate paths.

| Requirement | F2P | P2W |
| --- | ---: | ---: |
| Oro total | 50,000 | 150,000 |
| Azuras total | 6,400 | 12,800 |
| Unit A + matching weapon bundles | 5 | 2 |
| Unit B + matching weapon bundles | 1 | 6 |
| Weapon Tokens | 2 | 1 |
| Unit Tokens | 2 | 1 |
| Ultimate Skins | 0 | 1 |

- `UA` identifies Unit A; `UB` identifies Unit B.
- A unit reward is one inseparable package containing the unit copy and its
  corresponding weapon copy. The first bundle unlocks the unit; subsequent
  bundles are duplicate copies.
- F2P level 100 grants Unit B and its matching weapon.
- P2W level 100 grants the Ultimate Skin.
- Each path distributes Oro and Azuras across 20 currency checkpoints.
- The working season direction is 45 days, but the timer is not active.
- Generic cosmetic/material entries use placeholder AssetKeys until the final
  item names and actual asset IDs are supplied.
- This catalog is presentation/configuration only. BP EXP, premium purchase,
  claim validation, duplicate application, DataStore persistence and grants
  must be implemented by a server-owned service before release.

## 9. Individual Missions and Battle Pass EXP

The individual mission catalog is defined in `UI/Config/MissionConfig.luau`
and displayed by `UI/Screens/MissionsScreen.luau`. The Battle Pass curve is
defined in `UI/Config/BattlePassConfig.luau`.

### Approved Battle Pass XP curve

- Level 1 -> 2 requires 800 BP EXP.
- Each subsequent level-up requirement increases by 28 BP EXP.
- Level 99 -> 100 requires 3,544 BP EXP.
- The sum of all 99 level-up requirements is exactly **215,028 BP EXP**.
- Level 100 is the cap; there is no level 101 requirement.

The formula for the requirement at level L (where L is 1 through 99) is:

`XP(L) = 800 + 28 × (L - 1)`

### Individual mission XP catalog

- Daily: 500 + 700 + 800 BP EXP, plus an 800 BP EXP bonus for claiming all
  three daily missions. Total: **2,800 BP EXP per daily rotation**.
- Match completion: 200 BP EXP per server-confirmed match, capped at four
  rewarded matches per daily rotation. Total maximum: **800 BP EXP per day**.
- Weekly: four missions worth 2,000 BP EXP each. Total: **8,000 BP EXP per
  counted weekly period**.
- Season milestones: 1,000 + 1,000 + 1,200 + 1,400 + 1,400 BP EXP. Total:
  **6,000 BP EXP per season**.

For the 45-day planning model, six weekly periods are counted. The theoretical
maximum is **216,000 BP EXP**: 126,000 daily mission XP + 36,000 match XP +
48,000 weekly XP + 6,000 milestone XP. This is 972 XP above the 215,028 XP
level-100 requirement.

The daily reset is approved at **00:00 UTC**, equivalent to 18:00 on the
previous calendar day in central Mexico (UTC-6). A temporary test season
SEASON_001_TEST is configured from 2026-12-14 00:15:16 UTC to 2027-01-28
00:15:16 UTC (exclusive). Replace this ID and timestamp before official launch.
The six weekly-period cap is enforced by MissionService from the configured
server season start; the final three days have no new weekly set.

### Server implementation and remaining integration

1. Missions/MissionService.luau loads the server-owned catalog and persistent mission state through the existing PlayerData module.
2. Missions/MissionServer.server.luau creates read/claim remotes; the client cannot submit objective progress.
3. Trusted gameplay services must report objective events through RecordProgress and match completions through RecordMatchCompletion.
4. MissionService updates progress, enforces target caps, UTC daily resets and six season weekly periods.
5. A claim request is validated for completion and unclaimed state; the daily bonus requires all three daily claims.
6. The server grants mission BP EXP once, persists it in the existing PlayerData profile and rolls back a claim if saving fails.
7. BattlePassScreen reads the same server BP EXP and displays the calculated level and in-level progress. BP EXP caps at level 100.
8. SEASON_001_TEST is temporarily active using StartUnix 1797207316; replace it with a new season ID and timestamp before official launch.
9. Battle Pass reward claims and premium purchase remain pending until real asset keys and trusted grant/purchase adapters exist.

The service API is implemented, but the repository does not yet contain verified
gameplay event sources for unit deployments, enemy defeats, cleared waves or
unit upgrades. Those server controllers must call the service API before
mission objectives can progress in live matches. See Missions/README.md for
installation and API examples.

Guild and Clan missions remain intentionally unpopulated. Their objective
catalogs, reset windows, contribution rules and currency names require
approval before implementation.
