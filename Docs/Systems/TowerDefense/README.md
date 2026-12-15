# Tower Defense — backend de partida

El primer bloque del loop principal ya está creado en GitHub. Es una base server-authoritative, no una afirmación de que el modo esté listo para jugar: permanece deshabilitada hasta instalar mapa, modelos, oleadas, unidades y valores de balance aprobados.

## Archivos

| Archivo | Responsabilidad |
| --- | --- |
| `ReplicatedStorage/GachaLegendsGame/Config/MatchConfig.luau` | Configuración de mapas, unidades, enemigos, economía y recompensas |
| `ServerScriptService/GachaLegendsGame/MatchService.luau` | Crear, consultar, terminar y liberar partidas |
| `ServerScriptService/GachaLegendsGame/EnemyService.luau` | Spawn, movimiento por waypoints, vida, daño y llegada a la base |
| `ServerScriptService/GachaLegendsGame/WaveService.luau` | Secuencia de oleadas, intermedios y condición de victoria/derrota |
| `ServerScriptService/GachaLegendsGame/UnitPlacementService.luau` | Ownership, equipo, coste, área y límite de despliegue |
| `ServerScriptService/GachaLegendsGame/UnitCombatService.luau` | Selección de objetivo, alcance, daño y cooldown |
| `ServerScriptService/GachaLegendsGame/UnitUpgradeService.luau` | Upgrade por nivel configurado y venta con reembolso configurable |
| `ServerScriptService/GachaLegendsGame/MatchRewards.luau` | Recompensas persistentes e integración con misiones |
| `ServerScriptService/GachaLegendsGame/MatchServer.server.luau` | Remotes, validación de inicio, cooldowns y orquestación |
| `StarterGui/MatchGui/MatchClient.client.luau` | HUD, selector de unidades equipadas, click/tap para desplegar, selección de unidad y acciones upgrade/sell |

## Jerarquía necesaria en Studio

```text
ReplicatedStorage
└── GachaLegendsGame (Folder)
    └── Config (Folder)
        └── MatchConfig (ModuleScript)

ServerScriptService
└── GachaLegendsGame (Folder)
    ├── MatchService (ModuleScript)
    ├── EnemyService (ModuleScript)
    ├── WaveService (ModuleScript)
    ├── UnitPlacementService (ModuleScript)
    ├── UnitCombatService (ModuleScript)
    ├── UnitUpgradeService (ModuleScript)
    ├── MatchRewards (ModuleScript)
    └── MatchServer (Script)

ServerStorage
└── GachaLegendsAssets (Folder)
    ├── Enemies (Folder; modelos Model)
    └── Units (Folder; modelos Model)

Workspace
└── GachaLegendsGame (Folder)
    ├── MatchStart (Part)
    ├── Maps (Folder)
    │   └── Normal (Folder)
    │       ├── EnemySpawn (Part)
    │       ├── EnemyPath (Folder; Parts numeradas 1, 2, 3...)
    │       ├── BaseCore (Part)
    │       └── BuildArea (Part)
    ├── ActiveEnemies (Folder; creado por servidor)
    └── ActiveUnits (Folder; creado por servidor)

StarterGui
└── MatchGui (ScreenGui)
    └── MatchClient (LocalScript)
```

## Cómo habilitar un mapa

1. Crear la jerarquía anterior con Parts reales y probar la ruta en Studio.
2. Poner modelos de enemigos en `ServerStorage/GachaLegendsAssets/Enemies`.
3. Poner modelos de unidades en `ServerStorage/GachaLegendsAssets/Units`.
4. Registrar en MatchConfig cada enemigo con `Enabled=true`, `ModelName`, `Health`, `Speed`, `BaseDamage` y `RewardCoins`.
5. Registrar unidades con `Enabled=true`, `CharacterKey`, `ModelName`, `Cost`, `Damage`, `Range` y `Cooldown`.
6. Definir `StartingCoins`, `BaseHealth`, `Waves` y recompensas de Oro tras aprobar el balance.
7. Configurar `Maps.Normal.Enabled=true` y después `Config.Enabled=true`.
8. Probar en una experiencia privada con varios clientes antes de publicar.

## Reglas de partida

- El jugador debe estar cerca de `MatchStart` para pedir entrada.
- El servidor comprueba mapa, partes, waypoints, wave groups, modelos, stats y perfil.
- Solo se pueden desplegar unidades que el jugador posea y tenga equipadas en su equipo.
- Las posiciones deben estar dentro de BuildArea y no demasiado cerca de otra unidad.
- Enemigos, movimiento, vida, daño, monedas de partida, resultado y rewards son controlados por servidor.
- Cada fin de partida usa un GUID de servidor para evitar repetir el claim de misión.
- Las misiones reciben progreso solo desde el servidor.
- Si falla el spawn de un enemigo o falta contenido, la partida se aborta; nunca se declara victoria por omitir contenido faltante.

## Limitaciones pendientes

- No hay catálogo real de unidades/enemigos ni modelos incluidos.
- No hay mapa, rutas, wave data ni economía aprobada en el repositorio.
- MatchClient ya permite seleccionar unidades configuradas/equipadas, tocar o hacer click dentro del mapa para desplegar, seleccionar una unidad aliada y solicitar upgrade/venta. Falta prueba de input y UX en Studio.
- El backend de upgrade/venta ya existe con remotes validados; cada unidad necesita definir `Upgrades[level]` y el reembolso permanece en 0 hasta balance.
- No hay mejoras/venta de unidades, habilidades activas, matchmaking de grupo ni reconexión a partidas.
- No se ha probado en Roblox Studio.
- Las recompensas están en 0 y el modo está deshabilitado por seguridad.
