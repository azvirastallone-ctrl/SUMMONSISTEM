# Gacha Legends — estado del proyecto

> Última revisión documental: 2026-12-15  
> Rama principal de trabajo: `main`  
> Repositorio: [azvirastallone-ctrl/SUMMONSISTEM](https://github.com/azvirastallone-ctrl/SUMMONSISTEM)

Este documento distingue entre archivos presentes en GitHub, integración en Roblox Studio y pruebas realizadas. **La presencia de código en el repositorio no significa que esté instalado, integrado ni probado en Studio.**

## Acuerdo de trabajo vigente

- Trabajar directamente sobre `main`, como se acordó.
- Leer la versión más reciente antes de modificar archivos y usar commits enfocados.
- Mantener la jerarquía del repositorio alineada con los servicios de Roblox Studio.
- Preservar Characters, Summon y el PlayerData compartido.
- No duplicar persistencia, remotes, monedas ni ownership de datos.
- No inventar IDs de assets, animaciones, PlaceIds, modelos o reglas económicas.
- No habilitar funciones que todavía dependan de datos o validación inexistentes.
- Marcar como probado en Studio únicamente cuando exista resultado real reportado.

## Dirección del proyecto

- UI: **Honkai: Star Rail**, con superficies oscuras/grafito, detalles dorados, tipografía clara y presentación premium.
- Home: experiencia de teléfono físico en avatar R6.
- Código: módulos pequeños por sistema, configuración separada, lógica autoritativa en servidor y documentación junto a cada sistema.
- Organización: carpetas de primer nivel equivalentes a los servicios de Roblox Studio.

## Estado de implementación conocido

| Área | Estado en GitHub | Pendiente principal |
| --- | --- | --- |
| UI compartida / navegación | Base implementada | Validación en Studio y pase visual HSR |
| Home | Pantalla y navegación presentes | Pulido, responsive y validación |
| Teléfono R6 | PhonePropFactory provisional | Prueba aislada, animaciones reales e integración |
| Characters | Sistema existente conservado | Pruebas de integración y multiplayer |
| Summon | Sistema existente conservado; dependencia de rotación duplicada eliminada | Pruebas completas de gacha, rotación y persistencia |
| PlayerData | Módulo compartido; grants de prueba/reset destructivo neutralizados y guardados serializados | Session lock y pruebas de migración/guardado |
| Lobby | Configuración y teletransportes existentes | Construcción de zonas/destinos y pruebas |
| Missions | Servicio y claims base; remotes limitados por frecuencia | Conectar eventos reales y probar guardados |
| Battle Pass | Configuración, UI y XP base | Claims, grants y compras validadas |
| Shop | Catálogo de skins data-driven y compra server-side conectada; catálogo vacío | Registrar skins/precios aprobados y probar compras |
| Game Modes | Selector y validación base | Mapas, spawns y PlaceIds reales |
| Codes | Catálogo seguro vacío, CodeService/CodeServer y panel Home conectado | Añadir códigos/recompensas aprobados y probar canjes |
| Guild / Raids / Events / Index | Páginas base/diseño | Backend, datos y acciones reales |
| Profile | Resumen real de PlayerData | Estadísticas de combate, nametags y personalización |
| Settings | Preferencias persistentes | Aplicar volumen/efectos a sistemas de audio y gameplay |
| Tower Defense | Backend server-authoritative; primer blockout Normal y modelos placeholder generables en Studio; catálogo provisional Kafka/March7th y 3 hordas | Sustituir placeholders por arte final, revisar mapa, balancear y probar; modo sigue deshabilitado |
| Arte / audio | Parcial / assets no completos | Modelos, iconos, banners, VFX y SFX |
| QA / lanzamiento | No validado | Multiplayer, exploits, rendimiento y balance |

Los estados anteriores son un inventario documental del repositorio, no una certificación de que los scripts funcionan en Studio.

## Próxima fuente de trabajo

La lista completa y priorizada vive en:

- [Lista maestra de pendientes](Docs/Backlog/README.md)
- [Fases de implementación](Docs/Backlog/PHASES.md)
- [Checklist de validación en Studio](Docs/Backlog/STUDIO_VALIDATION.md)
- [Ownership de datos y auditoría de seguridad](Docs/Backlog/DATA_OWNERSHIP.md)
- [Tower Defense backend y requisitos de Studio](Docs/Systems/TowerDefense/README.md)

La prioridad es P0 (integridad/arquitectura), P1 (UI/Home/teléfono), P2 (integración de sistemas existentes), P3 (loop Tower Defense), P4 (progresión/economía), P5 (modos y sistemas sociales), P6 (arte/audio) y P7 (QA/lanzamiento). El backend inicial de P3 ya está en GitHub pero no está habilitado ni probado.

## Teléfono físico R6 — handoff

**Archivo:** `ReplicatedStorage/GachaLegendsUI/PhonePropFactory.luau`  
**Destino en Studio:** `ReplicatedStorage > GachaLegendsUI > PhonePropFactory` (ModuleScript).

El módulo genera un teléfono provisional con Parts y lo une al `Right Arm` del avatar R6. El offset y la orientación necesitan revisión visual real.

### Prueba aislada requerida

- [ ] Instalar el ModuleScript en una experiencia de test R6.
- [ ] Confirmar que se crea sin errores.
- [ ] Confirmar que queda unido al Right Arm al caminar/saltar.
- [ ] Revisar orientación, escala, pantalla y agarre.
- [ ] Ajustar el grip offset usando capturas reales de Studio.
- [ ] Retirar scripts temporales de prueba.

Solo después de aprobar la prueba se deben crear/publicar `Phone_Open`, `Phone_Idle` y `Phone_Close`, registrar sus IDs reales e implementar el controlador de cámara/movimiento. No usar IDs de ejemplo.

## Sistemas protegidos y dependencias

- Characters es la fuente de verdad para roster, equipamiento y progresión de personajes.
- Summon conserva banners, costes, rates, pity, garantía, historial, rotaciones y entrega de recompensas.
- `ServerScriptService.StellarServer.PlayerData` es la persistencia compartida.
- `ReplicatedStorage.StellarOdyssey` y `ReplicatedStorage.LobbySystem` se mantienen por compatibilidad.
- Los scripts existentes crean sus propios remotes; verificar antes de crear nuevos.
- `GlobalBannerRotations.luau` no debe instalarse automáticamente: el README de Summon indica que SummonServer mantiene su propia lógica de rotación. Confirmar la dependencia de la versión exacta antes de usarlo.

## Lo que todavía no se afirma

- No se afirma que el proyecto completo esté instalado en Roblox Studio.
- No se afirma que Home, Characters, Summon, Lobby o los sistemas nuevos hayan pasado pruebas funcionales.
- No se afirma que el loop Tower Defense esté completo.
- No se afirma que existan mapas/PlaceIds, modelos, animaciones o audio finales.
- Los commits de GitHub no sincronizan automáticamente la experiencia local de Roblox Studio.


## Primer avance de Tower Defense (2026-12-17)

- Se preparó MatchConfig con un prototipo provisional: mapa Normal, 3 hordas, Kafka/March7th como unidades de prueba y cinco categorías de enemigos.
- Se añadió GrayboxBuilder.server.luau, limitado a Roblox Studio y controlado por GenerateGrayboxInStudio.
- El generador crea el mapa base, spawn, waypoints, base, área de construcción y modelos geométricos temporales en ServerStorage.
- Config.Enabled y Maps.Normal.Enabled permanecen false. Ninguna partida se activa automáticamente.
- Las estadísticas y recompensas del blockout son valores temporales para comenzar el balance, no cifras finales aprobadas.
- No se ha ejecutado Roblox Studio ni se ha validado el resultado visual/funcional.
