# Characters — instalación y dependencias

El sistema existente de personajes se conserva. Su interfaz y lógica de
servidor no deben reemplazarse por una pantalla nueva.

## Roblox Studio hierarchy

```text
ReplicatedStorage
└── StellarOdyssey (Folder)
    ├── AssetCatalog (ModuleScript)                 <- Assets/AssetCatalog.luau
    ├── CharacterSystemConfig (ModuleScript)        <- Characters/CharacterSystemConfig.luau
    └── UIController (ModuleScript)                 <- UI/UIController.luau

ServerScriptService
└── StellarServer (Folder)
    ├── PlayerData (ModuleScript)                   <- PlayerData/PlayerData.luau
    └── CharactersServer (Script)                   <- Characters/CharactersServer.luau

StarterGui
└── CharactersGui (ScreenGui)
    └── CharactersClient (LocalScript)              <- Characters/CharactersClient.luau
```

The Characters server creates `GetCharacterData` and `CharacterAction`
inside `ReplicatedStorage.StellarOdyssey`. Do not create duplicate remotes.

## Shared navigation

The updated `UIController` exposes open/close BindableEvents. The Characters
client listens to these events so the shared Gacha Legends navigation can open
and close the existing archive. The character screen remains its own ScreenGui
and retains its current visual design and sections.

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
