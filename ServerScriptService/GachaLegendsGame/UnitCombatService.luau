-- GACHA LEGENDS - UNIT COMBAT SERVICE
-- ServerScriptService > GachaLegendsGame > UnitCombatService (ModuleScript)

local EnemyService = require(script.Parent:WaitForChild("EnemyService"))

local UnitCombatService = {}

local function findTarget(match, unitPosition, range)
    local best, bestDistance = nil, range
    for enemy in pairs(match.Enemies) do
        if enemy and enemy.Parent and not enemy:GetAttribute("Resolved") then
            local distance = (enemy:GetPivot().Position - unitPosition).Magnitude
            if distance <= bestDistance then
                best = enemy
                bestDistance = distance
            end
        end
    end
    return best
end

function UnitCombatService.Register(match, model, owner, definition)
    task.spawn(function()
        local nextAttackAt = 0
        while model.Parent and match.State == "Running" do
            local primary = model.PrimaryPart
            if not primary then break end

            local now = os.clock()
            if now >= nextAttackAt then
                local range = math.max(0, tonumber(model:GetAttribute("Range")) or 0)
                local target = findTarget(match, primary.Position, range)
                if target then
                    local damage = math.max(0, math.floor(tonumber(model:GetAttribute("Damage")) or 0))
                    local cooldown = math.max(0.1, tonumber(model:GetAttribute("Cooldown")) or 1)
                    local success = EnemyService.Damage(match, target, damage, owner)
                    if success then
                        nextAttackAt = now + cooldown
                    end
                end
            end
            task.wait(0.1)
        end
    end)
end

return UnitCombatService
