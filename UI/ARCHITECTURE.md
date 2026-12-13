# Gacha Legends — architecture and integration contract

This document is the source of truth for the current UI architecture and the
planned integration of existing game systems. A planned folder is not considered
implemented until its scripts and installation guide exist.

## 1. Current UI installation

```text
ReplicatedStorage
└── GachaLegendsUI (Folder)
    ├── Theme (ModuleScript)                  <- UI/Theme.luau
    ├── Components (ModuleScript)             <- UI/Components.luau
    ├── ScreenRegistry (ModuleScript)         <- UI/ScreenRegistry.luau
    ├── Config (Folder)
    │   └── NavigationConfig (ModuleScript)   <- UI/Config/NavigationConfig.luau
    └── Screens (Folder)
        └── HomeScreen (ModuleScript)         <- UI/Screens/HomeScreen.luau

StarterPlayer
└── StarterPlayerScripts
    └── Main (LocalScript)                    <- UI/Main.client.luau
```

The Main LocalScript creates `GachaLegendsGui` at runtime. Do not create a
duplicate ScreenGui in StarterGui.

## 2. Protected legacy package — do not rename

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
    ├── GlobalBannerRotations (ModuleScript, if required by current server)
    └── CharactersServer (Script)
```

The exact remote creation behavior must be checked in the current server scripts
before installation. Do not manually create duplicate remotes if the server
creates them.

The existing Characters client is installed separately in its existing
CharactersGui ScreenGui. Its server uses StellarServer.PlayerData and the
StellarOdyssey asset/config modules. The existing Summon client and server are
also retained. Neither system is to be rewritten during the shared UI phase.

## 3. Navigation integration contract

- `NavigationConfig` defines all destinations and labels.
- `ScreenRegistry` stores screen modules with `Open()` and `Close()`.
- `Main.client.luau` creates the one shared shell and routes navigation.
- A screen is considered implemented only after its module is registered.
- An unregistered destination displays a development placeholder.
- The Home wallet is display-only until a server-owned currency API is designed.
- New screen modules must not create or destroy the shared ScreenGui.

## 4. Planned target modules

| Area | Planned screens |
| --- | --- |
| Characters | Overview, Weapon, Forte, Resonance Chain, Echoes, Outfits |
| Collection | Inventory, Armory, materials, consumables, accessories |
| Progression | Leveling, ascension, evolution, enchantment, laboratory |
| Social | Guild, missions, profile, Battle Pass, milestones |
| World | Game Modes, Raids, Events, Index, NPC interactions |
| Supporting | Codes, AFK, daily/weekly rewards, settings, notifications |

These are scope definitions, not claims of completed gameplay logic.

## 5. Data and security rules

1. The server remains authoritative for summons, ownership, currencies, prices,
   rewards, upgrades, progression and purchases.
2. Do not create a second PlayerData store.
3. Do not silently change the existing `StellarOdyssey_V4` DataStore name.
4. Any new remotes must be documented with class, direction, payload and
   server-side validation before installation.
5. Client UI modules are presentation/controllers only.
6. Do not destroy other ScreenGuis, shared Lighting effects or unrelated objects.
7. Preserve existing character and summon visual flows until an adapter is tested.

## 6. Delivery process

1. Prepare and document files in GitHub.
2. Review exact Studio hierarchy and install instructions.
3. Install one phase in Roblox Studio.
4. Run a test and capture Output errors or screenshots.
5. Fix and verify before proceeding to the next phase.

No script in this repository is considered Studio-tested unless the user has
actually run it in Roblox Studio and reported the result.
