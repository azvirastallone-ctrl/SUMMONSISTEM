# Gacha Legends — UI foundation

The shared interface layer owns one ScreenGui, global navigation and routing.
Each screen is an independent ModuleScript registered through ScreenRegistry.

## Current implementation status

| Module | Status |
| --- | --- |
| Theme, Components, ScreenRegistry | Shared Theme tokens and Home phone palette updated to charcoal/gold in GitHub; Studio visual/responsive validation pending |
| Shared screen presentation | Feature pages, Game Modes, Enchantment, Missions and Battle Pass refreshed with cinematic depth and panel hierarchy |
| Legacy Characters and Summon | Existing interfaces retained; visual restyling is intentionally deferred to avoid changing protected Summon/Characters screens |
| PhonePropFactory | Provisional R6 phone prop; isolated Studio test pending; not integrated into HomeScreen |
| NavigationConfig and Main controller | Implemented; requires Studio validation |
| Home | Implemented; requires Studio validation |
| LegacyScreenAdapter | Implemented |
| Characters, Summon and Shop bridges | Connected additively; require Studio validation |
| Game Modes | Mode elevator selection; server destination validation pending Studio test |
| Enchantment | Read-only trait reference; no reroll service |
| Missions | Dedicated catalog, server-owned progress service and validated claim remotes implemented; temporary 45-day test season active, gameplay event hooks pending |
| Battle Pass | Three horizontal 100-level Free / Premium / Ultimate lanes; shared BP EXP/level display; reward grants, purchases and claims pending |
| Guild, Missions, Index, Raids and Events | Design/status pages registered; server data/actions pending |
| Separate Inventory / Armory / Progression menus | Intentionally not created to avoid duplicating Characters |

## Exact Roblox Studio installation — shared UI

```text
ReplicatedStorage
└── GachaLegendsUI (Folder)
    ├── Theme (ModuleScript)                       <- ReplicatedStorage/GachaLegendsUI/Theme.luau
    ├── Components (ModuleScript)                  <- ReplicatedStorage/GachaLegendsUI/Components.luau
    ├── ScreenRegistry (ModuleScript)              <- ReplicatedStorage/GachaLegendsUI/ScreenRegistry.luau
    ├── Config (Folder)
    │   ├── NavigationConfig (ModuleScript)        <- ReplicatedStorage/GachaLegendsUI/Config/NavigationConfig.luau
    │   ├── GameModeConfig (ModuleScript)           <- ReplicatedStorage/GachaLegendsUI/Config/GameModeConfig.luau
    │   ├── TraitCatalog (ModuleScript)             <- ReplicatedStorage/GachaLegendsUI/Config/TraitCatalog.luau
    │   ├── BattlePassConfig (ModuleScript)          <- ReplicatedStorage/GachaLegendsUI/Config/BattlePassConfig.luau
    │   ├── MissionConfig (ModuleScript)              <- ReplicatedStorage/GachaLegendsUI/Config/MissionConfig.luau
    │   └── FeaturePageConfig (ModuleScript)         <- ReplicatedStorage/GachaLegendsUI/Config/FeaturePageConfig.luau
    ├── PhonePropFactory (ModuleScript)             <- ReplicatedStorage/GachaLegendsUI/PhonePropFactory.luau (provisional; isolated prop test only)
    └── Screens (Folder)
        ├── HomeScreen (ModuleScript)               <- ReplicatedStorage/GachaLegendsUI/Screens/HomeScreen.luau
        ├── LegacyScreenAdapter (ModuleScript)      <- ReplicatedStorage/GachaLegendsUI/Screens/LegacyScreenAdapter.luau
        ├── GameModesScreen (ModuleScript)           <- ReplicatedStorage/GachaLegendsUI/Screens/GameModesScreen.luau
        ├── EnchantmentScreen (ModuleScript)         <- ReplicatedStorage/GachaLegendsUI/Screens/EnchantmentScreen.luau
        ├── BattlePassScreen (ModuleScript)          <- ReplicatedStorage/GachaLegendsUI/Screens/BattlePassScreen.luau
        ├── MissionsScreen (ModuleScript)             <- ReplicatedStorage/GachaLegendsUI/Screens/MissionsScreen.luau
        ├── FeaturePageScreen (ModuleScript)         <- ReplicatedStorage/GachaLegendsUI/Screens/FeaturePageScreen.luau
        ├── ProfileScreen (ModuleScript)              <- ReplicatedStorage/GachaLegendsUI/Screens/ProfileScreen.luau
        └── SettingsScreen (ModuleScript)             <- ReplicatedStorage/GachaLegendsUI/Screens/SettingsScreen.luau

StarterPlayer
└── StarterPlayerScripts
    └── Main (LocalScript)                          <- StarterPlayer/StarterPlayerScripts/Main.client.luau
```

