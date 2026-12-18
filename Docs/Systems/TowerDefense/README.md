# Tower Defense — sistema de hordas continuas

El loop de combate usa **hordas**, no oleadas tradicionales. Cada horda mantiene una ventana de aparición continua de 3 minutos: durante ese tiempo el servidor genera enemigos aleatorios desde el catálogo configurado. No existen grupos de enemigos preescritos por oleada.

El backend permanece deshabilitado hasta que existan mapas, unidades, enemigos, pesos de aparición, jefes y balance aprobados. La lógica ya contempla el nuevo flujo, pero todavía no hay probabilidades ni roster real configurados.

## Archivos

| Archivo | Responsabilidad |
| --- | --- |
| `ReplicatedStorage/GachaLegendsGame/Config/MatchConfig.luau` | Mapas, duración/ritmo de hordas, catálogo y categorías de enemigos, pesos, unidades, economía y recompensas |
| `ServerScriptService/GachaLegendsGame/MatchService.luau` | Crear, consultar, terminar y liberar partidas; publica horda actual/total |
| `ServerScriptService/GachaLegendsGame/EnemyService.luau` | Spawn, movimiento por waypoints, vida, daño y llegada a la base |
| `ServerScriptService/GachaLegendsGame/HordeService.luau` | Generación continua aleatoria, pesos de aparición, jefes de horda y jefe final |
| `ServerScriptService/GachaLegendsGame/UnitPlacementService.luau` | Ownership, equipo, coste, área y límite de despliegue |
| `ServerScriptService/GachaLegendsGame/UnitCombatService.luau` | Selección de objetivo, alcance, daño y cooldown |
| `ServerScriptService/GachaLegendsGame/UnitUpgradeService.luau` | Upgrade por nivel configurado y venta con reembolso configurable |
| `ServerScriptService/GachaLegendsGame/MatchRewards.luau` | Recompensas persistentes e integración con misiones |
| `ServerScriptService/GachaLegendsGame/MatchServer.server.luau` | Remotes, validación de inicio, cooldowns y orquestación |
| `StarterGui/MatchGui/MatchClient.client.luau` | HUD, horda actual/total, selector de unidades, despliegue y acciones upgrade/sell |

## Reglas de aparición

Cada entrada de `Config.Enemies` debe tener una categoría:

| Categoría | Comportamiento |
| --- | --- |
| `Common` | Entra en el sorteo aleatorio durante los 3 minutos |
| `Elite` | Entra en el sorteo aleatorio durante los 3 minutos |
| `MiniBoss` | Puede aparecer aleatoriamente durante los 3 minutos |
| `HordeBoss` | Se genera al terminar cada horda que no sea la final |
| `FinalBoss` | Se genera al terminar la última horda; es el jefe principal |

Las tres categorías aleatorias usan `SpawnWeight`. La probabilidad real de una entrada es:

`probabilidad = SpawnWeight del enemigo / suma de SpawnWeight de todo el catálogo aleatorio`

Los pesos son relativos, no porcentajes. Por ejemplo, un peso 20 frente a un peso 10 equivale a una proporción 2:1 dentro del pool elegible. No se han asignado valores de ejemplo como balance real: todos los pesos deben permanecer en 0 hasta aprobar el catálogo y las probabilidades.

## Ciclo de cada horda

1. El servidor publica el número de horda actual.
2. Durante exactamente 180 segundos, genera enemigos de forma continua según `HordeSpawnIntervalSeconds`.
3. Cada selección aleatoria se hace con el pool de categorías `Common`, `Elite` y `MiniBoss`, ponderado por `SpawnWeight`.
4. Al terminar el temporizador, deja de generar enemigos normales y aparece el jefe de esa horda (`HordeBoss`).
5. La siguiente horda no comienza hasta derrotar al jefe de horda y limpiar los enemigos que sigan vivos.
6. En la última horda, el jefe de cierre es `FinalBoss`, no un `HordeBoss`. Derrotarlo da la victoria.

