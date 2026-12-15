# Shop — installation and current status

The current Shop interface is retained and can be opened from the shared
Gacha Legends navigation. The server-side purchase catalog and validation are
not complete; displayed placeholder items must not be treated as purchasable.

## Roblox Studio hierarchy

```text
ReplicatedStorage
└── StellarOdyssey (Folder)
    ├── UIController (ModuleScript)                 <- ReplicatedStorage/StellarOdyssey/UIController.luau
    └── (SummonServer creates GetSummonData RemoteFunction)

ServerScriptService
└── StellarServer (Folder)
    ├── PlayerData (ModuleScript)                   <- ServerScriptService/StellarServer/PlayerData.luau
    └── SkinGrantService (ModuleScript)             <- ServerScriptService/StellarServer/SkinGrantService.luau

StarterGui
└── ShopGui (ScreenGui)
    └── ShopClient (LocalScript)                    <- StarterGui/ShopGui/ShopClient.client.luau
```

The Shop client reads currency data through the existing
`StellarOdyssey.GetSummonData` RemoteFunction. Install the Summon server
package and shared PlayerData module before enabling this Shop client.

## SkinGrantService

Install `SkinGrantService` as a ModuleScript under the same
`ServerScriptService.StellarServer` folder as `PlayerData`. It is a
server-only helper for approved Event and Reward skin grants. Never call it
from a LocalScript or trust a client RemoteEvent to authorize a grant.

## Shared navigation

The updated `UIController` exposes open/close events. The Shop client listens
to them, and the navigation adapter opens the existing ShopGui without
rebuilding it.

## Status

- Existing Shop interface: retained.
- Navigation bridge: added; requires Studio validation.
- Purchase catalog and server purchase flow: pending.
