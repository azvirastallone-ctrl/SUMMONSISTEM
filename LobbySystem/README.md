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
