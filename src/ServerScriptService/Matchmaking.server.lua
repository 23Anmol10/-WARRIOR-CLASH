-- ============================================================
--  WARRIOR CLASH | Matchmaking.server.lua
--  ELO-based queue — pairs players within ELO range.
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config  = require(game.ReplicatedStorage.Modules.Config)
local Utils   = require(game.ReplicatedStorage.Modules.Utils)

while not _G.DataManager    do task.wait(0.1) end
while not _G.CombatServer   do task.wait(0.1) end
local DataManager  = _G.DataManager
local CombatServer = _G.CombatServer

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local RE_JoinQueue    = Remotes:WaitForChild("JoinQueue")
local RE_LeaveQueue   = Remotes:WaitForChild("LeaveQueue")
local RE_QueueStatus  = Remotes:WaitForChild("QueueStatus")

-- Queue: array of { player, elo, joinTime }
local queue    = {}
local inMatch  = {}   -- set of userIds currently in a match
local arenaUsed = {}  -- set of used arena IDs

local function getNextArena()
    for i = 1, Config.COMBAT.ARENA_COUNT do
        if not arenaUsed[i] then
            arenaUsed[i] = true
            return i
        end
    end
    return nil  -- all arenas busy
end

local function freeArena(id)
    arenaUsed[id] = nil
end

local function isInQueue(player)
    for _, entry in ipairs(queue) do
        if entry.player == player then return true end
    end
    return false
end

local function removeFromQueue(player)
    for i, entry in ipairs(queue) do
        if entry.player == player then
            table.remove(queue, i)
            return
        end
    end
end

-- ── Join queue ───────────────────────────────────────────────
RE_JoinQueue.OnServerEvent:Connect(function(player)
    if inMatch[player.UserId] then
        RE_QueueStatus:FireClient(player, { status = "IN_MATCH" })
        return
    end
    if isInQueue(player) then
        RE_QueueStatus:FireClient(player, { status = "ALREADY_QUEUED" })
        return
    end

    local profile = DataManager.getProfile(player)
    local elo     = profile and profile.elo or Config.RANK.STARTING_ELO

    table.insert(queue, { player = player, elo = elo, joinTime = tick() })
    RE_QueueStatus:FireClient(player, { status = "QUEUED", queueSize = #queue })
    print(string.format("Matchmaking: %s joined queue (ELO: %d)", player.Name, elo))
end)

-- ── Leave queue ──────────────────────────────────────────────
RE_LeaveQueue.OnServerEvent:Connect(function(player)
    removeFromQueue(player)
    RE_QueueStatus:FireClient(player, { status = "LEFT_QUEUE" })
end)

-- Remove from queue on disconnect
Players.PlayerRemoving:Connect(function(player)
    removeFromQueue(player)
    inMatch[player.UserId] = nil
end)

-- ── Matchmaking loop ─────────────────────────────────────────
task.spawn(function()
    while true do
        task.wait(2)

        if #queue < 2 then continue end

        -- Sort by join time (FIFO for fairness)
        table.sort(queue, function(a, b) return a.joinTime < b.joinTime end)

        local matched = {}

        for i = 1, #queue do
            local entryA = queue[i]
            if not Utils.tableContains(matched, i) then
                for j = i + 1, #queue do
                    local entryB = queue[j]
                    if not Utils.tableContains(matched, j) then
                        -- Expand ELO range over time
                        local waitTime = tick() - entryA.joinTime
                        local range = Config.RANK.MATCHMAKING_RANGE +
                                      math.floor(waitTime / Config.RANK.QUEUE_TIMEOUT) * 200

                        if math.abs(entryA.elo - entryB.elo) <= range then
                            -- Found a match!
                            local arenaId = getNextArena()
                            if arenaId then
                                table.insert(matched, i)
                                table.insert(matched, j)

                                local pA = entryA.player
                                local pB = entryB.player

                                inMatch[pA.UserId] = arenaId
                                inMatch[pB.UserId] = arenaId

                                print(string.format(
                                    "Matchmaking: %s (ELO %d) vs %s (ELO %d) → Arena %d",
                                    pA.Name, entryA.elo, pB.Name, entryB.elo, arenaId
                                ))

                                -- Countdown
                                RE_QueueStatus:FireClient(pA, { status = "MATCH_FOUND", countdown = 3, opponent = pB.Name })
                                RE_QueueStatus:FireClient(pB, { status = "MATCH_FOUND", countdown = 3, opponent = pA.Name })

                                task.spawn(function()
                                    task.wait(3)
                                    -- Start match
                                    local ok = CombatServer.startMatch(pA, pB, arenaId)
                                    if not ok then
                                        inMatch[pA.UserId] = nil
                                        inMatch[pB.UserId] = nil
                                        freeArena(arenaId)
                                    end
                                end)

                                -- Listen for match end to free arena and inMatch
                                task.spawn(function()
                                    local matchDuration = Config.COMBAT.MATCH_DURATION +
                                                          Config.COMBAT.SUDDEN_DEATH_DURATION + 30
                                    task.wait(matchDuration)
                                    inMatch[pA.UserId] = nil
                                    inMatch[pB.UserId] = nil
                                    freeArena(arenaId)
                                end)

                                break
                            end
                        end
                    end
                end
            end
        end

        -- Remove matched entries from queue (reverse order)
        table.sort(matched, function(a,b) return a > b end)
        for _, idx in ipairs(matched) do
            table.remove(queue, idx)
        end
    end
end)

print("Matchmaking: System online")
