-- GACHA LEGENDS - LOBBY INTERACTION SERVER
-- ServerScriptService > LobbyServer
--
-- Supports two server-authoritative interaction types:
-- 1) physical zone transfers using named destination parts;
-- 2) opening shared UI pages through a client RemoteEvent.
--
-- Mode selection uses TeleportAsync on the server. A mode remains locked
-- until its approved PlaceId and Enabled flag are configured in GameModeConfig.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local Config = require(
    ReplicatedStorage:WaitForChild("LobbySystem"):WaitForChild("LobbyConfig")
)

-- Create remotes before checking the optional physical Lobby model.
-- LobbyClient can initialize even when the physical Lobby map is absent.
local remoteFolder = ReplicatedStorage:FindFirstChild(Config.RemoteFolder)
if not remoteFolder then
    remoteFolder = Instance.new("Folder")
    remoteFolder.Name = Config.RemoteFolder
    remoteFolder.Parent = ReplicatedStorage
end

local lobby = workspace:FindFirstChild("Lobby")
local interactions = lobby and lobby:FindFirstChild(Config.InteractionsFolder)
local destinations = lobby and lobby:FindFirstChild(Config.DestinationsFolder)

if not lobby then
    warn("[Lobby] Workspace.Lobby no existe; se omiten transferencias fisicas, pero las interfaces siguen disponibles.")
elseif not interactions then
    warn("[Lobby] Falta la carpeta de interacciones: " .. Config.InteractionsFolder)
elseif not destinations then
    warn("[Lobby] Falta la carpeta de destinos: " .. Config.DestinationsFolder)
end

local function getOrCreateRemote(name, className)
    local remote = remoteFolder:FindFirstChild(name)
    if remote and not remote:IsA(className) then
        remote:Destroy()
        remote = nil
    end
    if not remote then
        remote = Instance.new(className)
        remote.Name = name
        remote.Parent = remoteFolder
    end
    return remote
end

local transitionRemote = getOrCreateRemote(Config.TransitionRemote, "RemoteEvent")
local openScreenRemote = getOrCreateRemote(Config.OpenScreenRemote, "RemoteEvent")
local modeTeleportFunction = getOrCreateRemote(Config.ModeTeleportFunction, "RemoteFunction")

local lastTeleportAt = {}
local lastModeRequestAt = {}
local modeElevatorAccess = {}

local function findDestination(destinationName)
    local destination = destinations and destinations:FindFirstChild(destinationName)
    if destination and destination:IsA("BasePart") then
        return destination
    end

    warn(("[Lobby] Destino '%s' no existe o no es un BasePart."):format(tostring(destinationName)))
    return nil
end

local function canInteract(player)
    local now = os.clock()
    local previous = lastTeleportAt[player]
    if previous and now - previous < Config.Teleport.Cooldown then
        return false
    end
    lastTeleportAt[player] = now
    return true
end

local function teleportPlayer(player, destinationName, bypassCooldown)
    if not bypassCooldown and not canInteract(player) then
        return false
    end

    local destination = findDestination(destinationName)
    if not destination then
        return false
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or humanoid.Health <= 0 or not root then
        return false
    end

    transitionRemote:FireClient(player, "FadeOut", Config.Teleport.FadeOutDuration)
    task.wait(Config.Teleport.FadeOutDuration)

    character = player.Character
    root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not root then
        transitionRemote:FireClient(player, "FadeIn", 0.25)
        return false
    end

    character:PivotTo(destination.CFrame * CFrame.new(0, Config.Teleport.HeightOffset, 0))

    task.delay(Config.Teleport.FadeInDelay, function()
        if player.Parent == Players then
            transitionRemote:FireClient(player, "FadeIn", 0.3)
        end
    end)
    return true
end

local function createPrompt(part, displayName, actionText, callback)
    if not part or not part:IsA("BasePart") then
        warn("[Lobby] Un bloque de interaccion no existe o no es un BasePart.")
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

    prompt.Triggered:Connect(callback)
end

-- Existing physical lobby-to-zone transfers.
for zoneKey, zoneInfo in pairs(Config.Zones) do
    local interactionPart = interactions and interactions:FindFirstChild(zoneKey)
    if interactionPart then
        if findDestination(zoneInfo.Destination) then
            createPrompt(interactionPart, zoneInfo.DisplayName, Config.Prompt.ActionText, function(player)
                teleportPlayer(player, zoneInfo.Destination)
            end)
        end
    else
        warn(("[Lobby] Falta InteractionBlocks/%s"):format(zoneKey))
    end
end

