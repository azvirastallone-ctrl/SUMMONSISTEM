-- GACHA LEGENDS - LOBBY CONFIG
-- ReplicatedStorage > LobbySystem > LobbyConfig

local Config = {}

Config.InteractionsFolder = "InteractionBlocks"
Config.DestinationsFolder = "Destinations"
Config.RemoteFolder = "LobbySystem"
Config.TransitionRemote = "LobbyTransition"
Config.OpenScreenRemote = "OpenScreen"
Config.ModeTeleportFunction = "RequestModeTeleport"

Config.Prompt = {
    ActionText = "Entrar",
    HoldDuration = 0,
    MaxActivationDistance = 12,
    RequiresLineOfSight = false,
    KeyboardKeyCode = Enum.KeyCode.E,
    GamepadKeyCode = Enum.KeyCode.ButtonX,
}

Config.Teleport = {
    HeightOffset = 3,
    Cooldown = 1.5,
    FadeOutDuration = 0.25,
    FadeInDelay = 0.15,
}

-- Physical lobby-zone transfers. Keep the existing part names and destinations.
Config.Zones = {
    Traits = {DisplayName = "Traits", Destination = "TraitsSpawn"},
    Guild = {DisplayName = "Gremio", Destination = "GuildSpawn"},
    NPCs = {DisplayName = "NPCs", Destination = "NPCsSpawn"},
    Enchantment = {DisplayName = "Enchantment", Destination = "EnchantmentSpawn"},
    Laboratory = {DisplayName = "Laboratorio", Destination = "LaboratorySpawn"},
    Index = {DisplayName = "Index", Destination = "IndexSpawn"},
    Sewing = {DisplayName = "Costura / Skins", Destination = "SewingSpawn"},
    Milestones = {DisplayName = "Milestones", Destination = "MilestonesSpawn"},
    AFK = {DisplayName = "AFK", Destination = "AFKSpawn"},
    Play = {DisplayName = "Play", Destination = "PlaySpawn"},
    CoordinatedAttacks = {DisplayName = "Ataques coordinados", Destination = "CoordinatedAttacksSpawn"},
    Evolutions = {DisplayName = "Evoluciones", Destination = "EvolutionsSpawn"},
    Ascensions = {DisplayName = "Ascensiones", Destination = "AscensionsSpawn"},
    Rewards = {DisplayName = "Recompensas", Destination = "RewardsSpawn"},
    GeneralInfo = {DisplayName = "Informacion general", Destination = "GeneralInfoSpawn"},
}

-- Named BaseParts can be placed anywhere in Workspace, including inside a
-- zone. Their ProximityPrompts open the corresponding shared UI page.
-- ModeElevator belongs in/near PlaySpawn and opens the mode-selection screen.
Config.UIInteractions = {
    CharactersTerminal = {DisplayName = "Archivo de personajes", ScreenKey = "Characters"},
    SummonTerminal = {DisplayName = "Summon", ScreenKey = "Summon"},
    ShopTerminal = {DisplayName = "Tienda", ScreenKey = "Shop"},
    BattlePassTerminal = {DisplayName = "Battle Pass", ScreenKey = "BattlePass"},
    MissionBoard = {DisplayName = "Misiones", ScreenKey = "Missions"},
    GuildTerminal = {DisplayName = "Gremio", ScreenKey = "Guild"},
    IndexTerminal = {DisplayName = "Index", ScreenKey = "Index"},
    EnchantmentTerminal = {DisplayName = "Enchantment", ScreenKey = "Enchantment"},
    RaidsTerminal = {DisplayName = "Raids", ScreenKey = "Raids"},
    EventsTerminal = {DisplayName = "Eventos", ScreenKey = "Events"},
    SettingsTerminal = {DisplayName = "Configuracion", ScreenKey = "Settings"},
    ProfileTerminal = {DisplayName = "Perfil", ScreenKey = "Profile"},
    ModeElevator = {DisplayName = "Elevador de modos", ScreenKey = "GameModes"},
}

Config.ReturnZone = {
    Enabled = true,
    InteractionName = "ReturnToLobby",
    DisplayName = "Volver al Lobby",
    Destination = "LobbySpawn",
}

return Config
