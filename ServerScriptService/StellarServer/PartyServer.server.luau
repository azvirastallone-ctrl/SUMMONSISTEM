--========================================================
-- GACHA LEGENDS - PARTY SERVER
-- Server-authoritative parties and invitations within the current server.
-- Maximum party size: 6 players, including the leader.
--========================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MAX_PARTY_SIZE = 6
local Stellar = ReplicatedStorage:WaitForChild("StellarOdyssey")
local ServerFolder = script.Parent
local PlayerData = require(ServerFolder:WaitForChild("PlayerData"))
local Assets = require(Stellar:WaitForChild("AssetCatalog"))

local function ensureRemote(name, className)
    local remote = Stellar:FindFirstChild(name)
    if remote and not remote:IsA(className) then
        remote:Destroy()
        remote = nil
    end
    if not remote then
        remote = Instance.new(className)
        remote.Name = name
        remote.Parent = Stellar
    end
    return remote
end

local GetPartyState = ensureRemote("GetPartyState", "RemoteFunction")
local PartyAction = ensureRemote("PartyAction", "RemoteFunction")
local PartyInvite = ensureRemote("PartyInvite", "RemoteEvent")
local PartyUpdated = ensureRemote("PartyUpdated", "RemoteEvent")

local parties = {}
local playerParty = {}
local invitations = {}

local function getPartyFor(player)
    local leaderId = playerParty[player.UserId]
    return leaderId and parties[leaderId] or nil
end

local function getMemberCount(party)
    local count = 0
    for userId in pairs(party.Members) do
        if Players:GetPlayerByUserId(userId) then count += 1 end
    end
    return count
end

local function getEquippedUnits(member)
    local data = PlayerData.Get(member)
    if not data or data.Loaded ~= true then return {} end

    -- Only the committed lineup is exposed to Party. Preset browsing/editing
    -- never changes this field; EQUIP TEAM is the only action that commits it.
    local equippedTeam = type(data.EquippedTeam) == "table" and data.EquippedTeam or {}
    local units = {}

    for slot = 1, 6 do
        local characterKey = equippedTeam[tostring(slot)] or equippedTeam[slot]
        if type(characterKey) == "string" and characterKey ~= "" then
            local info = Assets.GetCharacterInfo(characterKey) or {}
            local image = Assets.GetCharacterArt(characterKey, "Portrait")
            table.insert(units, {
                Slot = slot,
                Key = characterKey,
                Name = info.Name or characterKey,
                Rarity = tonumber(info.Rarity) or 0,
                Image = type(image) == "string" and image or "",
            })
        end
    end
    return units
end

local function snapshot(party)
    if not party then return nil end
    local members = {}
    for userId in pairs(party.Members) do
        local member = Players:GetPlayerByUserId(userId)
        if member then
            table.insert(members, {
                UserId = member.UserId,
                Name = member.Name,
                DisplayName = member.DisplayName,
                IsLeader = member.UserId == party.LeaderUserId,
                Level = math.max(1, math.floor(tonumber((PlayerData.Get(member) or {}).PlayerLevel) or 1)),
                Wins = math.max(0, math.floor(tonumber((PlayerData.Get(member) or {}).Wins) or 0)),
                Losses = math.max(0, math.floor(tonumber((PlayerData.Get(member) or {}).Losses) or 0)),
                Rank = tostring((PlayerData.Get(member) or {}).Rank or "UNRANKED"),
                ActiveTeamPreset = math.clamp(math.floor(tonumber((PlayerData.Get(member) or {}).ActiveTeamPreset) or 1), 1, 6),
                EquippedUnits = getEquippedUnits(member),
            })
        end
    end
    table.sort(members, function(a, b)
        if a.IsLeader ~= b.IsLeader then return a.IsLeader end
        return a.Name:lower() < b.Name:lower()
    end)
    return {
        LeaderUserId = party.LeaderUserId,
        Members = members,
        IsLeader = false,
        MaxMembers = MAX_PARTY_SIZE,
    }
end

local function broadcast(party)
    if not party then return end
    for userId in pairs(party.Members) do
        local member = Players:GetPlayerByUserId(userId)
        if member then
            local state = snapshot(party)
            state.IsLeader = member.UserId == party.LeaderUserId
            PartyUpdated:FireClient(member, state)
        end
    end
end

local function removeFromParty(player)
    local leaderId = playerParty[player.UserId]
    if not leaderId then return end
    local party = parties[leaderId]
    playerParty[player.UserId] = nil
    if not party then return end
    party.Members[player.UserId] = nil

    if player.UserId == party.LeaderUserId then
        local nextLeaderId
        for userId in pairs(party.Members) do
            if Players:GetPlayerByUserId(userId) and (not nextLeaderId or userId < nextLeaderId) then
                nextLeaderId = userId
            end
        end
        if nextLeaderId then
            parties[nextLeaderId] = party
            parties[leaderId] = nil
            party.LeaderUserId = nextLeaderId
            for userId in pairs(party.Members) do playerParty[userId] = nextLeaderId end
        else
            parties[leaderId] = nil
            return
        end
    elseif next(party.Members) == nil then
        parties[leaderId] = nil
        return
    end
    broadcast(party)