-- UI terminals can be placed anywhere in Workspace. This allows the mode
-- elevator to sit inside the Play zone rather than in the main lobby.
for interactionName, info in pairs(Config.UIInteractions or {}) do
    local found = 0
    for _, descendant in ipairs(workspace:GetDescendants()) do
        if descendant.Name == interactionName and descendant:IsA("BasePart") then
            found += 1
            createPrompt(descendant, info.DisplayName, "Abrir", function(player)
                if not canInteract(player) then
                    return
                end
                if info.ScreenKey == "GameModes" then
                    modeElevatorAccess[player] = {
                        Part = descendant,
                        OpenedAt = os.clock(),
                    }
                end
                openScreenRemote:FireClient(player, info.ScreenKey)
            end)
        end
    end
    if found == 0 then
        warn(("[Lobby] No se encontro el terminal '%s'. Se puede agregar despues."):format(interactionName))
    end
end

-- Optional return blocks can be placed in any zone.
if Config.ReturnZone.Enabled then
    local returnBlocksFound = 0
    for _, descendant in ipairs(workspace:GetDescendants()) do
        if descendant.Name == Config.ReturnZone.InteractionName and descendant:IsA("BasePart") then
            if findDestination(Config.ReturnZone.Destination) then
                createPrompt(descendant, Config.ReturnZone.DisplayName, "Regresar", function(player)
                    teleportPlayer(player, Config.ReturnZone.Destination)
                end)
                returnBlocksFound += 1
            end
        end
    end
    if returnBlocksFound == 0 then
        warn("[Lobby] No hay bloques ReturnToLobby. El regreso desde las zonas no estara disponible.")
    end
end

-- Mode teleportation is validated on the server. The client can only request
-- a key; it cannot supply a PlaceId or teleport destination.
local gameModeConfig = require(
    ReplicatedStorage:WaitForChild("GachaLegendsUI"):WaitForChild("Config"):WaitForChild("GameModeConfig")
)
local modesByKey = {}
for _, mode in ipairs(gameModeConfig.Modes or {}) do
    modesByKey[mode.Key] = mode
end

modeTeleportFunction.OnServerInvoke = function(player, modeKey)
    if type(modeKey) ~= "string" or #modeKey > 40 then
        return {Success = false, Message = "InvalidMode"}
    end

    local now = os.clock()
    local previousRequest = lastModeRequestAt[player]
    if previousRequest and now - previousRequest < 2 then
        return {Success = false, Message = "PleaseWait"}
    end
    lastModeRequestAt[player] = now

    -- Mode entry is only authorized after the player used a real elevator
    -- prompt. This prevents clients from bypassing the Play -> Elevator flow.
    local access = modeElevatorAccess[player]
    if not access or os.clock() - access.OpenedAt > 90 then
        modeElevatorAccess[player] = nil
        return {Success = false, Message = "UseModeElevatorFirst"}
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root or not access.Part or not access.Part.Parent
        or (root.Position - access.Part.Position).Magnitude > Config.Prompt.MaxActivationDistance + 10 then
        modeElevatorAccess[player] = nil
        return {Success = false, Message = "TooFarFromModeElevator"}
    end

    local mode = modesByKey[modeKey]
    if not mode then
        return {Success = false, Message = "UnknownMode"}
    end

    if mode.Enabled ~= true then
        return {Success = false, Message = "ModeNotEnabled"}
    end

    -- Preferred route: move to a named spawn part inside this Lobby place.
    -- This matches the physical zone-transfer system already used by Play.
    local destinationPart = mode.DestinationPart
    if type(destinationPart) == "string" and destinationPart ~= "" then
        local localDestination = findDestination(destinationPart)
        if localDestination then
            local moved = teleportPlayer(player, destinationPart, true)
            if not moved then
                return {Success = false, Message = "LocalTeleportFailed"}
            end
            modeElevatorAccess[player] = nil
            openScreenRemote:FireClient(player, "Home")
            return {Success = true, Message = "LocalTransferStarted"}
        end
    end

    -- Optional route: send the player to a separate published Place.
    local placeId = tonumber(mode.PlaceId)
    if not placeId or placeId <= 0 then
        return {Success = false, Message = "ModeDestinationMissing"}
    end

    local options = Instance.new("TeleportOptions")
    options:SetTeleportData({
        ModeKey = modeKey,
        Source = "GachaLegendsModeElevator",
    })

    local success, result = pcall(function()
        return TeleportService:TeleportAsync(placeId, {player}, options)
    end)

    if not success then
        warn(("[Lobby] TeleportAsync fallo para %s: %s"):format(modeKey, tostring(result)))
        return {Success = false, Message = "TeleportFailed"}
    end

    modeElevatorAccess[player] = nil
    return {Success = true, Message = "TeleportStarted"}
end

Players.PlayerRemoving:Connect(function(player)
    lastTeleportAt[player] = nil
    lastModeRequestAt[player] = nil
    modeElevatorAccess[player] = nil
end)

print("[Lobby] Interacciones, terminales UI y elevador de modos inicializados.")
