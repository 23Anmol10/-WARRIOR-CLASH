-- ============================================================
--  WARRIOR CLASH | CombatServer.server.lua
--  Server-authoritative combat: damage, abilities, win/loss.
-- ============================================================

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config      = require(game.ReplicatedStorage.Modules.Config)
local WarriorData = require(game.ReplicatedStorage.Modules.WarriorData)
local Utils       = require(game.ReplicatedStorage.Modules.Utils)

-- Wait for DataManager to be ready
while not _G.DataManager do task.wait(0.1) end
local DataManager = _G.DataManager

-- ── Remote Events ─────────────────────────────────────────────
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local RE_UseAbility     = Remotes:WaitForChild("UseAbility")
local RE_MatchResult    = Remotes:WaitForChild("MatchResult")
local RE_UpdateHealth   = Remotes:WaitForChild("UpdateHealth")
local RE_CombatEffect   = Remotes:WaitForChild("CombatEffect")
local RE_MatchStart     = Remotes:WaitForChild("MatchStart")

-- ── Active Matches ────────────────────────────────────────────
-- matches[arenaId] = {
--   playerA, playerB,
--   healthA, healthB,
--   cooldownsA, cooldownsB,
--   startTime, timer,
--   active
-- }
local matches = {}

-- ── Arena Positions (6 arenas, spread around the map) ─────────
local ARENA_SPAWNS = {
    [1] = { a = Vector3.new(50, 5, 0),   b = Vector3.new(70, 5, 0)   },
    [2] = { a = Vector3.new(-50, 5, 0),  b = Vector3.new(-70, 5, 0)  },
    [3] = { a = Vector3.new(0, 5, 50),   b = Vector3.new(0, 5, 70)   },
    [4] = { a = Vector3.new(0, 5, -50),  b = Vector3.new(0, 5, -70)  },
    [5] = { a = Vector3.new(100, 5, 100),b = Vector3.new(120, 5, 100)},
    [6] = { a = Vector3.new(-100,5, 100),b = Vector3.new(-120,5,100) },
}

-- ── Helper: get warrior stats for player ─────────────────────
local function getPlayerWarriorStats(player)
    local profile = DataManager.getProfile(player)
    if not profile then return nil end

    local equippedId = profile.equippedWarrior
    local warriorDef = WarriorData.getById(equippedId)
    if not warriorDef then
        warriorDef = WarriorData.WARRIORS[1]
    end

    -- Find level
    local level = 1
    for _, w in ipairs(profile.warriors) do
        if w.id == equippedId then level = w.level break end
    end

    local stats = WarriorData.getScaledStats(warriorDef, level)
    return warriorDef, stats, level
end

-- ── Spawn player into arena ───────────────────────────────────
local function spawnPlayerAt(player, position)
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if root then
        root.CFrame = CFrame.new(position)
    end
end

-- ── Start a match ─────────────────────────────────────────────
function CombatServer.startMatch(playerA, playerB, arenaId)
    arenaId = arenaId or 1

    local wA, statsA = getPlayerWarriorStats(playerA)
    local wB, statsB = getPlayerWarriorStats(playerB)
    if not wA or not wB then
        warn("CombatServer: Could not get warrior data for match")
        return false
    end

    local spawns = ARENA_SPAWNS[arenaId] or ARENA_SPAWNS[1]
    spawnPlayerAt(playerA, spawns.a)
    spawnPlayerAt(playerB, spawns.b)

    -- Face each other
    task.wait(0.1)
    local charA = playerA.Character
    local charB = playerB.Character
    if charA and charB then
        local rootA = charA:FindFirstChild("HumanoidRootPart")
        local rootB = charB:FindFirstChild("HumanoidRootPart")
        if rootA and rootB then
            rootA.CFrame = CFrame.lookAt(rootA.Position, rootB.Position)
            rootB.CFrame = CFrame.lookAt(rootB.Position, rootA.Position)
        end
    end

    local matchData = {
        playerA     = playerA,
        playerB     = playerB,
        healthA     = statsA.health,
        healthB     = statsB.health,
        maxHealthA  = statsA.health,
        maxHealthB  = statsB.health,
        statsA      = statsA,
        statsB      = statsB,
        warriorA    = wA,
        warriorB    = wB,
        cooldownsA  = {},
        cooldownsB  = {},
        startTime   = tick(),
        arenaId     = arenaId,
        active      = true,
    }

    matches[arenaId] = matchData

    -- Notify clients to start
    RE_MatchStart:FireClient(playerA, {
        opponent     = playerB.Name,
        opponentWarrior = wB.id,
        myWarrior    = wA.id,
        myHealth     = statsA.health,
        oppHealth    = statsB.health,
        duration     = Config.COMBAT.MATCH_DURATION,
        arenaId      = arenaId,
    })
    RE_MatchStart:FireClient(playerB, {
        opponent     = playerA.Name,
        opponentWarrior = wA.id,
        myWarrior    = wB.id,
        myHealth     = statsB.health,
        oppHealth    = statsA.health,
        duration     = Config.COMBAT.MATCH_DURATION,
        arenaId      = arenaId,
    })

    -- Match timer
    task.spawn(function()
        task.wait(Config.COMBAT.MATCH_DURATION)
        if matches[arenaId] and matches[arenaId].active then
            -- Time out — highest health % wins
            local m = matches[arenaId]
            local pctA = m.healthA / m.maxHealthA
            local pctB = m.healthB / m.maxHealthB
            if pctA >= pctB then
                CombatServer.endMatch(arenaId, playerA, playerB)
            else
                CombatServer.endMatch(arenaId, playerB, playerA)
            end
        end
    end)

    return true