Main creates `GachaLegendsGui` at runtime. Do not create a duplicate ScreenGui.

## Exact legacy compatibility installation

```text
ReplicatedStorage
└── StellarOdyssey (Folder)
    ├── AssetCatalog (ModuleScript)                 <- ReplicatedStorage/StellarOdyssey/AssetCatalog.luau
    ├── CharacterSystemConfig (ModuleScript)        <- ReplicatedStorage/StellarOdyssey/CharacterSystemConfig.luau
    ├── SummonConfig (ModuleScript)                  <- ReplicatedStorage/StellarOdyssey/SummonConfig.luau
    └── UIController (ModuleScript)                 <- ReplicatedStorage/StellarOdyssey/UIController.luau

ServerScriptService
└── StellarServer (Folder)
    ├── PlayerData (ModuleScript)                   <- ServerScriptService/StellarServer/PlayerData.luau
    ├── SummonServer (Script)                       <- ServerScriptService/StellarServer/SummonServer.server.luau
    ├── CharactersServer (Script)                   <- ServerScriptService/StellarServer/CharactersServer.server.luau
    ├── SkinGrantService (ModuleScript)             <- ServerScriptService/StellarServer/SkinGrantService.luau
    ├── MissionService (ModuleScript)                <- ServerScriptService/StellarServer/MissionService.luau
    └── MissionServer (Script)                       <- ServerScriptService/StellarServer/MissionServer.server.luau

StarterGui
├── CharactersGui (ScreenGui)
│   └── CharactersClient (LocalScript)              <- StarterGui/CharactersGui/CharactersClient.client.luau
├── SummonGui (ScreenGui)
│   └── SummonClient (LocalScript)                  <- StarterGui/SummonGui/SummonClient.client.luau
└── ShopGui (ScreenGui)
    └── ShopClient (LocalScript)                    <- StarterGui/ShopGui/ShopClient.client.luau
```

The server scripts create their own RemoteFunctions/RemoteEvents. Do not create
duplicates. SummonServer, CharactersServer and MissionService must share the same
`StellarServer.PlayerData` ModuleScript. MissionServer creates `GachaLegendsUI/Remotes`
automatically; do not create those remotes manually.

## Important ownership rule: Characters is the troop inventory

The existing Characters system is the single source of truth for the player's
owned roster and its character-specific systems. It already contains the
character list, weapon equipment, stats, upgrades and ascensions.

- Do not add a second troop Inventory screen or duplicate Inventory button.
- Do not create an Armory screen that repeats character weapons already inside
  Characters.
- Do not create a Progression screen that repeats character upgrades or
  ascensions already inside Characters.
- The Lobby design mentions Beta troop equipment. A separate Armory can be
  considered later only for that distinct Beta equipment system, once its data
  and server rules exist.
- A general materials/items inventory has not been defined as a separate UI
  destination yet. Do not invent one.

## Navigation behavior

- Characters, Summon and Shop use adapters that call the existing
  `StellarOdyssey.UIController` BindableEvents. Lobby terminals also use its
  `OpenPage` event to route registered shared screens.
- Missions has a dedicated daily, weekly and season-milestone catalog. MissionService validates objective progress, duplicate claims and match completion on the server. Gameplay controllers still need to call its trusted API. The daily reset is 00:00 UTC (18:00 on the previous day in central Mexico, UTC-6). `Config.Season.StartUnix` is temporarily set to 1797207316 for the test season SEASON_001_TEST, beginning 2026-12-14 00:15:16 UTC (18:15:16 central Mexico on Dec 13). Replace it before official launch. Guild and clan missions remain unconfigured.
- Battle Pass now displays three horizontally scrolling 100-level lanes: Free (40 pulls / 6,400 Azuras), Premium (80 additional pulls / 12,800 Azuras) and Ultimate (160 additional pulls / 25,600 Azuras). Each pull costs 160 Azuras. Ultimate ownership also unlocks Premium; Premium does not unlock Ultimate. The Free catalog currently totals 50,000 Oro and the Premium catalog 150,000 Oro. Unit rewards remain paired with their matching weapon in those existing tracks. The shared XP curve remains 800 XP at level 1, increasing by 28 per level; level 99 requires 3,544 XP and level 100 requires 215,028 total. Mission claims and match XP are saved through PlayerData. Battle Pass reward claims, purchase receipts and placeholder asset grants remain pending.
- Game Modes is the mode-elevator selection interface. It can request a server
  teleport only after a mode is enabled in the server-owned GameModeConfig and
  has either a valid same-place spawn part or an approved PlaceId. All modes
  remain disabled until their destination parts/Places are prepared.
