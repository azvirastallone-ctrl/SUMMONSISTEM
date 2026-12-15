# Characters — instalación y dependencias

El sistema existente de personajes se conserva. Su interfaz y lógica de
servidor no deben reemplazarse por una pantalla nueva.

## Roblox Studio hierarchy

```text
ReplicatedStorage
└── StellarOdyssey (Folder)
    ├── AssetCatalog (ModuleScript)                 <- ReplicatedStorage/StellarOdyssey/AssetCatalog.luau
    ├── CharacterSystemConfig (ModuleScript)        <- ReplicatedStorage/StellarOdyssey/CharacterSystemConfig.luau
    └── UIController (ModuleScript)                 <- ReplicatedStorage/StellarOdyssey/UIController.luau

ServerScriptService
└── StellarServer (Folder)
    ├── PlayerData (ModuleScript)                   <- ServerScriptService/StellarServer/PlayerData.luau
    └── CharactersServer (Script)                   <- ServerScriptService/StellarServer/CharactersServer.server.luau

StarterGui
└── CharactersGui (ScreenGui)
    └── CharactersClient (LocalScript)              <- StarterGui/CharactersGui/CharactersClient.client.luau
```

The Characters server creates `GetCharacterData` and `CharacterAction`
inside `ReplicatedStorage.StellarOdyssey`. Do not create duplicate remotes.

The interface may be redesigned from scratch. Preserve the current data/action
contracts and all character sections. The target layout has a central 3D
character stage, inspired by Wuthering Waves. See [REDESIGN_SPEC.md](REDESIGN_SPEC.md).

## Shared navigation

The updated `UIController` exposes open/close BindableEvents. The Characters
client listens to these events so the shared Gacha Legends navigation can open
and close the existing archive. The character screen remains its own ScreenGui. Its visual design can be
replaced, but its sections and all existing character functionality must remain.

The standalone launcher is disabled at startup to avoid a duplicate floating
button when the shared navigation is installed. The C key remains as a fallback
entry point.

## Data dependency

`CharactersServer` requires `ServerScriptService.StellarServer.PlayerData`.
It must use the same PlayerData ModuleScript as Summon. Do not create a second
DataStore or rename `StellarOdyssey_V4`.

## Protected functionality

Keep the existing overview, weapon equipment, Forte progression, Resonance
Chain, Echoes, outfits, character stats, level/ascension actions and server
validation. The navigation changes only add an open/close bridge.

## Status

- Existing client/server: retained.
- Shared navigation bridge: added; requires Studio validation.
- Full UI and gameplay testing: not yet performed in Roblox Studio.
- 3D ViewportFrame pipeline exists; actual rigs are not included in the repository.
- Add ReplicatedStorage.StellarOdyssey.CharacterModels before enabling the 3D presentation.
