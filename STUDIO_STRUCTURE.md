# Gacha Legends — estructura de Roblox Studio

Este documento es el mapa oficial entre los archivos fuente de este repositorio y su ubicación dentro de Roblox Studio.

**Rama de trabajo:** `main`  
**Repositorio:** `azvirastallone-ctrl/SUMMONSISTEM`

## Regla de organización

- Los archivos fuente viven en las carpetas de sistema del repositorio.
- La jerarquía de abajo indica exactamente dónde debe colocarse cada archivo en Studio.
- No se crean copias de un mismo ModuleScript en distintos servicios.
- No se reemplazan sistemas existentes sin revisar primero sus dependencias.
- GitHub no instala ni sincroniza automáticamente los archivos con Studio; la instalación se realiza siguiendo este mapa.

## 1. ReplicatedStorage

```text
ReplicatedStorage
├── GachaLegendsUI (Folder)
│   ├── Theme (ModuleScript)                         <- UI/Theme.luau
│   ├── Components (ModuleScript)                     <- UI/Components.luau
│   ├── ScreenRegistry (ModuleScript)                 <- UI/ScreenRegistry.luau
│   ├── UIController (ModuleScript)                   <- UI/UIController.luau
│   ├── Config (Folder)
│   │   ├── NavigationConfig                          <- UI/Config/NavigationConfig.luau
│   │   ├── GameModeConfig                             <- UI/Config/GameModeConfig.luau
│   │   ├── TraitCatalog                               <- UI/Config/TraitCatalog.luau
│   │   ├── BattlePassConfig                           <- UI/Config/BattlePassConfig.luau
│   │   ├── MissionConfig                              <- UI/Config/MissionConfig.luau
│   │   └── FeaturePageConfig                          <- UI/Config/FeaturePageConfig.luau
│   └── Screens (Folder)
│       ├── HomeScreen                                 <- UI/Screens/HomeScreen.luau
│       ├── LegacyScreenAdapter                        <- UI/Screens/LegacyScreenAdapter.luau
│       ├── GameModesScreen                            <- UI/Screens/GameModesScreen.luau
│       ├── EnchantmentScreen                          <- UI/Screens/EnchantmentScreen.luau
│       ├── FeaturePageScreen                          <- UI/Screens/FeaturePageScreen.luau
│       ├── MissionsScreen                             <- UI/Screens/MissionsScreen.luau
│       ├── BattlePassScreen                           <- UI/Screens/BattlePassScreen.luau
│       └── TeamScreen                                 <- UI/Screens/TeamScreen.luau
│
└── StellarOdyssey (Folder)                            <- compatibilidad con sistemas existentes
    ├── AssetCatalog                                   <- Assets/AssetCatalog.luau
    ├── CharacterSystemConfig                          <- Characters/CharacterSystemConfig.luau
    ├── SummonConfig                                   <- Summon/SummonConfig.luau
    └── UIController                                   <- UI/UIController.luau (si la integración actual lo requiere)
```

**Importante:** los RemoteEvents y RemoteFunctions de Summon, Characters y Missions son creados por sus scripts de servidor. No los dupliques manualmente. Consulta los README de cada sistema antes de instalarlos.

## 2. ServerScriptService

```text
ServerScriptService
└── StellarServer (Folder)
    ├── PlayerData (ModuleScript)                      <- PlayerData/PlayerData.luau
    ├── SummonServer (Script)                          <- Summon/SummonServer.luau
    ├── CharactersServer (Script)                      <- Characters/CharactersServer.luau
    ├── SkinGrantService (ModuleScript)                <- Shop/SkinGrantService.luau
    ├── MissionService (ModuleScript)                  <- Missions/MissionService.luau
    └── MissionServer (Script)                         <- Missions/MissionServer.server.luau
```

Todos los sistemas que usan datos del jugador deben compartir el mismo módulo `PlayerData`. No crees un segundo DataStore ni cambies el nombre existente sin una migración aprobada.

## 3. StarterPlayer

```text
StarterPlayer
└── StarterPlayerScripts
    └── Main (LocalScript)                             <- UI/Main.client.luau
```

Este controlador crea `GachaLegendsGui` durante la ejecución. No crees otro ScreenGui con ese nombre.

## 4. StarterGui

Los clientes heredados siguen instalándose aquí mientras se completa su integración con la interfaz compartida:

```text
StarterGui
├── CharactersGui (ScreenGui)
│   └── CharactersClient (LocalScript)                <- Characters/CharactersClient.luau
├── SummonGui (ScreenGui)
│   └── SummonClient (LocalScript)                    <- Summon/SummonClient.luau
└── ShopGui (ScreenGui)
    └── ShopClient (LocalScript)                      <- Shop/ShopClient.luau
```

No elimines estas interfaces hasta validar sus adaptadores en una sesión de prueba de Roblox Studio.

## 5. Workspace

Los modelos, partes de interacción, terminales, elevadores y puntos de aparición pertenecen al mapa del juego. Sus nombres y jerarquía deben documentarse en el README del sistema que los utiliza. No se generan ni reemplazan automáticamente desde estos scripts.

## Orden de instalación recomendado

1. Instalar los módulos compartidos de `ReplicatedStorage/GachaLegendsUI`.
2. Instalar `ReplicatedStorage/StellarOdyssey` y comprobar que los módulos heredados requeridos existan.
3. Instalar `ServerScriptService/StellarServer` respetando la dependencia compartida de `PlayerData`.
4. Instalar `StarterPlayerScripts/Main`.
5. Instalar las interfaces heredadas de `StarterGui` y probar navegación.
6. Probar en una experiencia de prueba antes de publicar.

## Estado de validación

Que un archivo exista en GitHub no significa que ya esté instalado o probado en Roblox Studio. Marca cada paso como validado únicamente después de ejecutarlo en Studio y revisar la ventana Output.
