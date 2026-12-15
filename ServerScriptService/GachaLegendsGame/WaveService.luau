-- GACHA LEGENDS - WAVE SERVICE
-- ServerScriptService > GachaLegendsGame > WaveService (ModuleScript)

local Players = game:GetService("Players")
local MissionService = require(game:GetService("ServerScriptService"):WaitForChild("StellarServer"):WaitForChild("MissionService"))

local WaveService = {}

function WaveService.Run(match, config, enemyService, activeEnemiesFolder, onState)
    local waves = match.MapConfig.Waves
    if type(waves) ~= "table" or #waves == 0 then
        return "Aborted", "WavesNotConfigured"
    end

    for waveIndex, wave in ipairs(waves) do
        if match.State ~= "Running" then return "Aborted", "MatchStopped" end
        if match.BaseHealth <= 0 then return "Defeat", "BaseDestroyed" end

        match.CurrentWave = waveIndex
        if onState then onState(match) end

        for _, group in ipairs(wave.Groups or {}) do
            local count = math.clamp(math.floor(tonumber(group.Count) or 0), 0, 500)
            local interval = math.max(0.05, tonumber(group.SpawnInterval) or 1)
            for _ = 1, count do
                if match.State ~= "Running" or match.BaseHealth <= 0 then break end
                local ok, reason = enemyService.Spawn(match, group.EnemyKey, config, activeEnemiesFolder)
                if not ok then
                    warn("[GachaLegendsGame] Enemy spawn failed:", reason, group.EnemyKey)
                    return "Aborted", "EnemySpawnFailed:" .. tostring(reason)
                end
                if onState then onState(match) end
                task.wait(interval)
            end
        end

        while match.State == "Running" and match.BaseHealth > 0 and match.AliveEnemies > 0 do
            if onState then onState(match) end
            task.wait(0.25)
        end

        if match.BaseHealth <= 0 then
            return "Defeat", "BaseDestroyed"
        end
        if match.State ~= "Running" then
            return "Aborted", "MatchStopped"
        end

        for _, player in ipairs(match.Players) do
            if player.Parent == Players then
                MissionService.RecordProgress(player, "WavesCleared", 1)
            end
        end
        if onState then onState(match) end
        task.wait(math.max(0, tonumber(wave.Intermission) or 0))
    end

    return "Victory", "AllWavesCleared"
end

return WaveService
