-- GACHA LEGENDS - LOBBY CONFIG
-- ReplicatedStorage > LobbySystem > LobbyConfig

local Config = {}

Config.InteractionsFolder = "InteractionBlocks"
Config.DestinationsFolder = "Destinations"
Config.RemoteFolder = "LobbySystem"
Config.TransitionRemote = "LobbyTransition"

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

Config.ReturnZone = {
    Enabled = true,
    InteractionName = "ReturnToLobby",
    DisplayName = "Volver al Lobby",
    Destination = "LobbySpawn",
}

return Config
