# GACHA LEGENDS — Roblox systems

Repositorio principal de scripts, configuraciones, assets de referencia y documentación de Gacha Legends.

## Organización

El repositorio replica los servicios de Roblox Studio. Las carpetas de primer nivel indican el servicio donde debe instalarse cada archivo:

- `ReplicatedStorage/`: módulos compartidos, configuraciones, catálogos y compatibilidad con `StellarOdyssey`.
- `ServerScriptService/`: scripts y módulos de servidor.
- `StarterGui/`: clientes heredados que conservan sus ScreenGui.
- `StarterPlayer/`: controladores LocalScript del jugador.
- `Workspace/`: scripts que deben ser hijos de partes del mundo.
- `Docs/`: documentación, especificaciones, fases y pruebas; no se copia a Roblox Studio.

## Empieza aquí

- [Lista maestra de pendientes](Docs/Backlog/README.md)
- [Ownership de datos y auditoría de seguridad](Docs/Backlog/DATA_OWNERSHIP.md)
- [Plantilla de contenido Tower Defense](Docs/Backlog/TOWER_DEFENSE_CONTENT_TEMPLATE.md)
- [Fases y prioridades](Docs/Backlog/PHASES.md)
- [Checklist de pruebas en Studio](Docs/Backlog/STUDIO_VALIDATION.md)
- [Mapa exacto de Roblox Studio](STUDIO_STRUCTURE.md)
- [Estado actual del proyecto](PROJECT_STATUS.md)
- [Arquitectura de UI](Docs/UI/ARCHITECTURE.md)
- [Guía de UI](Docs/UI/README.md)
- [Characters](Docs/Systems/Characters/README.md)
- [Summon](Docs/Systems/Summon/README.md)
- [Shop](Docs/Systems/Shop/README.md)
- [Missions](Docs/Systems/Missions/README.md)
- [Lobby](Docs/Systems/Lobby/README.md)
- [Tower Defense / Match Backend](Docs/Systems/TowerDefense/README.md)
- [Codes / secure redemption](Docs/Systems/Codes/README.md)
- [Profile and Settings](Docs/UI/README.md)

## Sistemas protegidos y reglas

- `Characters` y `Summon` se conservan como sistemas existentes. No reemplazar sus contratos de datos/acciones sin una revisión específica.
- No renombrar `ReplicatedStorage.StellarOdyssey` ni sus dependencias.
- No crear un segundo sistema de persistencia: los sistemas existentes comparten `ServerScriptService.StellarServer.PlayerData`.
- Los remotes se crean desde los scripts de servidor correspondientes; inspeccionar antes de añadir otros.
- Monedas, compras, recompensas, ownership, progreso y teletransportes deben validarse en servidor.
- No considerar un sistema terminado hasta instalarlo y probarlo en Roblox Studio.
- GitHub no sincroniza automáticamente con Roblox Studio. Usa el mapa de instalación.

## Dirección visual

La dirección acordada para la interfaz es Honkai: Star Rail: base oscura/grafito, acentos dorados, superficies limpias, jerarquía clara y animaciones discretas. Home está planteado como un teléfono físico para avatar R6; la integración cinematográfica depende de pruebas y assets reales.

## Nota

La reorganización de carpetas y los commits de documentación no implican que los scripts ya estén instalados, ni que hayan sido probados en Roblox Studio. Consulta el backlog y el estado del proyecto antes de publicar.
