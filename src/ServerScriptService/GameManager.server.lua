-- ============================================================
--  WARRIOR CLASH | GameManager.server.lua
--  Bootstraps the game: creates Remotes, builds the map,
--  handles daily bonus, leaderboard, and global events.
-- ============================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")

local Config      = require(game.ReplicatedStorage.Modules.Config)
local WarriorData = require(game.ReplicatedStorage.Modules.WarriorData)

-- ── Create all RemoteEvents ───────────────────────────────────
local function createRemotes()
    local folder = Instance.new("Folder")
    folder.Name  = "Remotes"
    folder.Parent = ReplicatedStorage

    local remoteNames = {
        -- Combat
        "UseAbility", "MatchResult", "UpdateHealth", "CombatEffect", "MatchStart",
        -- Matchmaking
        "JoinQueue", "LeaveQueue", "QueueStatus",
        -- Shop
        "BuyPack", "PackResult", "ShopResult", "PromptPurchase",
        -- Trade
        "SendTradeRequest", "RespondTrade", "UpdateTradeOffer",
        "ConfirmTrade", "TradeNotify",
        -- Tournament
        "JoinTournament", "TournamentNotify", "TournamentStatus",
        -- General
        "GetProfile", "EquipWarrior", "ClaimDailyBonus",
        "GetLeaderboard", "PlayerDataUpdate",
    }

    for _, name in ipairs(remoteNames) do
        if not folder:FindFirstChild(name) then
            local re   = Instance.new("RemoteEvent")
            re.Name    = name
            re.Parent  = folder
        end
    end

    -- RemoteFunctions
    local rfNames = { "GetProfile", "GetLeaderboard" }
    for _, name in ipairs(rfNames) do
        if not folder:FindFirstChild(name .. "RF") then
            local rf   = Instance.new("RemoteFunction")
            rf.Name    = name .. "RF"
            rf.Parent  = folder
        end
    end

    return folder
end

local Remotes = createRemotes()

-- Wait for DataManager
while not _G.DataManager do task.wait(0.1) end
local DataManager = _G.DataManager

-- ── RemoteFunction: GetProfile ────────────────────────────────
local RF_GetProfile = Remotes:WaitForChild("GetProfileRF")
RF_GetProfile.OnServerInvoke = function(player)
    local data = DataManager.getProfile(player)
    if not data then return nil end

    -- Return safe copy (don't expose internal fields)
    return {
        displayName     = data.displayName,
        coins           = data.coins,
        elo             = data.elo,
        wins            = data.wins,
        losses          = data.losses,
        totalMatches    = data.totalMatches,
        warriors        = data.warriors,
        equippedWarrior = data.equippedWarrior,
        hasVIP          = data.hasVIP,
        hasTournamentPass = data.hasTournamentPass,
        trophies        = data.trophies,
        tournamentWins  = data.tournamentWins,
        seasonWins      = data.seasonWins,
        seasonELO       = data.seasonELO,
        lastDailyBonus  = data.lastDailyBonus,
        joinDate        = data.joinDate,
    }
end

-- ── Equip warrior ─────────────────────────────────────────────
local RE_EquipWarrior = Remotes:WaitForChild("EquipWarrior")
RE_EquipWarrior.OnServerEvent:Connect(function(player, warriorId)
    local ok = DataManager.equipWarrior(player, warriorId)
    if ok then
        local RE_Update = Remotes:WaitForChild("PlayerDataUpdate")
        RE_Update:FireClient(player, { equippedWarrior = warriorId })
    end
end)

-- ── Daily bonus ───────────────────────────────────────────────
local RE_ClaimDaily = Remotes:WaitForChild("ClaimDailyBonus")
RE_ClaimDaily.OnServerEvent:Connect(function(player)
    local claimed, amount = DataManager.claimDailyBonus(player)
    local RE_ShopResult = Remotes:WaitForChild("ShopResult")
    if claimed then
        RE_ShopResult:FireClient(player, {
            success = true,
            type    = "DAILY_BONUS",
            message = string.format("🎁 Daily Bonus: +%d Coins!", amount),
            amount  = amount,
        })
        -- Update client data
        local profile = DataManager.getProfile(player)
        Remotes:WaitForChild("PlayerDataUpdate"):FireClient(player, { coins = profile.coins })
    else
        RE_ShopResult:FireClient(player, {
            success = false,
            message = "⏰ Daily bonus already claimed. Come back tomorrow!",
        })
    end
end)

-- ── Leaderboard (top 10 by ELO) ──────────────────────────────
local RF_GetLeaderboard = Remotes:WaitForChild("GetLeaderboardRF")
RF_GetLeaderboard.OnServerInvoke = function(player)
    -- Build leaderboard from online players
    local entries = {}
    for _, p in ipairs(Players:GetPlayers()) do
        local data = DataManager.getProfile(p)
        if data then
            table.insert(entries, {
                name    = p.Name,
                elo     = data.elo,
                wins    = data.wins,
                losses  = data.losses,
                trophies = data.trophies,
            })
        end
    end
    table.sort(entries, function(a, b) return a.elo > b.elo end)
    -- Return top 10
    local top = {}
    for i = 1, math.min(10, #entries) do
        top[i] = entries[i]
    end
    return top
end

-- ── Announce new player ───────────────────────────────────────
Players.PlayerAdded:Connect(function(player)
    task.wait(3)   -- wait for data load
    local profile = DataManager.getProfile(player)
    if profile then
        -- Push initial data to client
        Remotes:WaitForChild("PlayerDataUpdate"):FireClient(player, {
            coins           = profile.coins,
            elo             = profile.elo,
            equippedWarrior = profile.equippedWarrior,
            warriors        = profile.warriors,
            hasVIP          = profile.hasVIP,
        })
    end
end)

-- ── Keep server alive (anti-idle) ────────────────────────────
RunService.Heartbeat:Connect(function() end)

print(string.format(
    "[%s v%s] Game Manager online — Season: %s",
    Config.GAME_NAME, Config.VERSION, Config.SEASON
))
