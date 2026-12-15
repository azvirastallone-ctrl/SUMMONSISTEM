# Plantilla de contenido Tower Defense

Usa esta plantilla al registrar un mapa real en `MatchConfig.luau`. No habilites el mapa hasta que todos los modelos, rutas, oleadas, valores y recompensas existan.

## Mapa

- Key:
- WorkspaceFolder:
- Enabled: false hasta validar
- EnemySpawnPart:
- EnemyPathFolder:
- BasePart:
- BuildAreaPart:
- BaseHealth:
- StartingCoins:

## Enemigos

| EnemyKey | ModelName | Health | Speed | BaseDamage | RewardCoins |
| --- | --- | ---: | ---: | ---: | ---: |
| Pendiente | Pendiente | Pendiente | Pendiente | Pendiente | Pendiente |

## Unidades

| CharacterKey | ModelName | Cost | Damage | Range | Cooldown |
| --- | --- | ---: | ---: | ---: | ---: |
| Pendiente | Pendiente | Pendiente | Pendiente | Pendiente | Pendiente |

La unidad debe corresponder a un personaje que el jugador pueda poseer y equipar. No registrar modelos que no existan en ServerStorage.

## Oleadas

```lua
Waves = {
    {
        Intermission = 5,
        Groups = {
            {EnemyKey = "EnemyKeyReal", Count = 5, SpawnInterval = 1.2},
        },
    },
}
```

Los valores son ejemplo de estructura, no balance aprobado. Reemplazar claves y cantidades por los datos definitivos.

## Rewards

- Victory.Oro:
- Defeat.Oro:
- ¿Se entregan otras monedas? Definir el dueño del dato y la validación antes de añadirlas.
