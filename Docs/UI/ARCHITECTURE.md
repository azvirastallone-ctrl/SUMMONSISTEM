# Gacha Legends — architecture and integration contract

This document is the source of truth for the current UI architecture and the
planned integration of existing game systems. A planned module is not
implemented until its code and installation guide exist.

## 1. Shared UI installation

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
    │   └── FeaturePageConfig (ModuleScript)         <- ReplicatedStorage/GachaLegendsUI/Config/FeaturePageConfig.luau
    └── Screens (Folder)
        ├── HomeScreen (ModuleScript)               <- ReplicatedStorage/GachaLegendsUI/Screens/HomeScreen.luau
        ├── LegacyScreenAdapter (ModuleScript)      <- ReplicatedStorage/GachaLegendsUI/Screens/LegacyScreenAdapter.luau
        ├── GameModesScreen (ModuleScript)           <- ReplicatedStorage/GachaLegendsUI/Screens/GameModesScreen.luau
        ├── EnchantmentScreen (ModuleScript)         <- ReplicatedStorage/GachaLegendsUI/Screens/EnchantmentScreen.luau
        └── FeaturePageScreen (ModuleScript)         <- ReplicatedStorage/GachaLegendsUI/Screens/FeaturePageScreen.luau

StarterPlayer
└── StarterPlayerScripts
    └── Main (LocalScript)                          <- StarterPlayer/StarterPlayerScripts/Main.client.luau
```

Main creates `GachaLegendsGui` at runtime. Do not create a duplicate ScreenGui.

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
SummonServer and CharactersServer share the same PlayerData module and cache.

## 3. Navigation contract

- NavigationConfig defines destinations and labels.
- ScreenRegistry stores screen modules with `Open()` and `Close()`.
- Main creates the shared shell and routes navigation.
- LegacyScreenAdapter adapts existing ScreenGuis without rebuilding them.
- UIController.OpenPage routes server-approved Lobby terminal requests into Main.
- Characters, Summon and Shop open through StellarOdyssey.UIController events.
- Game Modes is the mode-elevator selection screen. It requests mode entry through
  a server RemoteFunction; the server validates the elevator interaction and
  either moves the player to a same-place destination part or uses
  TeleportService:TeleportAsync when a valid PlaceId is configured.
- Enchantment is a read-only trait reference and does not reroll or spend currency.
- Guild, Missions, Battle Pass, Index, Raids, Events, Profile and Settings use
  config-driven design/status pages; reward claims and data mutations remain disabled.
- LobbySystem opens registered screens through OpenScreen and UIController.OpenPage.

## 4. Ownership and no-duplicate rule

Characters is the single source of truth for the player's troop/character
collection and its character-specific progression. It already includes the
roster, weapon equipment, stats, upgrades and ascensions.

Do not create:
- A second troop Inventory screen or duplicate Inventory button.
- An Armory screen that repeats character weapons.
- A Progression screen that repeats character upgrades or ascensions.

The Lobby board mentions Beta troop equipment in the Armory. A separate Armory
may be designed later only for that distinct Beta equipment system, after its
data and server rules are defined. A separate general materials/items inventory
is not currently specified.

## 5. Protected systems

Characters retains its existing interface and server logic for overview,
weapons, stats, upgrades, ascensions, Forte, Resonance Chain, Echoes and outfits.
Summon retains its existing client, server, config, AssetCatalog, banner
logic, pity, guarantees, history and reveal flow.
Shop is connected to navigation, but its purchase catalog and server purchase
validation are not complete.

## 6. Planned feature modules

| Area | Planned screens |
| --- | --- |
| Social | Guild, missions, profile, Battle Pass, milestones |
| World | Game Modes, Raids, Events, Index, NPC interactions |
| Supporting | Codes, AFK, daily/weekly rewards, settings, notifications |
| Lobby | Enchantment, Beta equipment, sewing/skins and physical zone access |

These are scope definitions, not claims of completed gameplay logic.

## 7. Data and security rules

1. The server remains authoritative for summons, ownership, currencies, prices,
   rewards, upgrades, progression and purchases.
2. Do not create a second PlayerData store.
3. Do not silently change the existing `StellarOdyssey_V4` DataStore name.
4. Any new remotes must be documented with class, direction, payload and
   server-side validation before installation.
5. Client UI modules are presentation/controllers only.
6. Do not destroy other ScreenGuis, shared Lighting effects or unrelated objects.
7. Preserve existing character and summon visual flows until an adapter is tested.

## 8. Delivery process

1. Prepare and document files in GitHub.
2. Review exact Studio hierarchy and installation instructions.
3. Install one phase in Roblox Studio.
4. Run a test and capture Output errors or screenshots.
5. Fix and verify before proceeding to the next phase.

No script is considered Studio-tested unless the user has actually run it in
Roblox Studio and reported the result.
