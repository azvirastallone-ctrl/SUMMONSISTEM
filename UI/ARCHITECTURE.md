# Gacha Legends — clean installation architecture

This is the target hierarchy for a new Roblox Studio place. It describes the planned structure; systems are implemented and installed phase by phase.

## Roblox Studio Explorer

```text
ReplicatedStorage
└── GachaLegendsUI (Folder)
    ├── Theme (ModuleScript)
    ├── Components (ModuleScript)
    ├── ScreenRegistry (ModuleScript)
    └── Screens (Folder)
        ├── HomeScreen (ModuleScript)
        ├── CharactersScreen (ModuleScript)
        ├── SummonScreen (ModuleScript)
        ├── InventoryScreen (ModuleScript)
        ├── ArmoryScreen (ModuleScript)
        ├── ProgressionScreen (ModuleScript)
        ├── GameModesScreen (ModuleScript)
        ├── MissionsScreen (ModuleScript)
        ├── GuildScreen (ModuleScript)
        ├── ShopScreen (ModuleScript)
        ├── IndexScreen (ModuleScript)
        ├── BattlePassScreen (ModuleScript)
        ├── ProfileScreen (ModuleScript)
        └── SettingsScreen (ModuleScript)

ReplicatedStorage
└── GachaLegends (Folder)
    ├── Shared (Folder)
    │   ├── Config (Folder)
    │   └── Utilities (Folder)
    ├── Assets (Folder)
    │   ├── UI (Folder)
    │   ├── Characters (Folder)
    │   ├── Weapons (Folder)
    │   ├── Items (Folder)
    │   └── Audio (Folder)
    └── Remotes (Folder)
        ├── Player (Folder)
        ├── Summon (Folder)
        ├── Characters (Folder)
        ├── Inventory (Folder)
        ├── Progression (Folder)
        └── Social (Folder)

ServerScriptService
└── GachaLegends (Folder)
    ├── Bootstrap.server.lua (Script)
    ├── Services (Folder)
    │   ├── PlayerDataService (ModuleScript)
    │   ├── CurrencyService (ModuleScript)
    │   ├── SummonService (ModuleScript)
    │   ├── CharacterService (ModuleScript)
    │   ├── InventoryService (ModuleScript)
    │   ├── WeaponService (ModuleScript)
    │   ├── ProgressionService (ModuleScript)
    │   ├── ShopService (ModuleScript)
    │   ├── MissionService (ModuleScript)
    │   ├── GuildService (ModuleScript)
    │   └── GameModeService (ModuleScript)
    └── Systems (Folder)
        ├── Summon (Folder)
        ├── Characters (Folder)
        ├── Inventory (Folder)
        ├── Progression (Folder)
        ├── GameModes (Folder)
        └── Social (Folder)

StarterPlayer
└── StarterPlayerScripts
    └── GachaLegendsUI (LocalScript)

Workspace
└── Lobby (Folder)
    ├── Spawn (Folder)
    ├── Interactables (Folder)
    └── Portals (Folder)
```

## Initial UI delivery

Install these exact files:

- `ReplicatedStorage/GachaLegendsUI/Theme` ← `UI/Theme.luau`
- `ReplicatedStorage/GachaLegendsUI/Components` ← `UI/Components.luau`
- `ReplicatedStorage/GachaLegendsUI/ScreenRegistry` ← `UI/ScreenRegistry.luau`
- `ReplicatedStorage/GachaLegendsUI/Screens/HomeScreen` ← `UI/Home/HomeScreen.luau`
- `StarterPlayer/StarterPlayerScripts/GachaLegendsUI` ← `UI/NavigationController.client.luau`

The wallet currently displays `--` because it is not yet connected to server-owned player data. Navigation entries without a registered screen intentionally warn instead of pretending the screen is implemented.

## Screen scope

- Characters: overview, 3D preview, weapons, Forte, Resonance Chain, Echoes, skins.
- Summon: preserve the approved current layout and interactions; improve only without changing its identity.
- Inventory/Armory: characters, weapons, materials, consumables, equipment.
- Progression: leveling, ascension, evolution, fusion and laboratory.
- Game modes: History, Raids, Legend, Infinite, Endless, Almighty, Dungeons, Chaos, O'Clock, Ranked/PvP and Events.
- Social/progression: missions, guild, Battle Pass, milestones, daily/weekly rewards.
- World/index: characters, enemies, maps, objects, codes, AFK and NPC interactions.

## Safety rules

1. Never let the client decide summon rewards, pity, prices, ownership or progression costs.
2. Create remotes only when a delivered server bootstrap defines them.
3. UI modules own presentation; server services own authoritative data.
4. Summon remains visually unchanged during the Home/navigation phase.
5. Test each phase in Roblox Studio before migrating the next screen.