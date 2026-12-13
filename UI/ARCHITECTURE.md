# Gacha Legends — clean installation architecture

This is the target hierarchy for a new Roblox Studio place. The game is being rebuilt from a clean place, while the approved Summon interface and its existing server logic are retained as a compatibility package. Everything else is built as modular systems.

## 1. Explorer hierarchy

```text
ReplicatedStorage
├── GachaLegendsUI (Folder)
│   ├── Theme (ModuleScript)
│   ├── Components (ModuleScript)
│   ├── ScreenRegistry (ModuleScript)
│   └── Screens (Folder)
│       ├── HomeScreen (ModuleScript)
│       ├── CharactersScreen (ModuleScript)
│       ├── SummonScreen (ModuleScript) [integration adapter, not a redesign]
│       ├── InventoryScreen (ModuleScript)
│       ├── ArmoryScreen (ModuleScript)
│       ├── ProgressionScreen (ModuleScript)
│       ├── GameModesScreen (ModuleScript)
│       ├── MissionsScreen (ModuleScript)
│       ├── GuildScreen (ModuleScript)
│       ├── ShopScreen (ModuleScript)
│       ├── IndexScreen (ModuleScript)
│       ├── BattlePassScreen (ModuleScript)
│       ├── ProfileScreen (ModuleScript)
│       └── SettingsScreen (ModuleScript)
│
├── GachaLegends (Folder)
│   ├── Shared (Folder)
│   │   ├── Config (Folder)
│   │   └── Utilities (Folder)
│   ├── Assets (Folder)
│   │   ├── UI (Folder)
│   │   ├── Characters (Folder)
│   │   ├── Weapons (Folder)
│   │   ├── Items (Folder)
│   │   └── Audio (Folder)
│   └── Remotes (Folder)
│       ├── Player (Folder)
│       ├── Characters (Folder)
│       ├── Inventory (Folder)
│       ├── Progression (Folder)
│       ├── Shop (Folder)
│       ├── Missions (Folder)
│       ├── Guild (Folder)
│       └── GameModes (Folder)
│
└── StellarOdyssey (Folder) [Summon compatibility package]
    ├── AssetCatalog (ModuleScript)
    ├── SummonConfig (ModuleScript)
    ├── UIController (ModuleScript)
    ├── SummonRequest (RemoteFunction) [created by SummonServer]
    ├── GetSummonData (RemoteFunction) [created by SummonServer]
    └── OpenSummon (RemoteEvent) [created by SummonServer]

ServerScriptService
├── GachaLegends (Folder)
│   ├── Bootstrap.server.lua (Script)
│   ├── Services (Folder)
│   │   ├── PlayerDataService (ModuleScript)
│   │   ├── CurrencyService (ModuleScript)
│   │   ├── CharacterService (ModuleScript)
│   │   ├── InventoryService (ModuleScript)
│   │   ├── WeaponService (ModuleScript)
│   │   ├── ProgressionService (ModuleScript)
│   │   ├── ShopService (ModuleScript)
│   │   ├── MissionService (ModuleScript)
│   │   ├── GuildService (ModuleScript)
│   │   └── GameModeService (ModuleScript)
│   └── Systems (Folder)
│       ├── Characters (Folder)
│       ├── Inventory (Folder)
│       ├── Progression (Folder)
│       ├── GameModes (Folder)
│       └── Social (Folder)
│
└── StellarServer (Folder) [retained Summon backend]
    ├── PlayerData (ModuleScript)
    ├── SummonServer (Script)
    └── GlobalBannerRotations (ModuleScript, if required by the delivered server version)

StarterPlayer
└── StarterPlayerScripts
    └── GachaLegendsUI (LocalScript)

StarterGui
└── SummonGui (ScreenGui)
    └── SummonClient (LocalScript) [keep the approved current client]

Workspace
└── Lobby (Folder)
    ├── Spawn (Folder)
    ├── Interactables (Folder)
    └── Portals (Folder)
```

## 2. First installation files

- `ReplicatedStorage/GachaLegendsUI/Theme` ← `UI/Theme.luau`
- `ReplicatedStorage/GachaLegendsUI/Components` ← `UI/Components.luau`
- `ReplicatedStorage/GachaLegendsUI/ScreenRegistry` ← `UI/ScreenRegistry.luau`
- `ReplicatedStorage/GachaLegendsUI/Screens/HomeScreen` ← `UI/Home/HomeScreen.luau`
- `StarterPlayer/StarterPlayerScripts/GachaLegendsUI` ← `UI/NavigationController.client.luau`

The Summon compatibility package will be installed from its existing source files, without redesigning the approved client. Its remotes are created by its server script; do not create duplicate remotes manually.

## 3. Summon preservation contract

The current Summon client expects `ReplicatedStorage.StellarOdyssey`, and its server expects `ServerScriptService.StellarServer.PlayerData`. The Summon config also requires the AssetCatalog from that same folder. Those paths are retained specifically to keep the approved Summon client and server working while the rest of the game is rebuilt.

The current Summon client includes eight banner categories/variants, character and weapon art, currency costs, rates, pity, featured guarantee, history, reveal and shop UI. Do not alter its layout or interaction flow during Home/navigation work. Improvements must be additive and reviewed against the current appearance.

## 4. Screen scope

- Characters: overview, 3D preview, weapons, Forte, Resonance Chain, Echoes, skins.
- Inventory/Armory: characters, weapons, materials, consumables, equipment.
- Progression: leveling, ascension, evolution, fusion and laboratory.
- Game modes: History, Raids, Legend, Infinite, Endless, Almighty, Dungeons, Chaos, O'Clock, Ranked/PvP and Events.
- Social/progression: missions, guild, Battle Pass, milestones, daily/weekly rewards.
- World/index: characters, enemies, maps, objects, codes, AFK and NPC interactions.
- Summon: retained as described above, with an adapter added only when the navigation integration is ready.

## 5. Data and security rules

1. The server remains authoritative for summon rewards, pity, prices, ownership, currencies and progression costs.
2. UI modules own presentation; server services own gameplay data.
3. Do not create a second PlayerData store or silently rename the existing Summon DataStore during the initial rebuild.
4. The Home wallet displays temporary dashes until it is connected to server-owned player data.
5. Create remotes only when a delivered server bootstrap defines them.
6. Test each phase in Roblox Studio before migrating the next system.