end

-- ── Deal damage (server authority) ───────────────────────────
local function dealDamage(arenaId, attacker, damage)
    local m = matches[arenaId]
    if not m or not m.active then return end

    local isA = (attacker == m.playerA)
    local defStats = isA and m.statsB or m.statsA
    local defender = isA and m.playerB or m.playerA

    -- Apply defense reduction
    local reduction = defStats.defense / (defStats.defense + 100)
    local finalDmg  = math.max(1, math.floor(damage * (1 - reduction)))

    -- Critical hit check
    if math.random() < Config.COMBAT.CRIT_CHANCE then
        finalDmg = math.floor(finalDmg * Config.COMBAT.CRIT_MULTIPLIER)
    end

    if isA then
        m.healthB = math.max(0, m.healthB - finalDmg)
    else
        m.healthA = math.max(0, m.healthA - finalDmg)
    end

    -- Sync health to both clients
    RE_UpdateHealth:FireClient(m.playerA, {
        myHealth  = m.healthA,
        oppHealth = m.healthB,
        damage    = finalDmg,
        damagedMe = not isA,
    })
    RE_UpdateHealth:FireClient(m.playerB, {
        myHealth  = m.healthB,
        oppHealth = m.healthA,
        damage    = finalDmg,
        damagedMe = isA,
    })

    -- Broadcast combat effect
    RE_CombatEffect:FireAllClients({
        type     = "hit",
        position = defender.Character and
                   defender.Character:FindFirstChild("HumanoidRootPart") and
                   defender.Character.HumanoidRootPart.Position or Vector3.zero,
        damage   = finalDmg,
    })

    -- Check KO
    if m.healthB <= 0 then
        CombatServer.endMatch(arenaId, m.playerA, m.playerB)
    elseif m.healthA <= 0 then
        CombatServer.endMatch(arenaId, m.playerB, m.playerA)
    end

    return finalDmg
end

