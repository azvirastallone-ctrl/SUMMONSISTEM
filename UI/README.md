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
| LegacyScreenAdapter | Implemented |
| Characters navigation bridge | Connected additively; requires Studio validation |
| Summon navigation bridge | Connected additively; visual/gameplay code preserved |
| Shop navigation bridge | Connected additively; purchases remain unimplemented |
| Inventory, Armory, Progression and other new screens | Not implemented |

## Exact Roblox Studio installation — shared UI

Create these objects with the exact names and classes:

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
second ScreenGui manually.

## Exact legacy compatibility installation

These objects are required for the existing Characters, Summon and Shop
interfaces to open through the shared navigation.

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

The server scripts create their own RemoteFunctions/RemoteEvents. Do not
manually create duplicates. `SummonServer` and `CharactersServer` must share
the same `StellarServer.PlayerData` ModuleScript.

The current `SummonServer` contains its own global featured-rotation logic.
Do not install `Summon/GlobalBannerRotations.luau` unless the exact server
version being installed explicitly requires it.

## Navigation behavior

- Home is a new screen built for the shared UI.
- Characters, Summon and Shop use adapters that call the existing
  `StellarOdyssey.UIController` BindableEvents.
- The existing full-screen interfaces render above the shared shell.
- Closing one of those interfaces returns the shared navigation to Home.
- Other configured destinations show an explicit development placeholder.
- The sidebar becomes compact on narrower viewports.
- The header wallet is display-only and intentionally shows a dash until a
  server-authoritative currency source is connected.

## Protected legacy systems

### Characters

The existing character archive remains responsible for its own interface and
its existing server endpoints. The navigation integration only opens and closes
that archive through `UIController`. Do not replace its overview, weapon,
Forte, Resonance Chain, Echoes, outfits, model preview or progression code.

### Summon

Summon remains visually and functionally protected. Its banner presentation,
currency/ticket selection, pity, guarantee, history, reveal sequence and
server reward logic must not be rewritten as part of navigation work. The
adapter opens and closes the existing screen through `UIController`.

### Shop

The existing Shop screen can be opened from shared navigation. Its purchase
catalog and server purchase validation are still pending; do not present
placeholder products as purchasable items.

## Legacy duplicate files

The old duplicate Home and navigation bootstrap files have been removed.
`UI/UIController.luau` is the compatibility bridge for the retained
StellarOdyssey interfaces; it is not the main navigation controller.

## Remaining build order

1. Validate shared navigation, Home and legacy adapters in Studio.
2. Build Inventory, Armory and Progression.
3. Build Enchantment and the remaining character-related extensions.
4. Build Lobby, Social, Guild, Missions and Battle Pass.
5. Build Index, Game Modes, Raids, Events and supporting pages.
6. Connect server-authoritative data and purchases only after their contracts
   and data ownership have been reviewed.

## Safety rules

- Server services remain authoritative for ownership, currencies, rewards,
  prices, upgrades and progression.
- Do not create a second PlayerData store or silently migrate the existing
  DataStore.
- Do not invent remotes, data fields, costs, rewards or asset IDs.
- Do not destroy other ScreenGuis or shared Lighting effects.
- Install and test one phase at a time in Roblox Studio.
