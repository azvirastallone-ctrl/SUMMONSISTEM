# Gacha Legends — UI foundation

The shared interface layer owns one ScreenGui, global navigation and routing.
Each screen is an independent ModuleScript registered through ScreenRegistry.

## Current implementation status

| Module | Status |
| --- | --- |
| Theme, Components, ScreenRegistry | Implemented |
| NavigationConfig and Main controller | Implemented; requires Studio validation |
| Home | Implemented; requires Studio validation |
| LegacyScreenAdapter | Implemented |
| Characters, Summon and Shop bridges | Connected additively; require Studio validation |
| Inventory | Read-only screen connected to existing GetCharacterData |
| Armory | Read-only weapon collection connected to existing GetCharacterData |
| Progression | Read-only overview connected to existing GetCharacterData |
| Game Modes | Mode directory and design notes; no matchmaking |
| Enchantment | Read-only trait catalogue; no reroll service |
| Missions, Battle Pass, Guild, Index, Raids, Events, Profile, Settings | Not implemented |

## Exact Roblox Studio installation — shared UI

Create these objects with the exact names and classes:

```text
ReplicatedStorage
└── GachaLegendsUI (Folder)
    ├── Theme (ModuleScript)                       <- UI/Theme.luau
    ├── Components (ModuleScript)                  <- UI/Components.luau
    ├── ScreenRegistry (ModuleScript)              <- UI/ScreenRegistry.luau
    ├── Config (Folder)
    │   ├── NavigationConfig (ModuleScript)        <- UI/Config/NavigationConfig.luau
    │   ├── GameModeConfig (ModuleScript)           <- UI/Config/GameModeConfig.luau
    │   └── TraitCatalog (ModuleScript)             <- UI/Config/TraitCatalog.luau
    ├── Shared (Folder)
    │   ├── Formatters (ModuleScript)               <- UI/Shared/Formatters.luau
    │   └── ArchiveDataClient (ModuleScript)        <- UI/Shared/ArchiveDataClient.luau
    └── Screens (Folder)
        ├── HomeScreen (ModuleScript)               <- UI/Screens/HomeScreen.luau
        ├── LegacyScreenAdapter (ModuleScript)      <- UI/Screens/LegacyScreenAdapter.luau
        ├── InventoryScreen (ModuleScript)          <- UI/Screens/InventoryScreen.luau
        ├── ArmoryScreen (ModuleScript)             <- UI/Screens/ArmoryScreen.luau
        ├── ProgressionScreen (ModuleScript)        <- UI/Screens/ProgressionScreen.luau
        ├── GameModesScreen (ModuleScript)           <- UI/Screens/GameModesScreen.luau
        └── EnchantmentScreen (ModuleScript)         <- UI/Screens/EnchantmentScreen.luau

StarterPlayer
└── StarterPlayerScripts
    └── Main (LocalScript)                          <- UI/Main.client.luau
```

Main creates `GachaLegendsGui` at runtime. Do not create a duplicate ScreenGui.

## Exact legacy compatibility installation

```text
ReplicatedStorage
└── StellarOdyssey (Folder)
    ├── AssetCatalog (ModuleScript)                 <- Assets/AssetCatalog.luau
    ├── CharacterSystemConfig (ModuleScript)        <- Characters/CharacterSystemConfig.luau
    ├── SummonConfig (ModuleScript)                  <- Summon/SummonConfig.luau
    └── UIController (ModuleScript)                 <- UI/UIController.luau

ServerScriptService
└── StellarServer (Folder)
    ├── PlayerData (ModuleScript)                   <- PlayerData/PlayerData.luau
    ├── SummonServer (Script)                       <- Summon/SummonServer.luau
    ├── CharactersServer (Script)                   <- Characters/CharactersServer.luau
    └── SkinGrantService (ModuleScript)             <- Shop/SkinGrantService.luau

StarterGui
├── CharactersGui (ScreenGui)
│   └── CharactersClient (LocalScript)              <- Characters/CharactersClient.luau
├── SummonGui (ScreenGui)
│   └── SummonClient (LocalScript)                  <- Summon/SummonClient.luau
└── ShopGui (ScreenGui)
    └── ShopClient (LocalScript)                    <- Shop/ShopClient.luau
```

The server scripts create their own RemoteFunctions/RemoteEvents. Do not create
duplicates. SummonServer and CharactersServer must share the same
`StellarServer.PlayerData` ModuleScript.

## Screen data contracts

Inventory, Armory and Progression use the existing
`StellarOdyssey.GetCharacterData` RemoteFunction, created by CharactersServer.
ArchiveDataClient calls it read-only and caches the response briefly.

- Inventory reads `Inventory` and `Currencies`.
- Armory reads `Weapons`, `WeaponProgress` and `EquippedWeapons`.
- Progression reads `Characters`, `Weapons` and `WeaponProgress`.
- These screens do not grant items, equip weapons, spend currency or upgrade
  anything. Those actions remain with existing server-validated systems.
- If CharactersServer is not installed or player data is not loaded, the screen
  displays an unavailable state instead of fabricating values.
- Game Modes is a directory only; it does not start a match or teleport.
- Enchantment displays the current-board Oro/350-pity notes and labels the
  legacy trait-effect list as unconfirmed; it does not reroll, spend currency
  or assign traits.

The current SummonServer contains its own global featured-rotation logic.
Do not install `Summon/GlobalBannerRotations.luau` unless the exact server
version being installed explicitly requires it.

## Navigation behavior

- Characters, Summon and Shop use adapters that call the existing
  `StellarOdyssey.UIController` BindableEvents.
- Other registered screens are independent modules.
- Unregistered destinations show a development placeholder.
- The sidebar becomes compact on narrower viewports.
- The header wallet is display-only until a server-authoritative currency
  source is connected.

## Protected legacy systems

Characters keeps its existing archive, model preview, weapon, Forte,
Resonance Chain, Echoes, outfits and progression implementation.
Summon keeps its banner presentation, currency/ticket selection, pity,
guarantee, history, reveal sequence and server reward logic.
Shop is connected to navigation, but its purchase catalog and server purchase
validation remain pending.

## Feature specifications

See [FEATURE_SPECS.md](FEATURE_SPECS.md) for the consolidated Lobby,
Enchantment, economy, Guild, Battle Pass, Dungeon, Raid, Index and Profile
requirements, including unresolved board conflicts.

## Studio validation

Use [TEST_PLAN.md](TEST_PLAN.md) to verify installation and behavior. Testing
must happen in a separate test experience/universe because the existing
PlayerData module uses a persistent DataStore and includes one-time development
migrations.

## Remaining build order

1. Validate shared navigation, Home and legacy adapters in Studio.
2. Validate Inventory, Armory and Progression against live test data.
3. Build Missions, Battle Pass, Guild and Profile.
4. Build Index, Raids, Events and remaining mode details.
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
