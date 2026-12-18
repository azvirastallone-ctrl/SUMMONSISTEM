# Gacha Legends — estructura oficial de Roblox Studio

**Repositorio:** `azvirastallone-ctrl/SUMMONSISTEM`  
**Rama base:** `main`

Este repositorio usa nombres de carpetas iguales a los servicios de Roblox Studio. Cada archivo de código se encuentra bajo el servicio donde debe instalarse. Los archivos dentro de `Docs/` son documentación y no se copian a Studio.

## 1. ReplicatedStorage

```text
ReplicatedStorage
├── GachaLegendsUI (Folder)
│   ├── Assets (Folder)
│   │   └── References (Folder)
│   │       └── HWgwBE_aQAEGVzM (1).jpeg
│   ├── Theme (ModuleScript)
│   ├── Components (ModuleScript)
│   ├── ScreenRegistry (ModuleScript)
│   ├── PhonePropFactory (ModuleScript; provisional)
│   ├── Config (Folder)
│   │   ├── BattlePassConfig
│   │   ├── FeaturePageConfig
│   │   ├── GameModeConfig
│   │   ├── MissionConfig
│   │   ├── CodeConfig
│   │   ├── NavigationConfig
│   │   └── TraitCatalog
│   └── Screens (Folder)
│       ├── BattlePassScreen
│       ├── EnchantmentScreen
│       ├── FeaturePageScreen
│       ├── GameModesScreen
│       ├── HomeScreen
│       ├── LegacyScreenAdapter
│       ├── MissionsScreen
│       ├── ProfileScreen
│       ├── SettingsScreen
│       └── TeamScreen
├── StellarOdyssey (Folder; NO RENOMBRAR)
│   ├── AssetCatalog (ModuleScript)
│   ├── CharacterSystemConfig (ModuleScript)
│   ├── SummonConfig (ModuleScript)
│   └── UIController (ModuleScript)
├── LobbySystem (Folder)
│   └── LobbyConfig (ModuleScript)
└── GachaLegendsGame (Folder)
    └── Config (Folder)
        └── MatchConfig (ModuleScript)
```

Los módulos dentro de `StellarOdyssey` conservan el nombre y la ruta que esperan los sistemas existentes. Los RemoteEvents y RemoteFunctions se crean por los scripts de servidor cuando corresponde; no crear duplicados. La rotación global está implementada dentro de `SummonServer`; no se instala un módulo de rotación adicional.

## 2. ServerScriptService

```text
ServerScriptService
├── StellarServer (Folder)
│   ├── PlayerData (ModuleScript; fuente única de datos)
│   ├── SummonServer (Script)
│   ├── CharactersServer (Script)
│   ├── SkinGrantService (ModuleScript)
│   ├── MissionService (ModuleScript)
│   ├── MissionServer (Script)
│   ├── CodeService (ModuleScript)
│   ├── CodeServer (Script)
│   ├── SettingsService (ModuleScript)
│   ├── SettingsServer (Script)
│   ├── ProfileService (ModuleScript)
│   └── ProfileServer (Script)
├── GachaLegendsGame (Folder)
│   ├── MatchService (ModuleScript)
│   ├── EnemyService (ModuleScript)
│   ├── HordeService (ModuleScript)
│   ├── UnitPlacementService (ModuleScript)
│   ├── UnitCombatService (ModuleScript)
│   ├── UnitUpgradeService (ModuleScript)
│   ├── MatchRewards (ModuleScript)
│   ├── GrayboxBuilder (Script; Studio-only, optional)
│   └── MatchServer (Script)
└── LobbyServer (Script)
```

Todos los sistemas de jugador deben compartir el mismo `StellarServer.PlayerData`. No crear otro DataStore de jugador ni duplicar este módulo.

## 3. StarterGui

```text
StarterGui
├── CharactersGui (ScreenGui)
│   └── CharactersClient (LocalScript)
├── SummonGui (ScreenGui)
│   └── SummonClient (LocalScript)
├── ShopGui (ScreenGui)
│   └── ShopClient (LocalScript)
└── MatchGui (ScreenGui)
    └── MatchClient (LocalScript)
```

Son clientes heredados. No los elimines hasta validar la integración de sus adaptadores en Studio.

## 4. StarterPlayer

```text
StarterPlayer
└── StarterPlayerScripts
    ├── Main (LocalScript)
    └── LobbyClient (LocalScript)
```

`Main` crea `GachaLegendsGui` durante la ejecución. No crees otro ScreenGui con ese nombre.

