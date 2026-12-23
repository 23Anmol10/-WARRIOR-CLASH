-- ============================================================
--  WARRIOR CLASH | UIManager.client.lua
--  Builds and manages the full game UI:
--  MainMenu, HUD, Collection, Shop, Trade, Tournament.
-- ============================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")

local localPlayer = Players.LocalPlayer
local PlayerGui   = localPlayer:WaitForChild("PlayerGui")

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Modules = ReplicatedStorage:WaitForChild("Modules")

local WarriorData = require(Modules:WaitForChild("WarriorData"))
local Config      = require(Modules:WaitForChild("Config"))

-- Remotes
local RE_JoinQueue       = Remotes:WaitForChild("JoinQueue")
local RE_LeaveQueue      = Remotes:WaitForChild("LeaveQueue")
local RE_QueueStatus     = Remotes:WaitForChild("QueueStatus")
local RE_EquipWarrior    = Remotes:WaitForChild("EquipWarrior")
local RE_ClaimDailyBonus = Remotes:WaitForChild("ClaimDailyBonus")
local RE_PromptPurchase  = Remotes:WaitForChild("PromptPurchase")
local RE_BuyPack         = Remotes:WaitForChild("BuyPack")
local RE_ShopResult      = Remotes:WaitForChild("ShopResult")
local RE_PackResult      = Remotes:WaitForChild("PackResult")
local RE_SendTradeRequest = Remotes:WaitForChild("SendTradeRequest")
local RE_RespondTrade     = Remotes:WaitForChild("RespondTrade")
local RE_UpdateTradeOffer = Remotes:WaitForChild("UpdateTradeOffer")
local RE_ConfirmTrade     = Remotes:WaitForChild("ConfirmTrade")
local RE_TradeNotify      = Remotes:WaitForChild("TradeNotify")
local RE_JoinTournament   = Remotes:WaitForChild("JoinTournament")
local RE_TournamentNotify = Remotes:WaitForChild("TournamentNotify")
local RF_GetLeaderboard   = Remotes:WaitForChild("GetLeaderboardRF")

local UIManager = {}
local screens   = {}  -- screen GUI objects

-- ── Colors / Theme ────────────────────────────────────────────
local THEME = {
    BG         = Color3.fromRGB(12, 12, 20),
    PANEL      = Color3.fromRGB(22, 22, 35),
    ACCENT     = Color3.fromRGB(80, 130, 255),
    ACCENT2    = Color3.fromRGB(255, 80, 120),
    GOLD       = Color3.fromRGB(255, 200, 0),
    SUCCESS    = Color3.fromRGB(50, 200, 100),
    DANGER     = Color3.fromRGB(220, 60, 60),
    TEXT       = Color3.fromRGB(240, 240, 255),
    SUBTEXT    = Color3.fromRGB(160, 160, 190),
    RARITY = WarriorData.RARITY_COLOR,
}

-- ── UI Helper ────────────────────────────────────────────────
local function makeCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = parent
    return c
end

local function makeLabel(parent, text, size, pos, color, font, xAlign)
    local l = Instance.new("TextLabel")
    l.Size            = size
    l.Position        = pos
    l.Text            = text
    l.TextColor3      = color or THEME.TEXT
    l.Font            = font or Enum.Font.Gotham
    l.TextScaled      = true
    l.BackgroundTransparency = 1
    l.TextXAlignment  = xAlign or Enum.TextXAlignment.Center
    l.Parent          = parent
    return l
end

local function makeButton(parent, text, size, pos, bgColor)
    local btn = Instance.new("TextButton")
    btn.Size              = size
    btn.Position          = pos
    btn.Text              = text
    btn.TextColor3        = Color3.fromRGB(255, 255, 255)
    btn.Font              = Enum.Font.GothamBold
    btn.TextScaled        = true
    btn.BackgroundColor3  = bgColor or THEME.ACCENT
    btn.Parent            = parent
    makeCorner(btn, 10)

    -- Hover effect
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.new(
                math.min(1, (bgColor or THEME.ACCENT).R + 0.1),
                math.min(1, (bgColor or THEME.ACCENT).G + 0.1),
                math.min(1, (bgColor or THEME.ACCENT).B + 0.1)
            )
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = bgColor or THEME.ACCENT
        }):Play()
    end)
    return btn
end

