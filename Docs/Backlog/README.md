# Gacha Legends — lista maestra de pendientes

> Rama de trabajo: `main`  
> Dirección visual acordada: **Honkai: Star Rail — oscuro, premium y dorado**.  
> Home: **teléfono físico R6 como experiencia principal**.  
> Estado: plan vivo; las casillas solo se marcan cuando existe evidencia del nivel indicado.

Esta carpeta es el tablero de trabajo del proyecto. Cada tarea debe conservar su ubicación de Roblox Studio y su criterio de aceptación. Se permite añadir carpetas, módulos y documentos cuando un sistema nuevo lo necesite.

## Cómo marcar el avance

- [ ] **Pendiente:** no implementado.
- [~] **En desarrollo:** código o assets en preparación, aún incompletos.
- [x] **Implementado en GitHub:** archivos completos en el repositorio; no implica prueba.
- [x] **Integrado en Studio:** instalado en la jerarquía indicada y conectado.
- [x] **Probado en Studio:** probado en una experiencia de test; adjuntar fecha, resultado y errores resueltos.

No se debe marcar como probado por el mero hecho de que el script exista. Las compras, teletransportes entre Places y DataStores deben probarse en un entorno publicado/de prueba adecuado.

## Documentos de esta carpeta

- [PHASES.md](PHASES.md) — fases, prioridades, dependencias y criterios de aceptación.
- [STUDIO_VALIDATION.md](STUDIO_VALIDATION.md) — checklist de instalación y pruebas manuales.
- [DATA_OWNERSHIP.md](DATA_OWNERSHIP.md) — responsables de datos, remotes y hallazgos de seguridad.
- [TOWER_DEFENSE_CONTENT_TEMPLATE.md](TOWER_DEFENSE_CONTENT_TEMPLATE.md) — plantilla para configurar contenido real de mapas/oleadas/unidades.
- [ASSET_REGISTER.md](ASSET_REGISTER.md) — inventario de modelos, imágenes, VFX, audio y animaciones.
- [QA_LOG.md](QA_LOG.md) — registro de pruebas con evidencia.

## Estado inicial conocido

- La base compartida de UI, Home, navegación, adaptadores y pantallas está en GitHub; necesita validación en Studio.
- Characters y Summon son sistemas protegidos y deben conservar sus contratos actuales.
- PlayerData es la persistencia compartida; no crear otro DataStore ni otro módulo de datos.
- Missions y Battle Pass tienen base/configuración; faltan integraciones de gameplay y grants de recompensas. Se corrigió un setter de Ultimate y se limitaron remotes de misiones.
- Shop tiene interfaz, pero no catálogo final ni compras seguras.
- Guild, Index, Raids, Events, Profile, Settings y Codes necesitan datos/acciones reales.
- El Lobby tiene teletransporte/interacciones configurables; faltan zonas, destinos y contenido del mundo.
- Ya existe un backend modular de Tower Defense (partidas, oleadas, enemigos, despliegue, combate y recompensas) con configuración deshabilitada; faltan contenido y pruebas de Studio.
- PlayerData fue endurecido para evitar grants de prueba por defecto y una migración destructiva del roster; session-lock y concurrencia siguen pendientes.
- El teléfono físico R6 es provisional: requiere prueba aislada antes de integrar animaciones/cámara.

## Reglas que no se negocian

1. No reemplazar Characters ni Summon por una implementación nueva.
2. No duplicar PlayerData, inventario de personajes, remotes ni sistemas de moneda.
3. Toda moneda, compra, recompensa, propiedad, progreso y teletransporte se valida en servidor.
4. No usar IDs de assets, PlaceIds, animaciones ni modelos inventados.
5. Los sistemas nuevos deben tener config, servicio, interfaz, remotes documentados y pruebas donde corresponda.
6. Mantener carpetas de primer nivel alineadas con servicios de Roblox Studio; documentación dentro de `Docs/`.
7. Las funcionalidades sin datos, assets o reglas aprobadas deben permanecer deshabilitadas, no simular que funcionan.
