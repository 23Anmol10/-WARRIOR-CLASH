-- ============================================================
--  WARRIOR CLASH | TournamentServer.server.lua
--  Weekend 8-player bracket tournaments with prizes.
-- ============================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(game.ReplicatedStorage.Modules.Config)
local Utils  = require(game.ReplicatedStorage.Modules.Utils)

while not _G.DataManager  do task.wait(0.1) end
while not _G.CombatServer do task.wait(0.1) end
local DataManager  = _G.DataManager
local CombatServer = _G.CombatServer

local Remotes             = ReplicatedStorage:WaitForChild("Remotes")
local RE_JoinTournament   = Remotes:WaitForChild("JoinTournament")
local RE_TournamentNotify = Remotes:WaitForChild("TournamentNotify")
local RE_TournamentStatus = Remotes:WaitForChild("TournamentStatus")

-- Tournament state
local tournament = {
    active      = false,
    registrants = {},    -- list of players registered
    bracket     = {},    -- { round, matches: [{playerA, playerB, winner}] }
    currentRound = 0,
    prizes      = Config.TOURNAMENT.PRIZE_COINS,
}

local function broadcastTournament(data)
    for _, player in ipairs(Players:GetPlayers()) do
        RE_TournamentNotify:FireClient(player, data)
    end
end

-- ── Register for tournament ───────────────────────────────────
RE_JoinTournament.OnServerEvent:Connect(function(player)
    if tournament.active then
        RE_TournamentStatus:FireClient(player, {
            success = false,
            message = "Tournament already in progress!",
        })
        return
    end

    local profile = DataManager.getProfile(player)
    if not profile then return end

    -- Check tournament pass
    if not profile.hasTournamentPass and profile.coins < Config.TOURNAMENT.ENTRY_FEE_COINS then
        RE_TournamentStatus:FireClient(player, {
            success = false,
            message = string.format(
                "Need %d coins or Tournament Pass to enter!",
                Config.TOURNAMENT.ENTRY_FEE_COINS
            ),
        })
        return
    end

    -- Check already registered
    for _, p in ipairs(tournament.registrants) do
        if p == player then
            RE_TournamentStatus:FireClient(player, {
                success = false,
                message = "You're already registered!",
            })
            return
        end
    end

    -- Charge entry fee (unless has pass)
    if not profile.hasTournamentPass then
        DataManager.updateCoins(player, -Config.TOURNAMENT.ENTRY_FEE_COINS)
    end

    table.insert(tournament.registrants, player)
    local count   = #tournament.registrants
    local maxSize = Config.TOURNAMENT.BRACKET_SIZE

    RE_TournamentStatus:FireClient(player, {
        success  = true,
        message  = string.format("Registered! (%d/%d players)", count, maxSize),
        position = count,
    })

    broadcastTournament({
        type    = "REGISTRATION_UPDATE",
        count   = count,
        maxSize = maxSize,
        name    = player.Name .. " registered!",
    })

    -- Auto-start when bracket is full
    if count >= maxSize then
        task.spawn(function()
            task.wait(10)   -- 10 second countdown
            TournamentServer.startTournament()
        end)
        broadcastTournament({
            type      = "STARTING_SOON",
            countdown = 10,
            message   = "Tournament starting in 10 seconds!",
        })
    end
end)

-- ── Build bracket ─────────────────────────────────────────────
local function buildBracket(players)
    local shuffled = Utils.shuffleTable({table.unpack(players)})
    local bracket  = { round = 1, matches = {} }

    for i = 1, #shuffled, 2 do
        table.insert(bracket.matches, {
            playerA = shuffled[i],
            playerB = shuffled[i + 1],
            winner  = nil,
        })
    end
    return bracket
end

-- ── Start tournament ──────────────────────────────────────────
function TournamentServer.startTournament()
    if tournament.active then return end
    if #tournament.registrants < Config.TOURNAMENT.BRACKET_SIZE then
        broadcastTournament({
            type    = "TOURNAMENT_CANCELLED",
            message = "Not enough players to start tournament.",
        })
        tournament.registrants = {}
        return
    end

    tournament.active       = true
    tournament.currentRound = 1
    tournament.bracket      = buildBracket(tournament.registrants)

    broadcastTournament({
        type    = "TOURNAMENT_STARTED",
        round   = 1,
        message = "🏆 Tournament has started! Round 1 begins!",
        bracket = TournamentServer.getPublicBracket(),
    })

    TournamentServer.runRound()
end

-- ── Run current round ────────────────────────────────────────
function TournamentServer.runRound()
    local roundMatches = tournament.bracket.matches
    local pendingCount = 0

    for i, match in ipairs(roundMatches) do
        if not match.winner then
            pendingCount = pendingCount + 1
            local arenaId = i  -- Use arena slots 1-4 for tournament

            if match.playerA and match.playerA.Parent and
               match.playerB and match.playerB.Parent then

                -- Notify players
                RE_TournamentNotify:FireClient(match.playerA, {
                    type    = "YOUR_MATCH",
                    round   = tournament.currentRound,
                    opponent = match.playerB.Name,
                    message = "Your tournament match starts in 5s!",
                })
                RE_TournamentNotify:FireClient(match.playerB, {
                    type    = "YOUR_MATCH",
                    round   = tournament.currentRound,
                    opponent = match.playerA.Name,
                    message = "Your tournament match starts in 5s!",
                })

                task.spawn(function()
                    task.wait(5)
                    CombatServer.startMatch(match.playerA, match.playerB, arenaId)
                end)
            else
                -- Player left — award win to present player
                if match.playerA and match.playerA.Parent then
                    match.winner = match.playerA
                elseif match.playerB and match.playerB.Parent then
                    match.winner = match.playerB
                end
            end
        end
    end
