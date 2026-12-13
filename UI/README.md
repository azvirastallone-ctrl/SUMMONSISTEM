# Gacha Legends — UI foundation

The new interface layer is built from zero. It owns the shared visual shell, navigation,
and new screens. Existing summon gameplay and its visual design are treated as a
protected module until a deliberate integration pass.

## Roblox Studio hierarchy — first phase

Create these objects exactly:

```text
ReplicatedStorage
└── GachaLegendsUI (Folder)
    ├── Theme (ModuleScript)                         <- UI/Theme.luau
    ├── Components (ModuleScript)                    <- UI/Components.luau
    ├── ScreenRegistry (ModuleScript)                <- UI/ScreenRegistry.luau
    ├── Config (Folder)
    │   └── NavigationConfig (ModuleScript)          <- UI/Config/NavigationConfig.luau
    └── Screens (Folder)
        └── HomeScreen (ModuleScript)                 <- UI/Screens/HomeScreen.luau

StarterPlayer
└── StarterPlayerScripts
    └── Main (LocalScript)                            <- UI/Main.client.luau
```

Keep the existing summon dependencies in their own protected location. The current
summon scripts expect `ReplicatedStorage.StellarOdyssey`; do not rename that folder.

## First phase included

- Shared dark/silver theme with restrained warm-gold accents.
- Central navigation configuration and screen registry.
- Global header, currency placeholder, navigation rail, and content area.
- First Home screen with a featured panel and quick-access cards.
- Unbuilt destinations show a development placeholder instead of pretending
  gameplay systems already exist.

## Planned complete hierarchy

```text
ReplicatedStorage
├── GachaLegendsUI
│   ├── Theme
│   ├── Components
│   ├── ScreenRegistry
│   ├── Config
│   │   ├── NavigationConfig
│   │   ├── GameModeConfig
│   │   └── UIAssetConfig
│   ├── Shared
│   │   ├── Formatters
│   │   ├── Signal
│   │   └── ViewportController
│   └── Screens
│       ├── HomeScreen
│       ├── Characters
│       ├── SummonAdapter
│       ├── Inventory
│       ├── Armory
│       ├── Progression
│       ├── Enchantment
│       ├── Shop
│       ├── Guild
│       ├── Missions
│       ├── Index
│       ├── BattlePass
│       ├── GameModes
│       ├── Profile
│       └── Settings

ReplicatedStorage
└── GachaLegendsData
    ├── Remotes
    ├── Shared
    └── Config

ServerScriptService
└── GachaLegendsServer
    ├── Bootstrap.server
    ├── Services
    │   ├── PlayerDataService
    │   ├── CharacterService
    │   ├── InventoryService
    │   ├── WeaponService
    │   ├── ProgressionService
    │   ├── MissionService
    │   ├── BattlePassService
    │   ├── GuildService
    │   └── GameModeService
    └── Systems
        ├── Rewards
        ├── Codes
        └── DailyWeekly

StarterPlayer
└── StarterPlayerScripts
    └── GachaLegendsClient
        ├── Main
        ├── Controllers
        │   ├── NavigationController
        │   ├── CurrencyController
        │   ├── NotificationController
        │   └── AudioController
        └── Screens

StarterGui
└── GachaLegendsGui
    └── (created by Main at runtime; do not create a duplicate ScreenGui)

Workspace
└── Lobby
    ├── Spawn
    ├── SummonPart
    ├── ModePortals
    └── NPCs
```

This is the target architecture, not a claim that every module has already been
implemented. We will add modules in phases and update this guide as they are created.

## Summon preservation rule

Summon remains visually faithful to the approved design. Its banner presentation,
reveal flow, pity/history panels, currency controls, and animations are protected.
Improvements must be additive and tested independently. Keep its existing
`StellarOdyssey` dependencies intact until the adapter is ready.

## Build order

1. Home and shared navigation.
2. Characters, built from zero, with a 3D character viewport and dedicated sections.
3. Summon adapter: preserve the approved summon UI and connect it to shared navigation.
4. Inventory, Armory, and Progression.
5. Lobby, Social, Guild, Missions, and Battle Pass.
6. Index, Game Modes, secondary pages, and supporting systems.

## Safety rules

- Do not invent remotes, currencies, rewards, or saved-data fields.
- Server validates all purchases, rewards, upgrades, and progression.
- Client screens are presentation/controllers only.
- Do not destroy other ScreenGuis or shared Lighting effects when changing screens.
- Add asset IDs only when the user provides or approves them.
- Test one screen at a time in Roblox Studio before migrating the next system.
