# Gacha Legends — UI foundation

This folder contains the shared interface layer. The main controller owns one
ScreenGui, the global navigation and screen routing. Individual screens are
independent modules registered through ScreenRegistry.

## Current implementation status

| Module | Status |
| --- | --- |
| Theme | Implemented |
| Components | Implemented |
| ScreenRegistry | Implemented |
| NavigationConfig | Implemented |
| Main controller | Implemented; requires Roblox Studio validation |
| Home screen | Implemented; requires Roblox Studio validation |
| Characters adapter | Not implemented |
| Summon adapter | Not implemented; existing Summon package is protected |

## Exact Roblox Studio installation — current phase

Create these objects with the exact names and classes:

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
second ScreenGui manually.

## Navigation behavior

- Home is the only registered destination in this phase.
- Every other configured destination opens an explicit development placeholder.
- The sidebar becomes compact on narrower viewports.
- The header wallet is display-only and intentionally shows a dash until a
  server-authoritative currency source is connected.
- No rewards, purchases, currencies or player data are created by this UI layer.

## Protected legacy systems

Keep the existing `ReplicatedStorage.StellarOdyssey` package and its
dependencies intact. The current Characters scripts also depend on that package
and on `ServerScriptService.StellarServer.PlayerData`. Do not rename or replace
those paths during the navigation phase.

Summon remains visually and functionally protected. Its client, server, config,
AssetCatalog, remotes and banner behavior must not be rewritten as part of this
phase. A separate adapter will be designed only after the existing launch/close
flow has been inspected.

## Legacy duplicate files

`UI/Home/HomeScreen.luau` and `UI/NavigationController.client.luau` are
superseded by the canonical files listed above and must not be installed.
`UI/UIController.luau` is a separate compatibility module used by existing
legacy screens; do not confuse it with the new main navigation controller.

## Build order

1. Shared navigation and Home.
2. Characters adapter and screen integration, preserving its existing server logic.
3. Summon adapter, preserving the approved visual design and existing gameplay logic.
4. Inventory, Armory and Progression.
5. Lobby, Social, Guild, Missions and Battle Pass.
6. Index, Game Modes, Events, Raids and supporting pages.

## Safety rules

- Server services remain authoritative for ownership, currencies, rewards, prices,
  upgrades and progression.
- Do not create a second PlayerData store or silently migrate the existing DataStore.
- Do not invent remotes, data fields, costs, rewards or asset IDs.
- Do not destroy other ScreenGuis or shared Lighting effects.
- Install and test one phase at a time in Roblox Studio before continuing.
