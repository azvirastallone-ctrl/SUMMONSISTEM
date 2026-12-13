# Gacha Legends — feature specifications from the project board

This document consolidates the existing GACHA LEGENDS Trello board into a
technical reference. It separates confirmed design notes from unresolved
conflicts. It does not claim that the listed systems are implemented.

## 1. Lobby areas

The project board describes the Lobby as the social hub where players wait for
matches and access shops, units and system zones.

| Zone | Purpose described on the board |
| --- | --- |
| Enchantment | Traits, potions and elixirs that grant additional benefits in exchange for a currency |
| Armory | Character weapons and equipment for Beta troops |
| Index | Reference information for characters, enemies, maps, objects and gems |
| Guild | Individual and clan progression, missions and shops |
| NPCs | Interactions with NPCs |
| Laboratory | A separate progression area |
| Sewing | Skins and cosmetic customization |
| Milestones | Milestone rewards |
| AFK | AFK rewards |
| Play | Enter a game mode |
| Evolutions / Ascensions | Unit development zones |
| Rewards | Claimable rewards |
| General Info | General game information |

### Current Lobby integration gaps

- `LobbySystem` currently teleports through physical ProximityPrompts.
- It has separate `Traits` and `Enchantment` interaction zones, while the
  board groups traits inside Enchantment. Confirm whether these are separate
  rooms or one combined zone before changing the config.
- The current LobbyConfig has no dedicated Armory interaction zone.
- The shared UI has a read-only Armory screen, but it does not replace the
  physical Lobby destination.
- The current Lobby teleport system has no UI-driven teleport API. Do not call
  the server's local teleport function from a LocalScript.

## 2. Enchantment and traits

The board describes Enchantment as a way to apply additional benefits to units.
The latest zone description names Oro as the cost currency and mentions a
Legendary trait pity of 350 rerolls. Another Lobby-functions card mentions Gems,
so the currency is not yet consistent.

Trait names and effects currently listed:

| Trait | Listed effect |
| --- | --- |
| Power Up | +4% to +6% damage |
| Swift Mind | -4% to -6% cooldown |
| Reach | -5% to +8% range |
| Iron Skin | -5% to +7% defense |
| Sharpened Edge | +8% to +12% critical damage |
| Keen Eye | +4% to +6% critical chance |
| Ruthless Force | +10% damage |
| Arcane Clarity | -10% cooldown |
| Sniper | +12% range |
| Steel Body | +10% defense |
| Predator's Strike | +15% critical damage |
| Lucky Star | +9% critical chance |
| Chi Stream | +10% energy recharge |
| Focused Warrior | +10% damage, +10% defense, +15% health |
| Critical Pulse | +9% critical chance, +15% critical damage |
| Caster | -15% cooldown, +10% energy recharge |
| Toxic Soul | +15% damage over time, +10% defense penetration |
| Ghost Step | +15% dodge, +15% speed |
| Hawkeye | +15% range, +15% damage |
| Altruist's Touch | +15% healing, +15% defense, +20% health |
| Soul Burner | +20% damage over time, +15% defense penetration, +15% damage |
| Time Reaver | -20% cooldown, +15% energy recharge, +15% critical chance |
| Divine Pulse | +25% healing |

Several values use ranges or unusual negative-to-positive ranges. Do not put
these into a live gameplay config until their final values, eligible unit types,
stacking rules and currency cost are confirmed.

## 3. Inventory and currencies

The planned Inventory scope includes troops, materials, objects and accessories.
The current PlayerData currency fields are:

- Azuras
- Oro
- Astralitas
- Stardust
- PremiumStardust
- GoldenTicket
- BlueTicket

The project board also describes additional economy categories:

| Currency / category | Intended use described |
| --- | --- |
| Credits | General shops, objects, skins, troops and accessories |
| Oro | Legend shop and general gameplay purchases |
| Gems | Beta-mode purchases |
| Eris / Guild tokens | Guild shop |
| Seals | Clan shop |
| Incognito — Season | Seasonal items |
| Incognito — Events | Event-specific items |
| Incognito — Raids | Raid shop |

The board uses both “Eris” and “Fichas” for guild currency in different
descriptions. The existing PlayerData schema does not yet contain every
currency listed above. Additions require a reviewed data migration; do not
silently add or rename currency fields in the current DataStore.

## 4. Armory and cosmetics

- Armory covers weapons for characters and equipment for Beta troops.
- The current read-only Armory screen displays the existing character weapon
  collection only.
- The board describes a skin shop based on crates with 3★, 4★ and 5★ skin
  rarities.
- The existing SkinGrantService accepts only server-authorized Event or Reward
  grants. It is not a purchase service.
- Crate prices, item pools, odds, duplicates and purchase validation are not
  fully specified and must not be invented.

