-- ============================================================
--  WARRIOR CLASH | ShopServer.server.lua
--  Handles Robux purchases (gamepasses + dev products)
--  and coin-based shop purchases.
-- ============================================================

local MarketplaceService = game:GetService("MarketplaceService")
local Players            = game:GetService("Players")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")

local Config       = require(game.ReplicatedStorage.Modules.Config)
local RaritySystem = require(game.ReplicatedStorage.Modules.RaritySystem)
local WarriorData  = require(game.ReplicatedStorage.Modules.WarriorData)

while not _G.DataManager do task.wait(0.1) end
local DataManager = _G.DataManager

local Remotes     = ReplicatedStorage:WaitForChild("Remotes")
local RE_BuyPack  = Remotes:WaitForChild("BuyPack")
local RE_PackResult = Remotes:WaitForChild("PackResult")
local RE_ShopResult = Remotes:WaitForChild("ShopResult")
local RE_PromptPurchase = Remotes:WaitForChild("PromptPurchase")

-- ── Gamepass check on join ────────────────────────────────────
Players.PlayerAdded:Connect(function(player)
    task.wait(2)  -- wait for data to load

    -- Check VIP
    local hasVIP = false
    local ok, result = pcall(function()
        return MarketplaceService:UserOwnsGamePassAsync(player.UserId, Config.GAMEPASS.VIP)
    end)
    if ok then hasVIP = result end
    if hasVIP then DataManager.setVIP(player, true) end

    -- Check Tournament Pass
    local hasTPass = false
    ok, result = pcall(function()
        return MarketplaceService:UserOwnsGamePassAsync(player.UserId, Config.GAMEPASS.TOURNAMENT_PASS)
    end)
    if ok then hasTPass = result end
    if hasTPass then DataManager.setTournamentPass(player, true) end

    -- Starter pack (one-time)
    local profile = DataManager.getProfile(player)
    if profile and not profile.hasStarterPack then
        local hasStarter = false
        ok, result = pcall(function()
            return MarketplaceService:UserOwnsGamePassAsync(player.UserId, Config.GAMEPASS.STARTER_PACK)
        end)
        if ok then hasStarter = result end
        if hasStarter then
            profile.hasStarterPack = true
            DataManager.updateCoins(player, 1000)
            -- Give 3 rare warriors
            local rares = WarriorData.getByRarity("Rare")
            for i = 1, math.min(3, #rares) do
                DataManager.addWarrior(player, rares[i].id)
            end
        end
    end
end)

-- ── Gamepass purchase callback ────────────────────────────────
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
    if not purchased then return end

    if passId == Config.GAMEPASS.VIP then
        DataManager.setVIP(player, true)
        RE_ShopResult:FireClient(player, {
            success = true,
            message = "🎉 VIP Activated! Enjoy 2x coins and your exclusive VIP warrior!",
            type    = "VIP",
        })
    elseif passId == Config.GAMEPASS.TOURNAMENT_PASS then
        DataManager.setTournamentPass(player, true)
        RE_ShopResult:FireClient(player, {
            success = true,
            message = "🏆 Tournament Pass Activated! You can now enter ranked tournaments!",
            type    = "TOURNAMENT_PASS",
        })
    elseif passId == Config.GAMEPASS.STARTER_PACK then
        local profile = DataManager.getProfile(player)
        if profile and not profile.hasStarterPack then
            profile.hasStarterPack = true
            DataManager.updateCoins(player, 1000)
            local rares = WarriorData.getByRarity("Rare")
            local given = {}
            for i = 1, math.min(3, #rares) do
                DataManager.addWarrior(player, rares[i].id)
                table.insert(given, rares[i].name)
            end
            RE_ShopResult:FireClient(player, {
                success  = true,
                message  = "🎁 Starter Pack! You received +1000 coins and 3 Rare warriors!",
                warriors = given,
                type     = "STARTER_PACK",
            })
        end
    end
end)

-- ── Dev Product purchase (packs, coins) ──────────────────────
MarketplaceService.ProcessReceipt = function(receiptInfo)
    local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
    if not player then return Enum.ProductPurchaseDecision.NotProcessedYet end

    local productId = receiptInfo.ProductId
    local profile   = DataManager.getProfile(player)
    if not profile then return Enum.ProductPurchaseDecision.NotProcessedYet end

    -- Coin products
    local coinAmounts = {
        [Config.PRODUCTS.COINS_SMALL]  = 500,
        [Config.PRODUCTS.COINS_MEDIUM] = 1200,
        [Config.PRODUCTS.COINS_LARGE]  = 3000,
    }
    if coinAmounts[productId] then
        local amount = coinAmounts[productId]
        DataManager.updateCoins(player, amount)
        RE_ShopResult:FireClient(player, {
            success = true,
            message = string.format("💰 +%s Coins added to your wallet!", Utils and Utils.formatNumber(amount) or tostring(amount)),
            type    = "COINS",
            amount  = amount,
        })
        return Enum.ProductPurchaseDecision.PurchaseGranted
    end

    -- Pack products
    local packTypes = {
        [Config.PRODUCTS.PACK_BASIC]     = "BASIC",
        [Config.PRODUCTS.PACK_PREMIUM]   = "PREMIUM",
        [Config.PRODUCTS.PACK_LEGENDARY] = "LEGENDARY",
        [Config.PRODUCTS.PACK_LIMITED]   = "LIMITED",
    }
    if packTypes[productId] then
        local packType = packTypes[productId]
        local results  = RaritySystem.openPack(packType, 5, profile.warriors)

        local coinsFromDupes = 0
        local newWarriors    = {}

        for _, result in ipairs(results) do
            if result.isDuplicate then
                coinsFromDupes = coinsFromDupes + result.bonusCoins
            else
                DataManager.addWarrior(player, result.warriorId)
                table.insert(newWarriors, result)
            end
        end

        if coinsFromDupes > 0 then
            DataManager.updateCoins(player, coinsFromDupes)
        end

        RE_PackResult:FireClient(player, {
            packType     = packType,
            results      = results,
            bonusCoins   = coinsFromDupes,
        })

        return Enum.ProductPurchaseDecision.PurchaseGranted
    end

    return Enum.ProductPurchaseDecision.NotProcessedYet
end

-- ── Client requests gamepass prompt ──────────────────────────
RE_PromptPurchase.OnServerEvent:Connect(function(player, purchaseType, id)
    if purchaseType == "gamepass" then
        MarketplaceService:PromptGamePassPurchase(player, id)
    elseif purchaseType == "product" then
        MarketplaceService:PromptProductPurchase(player, id)
    end
end)

-- ── Coin-based pack (using in-game currency) ─────────────────
RE_BuyPack.OnServerEvent:Connect(function(player, packType)
    local packCost = {
        BASIC_COINS     = 300,
        PREMIUM_COINS   = 700,
    }
    local cost = packCost[packType]
    if not cost then return end

    local profile = DataManager.getProfile(player)
    if not profile or profile.coins < cost then
        RE_ShopResult:FireClient(player, { success = false, message = "Not enough coins!" })
        return
    end

    DataManager.updateCoins(player, -cost)

    local rarity = (packType == "PREMIUM_COINS") and "PREMIUM" or "BASIC"
    local results = RaritySystem.openPack(rarity, 3, profile.warriors)

    local coinsBack = 0
    for _, result in ipairs(results) do
        if result.isDuplicate then
            coinsBack = coinsBack + result.bonusCoins
        else
            DataManager.addWarrior(player, result.warriorId)
        end
    end
    if coinsBack > 0 then DataManager.updateCoins(player, coinsBack) end

    RE_PackResult:FireClient(player, {
        packType   = rarity,
        results    = results,
        bonusCoins = coinsBack,
        paidCoins  = cost,
    })
end)

print("ShopServer: Ready")