end

-- ── Report match winner (called by CombatServer) ─────────────
function TournamentServer.reportMatchWinner(winner, loser)
    if not tournament.active then return end

    for _, match in ipairs(tournament.bracket.matches) do
        if (match.playerA == winner and match.playerB == loser) or
           (match.playerA == loser  and match.playerB == winner) then
            match.winner = winner

            RE_TournamentNotify:FireClient(winner, {
                type    = "MATCH_WON",
                message = "✅ You advance to the next round!",
            })
            RE_TournamentNotify:FireClient(loser, {
                type    = "ELIMINATED",
                message = "❌ You've been eliminated. Better luck next time!",
            })

            broadcastTournament({
                type    = "MATCH_RESULT",
                winner  = winner.Name,
                loser   = loser.Name,
                round   = tournament.currentRound,
                bracket = TournamentServer.getPublicBracket(),
            })

            -- Check if round complete
            TournamentServer.checkRoundComplete()
            return
        end
    end
end

-- ── Check if current round is complete ────────────────────────
function TournamentServer.checkRoundComplete()
    local allDone = true
    for _, match in ipairs(tournament.bracket.matches) do
        if not match.winner then
            allDone = false
            break
        end
    end

    if not allDone then return end

    -- Collect winners
    local winners = {}
    for _, match in ipairs(tournament.bracket.matches) do
        table.insert(winners, match.winner)
    end

    -- Final!
    if #winners == 1 then
        TournamentServer.endTournament(winners[1])
        return
    end

    -- Semi-final with 2 players
    if #winners == 2 then
        tournament.currentRound = tournament.currentRound + 1
        tournament.bracket = {
            round = tournament.currentRound,
            matches = {{ playerA = winners[1], playerB = winners[2], winner = nil }}
        }
        broadcastTournament({
            type    = "NEW_ROUND",
            round   = tournament.currentRound,
            message = "🏆 FINAL MATCH! " .. winners[1].Name .. " vs " .. winners[2].Name,
        })
        task.spawn(function()
            task.wait(10)
            TournamentServer.runRound()
        end)
        return
    end

    -- Next round
    tournament.currentRound = tournament.currentRound + 1
    tournament.bracket = buildBracket(winners)
    broadcastTournament({
        type    = "NEW_ROUND",
        round   = tournament.currentRound,
        message = string.format("Round %d starting!", tournament.currentRound),
        bracket = TournamentServer.getPublicBracket(),
    })
    task.spawn(function()
        task.wait(10)
        TournamentServer.runRound()
    end)
end

-- ── End tournament ────────────────────────────────────────────
function TournamentServer.endTournament(champion)
    local prizes = tournament.prizes

    -- Award champion
    DataManager.updateCoins(champion, prizes[1])
    local cProfile = DataManager.getProfile(champion)
    if cProfile then
        cProfile.trophies       = cProfile.trophies + 1
        cProfile.tournamentWins = cProfile.tournamentWins + 1
    end

    broadcastTournament({
        type      = "TOURNAMENT_ENDED",
        champion  = champion.Name,
        prize     = prizes[1],
        message   = string.format("🏆 %s is the CHAMPION! +%d coins!", champion.Name, prizes[1]),
    })

    RE_TournamentNotify:FireClient(champion, {
        type    = "CHAMPION",
        message = string.format("👑 YOU ARE THE CHAMPION! +%d coins awarded!", prizes[1]),
        coins   = prizes[1],
    })

    print("Tournament ended. Champion:", champion.Name)

    -- Reset
    tournament.active        = false
    tournament.registrants   = {}
    tournament.bracket       = {}
    tournament.currentRound  = 0
end

-- ── Public bracket (safe for client) ─────────────────────────
function TournamentServer.getPublicBracket()
    local public = {}
    for _, match in ipairs(tournament.bracket.matches or {}) do
        table.insert(public, {
            playerA = match.playerA and match.playerA.Name or "?",
            playerB = match.playerB and match.playerB.Name or "?",
            winner  = match.winner  and match.winner.Name  or nil,
        })
    end
    return public
end

-- Status request
RE_TournamentStatus.OnServerEvent:Connect(function(player)
    RE_TournamentStatus:FireClient(player, {
        active       = tournament.active,
        registrants  = #tournament.registrants,
        maxSize      = Config.TOURNAMENT.BRACKET_SIZE,
        currentRound = tournament.currentRound,
        bracket      = TournamentServer.getPublicBracket(),
    })
end)

local TournamentServer = {}
TournamentServer.startTournament   = TournamentServer.startTournament   or function() end
TournamentServer.runRound          = TournamentServer.runRound          or function() end
TournamentServer.reportMatchWinner = TournamentServer.reportMatchWinner or function() end
TournamentServer.checkRoundComplete= TournamentServer.checkRoundComplete or function() end
TournamentServer.endTournament     = TournamentServer.endTournament     or function() end
TournamentServer.getPublicBracket  = TournamentServer.getPublicBracket  or function() return {} end

_G.TournamentServer = TournamentServer

print("TournamentServer: Ready")
return TournamentServer
