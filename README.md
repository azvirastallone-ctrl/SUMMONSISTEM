# GACHA LEGENDS — Roblox systems

Repositorio principal de scripts, configuraciones y documentación de Gacha Legends.

## Carpetas

- `Assets/`: catálogo central de imágenes, modelos y recursos.
- `Characters/`: sistema existente de personajes, equipamiento y progresión.
- `LobbySystem/`: interacción y teletransporte del lobby.
- `Misc/`: utilidades todavía pendientes de clasificación.
- `Missions/`: servicio de misiones, progreso de Battle Pass y guía de integración del servidor.
- `PlayerData/`: persistencia existente de datos de jugador.
- `Shop/`: interfaz de intercambio y helper de entrega de skins; compras pendientes.
- `Summon/`: sistema gacha existente, banners, pity, historial y resultados.
- `UI/`: capa compartida de interfaz, navegación y adaptadores de pantallas existentes.

## Fuente de verdad e instalación

La rama `main` es la fuente principal de los archivos. Consulta primero los
README de cada sistema antes de copiar scripts a Roblox Studio.

- [UI y guía de instalación](UI/README.md)
- [Mapa exacto de Roblox Studio](STUDIO_STRUCTURE.md)
- [Estado actual del proyecto y siguiente entrega](PROJECT_STATUS.md)
- [Arquitectura e integración](UI/ARCHITECTURE.md)
- [Characters](Characters/README.md)
- [Summon](Summon/README.md)
- [Shop](Shop/README.md)
- [Missions / MissionService](Missions/README.md)

## Reglas importantes

- Summon y Characters contienen sistemas existentes que deben conservarse.
- No renombrar `ReplicatedStorage.StellarOdyssey` ni sus dependencias.
- No crear un segundo sistema de persistencia de jugador.
- No considerar un sistema terminado hasta que tenga código, documentación
  de instalación y pruebas realizadas en Roblox Studio.
- Los módulos nuevos deben integrarse gradualmente y no reemplazar sistemas
  protegidos sin una migración aprobada.