-- ── Handle ability use ────────────────────────────────────────
RE_UseAbility.OnServerEvent:Connect(function(player, abilityKey, arenaId)
    local m = matches[arenaId]
    if not m or not m.active then return end

    -- Verify this player is in this match
    local isA = (player == m.playerA)
    if not isA and player ~= m.playerB then return end

    local warrior  = isA and m.warriorA or m.warriorB
    local cds      = isA and m.cooldownsA or m.cooldownsB
    local stats    = isA and m.statsA or m.statsB
    local ability  = warrior.abilities[abilityKey]

    if not ability then return end

    -- Check cooldown
    local now = tick()
    if cds[abilityKey] and now < cds[abilityKey] then
        return  -- Still on cooldown, ignore
    end

    -- Set cooldown
    cds[abilityKey] = now + ability.cooldown

    -- Calculate damage with attack stat
    local atkMult  = stats.attack / 20
    local damage   = math.floor(ability.damage * atkMult)

    -- Apply ability effects
    if ability.type == "melee" or ability.type == "projectile" or
       ability.type == "beam"  or ability.type == "aoe" or
       ability.type == "aoe_dot" or ability.type == "execute" or
       ability.type == "drain" or ability.type == "multi" or
       ability.type == "chain" then

        -- Range check for melee
        if ability.type == "melee" or ability.type == "aoe" then
            local attChar = player.Character
            local defChar = isA and m.playerB.Character or m.playerA.Character
            if attChar and defChar then
                local attRoot = attChar:FindFirstChild("HumanoidRootPart")
                local defRoot = defChar:FindFirstChild("HumanoidRootPart")
                if attRoot and defRoot then
                    local dist = (attRoot.Position - defRoot.Position).Magnitude
                    if dist > ability.range * 2 then return end  -- out of range
                end
            end
        end

        -- Execute bonus
        if ability.type == "execute" then
            local defHP = isA and m.healthB or m.healthA
            local maxHP = isA and m.maxHealthB or m.maxHealthA
            if defHP / maxHP <= 0.2 then
                damage = damage * 3  -- execute triple damage
            end
        end

        -- Drain (lifesteal)
        if ability.type == "drain" then
            local dmg = dealDamage(arenaId, player, damage)
            if dmg then
                local healAmount = math.floor(dmg * 0.5)
                if isA then
                    m.healthA = math.min(m.maxHealthA, m.healthA + healAmount)
                else
                    m.healthB = math.min(m.maxHealthB, m.healthB + healAmount)
                end
            end
            return
        end

        dealDamage(arenaId, player, damage)

    elseif ability.type == "heal" or ability.type == "buff" or
           ability.type == "shield" or ability.type == "revive" or
           ability.type == "stealth" or ability.type == "dash" or
           ability.type == "teleport" or ability.type == "transform" then
        -- Non-damage abilities: notify clients to play animation
        RE_CombatEffect:FireAllClients({
            type     = "ability",
            player   = player.Name,
            ability  = abilityKey,
            arenaId  = arenaId,
        })

        -- Healing abilities
        if ability.type == "heal" then
            local healAmt = math.floor(stats.health * 0.4)
            if isA then
                m.healthA = math.min(m.maxHealthA, m.healthA + healAmt)
            else
                m.healthB = math.min(m.maxHealthB, m.healthB + healAmt)
            end
            RE_UpdateHealth:FireClient(m.playerA, { myHealth = m.healthA, oppHealth = m.healthB, damage = 0, damagedMe = false })
            RE_UpdateHealth:FireClient(m.playerB, { myHealth = m.healthB, oppHealth = m.healthA, damage = 0, damagedMe = false })
        end
    else
        -- Default: treat as damage
        dealDamage(arenaId, player, damage)
    end

    -- Broadcast ability use to clients for animation
    RE_CombatEffect:FireAllClients({
        type    = "abilityUsed",
        player  = player.Name,
        ability = abilityKey,
        warrior = warrior.id,
        arenaId = arenaId,
    })
end)

-- ── End match ────────────────────────────────────────────────
function CombatServer.endMatch(arenaId, winner, loser)
    local m = matches[arenaId]
    if not m or not m.active then return end

    m.active = false
    matches[arenaId] = nil

    local profile     = DataManager.getProfile(winner)
    local gainCoins   = Config.WIN_COINS
    if profile and profile.hasVIP then
        gainCoins = math.floor(gainCoins * Config.VIP_COIN_MULTIPLIER)
    end

    -- ELO
    local winnerProfile = DataManager.getProfile(winner)
    local loserProfile  = DataManager.getProfile(loser)
    local wELO = winnerProfile and winnerProfile.elo or Config.RANK.STARTING_ELO
    local lELO = loserProfile  and loserProfile.elo  or Config.RANK.STARTING_ELO
    local gain, loss = Utils.calculateELO(wELO, lELO)

    DataManager.recordWin(winner)
    DataManager.recordLoss(loser)
    DataManager.updateELO(winner, gain)
    DataManager.updateELO(loser, -loss)
    DataManager.updateCoins(winner, gainCoins)
    DataManager.updateCoins(loser, Config.LOSS_COINS)

    -- Notify clients
    RE_MatchResult:FireClient(winner, {
        result      = "WIN",
        eloChange   = "+" .. gain,
        coinsEarned = gainCoins,
        newELO      = (winnerProfile and winnerProfile.elo or 0),
    })
    RE_MatchResult:FireClient(loser, {
        result      = "LOSS",
        eloChange   = "-" .. loss,
        coinsEarned = Config.LOSS_COINS,
        newELO      = (loserProfile and loserProfile.elo or 0),
    })

    print(string.format("Match ended: %s WINS (Arena %d)", winner.Name, arenaId))
end

-- Make accessible globally
_G.CombatServer = CombatServer
CombatServer = CombatServer  -- ensure the table is defined

local CombatServer = {}
CombatServer.startMatch = CombatServer.startMatch or function() end
CombatServer.endMatch   = CombatServer.endMatch   or function() end
_G.CombatServer         = CombatServer

return CombatServer