## 5. Guild, missions and Battle Pass

The board describes two Guild areas: individual progression and clan
progression.

- Individual guild missions grant guild points, currency/tokens, Azuras, Oro
  and selected rewards such as rerolls, skins or enemy Echo Medals.
- Clan missions grant clan points and Seals for the clan shop.
- Guild and clan progression should remain separate from the individual
  character progression system.
- The board describes a guild Battle Pass with 50 levels in one zone overview.
- The individual Battle Pass is described as a 100-level track in two separate
  cards, but those cards disagree on its reset schedule.
- Current working project direction from earlier planning is a 100-level pass
  refreshed every 1.5 months. Treat that as provisional until the board is
  reconciled; do not hard-code a season timer yet.
- Clan Battle Pass reward improvements are mentioned, but the full reward
  tables and point formulas are not present in the reviewed descriptions.

Missions should be the source of BP EXP / guild points only after a server-owned
mission catalog, progress rules and reward table are defined.

## 6. Game modes

The board's mode catalogue includes:

- Story / History
- Raids
- Legend
- Infinite
- Endless
- Almighty
- Dungeons
- Chaos
- O'Clock
- Ranked / PvP
- Events
- AFK

Only some modes have detailed mechanics in the reviewed cards. Do not create
fake matchmaking, queue or reward actions for modes that do not yet have a
server implementation.

### Dungeon mode — described mechanics

- PvE tactical exploration through 12 connected rooms per run.
- Branching paths include safer routes and riskier routes with better rewards.
- There are no traditional waves; the player's units are the run's survival
  condition.
- If all units fall, the run ends.
- Rooms can contain combat, traps, events, treasure or bosses.
- A temporary random perk can affect enemies or the map and is removed when
  advancing to the next room.
- Bosses drop keys required to open later boss paths.
- A safe rest area and traveling merchant appear every three rooms. The
  merchant can support formation changes, healing and temporary purchases.

These mechanics are design notes, not implemented server behavior.

### Raids — described mechanics

Raids are intended as special missions with unique mechanics, objectives,
enemies, dynamic events and specialized rewards. Listed objective examples:

- Defend multiple objectives.
- Eliminate specific enemies.
- Protect artifacts.
- Escort units.
- Activate mechanisms.
- Close portals.
- Recover resources.
- Survive for a set duration.

Individual raid rules, maps, rewards and matchmaking still need their own
server-side definitions.

## 7. Index and profile

- Index is intended to document characters, enemies, maps, objects and gems.
- The Profile direction includes player statistics and profile customization.
- Nametags and editable profile elements were previously discussed as profile
  features.
- Do not display invented statistics; connect only fields that exist in the
  authoritative player data.

## 8. Conflicts to resolve before server implementation

1. Enchantment currency: Oro in the zone description versus Gems in another
   Lobby-functions card.
2. Traits versus Enchantment: separate Lobby zones in LobbyConfig versus a
   combined zone in the project board.
3. Individual Battle Pass reset: 30 days / one version, 30 days / two versions,
   and the current 1.5-month planning direction.
4. Guild currency: Eris versus Fichas naming.
5. Guild Battle Pass: the board mentions 50 levels, while individual Battle
   Pass descriptions mention 100.
6. Shop crates: prices, drop pools, odds, duplicate handling and server
   purchase validation.
7. Non-Dungeon modes: complete rules, queue/matchmaking, party size, rewards
   and win/loss conditions.

## Board references

- [ZONAS](https://trello.com/c/RBDHVt9H/4-zonas)
- [ZONAS INFO GENERAL](https://trello.com/c/eoU8RHtn/27-zonas-info-general)
- [FUNCIONES LOBBY](https://trello.com/c/JdmSMDAX/8-funciones-lobby)
- [MODOS DE JUEGO](https://trello.com/c/N8jFfsDJ/1-modos-de-juego)
- [DUGEONS MODE](https://trello.com/c/Ts2Ep6f1/50-%F0%9F%8F%B0-dugeons-mode)
- [RAIDS](https://trello.com/c/E7fSu56X/55-%E2%9A%94%EF%B8%8F-raids)
- [BATTLEPASS — version A](https://trello.com/c/ebMTk7Y0/30-battlepass)
- [BATTLEPASS — version B](https://trello.com/c/KUvhTg75/33-battlepass)
- [MISIONES](https://trello.com/c/Jp1QldBx/45-misiones)
- [INVENTARIO](https://trello.com/c/XVV4osUv/27-inventario)
- [INVENTARIO DE TROPA](https://trello.com/c/s3vAoMum/45-inventario-de-tropa)
- [INDEX](https://trello.com/c/WDre1QZq/86-index)
- [SHOP — skin crates](https://trello.com/c/9TCtvBiJ/95-informacion-general-de-la-putisima-tienda)