## 5. Workspace

```text
Workspace
├── Interactions
│   └── SummonPart (Part)
│       └── OpenSummon (Script)
└── GachaLegendsGame (Folder; world content required by MatchConfig)
    ├── MatchStart (Part)
    ├── Maps (Folder)
    │   └── Normal (Folder)
    │       ├── EnemySpawn (Part)
    │       ├── EnemyPath (Folder; numbered waypoint Parts)
    │       ├── BaseCore (Part)
    │       └── BuildArea (Part)
    ├── ActiveEnemies (Folder; created by MatchServer)
    └── ActiveUnits (Folder; created by MatchServer)
```

`OpenSummon.server.luau` debe instalarse como Script hijo de la parte que abre la interfaz de invocación. El script usa `script.Parent` como la parte física. Si tu parte tiene otro nombre, puedes conservar el nombre real de tu parte en Studio y colocar el Script dentro de ella.

El sistema de Lobby existente también espera `Workspace.Lobby` con las carpetas/partes definidas por `LobbyConfig`. No se crean automáticamente las piezas del mapa.

## 6. ServerStorage

```text
ServerStorage
└── GachaLegendsAssets (Folder)
    ├── Enemies (Folder; enemy Models)
    └── Units (Folder; unit Models)
```

Los modelos de combate permanecen en ServerStorage y se clonan desde el servidor. No se replican como catálogo editable por el cliente.

## 7. Carpetas reservadas y documentación

- `ServerStorage/GachaLegendsAssets/`: reservado para modelos de unidades y enemigos del modo Tower Defense; debe crearse en Studio.
- `Lighting/` y `SoundService/`: se configuran directamente en Studio; no hay scripts actuales que deban copiarse allí.
- `Docs/`: documentación, planes de prueba y especificaciones; no se instala en el juego.

## Orden de instalación

1. Copia `ReplicatedStorage/GachaLegendsUI`, `ReplicatedStorage/StellarOdyssey` y `ReplicatedStorage/LobbySystem`.
2. Copia `ServerScriptService/StellarServer` y `ServerScriptService/LobbyServer`.
3. Copia los clientes de `StarterGui`.
4. Copia `Main` y `LobbyClient` a `StarterPlayerScripts`.
5. Coloca `OpenSummon` como Script hijo de la parte física de invocación.
6. Instala CodeService/CodeServer, SettingsService/SettingsServer y ProfileService/ProfileServer junto a los demás módulos de StellarServer; CodeConfig va dentro de GachaLegendsUI/Config.
7. Instala MatchGui, GachaLegendsGame y MatchServer solo cuando vayas a preparar el modo; déjalo deshabilitado hasta completar el contenido de Docs/Systems/TowerDefense/README.md.
8. Prueba en una experiencia privada y revisa Output antes de publicar.

## Tower Defense — instalación adicional (modo deshabilitado)

La base de partida vive en `ReplicatedStorage/GachaLegendsGame`, `ServerScriptService/GachaLegendsGame`, `StarterGui/MatchGui`, `Workspace/GachaLegendsGame` y `ServerStorage/GachaLegendsAssets`. Instala los módulos como se muestran arriba. `MatchConfig.Enabled` y `Maps.Normal.Enabled` permanecen en `false` hasta que existan mapa, rutas, modelos, unidades, catálogo/pesos de enemigos, jefes y balance. Sigue [Tower Defense README](Docs/Systems/TowerDefense/README.md).

## Reglas de seguridad de la migración

- Esta reorganización cambia las rutas del repositorio, no la lógica de los scripts.
- `ReplicatedStorage.StellarOdyssey` se mantiene por compatibilidad.
- `LobbySystem` de ReplicatedStorage también se mantiene porque el servidor y el cliente lo esperan por nombre.
- No crear una segunda persistencia ni duplicar RemoteEvents/RemoteFunctions.
- La existencia de un archivo en GitHub no significa que esté instalado o probado en Roblox Studio.


### Tower Defense graybox builder

`GrayboxBuilder.server.luau` runs only in Roblox Studio and only when `MatchConfig.GenerateGrayboxInStudio = true`. It creates a temporary Normal map and primitive placeholder Models under `ServerStorage/GachaLegendsAssets`. After one successful Studio session, set the flag back to false to prevent rebuilding. The builder does not enable the match; `Config.Enabled` and `Maps.Normal.Enabled` remain false until the map, placeholder models, and prototype balance are reviewed.