end

GetPartyState.OnServerInvoke = function(player)
    local party = getPartyFor(player)
    local state = snapshot(party)
    if state then state.IsLeader = party.LeaderUserId == player.UserId end

    local pending = {}
    for leaderId, invite in pairs(invitations[player.UserId] or {}) do
        local leader = Players:GetPlayerByUserId(leaderId)
        if leader and invite.ExpiresAt > os.time() then
            table.insert(pending, {
                LeaderUserId = leaderId,
                Name = leader.DisplayName,
                Username = leader.Name,
            })
        end
    end
    local selfMember = {
        UserId = player.UserId,
        Name = player.Name,
        DisplayName = player.DisplayName,
        IsLeader = state == nil or (party and party.LeaderUserId == player.UserId) or false,
        Level = math.max(1, math.floor(tonumber((PlayerData.Get(player) or {}).PlayerLevel) or 1)),
        Wins = math.max(0, math.floor(tonumber((PlayerData.Get(player) or {}).Wins) or 0)),
        Losses = math.max(0, math.floor(tonumber((PlayerData.Get(player) or {}).Losses) or 0)),
        Rank = tostring((PlayerData.Get(player) or {}).Rank or "UNRANKED"),
        EquippedUnits = getEquippedUnits(player),
    }
    return {Success = true, Party = state, SelfMember = selfMember, Invitations = pending}
end

PartyAction.OnServerInvoke = function(player, action, payload)
    payload = type(payload) == "table" and payload or {}

    if action == "Invite" then
        local targetId = tonumber(payload.TargetUserId)
        local target = targetId and Players:GetPlayerByUserId(targetId)
        if not target or target == player then
            return {Success = false, Error = "PlayerNotInServer"}
        end

        local party = getPartyFor(player)
        if party and party.LeaderUserId ~= player.UserId then
            return {Success = false, Error = "OnlyLeaderCanInvite"}
        end
        if playerParty[target.UserId] then
            return {Success = false, Error = "PlayerAlreadyInParty"}
        end
        if party and getMemberCount(party) >= MAX_PARTY_SIZE then
            return {Success = false, Error = "PartyFull"}
        end

        if not party then
            party = {LeaderUserId = player.UserId, Members = {[player.UserId] = true}}
            parties[player.UserId] = party
            playerParty[player.UserId] = player.UserId
        end

        invitations[target.UserId] = invitations[target.UserId] or {}
        invitations[target.UserId][player.UserId] = {ExpiresAt = os.time() + 120}
        PartyInvite:FireClient(target, {
            LeaderUserId = player.UserId,
            LeaderName = player.DisplayName,
            ExpiresIn = 120,
        })
        return {Success = true, Message = "InvitationSent"}
    elseif action == "Accept" then
        local leaderId = tonumber(payload.LeaderUserId)
        local leader = leaderId and Players:GetPlayerByUserId(leaderId)
        local invite = leaderId and invitations[player.UserId] and invitations[player.UserId][leaderId]
        if not leader or not invite or invite.ExpiresAt < os.time() then
            return {Success = false, Error = "InvitationExpired"}
        end
        if playerParty[player.UserId] then
            return {Success = false, Error = "AlreadyInParty"}
        end
        local party = parties[leaderId]
        if not party then
            return {Success = false, Error = "PartyNoLongerExists"}
        end
        if getMemberCount(party) >= MAX_PARTY_SIZE then
            invitations[player.UserId][leaderId] = nil
            return {Success = false, Error = "PartyFull"}
        end

        party.Members[player.UserId] = true
        playerParty[player.UserId] = leaderId
        invitations[player.UserId][leaderId] = nil
        broadcast(party)
        return {Success = true, Message = "JoinedParty"}
    elseif action == "Decline" then
        local leaderId = tonumber(payload.LeaderUserId)
        if leaderId and invitations[player.UserId] then
            invitations[player.UserId][leaderId] = nil
        end
        return {Success = true}
    elseif action == "Leave" then
        removeFromParty(player)
        return {Success = true}
    elseif action == "Kick" then
        local targetId = tonumber(payload.TargetUserId)
        local party = getPartyFor(player)
        if not party or party.LeaderUserId ~= player.UserId then
            return {Success = false, Error = "OnlyLeaderCanKick"}
        end
        if not targetId or not party.Members[targetId] or targetId == player.UserId then
            return {Success = false, Error = "InvalidPartyMember"}
        end
        local target = Players:GetPlayerByUserId(targetId)
        if target then
            removeFromParty(target)
        else
            party.Members[targetId] = nil
        end
        broadcast(party)
        return {Success = true}
    end

    return {Success = false, Error = "UnknownAction"}
end

-- Push fresh loadout snapshots to all party members after EQUIP TEAM.
task.spawn(function()
    while true do
        task.wait(2)
        for _, activeParty in pairs(parties) do
            broadcast(activeParty)
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    removeFromParty(player)
    invitations[player.UserId] = nil
    for _, pending in pairs(invitations) do
        pending[player.UserId] = nil
    end
end)
