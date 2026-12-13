# Gacha Legends — UI foundation

This folder contains the shared UI foundation. It is intentionally additive: existing
Summon, Characters, and Shop clients remain untouched until each screen is migrated
and tested against its existing remotes.

## Roblox installation

Create a Folder named `GachaLegendsUI` under `ReplicatedStorage`, then add these
ModuleScripts using the matching file names:

- `Theme` ← `Theme.luau`
- `Components` ← `Components.luau`
- `ScreenRegistry` ← `ScreenRegistry.luau`

Do not move or rename the existing `ReplicatedStorage.StellarOdyssey` folder.
The current game systems still depend on it.

## Design direction

Hybrid reference: Wuthering Waves' full-screen character presentation, restrained
panels, navigation hierarchy, and animated transitions combined with Honkai: Star
Rail's clear information grouping, rarity language, and compact data panels.

Gacha Legends keeps its own identity: deep charcoal backgrounds, cool silver
surfaces, restrained warm-gold highlights, and element/rarity accents.

## Migration rules

1. Do not replace existing remotes, DataStore schemas, summon logic, pity, rotation,
   character progression, duplicate conversion, or inventory keys as part of a UI pass.
2. A screen may call only remotes already implemented by its server system.
3. Screens must be independently openable/closable and must not destroy other
   ScreenGuis or shared Lighting effects.
4. Shared components may create presentation objects; they must not invent game data.
5. Missing assets remain empty slots. Do not substitute generated placeholder art.
6. Each migrated screen is tested in Studio before the next legacy screen is changed.

## Planned screen inventory

Core: Home, Characters, Summon, Inventory, Weapons/Armory, Enchantment, Shop,
Guild, Missions, Index, Battle Pass, Game Modes, Profile, Settings.

Game-mode selection/detail pages: History, Raids, Legend, Infinite, Endless,
Almighty, Dungeons, Chaos, O'Clock, Ranked/PvP, Events.

Secondary lobby/features from Trello: Costura/Skins, Laboratorio (fusion/evolution/
ascension), AFK, Milestones, NPC interaction, code redemption, daily/weekly rewards.

The planned inventory is a UI scope, not a claim that all underlying gameplay
systems already exist.
