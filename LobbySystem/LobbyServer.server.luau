-- GACHA LEGENDS - LOBBY TELEPORT SERVER
-- ServerScriptService > LobbyServer

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(
    ReplicatedStorage:WaitForChild("LobbySystem"):WaitForChild("LobbyConfig")
)

local lobby = workspace:WaitForChild("Lobby")
local interactions = lobby:WaitForChild(Config.InteractionsFolder)
local destinations = lobby:WaitForChild(Config.DestinationsFolder)

local remoteFolder = ReplicatedStorage:FindFirstChild(Config.RemoteFolder)
if not remoteFolder then
    remoteFolder = Instance.new("Folder")
    remoteFolder.Name = Config.RemoteFolder
    remoteFolder.Parent = ReplicatedStorage
end

local transitionRemote = remoteFolder:FindFirstChild(Config.TransitionRemote)
if not transitionRemote then
    transitionRemote = Instance.new("RemoteEvent")
    transitionRemote.Name = Config.TransitionRemote
    transitionRemote.Parent = remoteFolder
end

local lastTeleportAt = {}

local function findDestination(destinationName)
    local destination = destinations:FindFirstChild(destinationName)
    if destination and destination:IsA("BasePart") then
        return destination
    end

    warn(("[Lobby] Destino '%s' no existe o no es un BasePart."):format(destinationName))
    return nil
end

local function teleportPlayer(player, destinationName)
    local now = os.clock()
    if lastTeleportAt[player] and now - lastTeleportAt[player] < Config.Teleport.Cooldown then
        return
    end

    local destination = findDestination(destinationName)
    if not destination then
        return
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or humanoid.Health <= 0 or not root then
        return
    end

    lastTeleportAt[player] = now
    transitionRemote:FireClient(player, "FadeOut", Config.Teleport.FadeOutDuration)
    task.wait(Config.Teleport.FadeOutDuration)

    character = player.Character
    root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not root then
        transitionRemote:FireClient(player, "FadeIn", 0.25)
        return
    end

    -- Lee el CFrame actual: mover el bloque destino no requiere editar código.
    character:PivotTo(destination.CFrame * CFrame.new(0, Config.Teleport.HeightOffset, 0))

    task.delay(Config.Teleport.FadeInDelay, function()
        if player.Parent == Players then
            transitionRemote:FireClient(player, "FadeIn", 0.3)
        end
    end)
end

local function createPrompt(part, displayName, destinationName, actionText)
    if not part or not part:IsA("BasePart") then
        warn("[Lobby] Un bloque de interacción no existe o no es un BasePart.")
        return
    end

    if not findDestination(destinationName) then
        warn(("[Lobby] No se habilito '%s' porque falta su destino."):format(displayName))
        return
    end

    local oldPrompt = part:FindFirstChild("LobbyPrompt")
    if oldPrompt then
        oldPrompt:Destroy()
    end

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "LobbyPrompt"
    prompt.ActionText = actionText or Config.Prompt.ActionText
    prompt.ObjectText = displayName
    prompt.HoldDuration = Config.Prompt.HoldDuration
    prompt.MaxActivationDistance = Config.Prompt.MaxActivationDistance
    prompt.RequiresLineOfSight = Config.Prompt.RequiresLineOfSight
    prompt.KeyboardKeyCode = Config.Prompt.KeyboardKeyCode
    prompt.GamepadKeyCode = Config.Prompt.GamepadKeyCode
    prompt.Parent = part

    prompt.Triggered:Connect(function(player)
        teleportPlayer(player, destinationName)
    end)
end

-- Bloques principales de acceso a cada zona.
for zoneKey, zoneInfo in pairs(Config.Zones) do
    local interactionPart = interactions:FindFirstChild(zoneKey)
    if interactionPart then
        createPrompt(interactionPart, zoneInfo.DisplayName, zoneInfo.Destination)
    else
        warn(("[Lobby] Falta InteractionBlocks/%s"):format(zoneKey))
    end
end

-- Puedes colocar varios bloques llamados ReturnToLobby en cualquier zona.
-- Todos devolveran al jugador al mismo LobbySpawn.
if Config.ReturnZone.Enabled then
    local returnBlocksFound = 0

    for _, descendant in ipairs(workspace:GetDescendants()) do
        if descendant.Name == Config.ReturnZone.InteractionName and descendant:IsA("BasePart") then
            createPrompt(
                descendant,
                Config.ReturnZone.DisplayName,
                Config.ReturnZone.Destination,
                "Regresar"
            )
            returnBlocksFound += 1
        end
    end

    if returnBlocksFound == 0 then
        warn("[Lobby] No hay bloques ReturnToLobby. El regreso desde las zonas no estara disponible.")
    end
end

Players.PlayerRemoving:Connect(function(player)
    lastTeleportAt[player] = nil
end)

print("[Lobby] Sistema de teletransportacion inicializado.")
