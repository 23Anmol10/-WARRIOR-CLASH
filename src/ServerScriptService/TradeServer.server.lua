-- ============================================================
--  WARRIOR CLASH | TradeServer.server.lua
--  Player-to-player warrior trading system.
-- ============================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config       = require(game.ReplicatedStorage.Modules.Config)
local RaritySystem = require(game.ReplicatedStorage.Modules.RaritySystem)
local WarriorData  = require(game.ReplicatedStorage.Modules.WarriorData)

while not _G.DataManager do task.wait(0.1) end
local DataManager = _G.DataManager

local Remotes            = ReplicatedStorage:WaitForChild("Remotes")
local RE_SendTradeRequest  = Remotes:WaitForChild("SendTradeRequest")
local RE_RespondTrade      = Remotes:WaitForChild("RespondTrade")
local RE_UpdateTradeOffer  = Remotes:WaitForChild("UpdateTradeOffer")
local RE_ConfirmTrade      = Remotes:WaitForChild("ConfirmTrade")
local RE_TradeNotify       = Remotes:WaitForChild("TradeNotify")

-- Active trades: tradeId → trade data
local activeTrades = {}
local tradeCounter = 0

local function newTradeId()
    tradeCounter = tradeCounter + 1
    return tradeCounter
end

-- ── Send trade request ────────────────────────────────────────
RE_SendTradeRequest.OnServerEvent:Connect(function(sender, targetName)
    local target = Players:FindFirstChild(targetName)
    if not target then
        RE_TradeNotify:FireClient(sender, { success = false, message = "Player '" .. targetName .. "' not found." })
        return
    end
    if target == sender then
        RE_TradeNotify:FireClient(sender, { success = false, message = "You can't trade with yourself!" })
        return
    end

    -- Check if either is already in a trade
    for _, trade in pairs(activeTrades) do
        if trade.playerA == sender or trade.playerB == sender or
           trade.playerA == target or trade.playerB == target then
            RE_TradeNotify:FireClient(sender, { success = false, message = "One of you is already in a trade." })
            return
        end
    end

    local tradeId = newTradeId()
    activeTrades[tradeId] = {
        id         = tradeId,
        playerA    = sender,
        playerB    = target,
        offersA    = {},   -- warrior IDs sender offers
        offersB    = {},   -- warrior IDs target offers
        confirmedA = false,
        confirmedB = false,
        status     = "PENDING",
        createdAt  = tick(),
    }

    -- Notify target of incoming request
    RE_TradeNotify:FireClient(target, {
        type     = "TRADE_REQUEST",
        from     = sender.Name,
        tradeId  = tradeId,
        message  = sender.Name .. " wants to trade with you!",
    })
    RE_TradeNotify:FireClient(sender, {
        type    = "REQUEST_SENT",
        message = "Trade request sent to " .. target.Name .. "!",
        tradeId = tradeId,
    })

    -- Timeout
    task.delay(Config.TRADE.TRADE_TIMEOUT, function()
        if activeTrades[tradeId] and activeTrades[tradeId].status == "PENDING" then
            RE_TradeNotify:FireClient(sender,  { type = "TRADE_EXPIRED", tradeId = tradeId, message = "Trade request expired." })
            RE_TradeNotify:FireClient(target,  { type = "TRADE_EXPIRED", tradeId = tradeId, message = "Trade request expired." })
            activeTrades[tradeId] = nil
        end
    end)
end)

-- ── Respond to trade request ──────────────────────────────────
RE_RespondTrade.OnServerEvent:Connect(function(player, tradeId, accepted)
    local trade = activeTrades[tradeId]
    if not trade or trade.status ~= "PENDING" then return end
    if trade.playerB ~= player then return end

    if not accepted then
        RE_TradeNotify:FireClient(trade.playerA, { type = "TRADE_DECLINED", message = player.Name .. " declined your trade." })
        activeTrades[tradeId] = nil
        return
    end

    trade.status = "ACTIVE"
    RE_TradeNotify:FireClient(trade.playerA, {
        type    = "TRADE_ACCEPTED",
        tradeId = tradeId,
        message = player.Name .. " accepted! Add warriors to trade.",
    })
    RE_TradeNotify:FireClient(trade.playerB, {
        type    = "TRADE_OPEN",
        tradeId = tradeId,
        message = "Trade open with " .. trade.playerA.Name,
    })
end)

