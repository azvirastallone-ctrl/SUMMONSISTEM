# Summon — protected system and installation

Summon is an existing, approved interface and gameplay system. Its visual
presentation and summon flow are protected. Do not redesign or replace it.

## Roblox Studio hierarchy

```text
ReplicatedStorage
└── StellarOdyssey (Folder)
    ├── AssetCatalog (ModuleScript)                 <- ReplicatedStorage/StellarOdyssey/AssetCatalog.luau
    ├── SummonConfig (ModuleScript)                  <- ReplicatedStorage/StellarOdyssey/SummonConfig.luau
    └── UIController (ModuleScript)                 <- ReplicatedStorage/StellarOdyssey/UIController.luau

ServerScriptService
└── StellarServer (Folder)
    ├── PlayerData (ModuleScript)                   <- ServerScriptService/StellarServer/PlayerData.luau
    └── SummonServer (Script)                       <- ServerScriptService/StellarServer/SummonServer.server.luau

StarterGui
└── SummonGui (ScreenGui)
    └── SummonClient (LocalScript)                  <- StarterGui/SummonGui/SummonClient.client.luau
```

The server creates `SummonRequest`, `GetSummonData` and `OpenSummon` inside
`ReplicatedStorage.StellarOdyssey`. Do not create duplicate remotes.

The current SummonServer uses its own global featured-rotation logic and
DataStore. `ServerScriptService/StellarServer/GlobalBannerRotations.luau` is a
legacy reference module and is not a dependency of the current server. Do not
install it or run a second rotation writer.

## Shared navigation

The updated `UIController` exposes BindableEvents to open and close the
existing Summon screen. The navigation adapter only calls those events. The
existing screen remains responsible for its banners, payment selection, pity,
guarantees, history, reveals and results.

The ScreenGui DisplayOrder is set above the shared navigation so the existing
Summon screen remains visible over the shared shell. This is a layering change,
not a visual redesign.

## Data dependency

`SummonServer` requires `ServerScriptService.StellarServer.PlayerData`.
It must share the same ModuleScript and player data cache used by Characters.
Do not create a second PlayerData module or change the existing DataStore name.

## Protected functionality

Do not change banner configuration, costs, rates, pity, guarantee rules,
history, rotation, rollback behavior, result presentation or reveal animations
during navigation integration.

## Status

- Existing client/server/config: retained.
- Shared navigation bridge: added; requires Studio validation.
- Full UI and gameplay testing: not yet performed in Roblox Studio.
