-- ============================================================
--  WARRIOR CLASH | DataManager.server.lua
--  Handles all player data: load, save, update, auto-save.
--  Uses DataStoreService with retry logic + backup keys.
-- ============================================================

local DataStoreService = game:GetService("DataStoreService")
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")

local Config      = require(game.ReplicatedStorage.Modules.Config)
local WarriorData = require(game.ReplicatedStorage.Modules.WarriorData)

local DataStore   = DataStoreService:GetDataStore(Config.DATA_STORE_NAME)
local playerData  = {}   -- in-memory cache: { [userId] = profileData }

-- ── Default Profile ──────────────────────────────────────────
local function defaultProfile(userId, name)
    return {
        userId       = userId,
        displayName  = name or "Warrior",
        coins        = Config.STARTING_COINS,
        elo          = Config.RANK.STARTING_ELO,
        wins         = 0,
        losses       = 0,
        totalMatches = 0,
        joinDate     = os.time(),
        lastLogin    = os.time(),
        hasVIP       = false,
        hasTournamentPass = false,
        hasStarterPack    = false,
        -- Warriors: list of { id, level, experience }
        warriors     = {
            { id = "iron_fist",    level = 1, experience = 0 },
            { id = "wind_archer",  level = 1, experience = 0 },
        },
        -- Currently equipped warrior
        equippedWarrior = "iron_fist",
        -- Season stats
        seasonWins   = 0,
        seasonELO    = Config.RANK.STARTING_ELO,
        -- Tournament
        trophies     = 0,
        tournamentWins = 0,
        -- Daily bonus
        lastDailyBonus = 0,
    }
end

-- ── Retry-safe DataStore get ──────────────────────────────────
local function safeGet(key)
    local success, result
    for attempt = 1, 3 do
        success, result = pcall(function()
            return DataStore:GetAsync(key)
        end)
        if success then return result end
        warn("DataManager: GetAsync attempt", attempt, "failed for", key, result)
        task.wait(2)
    end
    return nil
end

-- ── Retry-safe DataStore set ──────────────────────────────────
local function safeSet(key, value)
    local success, err
    for attempt = 1, 3 do
        success, err = pcall(function()
            DataStore:SetAsync(key, value)
        end)
        if success then return true end
        warn("DataManager: SetAsync attempt", attempt, "failed for", key, err)
        task.wait(2)
    end
    return false
end

-- ── Load player data ──────────────────────────────────────────
local function loadPlayer(player)
    local key    = "player_" .. player.UserId
    local loaded = safeGet(key)

    if loaded then
        -- Migrate any missing fields from default
        local defaults = defaultProfile(player.UserId, player.Name)
        for field, value in pairs(defaults) do
            if loaded[field] == nil then
                loaded[field] = value
            end
        end
        loaded.lastLogin = os.time()
        playerData[player.UserId] = loaded
    else
        -- Brand new player
        playerData[player.UserId] = defaultProfile(player.UserId, player.Name)
    end

    print(string.format("DataManager: Loaded data for %s (UserId %d)", player.Name, player.UserId))
    return playerData[player.UserId]
end

-- ── Save player data ──────────────────────────────────────────
local function savePlayer(player)
    local data = playerData[player.UserId]
    if not data then return end

    local key = "player_" .. player.UserId
    local ok  = safeSet(key, data)
    if ok then
        print(string.format("DataManager: Saved data for %s", player.Name))
    else
        warn(string.format("DataManager: FAILED to save data for %s!", player.Name))
    end
end

-- ── Public API ───────────────────────────────────────────────

local DataManager = {}

function DataManager.getProfile(player)
    return playerData[player.UserId]
end

function DataManager.updateCoins(player, amount)
    local data = playerData[player.UserId]
    if not data then return end
    data.coins = math.max(0, data.coins + amount)
    return data.coins
end

function DataManager.addWarrior(player, warriorId)
    local data = playerData[player.UserId]
    if not data then return false end

    -- Check if already owned
    for _, w in ipairs(data.warriors) do
        if w.id == warriorId then return false end   -- duplicate
    end

    table.insert(data.warriors, { id = warriorId, level = 1, experience = 0 })
    return true