local function showToast(message, color)
    local gui = PlayerGui:FindFirstChild("ToastGui")
    if not gui then
        gui = Instance.new("ScreenGui")
        gui.Name        = "ToastGui"
        gui.ResetOnSpawn = false
        gui.Parent      = PlayerGui
    end

    local toast = Instance.new("Frame")
    toast.Size              = UDim2.new(0, 400, 0, 55)
    toast.Position          = UDim2.new(0.5, -200, 0, -60)
    toast.BackgroundColor3  = color or THEME.ACCENT
    toast.Parent            = gui
    makeCorner(toast, 10)

    makeLabel(toast, message, UDim2.new(1, -20, 1, 0), UDim2.new(0, 10, 0, 0), THEME.TEXT, Enum.Font.GothamBold)

    TweenService:Create(toast, TweenInfo.new(0.4, Enum.EasingStyle.Back), {
        Position = UDim2.new(0.5, -200, 0, 20)
    }):Play()

    task.delay(3, function()
        TweenService:Create(toast, TweenInfo.new(0.3), {
            Position = UDim2.new(0.5, -200, 0, -60)
        }):Play()
        task.delay(0.4, function()
            if toast and toast.Parent then toast:Destroy() end
        end)
    end)
end

-- ── Main Lobby HUD ────────────────────────────────────────────
local function buildLobbyHUD()
    local gui = Instance.new("ScreenGui")
    gui.Name         = "LobbyHUD"
    gui.ResetOnSpawn = false
    gui.Parent       = PlayerGui
    screens.lobby    = gui

    -- Top bar
    local topBar = Instance.new("Frame")
    topBar.Size             = UDim2.new(1, 0, 0, 55)
    topBar.BackgroundColor3 = THEME.PANEL
    topBar.Parent           = gui

    -- Game title
    makeLabel(topBar, "⚔️ WARRIOR CLASH", UDim2.new(0, 220, 1, 0), UDim2.new(0, 10, 0, 0), THEME.GOLD, Enum.Font.GothamBold, Enum.TextXAlignment.Left)

    -- Coins display
    local coinsLabel = makeLabel(topBar, "🪙 0", UDim2.new(0, 160, 1, 0), UDim2.new(0.4, 0, 0, 0), THEME.GOLD, Enum.Font.GothamBold)
    coinsLabel.Name = "CoinsLabel"

    -- ELO display
    local eloLabel = makeLabel(topBar, "🏅 ELO: 500", UDim2.new(0, 180, 1, 0), UDim2.new(0.6, 0, 0, 0), THEME.TEXT, Enum.Font.Gotham)
    eloLabel.Name = "ELOLabel"

    -- Season
    makeLabel(topBar, Config.SEASON, UDim2.new(0, 180, 1, 0), UDim2.new(1, -190, 0, 0), THEME.SUBTEXT, Enum.Font.Gotham, Enum.TextXAlignment.Right)

    -- Bottom nav bar
    local navBar = Instance.new("Frame")
    navBar.Size             = UDim2.new(1, 0, 0, 65)
    navBar.Position         = UDim2.new(0, 0, 1, -65)
    navBar.BackgroundColor3 = THEME.PANEL
    navBar.Parent           = gui

    local navItems = {
        { label = "🏠 Lobby",       action = "lobby"      },
        { label = "⚔️ Fight",        action = "fight"      },
        { label = "🗂️ Warriors",     action = "collection" },
        { label = "🏪 Shop",         action = "shop"       },
        { label = "🔄 Trade",        action = "trade"      },
        { label = "🏆 Tournament",   action = "tournament" },
    }

    for i, item in ipairs(navItems) do
        local btn = makeButton(
            navBar, item.label,
            UDim2.new(0, 110, 0, 46),
            UDim2.new(0, (i - 1) * 118 + 10, 0, 9),
            THEME.PANEL
        )
        btn.TextScaled   = false
        btn.TextSize     = 14
        btn.MouseButton1Click:Connect(function()
            UIManager.navigateTo(item.action)
        end)
    end

    -- Center "FIGHT" prominent button
    local fightBtn = makeButton(
        gui, "⚔️  FIND MATCH",
        UDim2.new(0, 280, 0, 60),
        UDim2.new(0.5, -140, 0.5, 60),
        THEME.ACCENT2
    )
    fightBtn.TextSize = 20
    fightBtn.Font     = Enum.Font.GothamBold

    local queueLabel = makeLabel(gui, "", UDim2.new(0, 300, 0, 30), UDim2.new(0.5, -150, 0.5, 130))
    queueLabel.Name = "QueueLabel"

    local inQueue = false
    fightBtn.MouseButton1Click:Connect(function()
        if not inQueue then
            inQueue = true
            fightBtn.Text            = "🔍 Searching..."
            fightBtn.BackgroundColor3 = THEME.PANEL
            RE_JoinQueue:FireServer()
        else
            inQueue = false
            fightBtn.Text            = "⚔️  FIND MATCH"
            fightBtn.BackgroundColor3 = THEME.ACCENT2
            RE_LeaveQueue:FireServer()
            queueLabel.Text = ""
        end
    end)

    -- Daily bonus button
    local dailyBtn = makeButton(
        gui, "🎁 Daily Bonus",
        UDim2.new(0, 180, 0, 44),
        UDim2.new(0, 20, 0.5, -22),
        THEME.SUCCESS
    )
    dailyBtn.MouseButton1Click:Connect(function()
        RE_ClaimDailyBonus:FireServer()
    end)

    -- Leaderboard button
    local lbBtn = makeButton(
        gui, "🏅 Leaderboard",
        UDim2.new(0, 180, 0, 44),
        UDim2.new(1, -200, 0.5, -22),
        THEME.GOLD
    )
    lbBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
    lbBtn.MouseButton1Click:Connect(function()
        UIManager.showLeaderboard()
    end)

    _G._lobbyFightBtn   = fightBtn
    _G._lobbyQueueLabel = queueLabel
