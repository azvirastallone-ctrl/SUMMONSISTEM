# GACHA LEGENDS — Roblox systems

Repositorio principal de scripts, configuraciones y documentación de Gacha Legends.

## Organización

El repositorio replica los servicios de Roblox Studio. Las carpetas de primer nivel indican el servicio real donde debe instalarse cada archivo:

- `ReplicatedStorage/`: módulos compartidos, configuraciones, catálogos y compatibilidad con `StellarOdyssey`.
- `ServerScriptService/`: scripts y módulos de servidor.
- `ServerStorage/`: reservado para contenido de servidor que no se replica al cliente (aún sin archivos).
- `StarterGui/`: clientes heredados que conservan sus ScreenGui.
- `StarterPlayer/StarterPlayerScripts/`: controladores LocalScript del jugador.
- `Workspace/`: scripts que deben ser hijos de partes del mundo.
- `Docs/`: documentación y especificaciones; no se copia a Roblox Studio.

## Guías

- [Mapa exacto de Roblox Studio](STUDIO_STRUCTURE.md)
- [Estado actual del proyecto](PROJECT_STATUS.md)
- [Arquitectura de UI](Docs/UI/ARCHITECTURE.md)
- [Guía de UI](Docs/UI/README.md)
- [Characters](Docs/Systems/Characters/README.md)
- [Summon](Docs/Systems/Summon/README.md)
- [Shop](Docs/Systems/Shop/README.md)
- [Missions](Docs/Systems/Missions/README.md)
- [Lobby](Docs/Systems/Lobby/README.md)

## Sistemas protegidos y reglas

- `Characters` y `Summon` se conservan como sistemas existentes; esta migración solo cambia la ubicación de sus archivos en el repositorio.
- No renombrar `ReplicatedStorage.StellarOdyssey` ni sus dependencias.
- No crear un segundo sistema de persistencia: todos los servicios existentes comparten `ServerScriptService.StellarServer.PlayerData`.
- Los remotes de Summon, Characters y Missions se crean desde servidor; no crear duplicados manualmente.
- No considerar un sistema terminado hasta instalarlo y probarlo en Roblox Studio.
- GitHub no sincroniza automáticamente con Roblox Studio. Usa el mapa de instalación.

## Nota sobre el proyecto

La reorganización de carpetas no implica que los scripts ya estén instalados, ni que hayan sido probados en Roblox Studio. Consulta `PROJECT_STATUS.md` y los planes de prueba antes de publicar.