-- ── Update trade offer ────────────────────────────────────────
RE_UpdateTradeOffer.OnServerEvent:Connect(function(player, tradeId, warriorIds)
    local trade = activeTrades[tradeId]
    if not trade or trade.status ~= "ACTIVE" then return end

    local isA = (player == trade.playerA)
    if not isA and player ~= trade.playerB then return end

    -- Validate count
    if #warriorIds > Config.TRADE.MAX_WARRIORS_PER_TRADE then
        RE_TradeNotify:FireClient(player, { success = false, message = "Max " .. Config.TRADE.MAX_WARRIORS_PER_TRADE .. " warriors per trade." })
        return
    end

    -- Validate ownership
    for _, wid in ipairs(warriorIds) do
        if not DataManager.hasWarrior(player, wid) then
            RE_TradeNotify:FireClient(player, { success = false, message = "You don't own warrior: " .. wid })
            return
        end
    end

    -- Reset confirmation since offer changed
    trade.confirmedA = false
    trade.confirmedB = false

    if isA then
        trade.offersA = warriorIds
    else
        trade.offersB = warriorIds
    end

    -- Check fair trade
    local isFair = RaritySystem.isFairTrade(trade.offersA, trade.offersB)

    -- Notify both players of updated offer
    local opponent = isA and trade.playerB or trade.playerA
    RE_TradeNotify:FireClient(opponent, {
        type        = "OFFER_UPDATED",
        tradeId     = tradeId,
        theirOffer  = warriorIds,
        isFair      = isFair,
        message     = player.Name .. " updated their offer.",
    })
    RE_TradeNotify:FireClient(player, {
        type    = "YOUR_OFFER_SET",
        tradeId = tradeId,
        isFair  = isFair,
    })
end)

-- ── Confirm trade ────────────────────────────────────────────
RE_ConfirmTrade.OnServerEvent:Connect(function(player, tradeId)
    local trade = activeTrades[tradeId]
    if not trade or trade.status ~= "ACTIVE" then return end

    local isA = (player == trade.playerA)
    if not isA and player ~= trade.playerB then return end

    if isA then
        trade.confirmedA = true
    else
        trade.confirmedB = true
    end

    -- Notify opponent
    local opponent = isA and trade.playerB or trade.playerA
    RE_TradeNotify:FireClient(opponent, {
        type    = "OPPONENT_CONFIRMED",
        tradeId = tradeId,
        message = player.Name .. " confirmed the trade. Confirm yours to complete!",
    })

    -- Both confirmed → execute trade
    if trade.confirmedA and trade.confirmedB then
        trade.status = "COMPLETING"

        local ok, msg = DataManager.tradeWarriors(
            trade.playerA,
            trade.playerB,
            trade.offersA,
            trade.offersB
        )

        if ok then
            RE_TradeNotify:FireClient(trade.playerA, {
                type       = "TRADE_COMPLETE",
                tradeId    = tradeId,
                received   = trade.offersB,
                gave       = trade.offersA,
                message    = "✅ Trade complete! Check your collection.",
            })
            RE_TradeNotify:FireClient(trade.playerB, {
                type       = "TRADE_COMPLETE",
                tradeId    = tradeId,
                received   = trade.offersA,
                gave       = trade.offersB,
                message    = "✅ Trade complete! Check your collection.",
            })
            print(string.format(
                "Trade #%d completed: %s ↔ %s",
                tradeId, trade.playerA.Name, trade.playerB.Name
            ))
        else
            RE_TradeNotify:FireClient(trade.playerA, { type = "TRADE_FAILED", message = "Trade failed: " .. msg })
            RE_TradeNotify:FireClient(trade.playerB, { type = "TRADE_FAILED", message = "Trade failed: " .. msg })
        end

        activeTrades[tradeId] = nil
    end
end)

-- Clean up trades when player leaves
Players.PlayerRemoving:Connect(function(player)
    for tradeId, trade in pairs(activeTrades) do
        if trade.playerA == player or trade.playerB == player then
            local other = (trade.playerA == player) and trade.playerB or trade.playerA
            RE_TradeNotify:FireClient(other, {
                type    = "TRADE_CANCELLED",
                tradeId = tradeId,
                message = player.Name .. " left. Trade cancelled.",
            })
            activeTrades[tradeId] = nil
        end
    end
end)

print("TradeServer: Ready")
