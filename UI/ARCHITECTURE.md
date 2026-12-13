# Gacha Legends — architecture and integration contract

This document is the source of truth for the current UI architecture and the
planned integration of existing game systems. A planned folder is not
implemented until its scripts and installation guide exist.

## 1. Shared UI installation

```text
ReplicatedStorage
└── GachaLegendsUI (Folder)
    ├── Theme (ModuleScript)                       <- UI/Theme.luau
    ├── Components (ModuleScript)                  <- UI/Components.luau
    ├── ScreenRegistry (ModuleScript)              <- UI/ScreenRegistry.luau
    ├── Config (Folder)
    │   └── NavigationConfig (ModuleScript)        <- UI/Config/NavigationConfig.luau
    └── Screens (Folder)
        ├── HomeScreen (ModuleScript)               <- UI/Screens/HomeScreen.luau
        └── LegacyScreenAdapter (ModuleScript)      <- UI/Screens/LegacyScreenAdapter.luau

StarterPlayer
└── StarterPlayerScripts
    └── Main (LocalScript)                          <- UI/Main.client.luau
```

The Main LocalScript creates `GachaLegendsGui` at runtime. Do not create a
duplicate ScreenGui in StarterGui.

## 2. Retained legacy package

```text
ReplicatedStorage
└── StellarOdyssey
    ├── AssetCatalog (ModuleScript)
    ├── CharacterSystemConfig (ModuleScript)
    ├── SummonConfig (ModuleScript)
    ├── UIController (ModuleScript)
    ├── GetSummonData (RemoteFunction; created by SummonServer)
    ├── SummonRequest (RemoteFunction; created by SummonServer)
    ├── OpenSummon (RemoteEvent; created by SummonServer)
    ├── GetCharacterData (RemoteFunction; created by CharactersServer)
    └── CharacterAction (RemoteFunction; created by CharactersServer)

ServerScriptService
└── StellarServer
    ├── PlayerData (ModuleScript)
    ├── SummonServer (Script)
    ├── CharactersServer (Script)
    └── SkinGrantService (ModuleScript)

StarterGui
├── CharactersGui (ScreenGui) > CharactersClient (LocalScript)
├── SummonGui (ScreenGui) > SummonClient (LocalScript)
└── ShopGui (ScreenGui) > ShopClient (LocalScript)
```

The server scripts create their own remotes. Do not manually create duplicates.
The existing Summon and Characters server scripts must share the same
`StellarServer.PlayerData` module and its existing DataStore.

## 3. Shared navigation contract

- `NavigationConfig` defines destinations and labels.
- `ScreenRegistry` stores screen modules with `Open()` and `Close()`.
- `Main.client.luau` creates the shared shell and routes navigation.
- `LegacyScreenAdapter` adapts existing ScreenGuis without rebuilding them.
- Characters, Summon and Shop are opened through the retained
  `StellarOdyssey.UIController` BindableEvents.
- A destination without a registered module displays a development placeholder.
- The Home wallet remains display-only until a server-owned currency API exists.
- New screen modules must not create or destroy the shared ScreenGui.

## 4. Protected systems

### Characters

The existing Characters client and server are retained. The client still owns
its archive, 3D preview, weapons, Forte, Resonance Chain, Echoes and outfits.
The server continues to validate character data, equipment and progression.
Only additive open/close events were added for shared navigation.

### Summon

The existing Summon client, server, config and AssetCatalog are retained.
Navigation opens the existing screen; it does not rebuild the banner UI or
change the summon gameplay flow. The close control reports when the player
closes the screen so navigation can return to Home.

### Shop

The existing Shop client is connected to navigation. Its purchase catalog and
server-side purchase flow are not complete and must not be treated as active.

## 5. Planned target modules

| Area | Planned screens |
| --- | --- |
| Characters | Overview, Weapon, Forte, Resonance Chain, Echoes, Outfits |
| Collection | Inventory, Armory, materials, consumables, accessories |
| Progression | Leveling, ascension, evolution, enchantment, laboratory |
| Social | Guild, missions, profile, Battle Pass, milestones |
| World | Game Modes, Raids, Events, Index, NPC interactions |
| Supporting | Codes, AFK, daily/weekly rewards, settings, notifications |

These are scope definitions, not claims of completed gameplay logic.

## 6. Data and security rules

1. The server remains authoritative for summons, ownership, currencies, prices,
   rewards, upgrades, progression and purchases.
2. Do not create a second PlayerData store.
3. Do not silently change the existing `StellarOdyssey_V4` DataStore name.
4. Any new remotes must be documented with class, direction, payload and
   server-side validation before installation.
5. Client UI modules are presentation/controllers only.
6. Do not destroy other ScreenGuis, shared Lighting effects or unrelated objects.
7. Preserve existing character and summon visual flows until an adapter is tested.

## 7. Delivery process

1. Prepare and document files in GitHub.
2. Review exact Studio hierarchy and installation instructions.
3. Install one phase in Roblox Studio.
4. Run a test and capture Output errors or screenshots.
5. Fix and verify before proceeding to the next phase.

No script in this repository is considered Studio-tested unless the user has
actually run it in Roblox Studio and reported the result.
