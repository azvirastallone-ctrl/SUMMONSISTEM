# Gacha Legends - Lobby Teleport System

Sistema de teletransporte por bloques. Los destinos se buscan por nombre, no por coordenadas, por lo que puedes moverlos sin editar los scripts.

## Estructura que debes crear en Roblox Studio

ReplicatedStorage
- LobbySystem (Folder)
  - LobbyConfig (ModuleScript)

ServerScriptService
- LobbyServer (Script)

StarterPlayer
- StarterPlayerScripts
  - LobbyClient (LocalScript)

Workspace
- Lobby (Folder o Model)
  - InteractionBlocks (Folder)
    - Traits (Part)
    - Guild (Part)
    - NPCs (Part)
    - Enchantment (Part)
    - Laboratory (Part)
    - Index (Part)
    - Sewing (Part)
    - Milestones (Part)
    - AFK (Part)
    - Play (Part)
    - CoordinatedAttacks (Part)
    - Evolutions (Part)
    - Ascensions (Part)
    - Rewards (Part)
    - GeneralInfo (Part)
    - ReturnToLobby (Part, opcional)
  - Destinations (Folder)
    - LobbySpawn (Part)
    - TraitsSpawn (Part)
    - GuildSpawn (Part)
    - NPCsSpawn (Part)
    - EnchantmentSpawn (Part)
    - LaboratorySpawn (Part)
    - IndexSpawn (Part)
    - SewingSpawn (Part)
    - MilestonesSpawn (Part)
    - AFKSpawn (Part)
    - PlaySpawn (Part)
    - CoordinatedAttacksSpawn (Part)
    - EvolutionsSpawn (Part)
    - AscensionsSpawn (Part)
    - RewardsSpawn (Part)
    - GeneralInfoSpawn (Part)

## Preparacion de bloques

1. Los bloques de interaccion y destino deben ser Part o MeshPart.
2. Pon cada destino en el punto exacto donde quieras que aparezca el jugador.
3. Para ocultar los destinos: Transparency = 1, CanCollide = false y CanTouch = false.
4. Los nombres deben coincidir exactamente, incluyendo mayusculas.
5. El servidor crea automaticamente un ProximityPrompt con la tecla E.
6. El personaje aparece 3 studs por encima del destino.
7. Puedes mover o rotar cualquier bloque de destino; el servidor lee su CFrame actual cada vez que teletransporta.

## Characters / Armeria

No se crea un segundo acceso aqui porque ambos sistemas comparten el boton/launcher de Characters que ya existe.

## Incluye

- Teletransportes ejecutados por el servidor.
- Cooldown por jugador.
- Transicion de pantalla.
- Regreso al Lobby mediante ReturnToLobby y LobbySpawn (opcional).
- Advertencias en Output si falta un bloque o destino.

Este paquete crea la infraestructura de desplazamiento. Los sistemas internos de Traits, Gremio, NPCs, Enchantment, Laboratorio, Index, Costura, Milestones, AFK y Play se conectaran a sus respectivas zonas en etapas posteriores.

## Shared UI terminals and mode elevator

Create BaseParts with these exact names anywhere in Workspace. The server
adds a ProximityPrompt and opens the corresponding page through the shared UI.

| Part name | Opens |
| --- | --- |
| CharactersTerminal | Characters |
| SummonTerminal | Summon |
| ShopTerminal | Shop |
| BattlePassTerminal | Battle Pass |
| MissionBoard | Missions |
| GuildTerminal | Guild |
| IndexTerminal | Index |
| EnchantmentTerminal | Enchantment |
| RaidsTerminal | Raids |
| EventsTerminal | Events |
| SettingsTerminal | Settings |
| ProfileTerminal | Profile |
| ModeElevator | Game Modes / mode selection |

Place ModeElevator inside the Play zone near the elevator model. Players use
the existing Play block to arrive at PlaySpawn, then interact with ModeElevator
to open the mode-selection screen.

Mode selection is server-validated. A mode can only be entered when its
GameModeConfig entry has Enabled = true and either a valid DestinationPart
inside Lobby/Destinations or a positive PlaceId. The server prefers the
same-place DestinationPart route; PlaceId is an optional cross-place route.
The client sends only the mode key. No PlaceIds are invented in this repository.
TeleportAsync must be tested in the published Roblox experience, not Studio.

For same-place mode transfers, add the matching spawn parts inside
Lobby/Destinations: HistoryModeSpawn, NormalModeSpawn, RaidsModeSpawn,
LegendModeSpawn, InfiniteModeSpawn, EndlessModeSpawn, AlmightyModeSpawn,
DungeonsModeSpawn, ChaosModeSpawn, OClockModeSpawn, RankedModeSpawn,
EventsModeSpawn and AFKModeSpawn. Then set the selected mode's Enabled flag
in GameModeConfig to true. The server moves the player to that spawn part.

UI terminals are optional until their physical BaseParts are placed. Missing
terminals produce warnings but do not stop the rest of the lobby system.
## Runtime remotes

LobbyServer creates these objects under ReplicatedStorage/LobbySystem:
- LobbyTransition (RemoteEvent): server-to-client fade transition.
- OpenScreen (RemoteEvent): server-approved terminal UI request.
- RequestModeTeleport (RemoteFunction): client sends a mode key; the server
  validates elevator proximity and the destination before moving the player.