- Enchantment displays the current-board Oro/350-pity notes and labels the
  legacy trait-effect list as unconfirmed; it does not reroll, spend currency
  or assign traits.
- Home is currently a compact in-game phone hub. The approved direction is Honkai: Star Rail-inspired: charcoal/black surfaces, restrained gold accents, clean hierarchy and subtle motion. Shared Theme, Home, Team, Feature Pages, Game Modes, Enchantment, Missions and Battle Pass use charcoal/gold styling in GitHub. Legacy Characters/Summon screens remain protected and are not restyled in this pass. Studio visual validation remains. The agreed presentation is a physical R6 phone; PhonePropFactory remains provisional until its isolated Studio test passes. Its app grid launches Characters, Summon, Shop, Missions, Battle Pass, Game Modes, Enchantment, Guild, Index, Raids, Events, Profile and Settings through the shared `Context.Navigate(key)` route.
- Selecting a full application closes the phone and opens its registered screen/legacy adapter. A floating PHONE button reopens the hub while playing. The phone close control hides the device and leaves the reopen button available.
- Profile now reads the live PlayerData summary (level, roster, weapons, skins and currencies) without inventing untracked combat statistics. Settings reads and saves the supported preference fields through SettingsService; actual volume/effect hooks still need integration with SoundGroups and gameplay VFX.
- Codes is an internal phone utility: its panel opens without closing the phone. The input calls CodeServer through a RemoteFunction; CodeService validates the catalog, expiration, per-player redemption ledger and currency/ticket rewards on the server. The catalog is intentionally empty until official codes and reward amounts are approved.
- Future physical Lobby terminals should call the same navigation route; the phone and screen modules do not need to be rebuilt for that change.
- Unregistered destinations show a development placeholder.
- The former shared sidebar and global header are disabled. Each destination owns its own visible panel; legacy Characters, Summon and Shop keep their existing interfaces. Physical Lobby terminals can open registered destinations through server-originated UI requests.

## Mission backend installation and integration

See [Missions/README.md](../Systems/Missions/README.md) for the exact server installation, required season timestamp, UTC reset policy, RemoteFunctions and trusted gameplay API. Add `MissionService`, `MissionServer`, `CodeService`, `CodeServer`, `SettingsService`, `SettingsServer`, `ProfileService` and `ProfileServer` under the existing `ServerScriptService > StellarServer` folder. The server API is not connected to gameplay events until match/gameplay controllers call it.

`PlayerData` now includes backward-compatible `MissionState` and `BattlePass` containers in the existing `StellarOdyssey_V4` profile. Do not create a second DataStore or PlayerData module.

## Protected legacy systems

Characters keeps its existing archive, model preview, weapons, stats, upgrades,
ascensions, Forte, Resonance Chain, Echoes and outfits.
Summon keeps its banner presentation, currency/ticket selection, pity,
guarantee, history, reveal sequence and server reward logic.
Shop is connected to navigation and now lists configured skins from CharacterSystemConfig. Skin purchases call the existing server-validated CharactersServer action; the catalog is currently empty and generic bundles/exchanges remain pending.

## Feature specifications

See [FEATURE_SPECS.md](FEATURE_SPECS.md) for the consolidated Lobby,
Enchantment, economy, Guild, Battle Pass, Dungeon, Raid, Index and Profile
requirements, including unresolved board conflicts.

## Studio validation

Use [TEST_PLAN.md](TEST_PLAN.md) to verify installation and behavior. Testing
must happen in a separate test experience/universe because the existing
PlayerData module uses a persistent DataStore and includes one-time development
migrations.


## Provisional R6 phone prop — isolated test only

`ReplicatedStorage/GachaLegendsUI/PhonePropFactory.luau` builds a temporary Gacha Legends smartphone and attaches it to an R6 character's `Right Arm`. It is **not yet integrated** into HomeScreen or Main and has **not been validated in Roblox Studio**.

