# Shop — instalación y estado actual

La tienda conserva su interfaz y ahora renderiza skins registradas en `CharacterSystemConfig.Skins`. Las compras pasan por `CharactersServer.CharacterAction("PurchaseSkin")`, que valida personaje, propiedad, origen, moneda, precio, saldo y guardado. No existe un catálogo activo de skins en el repositorio: la tienda mostrará un estado vacío hasta registrar artículos oficiales.

## Roblox Studio hierarchy

```text
ReplicatedStorage
└── StellarOdyssey (Folder)
    ├── UIController (ModuleScript)
    ├── CharacterSystemConfig (ModuleScript)
    └── AssetCatalog (ModuleScript)

ServerScriptService
└── StellarServer (Folder)
    ├── PlayerData (ModuleScript)
    ├── CharactersServer (Script)
    └── SkinGrantService (ModuleScript)

StarterGui
└── ShopGui (ScreenGui)
    └── ShopClient (LocalScript)
```

The Shop client reads wallet, skin ownership and character data through the existing `GetCharacterData` RemoteFunction. Install CharactersServer and the shared PlayerData module before using the Shop.

## Adding a purchasable skin

Add a real skin entry to `ReplicatedStorage/StellarOdyssey/CharacterSystemConfig.luau`:

```lua
Config.Skins = {
    Kafka_Alternate = {
        Character = "Kafka",
        DisplayName = "Alternate Attire",
        Source = "Shop",
        Currency = "Oro",
        Price = 5000,
        Model = nil,
        PreviewImage = "",
    },
}
```

This is a schema example only, not an approved skin or price. Use a real character key, an approved price/currency, and a valid model/image only when those assets exist. The server rejects unknown currencies, zero prices, unowned characters and non-Shop skin sources.

## SkinGrantService

Install `SkinGrantService` as a ModuleScript under the same `ServerScriptService.StellarServer` folder as `PlayerData`. It is a server-only helper for approved Event and Reward skin grants. Never call it from a LocalScript or trust a client RemoteEvent to authorize a grant.

## Shared navigation

The `UIController` exposes open/close events. The Shop client listens to them, and the navigation adapter opens the existing ShopGui without rebuilding it.

## Status

- Existing Shop interface: retained and connected to shared navigation.
- Skin catalog: data-driven from CharacterSystemConfig; currently empty.
- Skin purchases: server-side validation and rollback exist in CharactersServer.
- Generic bundles, points exchange and premium purchases: not implemented.
- Studio purchase testing: pending.
