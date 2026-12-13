# Gacha Legends — architecture and integration contract

This document is the source of truth for the current UI architecture and the
planned integration of existing game systems. A planned module is not
implemented until its code and installation guide exist.

## 1. Shared UI installation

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

## 3. Shared navigation contract

- NavigationConfig defines destinations and labels.
- ScreenRegistry stores screen modules with `Open()` and `Close()`.
- Main creates the shared shell and routes navigation.
- LegacyScreenAdapter adapts existing ScreenGuis without rebuilding them.
- Characters, Summon and Shop open through StellarOdyssey.UIController events.
- Inventory, Armory and Progression are read-only modules using the existing
  GetCharacterData RemoteFunction through ArchiveDataClient.
- GameModes is a design directory; it does not start matches.
- Enchantment is a read-only trait catalogue; it does not reroll or spend currency.
- A destination without a registered module displays a development placeholder.
- The Home wallet remains display-only until a server-owned currency API exists.

## 4. Read-only data contract

The existing CharactersServer builds a sanitized client snapshot. The shared
ArchiveDataClient reads that snapshot; it does not create a new remote or
write to PlayerData.

| Screen | Fields read |
| --- | --- |
| Inventory | Inventory, Currencies |
| Armory | Weapons, WeaponProgress, EquippedWeapons |
| Progression | Characters, Weapons, WeaponProgress |

All purchases, equipment changes, rewards and upgrades remain server-validated
through their existing systems. The new screens do not mutate ownership or
currency.

## 5. Protected systems

Characters retains its existing interface and server logic for overview,
weapons, Forte, Resonance Chain, Echoes, outfits and progression.
Summon retains its existing client, server, config, AssetCatalog, banner
logic, pity, guarantees, history and reveal flow.
Shop is connected to navigation, but its purchase catalog and server purchase
validation are not complete.

## 6. Planned target modules

| Area | Planned screens |
| --- | --- |
| Collection | Inventory, Armory, materials, consumables, accessories |
| Progression | Leveling, ascension, evolution, enchantment, laboratory |
| Social | Guild, missions, profile, Battle Pass, milestones |
| World | Game Modes, Raids, Events, Index, NPC interactions |
| Supporting | Codes, AFK, daily/weekly rewards, settings, notifications |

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
