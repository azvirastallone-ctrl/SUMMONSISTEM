# Codes — canje seguro

## Archivos

- `ReplicatedStorage/GachaLegendsUI/Config/CodeConfig.luau`: catálogo server-owned. Está vacío por defecto.
- `ServerScriptService/StellarServer/CodeService.luau`: valida código, expiración, recompensas permitidas, ledger y rollback.
- `ServerScriptService/StellarServer/CodeServer.server.luau`: crea `GachaLegendsUI/Remotes/RedeemCode` y limita frecuencia.
- `ReplicatedStorage/GachaLegendsUI/Screens/HomeScreen.luau`: panel Codes del teléfono conectado al RemoteFunction.
- `ServerScriptService/StellarServer/PlayerData.luau`: campo backward-compatible `RedeemedCodes` en el perfil existente.

## Recompensas permitidas en esta primera versión

- Monedas: Azuras, Oro, Astralitas, Stardust y PremiumStardust.
- Tickets: Golden y Blue.

No se aceptan desde el catálogo claves arbitrarias de inventario, asset IDs ni scripts. Las skins/unidades deben pasar por grant adapters específicos del servidor antes de ser compatibles con Codes.

## Activar un código

Añade una entrada con clave en mayúsculas a `CodeConfig.Codes`:

```lua
WELCOME = {
    Enabled = true,
    ExpiresAt = 0,
    MaxRedemptionsPerPlayer = 1,
    Rewards = {
        Azuras = 100,
        Oro = 500,
        Tickets = {Golden = 1},
    },
},
```

El ejemplo es solo la forma del catálogo, no un código activo ni una recomendación de balance. Sustituye cantidades por valores aprobados. El servicio normaliza espacios y mayúsculas, rechaza caracteres fuera de A-Z/0-9/_/-, y bloquea canjes repetidos según el límite configurado.

## Reglas

- El cliente solo envía el texto del código; nunca define las recompensas.
- El servidor comprueba perfil cargado, catálogo, fecha de expiración y ledger.
- Los grants se guardan en el mismo PlayerData.
- Si falla el guardado, el servicio revierte las monedas, tickets y registro del canje en memoria.
- El catálogo permanece vacío hasta que existan códigos oficiales.
- Prueba el flujo en un universo privado con DataStore habilitado antes de activar códigos en producción.