For the isolated test only, add it as `ReplicatedStorage > GachaLegendsUI > PhonePropFactory` (ModuleScript). Confirm the prop appears, stays welded while moving, and has a usable screen/hand orientation before any UI integration. Its grip offset is provisional and must be tuned from an actual Studio test.

Do not add cinematic camera handling, movement locking or animation playback yet. Those are a later phase, after the prop passes and the three R6 animation assets (`Phone_Open`, `Phone_Idle`, `Phone_Close`) have been authored and published. See [PROJECT_STATUS.md](../PROJECT_STATUS.md) for the handoff checklist and current limitations.

## Remaining build order

1. Validate shared navigation, Home and legacy adapters in Studio.
2. Install and validate MissionService/MissionServer, then connect trusted gameplay event hooks and verify persistent Battle Pass progression without duplicating Characters.
3. Build Index, Events, Raids and remaining mode details.
4. Replace placeholder Battle Pass reward AssetKeys with approved item definitions and implement trusted reward grant adapters before enabling level reward claims.
5. Connect server-authoritative data and purchases only after their contracts
   and data ownership have been reviewed.

## Safety rules

- Server services remain authoritative for ownership, currencies, rewards,
  prices, upgrades and progression.
- Do not create a second PlayerData store or silently migrate the existing
  DataStore.
- Do not invent remotes, data fields, costs, rewards or asset IDs.
- Do not destroy other ScreenGuis or shared Lighting effects.
- Install and test one phase at a time in Roblox Studio.


## Cinematic visual pass — 2026-12-14

The shared theme now uses deep ocean/navy surfaces, resonant cyan highlights,
restrained warm-gold accents and brighter cool-white text. Reusable gradient
and accent-bar helpers are available through Components.

The visual pass updated Home, FeaturePage, Game Modes, Enchantment, Missions
and Battle Pass presentation. Characters and Summon keep their existing
screens, data flow, remotes, banner/reveal behavior and character actions;
their palettes were aligned with the shared cinematic direction. No gameplay
logic, purchase rules, reward claims, or server authority was changed by this
visual pass.

All changes are committed to main. They still require installation in Roblox
Studio and visual/responsive testing at desktop and mobile viewport sizes.


## Team screen — six-unit 3D formation preparation

The Team destination is a separate unit-equipment screen. Currency balances and
player EXP are not displayed inside this screen; those belong to the always-on
Tower Defense lobby HUD, which is a separate interface.

The formation has six unit slots. Each slot is ready to render a full 3D
character model through its own Roblox ViewportFrame. Until a model is supplied,
the slot falls back to the character portrait already registered in
`AssetCatalog`. The existing owned-unit selector remains available, and
equipment continues to use the existing `GetCharacterData` and
`CharacterAction` RemoteFunctions.

### 3D model library contract

Create this folder in Roblox Studio:

- `ReplicatedStorage > StellarOdyssey > CharacterModels` (Folder)

Place one Model inside it for every character that should have a 3D preview.
The Model's name must exactly match that character's key in
`AssetCatalog.CharacterInfo` and the owned-character data (for example,
`Kafka` or `Seele`). The preview clones the model locally into a
`WorldModel`, anchors its BaseParts, disables collisions, and automatically
frames its bounding box with a ViewportFrame camera. A PrimaryPart is not
required for the current static preview.

Use clean, complete character rigs with their accessories parented under the
Model. Do not put gameplay Scripts or LocalScripts inside the preview model.
The current prepared preview is static; idle animation playback, model-specific
camera offsets, and the final cinematic shared 3D stage can be added after the
actual rigs are imported and checked in Studio. No fake model assets or asset
IDs are included.

### Roblox Studio installation

- `ReplicatedStorage > GachaLegendsUI > Screens > TeamScreen` (ModuleScript)
- Replace `ReplicatedStorage > GachaLegendsUI > Config > NavigationConfig` (ModuleScript)
- Replace `StarterPlayer > StarterPlayerScripts > Main` (LocalScript)
- Replace `ServerScriptService > StellarServer > CharactersServer` (Script)
- Replace `ServerScriptService > StellarServer > PlayerData` (ModuleScript)
- Replace `ReplicatedStorage > GachaLegendsUI > Screens > HomeScreen` (ModuleScript)

The existing `StellarOdyssey` folder, `AssetCatalog`, character inventory,
and remotes are reused. Do not create duplicate remotes or another PlayerData
module. Install the server modules before testing Team equipment.