La cadencia técnica inicial está en `HordeSpawnIntervalSeconds = 1` y es provisional, pendiente de pruebas de densidad y rendimiento. La duración sí queda fijada en 180 segundos.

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
    ├── HordeService (ModuleScript)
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
```

## Cómo preparar un mapa y su catálogo

1. Crear la jerarquía anterior con Parts reales y probar la ruta en Studio.
2. Poner los modelos de enemigos en `ServerStorage/GachaLegendsAssets/Enemies`.
3. Poner los modelos de unidades en `ServerStorage/GachaLegendsAssets/Units`.
4. Registrar cada enemigo con `Enabled`, `Category`, `SpawnWeight`, `ModelName`, `Health`, `Speed`, `BaseDamage` y `RewardCoins`.
5. Clasificar el catálogo antes de asignar pesos: Common, Elite, MiniBoss, HordeBoss y FinalBoss.
6. Asignar `HordeBossKey` y `FinalBossKey` al mapa. Son referencias a entradas del catálogo, no nombres de modelos inventados.
7. Definir `HordeCount`, `StartingCoins`, `BaseHealth`, unidades, upgrades y recompensas tras aprobar el balance.
8. Configurar `Maps.Normal.Enabled=true` y después `Config.Enabled=true`, únicamente tras validar todo en una experiencia privada.

## Reglas de partida y seguridad

- El servidor es dueño del estado, temporizador, selección aleatoria, pesos, spawn, movimiento, combate, monedas y resultado.
- El jugador debe estar cerca de `MatchStart` para pedir entrada.
- Solo se pueden desplegar unidades que el jugador posea y tenga equipadas en su equipo.
- Las posiciones deben estar dentro de BuildArea y no demasiado cerca de otra unidad.
- El servidor valida que haya pool aleatorio con peso positivo, modelos y estadísticas, y los dos tipos de jefe.
- Si falla un spawn o falta contenido, la partida se aborta; nunca se declara victoria por omitir contenido faltante.

## Pendientes

- No hay catálogo real de enemigos ni modelos incluidos.
- No hay probabilidades aprobadas. Los `SpawnWeight` permanecen en 0.
- Falta decidir el número total de hordas y balancear la cadencia de aparición.
- Falta configurar las referencias de jefe de horda y jefe final con modelos reales.
- No hay mapa, unidades ni economía aprobados.
- MatchClient ya permite seleccionar unidades configuradas/equipadas, tocar o hacer click dentro del mapa para desplegar, seleccionar una unidad aliada y solicitar upgrade/venta. Falta prueba de input y UX en Studio.
- No hay habilidades activas/pasivas, matchmaking de grupo ni reconexión a partidas.
- No se ha probado en Roblox Studio; el modo permanece deshabilitado.



## Primer prototipo graybox

Ya existe una primera base de contenido provisional en GitHub:

- Mapa Normal generado por GrayboxBuilder.server.luau.
- Camino con spawn, waypoints y base.
- Área de construcción.
- Unidades placeholder vinculadas a las claves de personaje existentes Kafka y March7th.
- Enemigos placeholder Common, Elite, MiniBoss, HordeBoss y FinalBoss.
- Configuración inicial de 3 hordas de 180 segundos.
- Economía, estadísticas, costes, daño y pesos provisionales para empezar el balance.

Esto no es arte final ni balance aprobado. Los modelos son figuras geométricas de prueba. Config.Enabled y Maps.Normal.Enabled permanecen en false, por lo que el modo no se activa accidentalmente.

### Cómo generar el blockout en Studio

1. Sincroniza los cambios de GitHub con Rojo.
2. Comprueba que ServerScriptService/GachaLegendsGame/GrayboxBuilder.server.luau esté instalado.
3. Inicia una sesión de prueba en Roblox Studio. El builder solo funciona dentro de Studio y si GenerateGrayboxInStudio = true.
4. Comprueba Workspace/GachaLegendsGame/Maps/Normal y ServerStorage/GachaLegendsAssets.
5. Cuando el blockout esté creado, cambia GenerateGrayboxInStudio a false para evitar regenerar los modelos placeholder en cada sesión.
6. No habilites Config.Enabled hasta revisar el mapa, los modelos y el balance.

El builder no publica assets ni crea modelos finales. Todo lo que genera es editable en Studio.

### Estado y pendientes

- [x] Backend server-authoritative de partida, spawn, movimiento, daño, despliegue, combate y upgrades.
- [x] Primer blockout de mapa y modelos placeholder generado desde Studio.
- [x] Catálogo provisional conectado a las claves Kafka y March7th existentes.
- [ ] Reemplazar modelos placeholder por modelos 3D finales y rigs funcionales.
- [ ] Revisar la ruta visual y el área de construcción en Studio.
- [ ] Balancear vida, velocidad, daño, cadencia, costes, recompensas y pesos.
- [ ] Probar el flujo completo de partida, victoria, derrota y guardado.
- [ ] Añadir habilidades activas/pasivas y efectos.
- [ ] Implementar salida/reconexión y pruebas multiplayer.
- [ ] Habilitar el modo únicamente después de validar el contenido y las pruebas.

El modo sigue deshabilitado y no se ha probado en Roblox Studio.