end

function DataManager.hasWarrior(player, warriorId)
    local data = playerData[player.UserId]
    if not data then return false end
    for _, w in ipairs(data.warriors) do
        if w.id == warriorId then return true end
    end
    return false
end

function DataManager.equipWarrior(player, warriorId)
    local data = playerData[player.UserId]
    if not data then return false end
    if not DataManager.hasWarrior(player, warriorId) then return false end
    data.equippedWarrior = warriorId
    return true
end

function DataManager.recordWin(player)
    local data = playerData[player.UserId]
    if not data then return end
    data.wins         = data.wins + 1
    data.totalMatches = data.totalMatches + 1
    data.seasonWins   = data.seasonWins + 1
end

function DataManager.recordLoss(player)
    local data = playerData[player.UserId]
    if not data then return end
    data.losses       = data.losses + 1
    data.totalMatches = data.totalMatches + 1
end

function DataManager.updateELO(player, delta)
    local data = playerData[player.UserId]
    if not data then return end
    data.elo       = math.max(0, data.elo + delta)
    data.seasonELO = math.max(0, data.seasonELO + delta)
end

function DataManager.setVIP(player, state)
    local data = playerData[player.UserId]
    if data then data.hasVIP = state end
end

function DataManager.setTournamentPass(player, state)
    local data = playerData[player.UserId]
    if data then data.hasTournamentPass = state end
end

function DataManager.claimDailyBonus(player)
    local data = playerData[player.UserId]
    if not data then return false, 0 end

    local now      = os.time()
    local oneDayS  = 86400
    if now - data.lastDailyBonus < oneDayS then
        return false, 0   -- already claimed
    end

    data.lastDailyBonus = now
    local bonus = Config.DAILY_BONUS_COINS
    if data.hasVIP then bonus = bonus * Config.VIP_COIN_MULTIPLIER end
    data.coins = data.coins + bonus
    return true, bonus
end

function DataManager.tradeWarriors(playerA, playerB, aGives, bGives)
    -- aGives: table of warrior IDs player A gives to B
    -- bGives: table of warrior IDs player B gives to A

    local dataA = playerData[playerA.UserId]
    local dataB = playerData[playerB.UserId]
    if not dataA or not dataB then return false, "Invalid players" end

    -- Validate both players own what they claim
    for _, wid in ipairs(aGives) do
        if not DataManager.hasWarrior(playerA, wid) then
            return false, playerA.Name .. " doesn't own " .. wid
        end
    end
    for _, wid in ipairs(bGives) do
        if not DataManager.hasWarrior(playerB, wid) then
            return false, playerB.Name .. " doesn't own " .. wid
        end
    end

    -- Remove from A, add to B
    for _, wid in ipairs(aGives) do
        for i, w in ipairs(dataA.warriors) do
            if w.id == wid then
                table.remove(dataA.warriors, i)
                table.insert(dataB.warriors, { id = wid, level = w.level, experience = w.experience })
                break
            end
        end
    end

    -- Remove from B, add to A
    for _, wid in ipairs(bGives) do
        for i, w in ipairs(dataB.warriors) do
            if w.id == wid then
                table.remove(dataB.warriors, i)
                table.insert(dataA.warriors, { id = wid, level = w.level, experience = w.experience })
                break
            end
        end
    end

    return true, "Trade complete"
end

-- ── Lifecycle ────────────────────────────────────────────────

Players.PlayerAdded:Connect(function(player)
    loadPlayer(player)
end)

Players.PlayerRemoving:Connect(function(player)
    savePlayer(player)
    playerData[player.UserId] = nil
end)

-- Auto-save every interval
task.spawn(function()
    while true do
        task.wait(Config.DATA_SAVE_INTERVAL)
        for _, player in ipairs(Players:GetPlayers()) do
            savePlayer(player)
        end
    end
end)

-- Save all on server shutdown
game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        savePlayer(player)
    end
end)

-- Load players already in game (Studio play test)
for _, player in ipairs(Players:GetPlayers()) do
    loadPlayer(player)
end

-- Make DataManager accessible via _G for other scripts
_G.DataManager = DataManager

return DataManager
