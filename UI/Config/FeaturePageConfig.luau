-- GACHA LEGENDS - FEATURE PAGE DIRECTORY
-- ReplicatedStorage > GachaLegendsUI > Config > FeaturePageConfig
--
-- These page definitions describe known systems and their current data status.
-- They do not grant rewards, create missions or activate gameplay services.

local Config = {
    Guild = {
        Title = "GUILD",
        Subtitle = "INDIVIDUAL AND CLAN PROGRESSION",
        Status = "GUILD DATA SERVICE NOT CONNECTED",
        Description = "The Lobby design separates individual guild progression from clan progression. Their points, missions and shops must remain distinct.",
        Sections = {
            {Title = "INDIVIDUAL GUILD", Detail = "Guild missions grant guild points and listed rewards. Eris and Fichas naming must be reconciled before currency fields are added.", Status = "DATA PENDING"},
            {Title = "CLAN PROGRESSION", Detail = "Clan missions add clan points and provide Seals. Clan membership, permissions and contribution rules are not connected.", Status = "DATA PENDING"},
            {Title = "GUILD SHOP", Detail = "The board describes a guild shop. Its catalog, prices and purchase validation are not defined in code.", Status = "CATALOG PENDING"},
            {Title = "CLAN SHOP", Detail = "The board describes a separate clan shop. Confirm whether it spends Seals or Fichas before implementation.", Status = "CURRENCY RULE PENDING"},
            {Title = "GUILD BATTLE PASS", Detail = "A 50-level guild-related individual track is described as progressing through guild mission points.", Status = "REWARD DATA PENDING"},
            {Title = "CLAN BATTLE PASS", Detail = "A separate clan track is described with improved rewards. Its exact level count and reward table are not confirmed.", Status = "SPECIFICATION PENDING"},
        },
    },

    Missions = {
        Title = "MISSIONS",
        Subtitle = "INDIVIDUAL AND CLAN OBJECTIVES",
        Status = "MISSION CATALOG NOT CONNECTED",
        Description = "Mission rewards must be calculated and granted by the server. No claim buttons are enabled in this design-only screen.",
        Sections = {
            {Title = "GUILD MISSIONS", Detail = "The board lists guild points, Fichas, Azuras, Oro and selected rewards such as rerolls, skins and enemy Echo Medals.", Status = "REWARD TYPES DOCUMENTED"},
            {Title = "CLAN MISSIONS", Detail = "Clan missions add points to the clan and grant Seals. Mission objectives and contribution rules are not yet defined.", Status = "REWARD TYPE DOCUMENTED"},
            {Title = "MISSION CATALOG", Detail = "Individual tasks, difficulty, progress conditions, reset schedule and exact reward quantities still need an approved catalog.", Status = "NOT IMPLEMENTED"},
            {Title = "REWARD VALIDATION", Detail = "The server must verify progress and claim state before granting any currency or item.", Status = "SERVER SERVICE REQUIRED"},
        },
    },

    BattlePass = {
        Title = "BATTLE PASS",
        Subtitle = "INDIVIDUAL AND CLAN REWARD TRACKS",
        Status = "REWARD TABLE REQUIRED — NOT ACTIVE",
        Description = "The 100-level individual pass and the guild/clan tracks are separate progression concepts. This page does not expose claim buttons until the exact reward data is imported.",
        Sections = {
            {Title = "GLOBAL INDIVIDUAL PASS", Detail = "100 levels. The current project direction uses a 1.5-month season; the Gacha Legends board card still lists 30 days, so the timer remains provisional.", Status = "100 LEVELS — TIMER PROVISIONAL"},
            {Title = "GUILD-RELATED PASS", Detail = "The Guild overview describes a 50-level individual track progressed with guild mission points.", Status = "50 LEVELS — REWARD DATA PENDING"},
            {Title = "CLAN PASS", Detail = "A separate clan track is described with better rewards. Exact level count and rewards need confirmation.", Status = "SPECIFICATION PENDING"},
            {Title = "REWARD TRACK", Detail = "The user has an existing reward design, but the level-by-level list is not present in the reviewed repository or verified board card.", Status = "IMPORT REQUIRED"},
        },
    },

    Index = {
        Title = "INDEX",
        Subtitle = "GAME KNOWLEDGE DATABASE",
        Status = "INDEX CATALOGS NOT CONNECTED",
        Description = "The Index is a reference library for planning teams and learning about the game's content.",
        Sections = {
            {Title = "CHARACTERS", Detail = "Character profiles and known attributes. The existing Characters archive remains the place to manage owned characters.", Status = "CATALOG PENDING"},
            {Title = "ENEMIES", Detail = "Enemy profiles, traits and encounter information.", Status = "CATALOG PENDING"},
            {Title = "MAPS", Detail = "Map references and environment information.", Status = "CATALOG PENDING"},
            {Title = "OBJECTS", Detail = "Items, objects and collectible references.", Status = "CATALOG PENDING"},
            {Title = "GEMS", Detail = "Gem reference entries and their documented uses.", Status = "CATALOG PENDING"},
        },
    },

    Raids = {
        Title = "RAIDS",
        Subtitle = "SPECIAL MISSIONS  /  UNIQUE OBJECTIVES",
        Status = "MATCHMAKING AND RAID SERVICE NOT CONNECTED",
        Description = "Raids are special missions with their own mechanics, objectives, enemies, dynamic events and specialized rewards.",
        Sections = {
            {Title = "DEFENSE OBJECTIVES", Detail = "Defend multiple objectives and protect important artifacts.", Status = "DESIGN NOTES"},
            {Title = "ELIMINATION AND ESCORT", Detail = "Eliminate specific enemies and escort units through an encounter.", Status = "DESIGN NOTES"},
            {Title = "MECHANISMS AND PORTALS", Detail = "Activate mechanisms and close portals as part of raid objectives.", Status = "DESIGN NOTES"},
            {Title = "RECOVERY AND SURVIVAL", Detail = "Recover resources or survive for a specified duration.", Status = "DESIGN NOTES"},
            {Title = "RAID REWARDS", Detail = "Each raid requires its own server-owned reward table and completion validation.", Status = "REWARD DATA PENDING"},
        },
    },

    Events = {
        Title = "EVENTS",
        Subtitle = "LIMITED-TIME ACTIVITIES",
        Status = "EVENT CATALOG NOT CONNECTED",
        Description = "Event schedules, objectives, shops and rewards must be driven by a server-owned event configuration.",
        Sections = {
            {Title = "ACTIVE EVENTS", Detail = "No active event schedule is connected to this screen.", Status = "DATA PENDING"},
            {Title = "EVENT MISSIONS", Detail = "Event-specific objectives and progress rules are not configured.", Status = "DATA PENDING"},
            {Title = "EVENT REWARDS", Detail = "Reward pools, claim limits and event currency rules are not configured.", Status = "DATA PENDING"},
        },
    },

    Profile = {
        Title = "PROFILE",
        Subtitle = "PLAYER IDENTITY  /  STATISTICS  /  CUSTOMIZATION",
        Status = "PROFILE DATA SERVICE NOT CONNECTED",
        Description = "The profile design includes player statistics, nametags and editable profile elements. Values must come from authoritative player data.",
        Sections = {
            {Title = "PLAYER OVERVIEW", Detail = "Player identity and account progression summary.", Status = "DATA PENDING"},
            {Title = "STATISTICS", Detail = "Gameplay statistics will appear only after their server-side tracking fields are defined.", Status = "DATA PENDING"},
            {Title = "NAMETAGS", Detail = "Unlockable and selectable nametags. Ownership and equip validation are not connected.", Status = "DATA PENDING"},
            {Title = "PROFILE CUSTOMIZATION", Detail = "Editable profile elements and presentation settings need a defined asset catalog.", Status = "CATALOG PENDING"},
        },
    },

    Settings = {
        Title = "SETTINGS",
        Subtitle = "GAME AND INTERFACE PREFERENCES",
        Status = "SETTINGS CATALOG NOT DEFINED",
        Description = "The settings screen is reserved for player preferences. No settings are saved or changed by this page yet.",
        Sections = {
            {Title = "AUDIO", Detail = "Audio preference options and persistence have not been defined.", Status = "SPECIFICATION PENDING"},
            {Title = "VISUAL", Detail = "Visual quality and effect preferences have not been defined.", Status = "SPECIFICATION PENDING"},
            {Title = "INTERFACE", Detail = "Interface layout and accessibility preferences have not been defined.", Status = "SPECIFICATION PENDING"},
        },
    },
}

return Config
