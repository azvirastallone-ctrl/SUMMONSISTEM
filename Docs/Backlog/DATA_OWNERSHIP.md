# Gacha Legends — ownership de datos y límites entre servicios

Este mapa describe la arquitectura observada en el código actual. No significa que todas las funciones estén probadas en Roblox Studio.

## Fuente única y responsables

| Datos / acción | Fuente de verdad | Quién puede escribir | Validación |
| --- | --- | --- | --- |
| Perfil completo del jugador | `ServerScriptService/StellarServer/PlayerData.luau` | Servicios de servidor a través del módulo compartido | Perfil cargado, tipos, límites y guardado |
| Preferencias de jugador | PlayerData.Settings | SettingsService / SettingsServer | Allowlist de claves, tipos, rangos y rollback |
| Resumen de perfil | PlayerData | ProfileService / ProfileServer (solo lectura) | Campos derivados del perfil; no acepta mutaciones del cliente |
| Azuras, Oro, Astralitas, Stardust, tickets | PlayerData | Servicios de servidor autorizados | Saldo suficiente, cantidades positivas, acción autorizada |
| Roster de personajes | PlayerData.Characters | SummonServer (entrega) y CharactersServer (solo acciones de progresión/equipamiento cuando aplique) | Catálogo AssetCatalog, propiedad y cantidad |
| Armas / equipo de personajes | PlayerData.Weapons / EquippedWeapons / WeaponProgress | SummonServer entrega; CharactersServer valida equipo y progreso | AssetCatalog, propiedad, requisitos y costes |
| Equipo activo | PlayerData.EquippedTeam | CharactersServer | Máximo de espacios, propiedad y claves válidas |
| Skins | PlayerData.UnlockedSkins / EquippedSkins | SkinGrantService concede; CharactersServer equipa | Grant de servidor, propiedad y catálogo |
| Pity, garantías e historial | PlayerData.Pity / FourPity / Guaranteed / HistoryByBanner | SummonServer | Banner válido, coste, tasa, pity y rollback |
| Rotación global de banners | DataStore global dentro de SummonServer | SummonServer | Selección determinista/actualización global |
| Misiones y BP XP | PlayerData.MissionState / BattlePass | MissionService | Evento confirmado por servidor, objetivo permitido, claim único |
| Entitlements Premium/Ultimate | PlayerData.BattlePass | Servicio de recibos/entitlements de servidor (pendiente) mediante MissionService | Receipt validado y persistencia |
| Interacciones del Lobby | Config Lobby + mundo | LobbyServer | ProximityPrompt, cooldown, parte destino válida |
| Shop / compras | Catálogo y recibos pendientes | Servicio de compras server-side (pendiente) | Precio/ítem en servidor, ProcessReceipt idempotente |
| Códigos | `CodeConfig` + `PlayerData.RedeemedCodes` | CodeService / CodeServer | Código activo, expiración, cooldown, ledger único y rollback; catálogo está vacío |
| Match / recompensas | MatchService / MatchConfig | MatchServer, WaveService, EnemyService, UnitPlacementService, MatchRewards | Resultado auténtico, ID único, cálculo de servidor; sistema aún deshabilitado |

## Remotes actuales

| Ubicación | Creado por | Uso |
| --- | --- | --- |
| `ReplicatedStorage/StellarOdyssey` | SummonServer / CharactersServer | Summon y acciones/lectura de Characters |
| `ReplicatedStorage/GachaLegendsUI/Remotes` | MissionServer | Lectura de estado y claims de misiones |
| `ReplicatedStorage/LobbySystem` | LobbyServer | Transiciones, apertura de pantallas y entrada a modos |

No crear remotes manualmente si el servidor ya los genera. No aceptar del cliente progreso, moneda, ownership, precios, PlaceIds ni resultados de partidas.

## Hallazgos de auditoría corregidos

- [x] PlayerData ya no entrega 100,000,000,000 Azuras por defecto; nuevos perfiles parten de 0.
- [x] Los grants de prueba de roster/materiales quedan detrás de `DEV_TEST_GRANTS_ENABLED = false`.
- [x] La antigua migración `RosterResetV1` ya no reemplaza personajes, armas ni materiales. Solo marca la bandera como migrada.
- [x] `MissionService.SetUltimateOwnership` ahora escribe el entitlement y revierte el valor en memoria si falla el guardado.
- [x] MissionServer aplica límites de frecuencia a lectura y claim, y limita longitudes de argumentos.
- [x] CodeService/CodeServer valida formato, expiración, tipos/cantidades de rewards, cooldown, canje repetido y rollback de guardado.
- [x] LobbyServer limita las solicitudes repetidas de entrada a modos.
- [x] Se eliminó el require sin uso y el módulo GlobalBannerRotations duplicado; la rotación global queda en SummonServer.

- [x] Backend inicial de Tower Defense creado en `ServerScriptService/GachaLegendsGame` con configuración compartida en `ReplicatedStorage/GachaLegendsGame`.
- [x] MatchStart, oleadas, enemigos, despliegue, combate y rewards permanecen server-authoritative.
- [x] El inicio preflight valida mapa, waypoints, grupos de oleadas, modelos y stats; si falta un enemigo la partida se aborta, no se declara victoria.

## Riesgos pendientes antes de producción

- [ ] PlayerData no tiene todavía un bloqueo de sesión explícito por usuario. Evaluar ProfileStore/session-locking o mecanismo equivalente antes de producción.
- [ ] PlayerData.Save usa UpdateAsync devolviendo una copia completa del cache; revisar concurrencia, serialización de guardados y conflictos de sesión.
- [~] CharacterAction ahora serializa mutaciones y captura errores; SummonRequest ya usa bloqueo Busy y rollback. Falta revisar cada payload/coste y añadir métricas de frecuencia.
- [ ] Implementar ProcessReceipt idempotente para compras y entitlements.
- [ ] Implementar catálogo seguro de Shop/Codes y evitar que el cliente suministre recompensas/precios.
- [ ] Definir política de reintentos y recuperación de DataStore, sin continuar con datos incompletos.
- [ ] Confirmar que cualquier progreso de misión que no se guarde inmediatamente esté cubierto por autosave y guardado de salida.

## Advertencia sobre perfiles existentes

La corrección impide futuros resets automáticos. No intenta reconstruir datos que una versión anterior ya haya reemplazado ni elimina saldos de prueba que ya estén guardados. Cualquier limpieza de perfiles existentes requiere una decisión explícita y una migración respaldada, nunca un reset masivo automático.
