-- ============================================================
--  WARRIOR CLASH | RaritySystem.lua
--  Handles pack opening, rarity rolls, and duplicate handling.
-- ============================================================

local RaritySystem = {}
local Config      = require(script.Parent.Config)
local WarriorData = require(script.Parent.WarriorData)

-- Roll a rarity given a weight table (values sum to 1000)
function RaritySystem.rollRarity(packType)
    local weights = Config.PACK_WEIGHTS[packType]
    if not weights then
        warn("RaritySystem: unknown pack type:", packType)
        return "Common"
    end

    local roll = math.random(1, 1000)
    local cumulative = 0

    local order = { "LIMITED", "LEGENDARY", "EPIC", "RARE", "COMMON" }
    for _, key in ipairs(order) do
        cumulative = cumulative + (weights[key] or 0)
        if roll <= cumulative then
            return key:sub(1,1) .. key:sub(2):lower()  -- "COMMON" → "Common"
        end
    end
    return "Common"
end

-- Pick a random warrior of a given rarity
function RaritySystem.pickWarrior(rarity)
    local pool = WarriorData.getByRarity(rarity)
    if #pool == 0 then
        -- Fallback if rarity pool is empty
        pool = WarriorData.getByRarity("Common")
    end
    return pool[math.random(1, #pool)]
end

-- Open a pack — returns a table of warrior IDs
-- packType: "BASIC" | "PREMIUM" | "LEGENDARY" | "LIMITED"
-- size: how many warriors per pack (default 5)
function RaritySystem.openPack(packType, size, existingCollection)
    size = size or 5
    local results = {}

    for i = 1, size do
        local rarity  = RaritySystem.rollRarity(packType)
        local warrior = RaritySystem.pickWarrior(rarity)
        local isDuplicate = false

        -- Check for duplicate
        if existingCollection then
            for _, owned in ipairs(existingCollection) do
                if owned.id == warrior.id then
                    isDuplicate = true
                    break
                end
            end
        end

        table.insert(results, {
            warriorId   = warrior.id,
            rarity      = warrior.rarity,
            isDuplicate = isDuplicate,
            -- Duplicates give coins instead
            bonusCoins  = isDuplicate and RaritySystem.getDuplicateCoins(warrior.rarity) or 0,
        })
    end

    return results
end

-- Coins given for duplicate warriors by rarity
function RaritySystem.getDuplicateCoins(rarity)
    local coins = {
        Common    = 50,
        Rare      = 150,
        Epic      = 400,
        Legendary = 1000,
        Limited   = 2500,
    }
    return coins[rarity] or 50
end

-- Calculate rarity score (used for fair-trade check)
function RaritySystem.getRarityScore(rarity)
    local scores = {
        Common    = 1,
        Rare      = 3,
        Epic      = 8,
        Legendary = 20,
        Limited   = 50,
    }
    return scores[rarity] or 1
end

-- Check if a trade is "fair" (within 30% value difference)
function RaritySystem.isFairTrade(offeredWarriors, requestedWarriors)
    local offerScore   = 0
    local requestScore = 0

    for _, wid in ipairs(offeredWarriors) do
        local w = WarriorData.getById(wid)
        if w then offerScore = offerScore + RaritySystem.getRarityScore(w.rarity) end
    end
    for _, wid in ipairs(requestedWarriors) do
        local w = WarriorData.getById(wid)
        if w then requestScore = requestScore + RaritySystem.getRarityScore(w.rarity) end
    end

    if offerScore == 0 or requestScore == 0 then return true end  -- empty side = fair

    local ratio = offerScore / requestScore
    return ratio >= 0.5 and ratio <= 2.0  -- within 2:1 ratio = fair
end

return RaritySystem