end

-- ── Queue Status Updates ──────────────────────────────────────
RE_QueueStatus.OnClientEvent:Connect(function(data)
    local btn   = _G._lobbyFightBtn
    local label = _G._lobbyQueueLabel
    if not btn or not label then return end

    if data.status == "MATCH_FOUND" then
        btn.Text            = "✅ Match Found!"
        btn.BackgroundColor3 = THEME.SUCCESS
        label.Text          = "Starting in " .. tostring(data.countdown) .. "s vs " .. tostring(data.opponent)
    elseif data.status == "QUEUED" then
        label.Text = "Players in queue: " .. tostring(data.queueSize)
    elseif data.status == "LEFT_QUEUE" then
        btn.Text             = "⚔️  FIND MATCH"
        btn.BackgroundColor3 = THEME.ACCENT2
        label.Text           = ""
    end
end)

-- ── Collection Screen ────────────────────────────────────────
function UIManager.showCollection()
    local old = PlayerGui:FindFirstChild("CollectionGui")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name         = "CollectionGui"
    gui.ResetOnSpawn = false
    gui.Parent       = PlayerGui

    local bg = Instance.new("Frame")
    bg.Size             = UDim2.new(0.9, 0, 0.85, 0)
    bg.Position         = UDim2.new(0.05, 0, 0.08, 0)
    bg.BackgroundColor3 = THEME.BG
    bg.Parent           = gui
    makeCorner(bg, 16)

    makeLabel(bg, "🗂️ MY WARRIORS", UDim2.new(1, 0, 0, 50), UDim2.new(0, 0, 0, 0), THEME.GOLD, Enum.Font.GothamBold)

    local closeBtn = makeButton(bg, "✕", UDim2.new(0, 40, 0, 40), UDim2.new(1, -50, 0, 5), THEME.DANGER)
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

    -- Scroll frame for warrior cards
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size              = UDim2.new(1, -20, 1, -60)
    scroll.Position          = UDim2.new(0, 10, 0, 55)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 6
    scroll.Parent            = bg

    local grid = Instance.new("UIGridLayout")
    grid.CellSize    = UDim2.new(0, 160, 0, 200)
    grid.CellPadding = UDim2.new(0, 10, 0, 10)
    grid.Parent      = scroll

    local state  = _G.ClientState
    local owned  = state and state.warriors or {}
    local equipped = state and state.equippedWarrior or ""

    for _, ownedW in ipairs(owned) do
        local wDef = WarriorData.getById(ownedW.id)
        if not wDef then continue end

        local card = Instance.new("Frame")
        card.BackgroundColor3 = THEME.PANEL
        card.Parent           = scroll
        makeCorner(card, 12)

        -- Rarity border
        local border = Instance.new("UIStroke")
        border.Color     = THEME.RARITY[wDef.rarity] or Color3.new(1,1,1)
        border.Thickness = 2
        border.Parent    = card

        -- Rarity badge
        local rarityBadge = Instance.new("Frame")
        rarityBadge.Size             = UDim2.new(1, 0, 0, 24)
        rarityBadge.BackgroundColor3 = THEME.RARITY[wDef.rarity] or THEME.PANEL
        rarityBadge.Parent           = card
        makeCorner(rarityBadge, 6)
        makeLabel(rarityBadge, wDef.rarity, UDim2.new(1,0,1,0), UDim2.new(0,0,0,0), Color3.new(1,1,1), Enum.Font.GothamBold)

        -- Name
        makeLabel(card, wDef.name, UDim2.new(1, -10, 0, 32), UDim2.new(0, 5, 0, 26), THEME.TEXT, Enum.Font.GothamBold)

        -- Element
        makeLabel(card, "⚡ " .. wDef.element, UDim2.new(1, -10, 0, 22), UDim2.new(0, 5, 0, 60), THEME.SUBTEXT, Enum.Font.Gotham)

        -- Level
        makeLabel(card, "Lv." .. tostring(ownedW.level), UDim2.new(0.5, 0, 0, 22), UDim2.new(0, 5, 0, 84), THEME.GOLD, Enum.Font.GothamBold, Enum.TextXAlignment.Left)

        -- Stats
        local statStr = string.format("❤️%d  ⚔️%d  🛡️%d  💨%d",
            wDef.stats.health, wDef.stats.attack, wDef.stats.defense, wDef.stats.speed)
        makeLabel(card, statStr, UDim2.new(1,-10,0,20), UDim2.new(0,5,0,108), THEME.SUBTEXT, Enum.Font.Gotham)

        -- Equip button
        local isEquipped = (ownedW.id == equipped)
        local equipBtn = makeButton(
            card, isEquipped and "✅ Equipped" or "Equip",
            UDim2.new(0.9, 0, 0, 36),
            UDim2.new(0.05, 0, 1, -44),
            isEquipped and THEME.SUCCESS or THEME.ACCENT
        )
        equipBtn.MouseButton1Click:Connect(function()
            RE_EquipWarrior:FireServer(ownedW.id)
            if _G.ClientState then _G.ClientState.equippedWarrior = ownedW.id end
            showToast("⚔️ " .. wDef.name .. " equipped!", THEME.SUCCESS)
            -- Refresh collection
            task.delay(0.3, function() UIManager.showCollection() end)
        end)
    end

    scroll.CanvasSize = UDim2.new(0, 0, 0, math.ceil(#owned / 4) * 220 + 20)
end

-- ── Shop Screen ───────────────────────────────────────────────
function UIManager.showShop()
    local old = PlayerGui:FindFirstChild("ShopGui")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name         = "ShopGui"
    gui.ResetOnSpawn = false
    gui.Parent       = PlayerGui

    local bg = Instance.new("Frame")
    bg.Size             = UDim2.new(0.9, 0, 0.88, 0)
    bg.Position         = UDim2.new(0.05, 0, 0.06, 0)
    bg.BackgroundColor3 = THEME.BG
    bg.Parent           = gui
    makeCorner(bg, 16)

    makeLabel(bg, "🏪 SHOP", UDim2.new(1, 0, 0, 50), UDim2.new(0, 0, 0, 0), THEME.GOLD, Enum.Font.GothamBold)
    local closeBtn = makeButton(bg, "✕", UDim2.new(0,40,0,40), UDim2.new(1,-50,0,5), THEME.DANGER)
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

    -- Packs
    local packData = {
        { name = "⚔️ Basic Pack",     desc = "5 warriors\nUp to Rare",        robux = 150, productKey = "PACK_BASIC",     color = THEME.ACCENT  },
        { name = "💎 Premium Pack",   desc = "5 warriors\nUp to Epic",        robux = 299, productKey = "PACK_PREMIUM",   color = Color3.fromRGB(160,50,255) },
        { name = "🌟 Legendary Pack", desc = "5 warriors\nGuaranteed Legend", robux = 499, productKey = "PACK_LEGENDARY", color = THEME.GOLD    },
        { name = "❄️ Limited Pack",   desc = "3 warriors\nChance at Limited", robux = 799, productKey = "PACK_LIMITED",   color = THEME.ACCENT2 },
    }

    for i, pack in ipairs(packData) do
        local card = Instance.new("Frame")
        card.Size             = UDim2.new(0, 185, 0, 200)
        card.Position         = UDim2.new(0, 20 + (i-1) * 198, 0, 65)
        card.BackgroundColor3 = THEME.PANEL
        card.Parent           = bg
        makeCorner(card, 14)

        local top = Instance.new("Frame")
        top.Size             = UDim2.new(1, 0, 0, 60)
        top.BackgroundColor3 = pack.color
        top.Parent           = card
        makeCorner(top, 14)
        makeLabel(top, pack.name, UDim2.new(1,0,1,0), UDim2.new(0,0,0,0), Color3.new(1,1,1), Enum.Font.GothamBold)

        makeLabel(card, pack.desc, UDim2.new(1,-16,0,60), UDim2.new(0,8,0,68), THEME.TEXT, Enum.Font.Gotham)

        local buyBtn = makeButton(card, "🪙 " .. pack.robux .. " Robux",
            UDim2.new(0.9,0,0,40), UDim2.new(0.05,0,1,-50), pack.color)
        buyBtn.MouseButton1Click:Connect(function()
            RE_PromptPurchase:FireServer("product", Config.PRODUCTS[pack.productKey])
        end)
    end

    -- Gamepasses section
    makeLabel(bg, "✨ GAMEPASSES", UDim2.new(0, 300, 0, 35), UDim2.new(0, 20, 0, 285), THEME.GOLD, Enum.Font.GothamBold, Enum.TextXAlignment.Left)

    local gpData = {
        { name = "👑 VIP Pass",         desc = "2x coins • VIP warrior • Exclusive border", robux = 399, key = "VIP",             color = THEME.GOLD  },
        { name = "🏆 Tournament Pass",  desc = "Enter exclusive tournaments • Win prizes",   robux = 99,  key = "TOURNAMENT_PASS", color = THEME.ACCENT },
        { name = "🎁 Starter Pack",     desc = "+1000 coins • 3 Rare warriors on join",      robux = 199, key = "STARTER_PACK",   color = THEME.SUCCESS },
    }

    for i, gp in ipairs(gpData) do
        local card = Instance.new("Frame")
        card.Size             = UDim2.new(0, 240, 0, 110)
        card.Position         = UDim2.new(0, 20 + (i-1) * 254, 0, 330)
        card.BackgroundColor3 = THEME.PANEL
        card.Parent           = bg
        makeCorner(card, 12)

        makeLabel(card, gp.name, UDim2.new(1,-16,0,30), UDim2.new(0,8,0,8), gp.color, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
        makeLabel(card, gp.desc, UDim2.new(1,-16,0,30), UDim2.new(0,8,0,38), THEME.SUBTEXT, Enum.Font.Gotham, Enum.TextXAlignment.Left)

        local gpBtn = makeButton(card, gp.robux .. " Robux",
            UDim2.new(0.6,0,0,30), UDim2.new(0.38,0,1,-38), gp.color)
        gpBtn.TextColor3 = Color3.fromRGB(0,0,0)
        gpBtn.MouseButton1Click:Connect(function()
            RE_PromptPurchase:FireServer("gamepass", Config.GAMEPASS[gp.key])
        end)
    end

    -- Coin packs
    makeLabel(bg, "💰 COINS", UDim2.new(0,300,0,35), UDim2.new(0,20,0,460), THEME.GOLD, Enum.Font.GothamBold, Enum.TextXAlignment.Left)

    local coinData = {
        { name = "+500 Coins",  robux = 75,  key = "COINS_SMALL"  },
        { name = "+1200 Coins", robux = 149, key = "COINS_MEDIUM" },
        { name = "+3000 Coins", robux = 299, key = "COINS_LARGE"  },
    }
    for i, cp in ipairs(coinData) do
        local btn = makeButton(bg, cp.name .. " — " .. cp.robux .. " 🪙",
            UDim2.new(0, 220, 0, 44),
            UDim2.new(0, 20 + (i-1) * 234, 0, 500),
            THEME.GOLD)
        btn.TextColor3 = Color3.fromRGB(0,0,0)
        btn.MouseButton1Click:Connect(function()
            RE_PromptPurchase:FireServer("product", Config.PRODUCTS[cp.key])
        end)
    end
end

-- ── Leaderboard ───────────────────────────────────────────────
function UIManager.showLeaderboard()
    local old = PlayerGui:FindFirstChild("LeaderboardGui")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name         = "LeaderboardGui"
    gui.ResetOnSpawn = false
    gui.Parent       = PlayerGui

    local bg = Instance.new("Frame")
    bg.Size             = UDim2.new(0, 440, 0, 500)
    bg.Position         = UDim2.new(0.5, -220, 0.5, -250)
    bg.BackgroundColor3 = THEME.BG
    bg.Parent           = gui
    makeCorner(bg, 16)

    makeLabel(bg, "🏅 LEADERBOARD", UDim2.new(1,0,0,50), UDim2.new(0,0,0,0), THEME.GOLD, Enum.Font.GothamBold)
    local closeBtn = makeButton(bg, "✕", UDim2.new(0,40,0,40), UDim2.new(1,-50,0,5), THEME.DANGER)
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

    local ok, entries = pcall(function()
        return RF_GetLeaderboard:InvokeServer()
    end)

    if ok and entries then
        for i, entry in ipairs(entries) do
            local row = Instance.new("Frame")
            row.Size             = UDim2.new(1,-20,0,40)
            row.Position         = UDim2.new(0,10,0, 55 + (i-1) * 44)
            row.BackgroundColor3 = i == 1 and Color3.fromRGB(80,65,20) or THEME.PANEL
            row.Parent           = bg
            makeCorner(row, 8)

            local medal = i == 1 and "🥇" or (i == 2 and "🥈" or (i == 3 and "🥉" or tostring(i)))
            makeLabel(row, medal, UDim2.new(0,40,1,0), UDim2.new(0,5,0,0), THEME.GOLD, Enum.Font.GothamBold)
            makeLabel(row, entry.name, UDim2.new(0,160,1,0), UDim2.new(0,50,0,0), THEME.TEXT, Enum.Font.Gotham, Enum.TextXAlignment.Left)
            makeLabel(row, "ELO: "..entry.elo, UDim2.new(0,100,1,0), UDim2.new(0,220,0,0), THEME.ACCENT, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
            makeLabel(row, entry.wins.."W/"..entry.losses.."L", UDim2.new(0,100,1,0), UDim2.new(0,330,0,0), THEME.SUBTEXT, Enum.Font.Gotham)
        end
    else
        makeLabel(bg, "No leaderboard data", UDim2.new(1,0,0,40), UDim2.new(0,0,0,100), THEME.SUBTEXT, Enum.Font.Gotham)
    end
end

-- ── Shop Result Toast ─────────────────────────────────────────
RE_ShopResult.OnClientEvent:Connect(function(data)
    local color = data.success and THEME.SUCCESS or THEME.DANGER
    showToast(data.message or "Purchase processed", color)

    if data.success and data.type == "DAILY_BONUS" then
        if _G.ClientState then
            _G.ClientState.coins = (_G.ClientState.coins or 0) + (data.amount or 0)
        end
        UIManager.refreshHUD()
    end
end)

-- ── Pack Result ───────────────────────────────────────────────
RE_PackResult.OnClientEvent:Connect(function(data)
    UIManager.showPackReveal(data)
end)

function UIManager.showPackReveal(data)
    local gui = Instance.new("ScreenGui")
    gui.Name         = "PackRevealGui"
    gui.ResetOnSpawn = false
    gui.Parent       = PlayerGui

    local bg = Instance.new("Frame")
    bg.Size             = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.fromRGB(5, 5, 15)
    bg.BackgroundTransparency = 0.1
    bg.Parent           = gui

    makeLabel(bg, "✨ PACK OPENED!", UDim2.new(0,400,0,60), UDim2.new(0.5,-200,0,20), THEME.GOLD, Enum.Font.GothamBold)

    -- Reveal cards with delay
    for i, result in ipairs(data.results) do
        task.delay((i - 1) * 0.4, function()
            local wDef = WarriorData.getById(result.warriorId)
            if not wDef then return end

            local card = Instance.new("Frame")
            card.Size             = UDim2.new(0, 160, 0, 220)
            card.Position         = UDim2.new(0, 40 + (i-1) * 175, 0.5, -110)
            card.BackgroundColor3 = THEME.PANEL
            card.BackgroundTransparency = 1
            card.Parent           = bg
            makeCorner(card, 14)

            local border = Instance.new("UIStroke")
            border.Color     = THEME.RARITY[wDef.rarity] or Color3.new(1,1,1)
            border.Thickness = 3
            border.Parent    = card

            -- Animate in
            TweenService:Create(card, TweenInfo.new(0.4, Enum.EasingStyle.Back), {
                BackgroundTransparency = 0
            }):Play()

            local rarityTop = Instance.new("Frame")
            rarityTop.Size             = UDim2.new(1,0,0,30)
            rarityTop.BackgroundColor3 = THEME.RARITY[wDef.rarity] or THEME.PANEL
            rarityTop.Parent           = card
            makeCorner(rarityTop, 10)
            makeLabel(rarityTop, wDef.rarity, UDim2.new(1,0,1,0), UDim2.new(0,0,0,0), Color3.new(1,1,1), Enum.Font.GothamBold)

            makeLabel(card, wDef.name, UDim2.new(1,-10,0,36), UDim2.new(0,5,0,34), THEME.TEXT, Enum.Font.GothamBold)
            makeLabel(card, "⚡ " .. wDef.element, UDim2.new(1,-10,0,24), UDim2.new(0,5,0,74), THEME.SUBTEXT, Enum.Font.Gotham)

            if result.isDuplicate then
                makeLabel(card, "DUPLICATE\n+" .. result.bonusCoins .. " Coins",
                    UDim2.new(1,-10,0,50), UDim2.new(0,5,0,120), THEME.GOLD, Enum.Font.GothamBold)
            else
                makeLabel(card, "NEW! 🎉", UDim2.new(1,-10,0,30), UDim2.new(0,5,0,120), THEME.SUCCESS, Enum.Font.GothamBold)
                local statStr = string.format("❤️%d ⚔️%d\n🛡️%d 💨%d",
                    wDef.stats.health, wDef.stats.attack, wDef.stats.defense, wDef.stats.speed)
                makeLabel(card, statStr, UDim2.new(1,-10,0,50), UDim2.new(0,5,0,152), THEME.SUBTEXT, Enum.Font.Gotham)
            end
        end)
    end

    if data.bonusCoins and data.bonusCoins > 0 then
        makeLabel(bg, "💰 +" .. data.bonusCoins .. " coins from duplicates!",
            UDim2.new(0,500,0,30), UDim2.new(0.5,-250,1,-80), THEME.GOLD, Enum.Font.GothamBold)
    end

    local closeBtn = makeButton(bg, "Continue →", UDim2.new(0,180,0,50), UDim2.new(0.5,-90,1,-65), THEME.ACCENT)
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
    task.delay(10, function()
        if gui and gui.Parent then gui:Destroy() end
    end)
end

-- ── Trade Screen ──────────────────────────────────────────────
function UIManager.showTrade()
    local old = PlayerGui:FindFirstChild("TradeGui")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name         = "TradeGui"
    gui.ResetOnSpawn = false
    gui.Parent       = PlayerGui

    local bg = Instance.new("Frame")
    bg.Size             = UDim2.new(0.85, 0, 0.8, 0)
    bg.Position         = UDim2.new(0.075, 0, 0.1, 0)
    bg.BackgroundColor3 = THEME.BG
    bg.Parent           = gui
    makeCorner(bg, 16)

    makeLabel(bg, "🔄 TRADING", UDim2.new(1,0,0,50), UDim2.new(0,0,0,0), THEME.GOLD, Enum.Font.GothamBold)
    local closeBtn = makeButton(bg, "✕", UDim2.new(0,40,0,40), UDim2.new(1,-50,0,5), THEME.DANGER)
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

    -- Player name input
    makeLabel(bg, "Enter player name to trade with:", UDim2.new(0,350,0,30), UDim2.new(0,20,0,65), THEME.TEXT, Enum.Font.Gotham, Enum.TextXAlignment.Left)

    local nameBox = Instance.new("TextBox")
    nameBox.Size              = UDim2.new(0, 300, 0, 40)
    nameBox.Position          = UDim2.new(0, 20, 0, 100)
    nameBox.PlaceholderText   = "PlayerName..."
    nameBox.Text              = ""
    nameBox.TextColor3        = THEME.TEXT
    nameBox.PlaceholderColor3 = THEME.SUBTEXT
    nameBox.Font              = Enum.Font.Gotham
    nameBox.TextScaled        = true
    nameBox.BackgroundColor3  = THEME.PANEL
    nameBox.Parent            = bg
    makeCorner(nameBox, 8)

    local sendBtn = makeButton(bg, "Send Request", UDim2.new(0,160,0,40), UDim2.new(0,335,0,100), THEME.ACCENT)
    sendBtn.MouseButton1Click:Connect(function()
        local name = nameBox.Text
        if name and #name > 0 then
            RE_SendTradeRequest:FireServer(name)
            showToast("Trade request sent to " .. name, THEME.ACCENT)
        end
    end)

    makeLabel(bg, "Active Trade Notifications appear as toast messages.", UDim2.new(0.9,0,0,25), UDim2.new(0.05,0,0,160), THEME.SUBTEXT, Enum.Font.Gotham)
end

-- Trade notifications
RE_TradeNotify.OnClientEvent:Connect(function(data)
    if data.type == "TRADE_REQUEST" then
        -- Show accept/decline popup
        local gui = Instance.new("ScreenGui")
        gui.Name         = "TradeRequestGui"
        gui.ResetOnSpawn = false
        gui.Parent       = PlayerGui

        local panel = Instance.new("Frame")
        panel.Size             = UDim2.new(0, 360, 0, 160)
        panel.Position         = UDim2.new(0.5,-180, 0, 20)
        panel.BackgroundColor3 = THEME.PANEL
        panel.Parent           = gui
        makeCorner(panel, 14)

        makeLabel(panel, "🔄 Trade Request from " .. tostring(data.from), UDim2.new(1,-16,0,40), UDim2.new(0,8,0,10), THEME.GOLD, Enum.Font.GothamBold)
        makeLabel(panel, data.message or "", UDim2.new(1,-16,0,30), UDim2.new(0,8,0,54), THEME.TEXT, Enum.Font.Gotham)

        local acceptBtn = makeButton(panel, "✅ Accept", UDim2.new(0.42,0,0,40), UDim2.new(0.04,0,1,-50), THEME.SUCCESS)
        local declineBtn = makeButton(panel, "❌ Decline", UDim2.new(0.42,0,0,40), UDim2.new(0.54,0,1,-50), THEME.DANGER)

        acceptBtn.MouseButton1Click:Connect(function()
            RE_RespondTrade:FireServer(data.tradeId, true)
            gui:Destroy()
        end)
        declineBtn.MouseButton1Click:Connect(function()
            RE_RespondTrade:FireServer(data.tradeId, false)
            gui:Destroy()
        end)
        task.delay(30, function()
            if gui and gui.Parent then gui:Destroy() end
        end)
    elseif data.type == "TRADE_COMPLETE" then
        showToast("✅ Trade complete!", THEME.SUCCESS)
    elseif data.type == "TRADE_CANCELLED" or data.type == "TRADE_EXPIRED" then
        showToast(data.message or "Trade cancelled", THEME.DANGER)
    else
        showToast(data.message or "", THEME.ACCENT)
    end
end)

-- ── Tournament Notifications ──────────────────────────────────
RE_TournamentNotify.OnClientEvent:Connect(function(data)
    local color = THEME.GOLD
    if data.type == "ELIMINATED" then color = THEME.DANGER
    elseif data.type == "CHAMPION" then color = THEME.GOLD end
    showToast(data.message or "", color)
end)

-- ── Navigation ────────────────────────────────────────────────
function UIManager.navigateTo(screen)
    if screen == "collection" then
        UIManager.showCollection()
    elseif screen == "shop" then
        UIManager.showShop()
    elseif screen == "trade" then
        UIManager.showTrade()
    elseif screen == "tournament" then
        UIManager.showTournamentPanel()
    elseif screen == "leaderboard" then
        UIManager.showLeaderboard()
    end
end

function UIManager.showTournamentPanel()
    local old = PlayerGui:FindFirstChild("TournamentGui")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name         = "TournamentGui"
    gui.ResetOnSpawn = false
    gui.Parent       = PlayerGui

    local bg = Instance.new("Frame")
    bg.Size             = UDim2.new(0, 440, 0, 380)
    bg.Position         = UDim2.new(0.5,-220,0.5,-190)
    bg.BackgroundColor3 = THEME.BG
    bg.Parent           = gui
    makeCorner(bg, 16)

    makeLabel(bg, "🏆 TOURNAMENT", UDim2.new(1,0,0,50), UDim2.new(0,0,0,0), THEME.GOLD, Enum.Font.GothamBold)
    local closeBtn = makeButton(bg, "✕", UDim2.new(0,40,0,40), UDim2.new(1,-50,0,5), THEME.DANGER)
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

    makeLabel(bg, "Weekend 8-player bracket tournament.\nEntry: " .. Config.TOURNAMENT.ENTRY_FEE_COINS .. " coins (free with Tournament Pass)\n1st Prize: " .. Config.TOURNAMENT.PRIZE_COINS[1] .. " coins!",
        UDim2.new(0.9,0,0,80), UDim2.new(0.05,0,0,60), THEME.TEXT, Enum.Font.Gotham)

    local joinBtn = makeButton(bg, "🏆 Register for Tournament",
        UDim2.new(0.7,0,0,50), UDim2.new(0.15,0,0,160), THEME.GOLD)
    joinBtn.TextColor3 = Color3.fromRGB(0,0,0)
    joinBtn.MouseButton1Click:Connect(function()
        RE_JoinTournament:FireServer()
    end)

    local prizes = {
        "🥇 1st Place: " .. Config.TOURNAMENT.PRIZE_COINS[1] .. " Coins",
        "🥈 2nd Place: " .. Config.TOURNAMENT.PRIZE_COINS[2] .. " Coins",
        "🥉 3rd Place: " .. Config.TOURNAMENT.PRIZE_COINS[3] .. " Coins",
    }
    for i, prize in ipairs(prizes) do
        makeLabel(bg, prize, UDim2.new(0.9,0,0,30), UDim2.new(0.05,0,0,220+(i-1)*35), THEME.TEXT, Enum.Font.Gotham, Enum.TextXAlignment.Left)
    end
end

-- ── HUD refresh ───────────────────────────────────────────────
function UIManager.refreshHUD()
    local state = _G.ClientState
    if not state then return end

    local lobby = PlayerGui:FindFirstChild("LobbyHUD")
    if not lobby then return end

    local coinsLabel = lobby:FindFirstChild("CoinsLabel", true)
    if coinsLabel then
        coinsLabel.Text = "🪙 " .. tostring(state.coins or 0)
    end

    local eloLabel = lobby:FindFirstChild("ELOLabel", true)
    if eloLabel then
        eloLabel.Text = "🏅 ELO: " .. tostring(state.elo or 0)
    end
end

function UIManager.updateCombatHP(myHP, oppHP)
    local refs = _G.CombatHUDRefs
    if not refs then return end

    -- Update HP fill bars
    local myPct  = math.max(0, myHP  / refs.maxMyHP)
    local oppPct = math.max(0, oppHP / refs.maxOppHP)

    TweenService:Create(refs.myHPFill, TweenInfo.new(0.2), {
        Size = UDim2.new(myPct, 0, 1, 0)
    }):Play()
    TweenService:Create(refs.oppHPFill, TweenInfo.new(0.2), {
        Size = UDim2.new(oppPct, 0, 1, 0)
    }):Play()

    -- Change color at low HP
    if myPct < 0.25 then
        refs.myHPFill.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
    end
end

function UIManager.updateMatchTimer(seconds)
    local refs = _G.CombatHUDRefs
    if not refs or not refs.timer then return end
    local m = math.floor(seconds / 60)
    local s = seconds % 60
    refs.timer.Text = string.format("%d:%02d", m, s)
    if seconds <= 30 then
        refs.timer.TextColor3 = Color3.fromRGB(255, 80, 80)
    end
end

-- ── Init ─────────────────────────────────────────────────────
function UIManager.init()
    buildLobbyHUD()
    UIManager.refreshHUD()
    showToast("Welcome to " .. Config.GAME_NAME .. "! ⚔️", THEME.ACCENT)
end

_G.UIManager = UIManager
return UIManager
