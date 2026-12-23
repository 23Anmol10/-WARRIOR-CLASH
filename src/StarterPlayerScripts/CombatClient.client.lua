-- ============================================================
--  WARRIOR CLASH | CombatClient.client.lua
--  Handles combat input, ability animations, and HUD sync.
-- ============================================================

local Players           = game:GetService("Players")
local UserInputService  = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")
local RunService        = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local PlayerGui   = localPlayer:WaitForChild("PlayerGui")
local character   = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local humanoid    = character:WaitForChild("Humanoid")

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Modules = ReplicatedStorage:WaitForChild("Modules")

local WarriorData = require(Modules:WaitForChild("WarriorData"))
local Config      = require(Modules:WaitForChild("Config"))

local RE_UseAbility    = Remotes:WaitForChild("UseAbility")
local RE_UpdateHealth  = Remotes:WaitForChild("UpdateHealth")
local RE_CombatEffect  = Remotes:WaitForChild("CombatEffect")
local RE_MatchStart    = Remotes:WaitForChild("MatchStart")
local RE_MatchResult   = Remotes:WaitForChild("MatchResult")

-- ── Combat State ──────────────────────────────────────────────
local inCombat       = false
local currentArenaId = nil
local abilityCooldowns = { Q = 0, E = 0, R = 0, F = 0 }
local warrior        = nil
local matchTimer     = 0
local timerActive    = false

-- ── Ability Key Bindings ──────────────────────────────────────
local abilityKeys = {
    [Enum.KeyCode.Q] = "Q",
    [Enum.KeyCode.E] = "E",
    [Enum.KeyCode.R] = "R",
    [Enum.KeyCode.F] = "F",
}

-- ── Match Start ──────────────────────────────────────────────
RE_MatchStart.OnClientEvent:Connect(function(data)
    inCombat       = true
    currentArenaId = data.arenaId
    matchTimer     = data.duration
    timerActive    = true

    -- Load warrior definition
    warrior = WarriorData.getById(data.myWarrior)

    -- Reset cooldowns
    for k in pairs(abilityCooldowns) do
        abilityCooldowns[k] = 0
    end

    -- Build combat HUD
    CombatClient.buildCombatHUD(data)

    -- Lock camera on opponent area
    -- (Full camera lock would require Camera manipulation — basic for now)

    print("CombatClient: Match started in Arena", data.arenaId, "vs", data.opponent)
end)

-- ── Match End ─────────────────────────────────────────────────
RE_MatchResult.OnClientEvent:Connect(function(data)
    inCombat    = false
    timerActive = false

    CombatClient.showMatchResult(data)
end)

-- ── Health Update ─────────────────────────────────────────────
RE_UpdateHealth.OnClientEvent:Connect(function(data)
    if _G.UIManager then
        _G.UIManager.updateCombatHP(data.myHealth, data.oppHealth)
    end

    -- Screen flash red if we took damage
    if data.damagedMe and data.damage > 0 then
        CombatClient.flashDamage()
    end
end)

-- ── Combat Effects ────────────────────────────────────────────
RE_CombatEffect.OnClientEvent:Connect(function(data)
    if data.type == "hit" then
        CombatClient.playHitEffect(data.position, data.damage)
    elseif data.type == "abilityUsed" then
        CombatClient.playAbilityEffect(data)
    end
end)

-- ── Input Handling ────────────────────────────────────────────
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not inCombat or not currentArenaId then return end

    local abilityKey = abilityKeys[input.KeyCode]
    if not abilityKey then return end

    -- Client-side cooldown check
    local now = tick()
    if abilityCooldowns[abilityKey] > now then
        CombatClient.showCooldownWarning(abilityKey)
        return
    end

    -- Get ability cooldown from warrior data
    if warrior and warrior.abilities[abilityKey] then
        local cd = warrior.abilities[abilityKey].cooldown
        abilityCooldowns[abilityKey] = now + cd
        CombatClient.startAbilityCooldownUI(abilityKey, cd)
    end

    -- Fire to server
    RE_UseAbility:FireServer(abilityKey, currentArenaId)

    -- Play local animation
    CombatClient.playAbilityAnimation(abilityKey)
end)

-- ── Match timer countdown ─────────────────────────────────────
RunService.Heartbeat:Connect(function(dt)
    if not timerActive or matchTimer <= 0 then return end
    matchTimer = matchTimer - dt
    if _G.UIManager then
        _G.UIManager.updateMatchTimer(math.max(0, math.floor(matchTimer)))
    end
end)

-- ── Visual Effects ────────────────────────────────────────────

function CombatClient.flashDamage()
    local gui = PlayerGui:FindFirstChild("CombatHUD")
    if not gui then return end
    local flash = gui:FindFirstChild("DamageFlash")
    if not flash then
        flash = Instance.new("Frame")
        flash.Name              = "DamageFlash"
        flash.Size              = UDim2.new(1, 0, 1, 0)
        flash.BackgroundColor3  = Color3.fromRGB(255, 0, 0)
        flash.BackgroundTransparency = 0.7
        flash.ZIndex            = 10
        flash.Parent            = gui
    end
    flash.BackgroundTransparency = 0.5
    TweenService:Create(flash, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
end

function CombatClient.playHitEffect(position, damage)
    if not position then return end
    -- Create a part at hit position
    local part = Instance.new("Part")
    part.Size        = Vector3.new(0.5, 0.5, 0.5)
    part.Position    = position
    part.Anchored    = true
    part.CanCollide  = false
    part.Material    = Enum.Material.Neon
    part.Color       = Color3.fromRGB(255, 80, 0)
    part.Parent      = workspace

    TweenService:Create(part, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {
        Size         = Vector3.new(5, 5, 5),
        Transparency = 1,
    }):Play()
    game:GetService("Debris"):AddItem(part, 0.5)
end

function CombatClient.playAbilityAnimation(abilityKey)
    local char = localPlayer.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    if not hum then return end

    -- Play simple animation based on ability key
    -- In production, you'd load specific AnimationTrack per warrior per ability
    local animId = {
        Q = "rbxassetid://507767972",   -- punch
        E = "rbxassetid://507770239",   -- spin
        R = "rbxassetid://507769365",   -- jump
        F = "rbxassetid://507771019",   -- roar
    }
    local id = animId[abilityKey]
    if id then
        local anim = Instance.new("Animation")
        anim.AnimationId = id
        local track = hum:LoadAnimation(anim)
        track:Play()
    end
end

function CombatClient.playAbilityEffect(data)
    -- Called when any player uses an ability
    -- You'd expand this with particle effects per warrior/ability
    print(string.format("[Effect] %s used %s", data.player or "?", data.ability or "?"))
end

function CombatClient.showCooldownWarning(abilityKey)
    -- Flash the ability button red briefly
    local gui = PlayerGui:FindFirstChild("CombatHUD")
    if not gui then return end
    local btn = gui:FindFirstChild("Ability_" .. abilityKey)
    if btn then
        local orig = btn.BackgroundColor3
        btn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
        task.delay(0.2, function()
            btn.BackgroundColor3 = orig
        end)
    end
end

function CombatClient.startAbilityCooldownUI(key, duration)
    local gui = PlayerGui:FindFirstChild("CombatHUD")
    if not gui then return end
    local btn = gui:FindFirstChild("Ability_" .. key)
    if not btn then return end

    local overlay = btn:FindFirstChild("CooldownOverlay")
    if not overlay then
        overlay = Instance.new("Frame")
        overlay.Name              = "CooldownOverlay"
        overlay.Size              = UDim2.new(1, 0, 1, 0)
        overlay.BackgroundColor3  = Color3.fromRGB(0, 0, 0)
        overlay.BackgroundTransparency = 0.5
        overlay.ZIndex            = 5
        overlay.Parent            = btn
    end

    overlay.Size = UDim2.new(1, 0, 1, 0)
    TweenService:Create(overlay, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
        Size = UDim2.new(1, 0, 0, 0),
    }):Play()
end

-- ── Build combat HUD ─────────────────────────────────────────
function CombatClient.buildCombatHUD(data)
    -- Remove old HUD
    local old = PlayerGui:FindFirstChild("CombatHUD")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name        = "CombatHUD"
    gui.ResetOnSpawn = false
    gui.Parent      = PlayerGui

    -- ─ Timer ─
    local timerFrame = Instance.new("Frame")
    timerFrame.Name              = "TimerFrame"
    timerFrame.Size              = UDim2.new(0, 120, 0, 50)
    timerFrame.Position          = UDim2.new(0.5, -60, 0, 20)
    timerFrame.BackgroundColor3  = Color3.fromRGB(20, 20, 20)
    timerFrame.BackgroundTransparency = 0.3
    timerFrame.Parent            = gui
    Instance.new("UICorner", timerFrame).CornerRadius = UDim.new(0, 8)

    local timerLabel = Instance.new("TextLabel")
    timerLabel.Name        = "TimerLabel"
    timerLabel.Size        = UDim2.new(1, 0, 1, 0)
    timerLabel.Text        = "3:00"
    timerLabel.TextColor3  = Color3.fromRGB(255, 255, 255)
    timerLabel.Font        = Enum.Font.GothamBold
    timerLabel.TextScaled  = true
    timerLabel.BackgroundTransparency = 1
    timerLabel.Parent      = timerFrame

    -- ─ My Health Bar ─
    local myHPFrame = Instance.new("Frame")
    myHPFrame.Size              = UDim2.new(0, 300, 0, 40)
    myHPFrame.Position          = UDim2.new(0, 20, 1, -100)
    myHPFrame.BackgroundColor3  = Color3.fromRGB(50, 50, 50)
    myHPFrame.Parent            = gui
    Instance.new("UICorner", myHPFrame).CornerRadius = UDim.new(0, 6)

    local myHPFill = Instance.new("Frame")
    myHPFill.Name              = "HPFill"
    myHPFill.Size              = UDim2.new(1, 0, 1, 0)
    myHPFill.BackgroundColor3  = Color3.fromRGB(50, 200, 50)
    myHPFill.Parent            = myHPFrame
    Instance.new("UICorner", myHPFill).CornerRadius = UDim.new(0, 6)

    local myHPLabel = Instance.new("TextLabel")
    myHPLabel.Name        = "HPLabel"
    myHPLabel.Size        = UDim2.new(1, 0, 1, 0)
    myHPLabel.Text        = localPlayer.Name
    myHPLabel.TextColor3  = Color3.fromRGB(255, 255, 255)
    myHPLabel.Font        = Enum.Font.GothamBold
    myHPLabel.TextScaled  = true
    myHPLabel.BackgroundTransparency = 1
    myHPLabel.ZIndex      = 2
    myHPLabel.Parent      = myHPFrame

    -- ─ Opponent Health Bar ─
    local oppHPFrame = Instance.new("Frame")
    oppHPFrame.Size              = UDim2.new(0, 300, 0, 40)
    oppHPFrame.Position          = UDim2.new(1, -320, 1, -100)
    oppHPFrame.BackgroundColor3  = Color3.fromRGB(50, 50, 50)
    oppHPFrame.Parent            = gui
    Instance.new("UICorner", oppHPFrame).CornerRadius = UDim.new(0, 6)

    local oppHPFill = Instance.new("Frame")
    oppHPFill.Name              = "HPFill"
    oppHPFill.Size              = UDim2.new(1, 0, 1, 0)
    oppHPFill.BackgroundColor3  = Color3.fromRGB(220, 50, 50)
    oppHPFill.Parent            = oppHPFrame
    Instance.new("UICorner", oppHPFill).CornerRadius = UDim.new(0, 6)

    local oppHPLabel = Instance.new("TextLabel")
    oppHPLabel.Name        = "OppLabel"
    oppHPLabel.Size        = UDim2.new(1, 0, 1, 0)
    oppHPLabel.Text        = data.opponent
    oppHPLabel.TextColor3  = Color3.fromRGB(255, 255, 255)
    oppHPLabel.Font        = Enum.Font.GothamBold
    oppHPLabel.TextScaled  = true
    oppHPLabel.BackgroundTransparency = 1
    oppHPLabel.ZIndex      = 2
    oppHPLabel.Parent      = oppHPFrame

    -- ─ Ability Buttons (Q E R F) ─
    local abilityNames = { Q = "Q", E = "E", R = "R", F = "☆" }
    local abilityColors = {
        Q = Color3.fromRGB(50, 150, 255),
        E = Color3.fromRGB(100, 50, 255),
        R = Color3.fromRGB(255, 100, 0),
        F = Color3.fromRGB(255, 215, 0),
    }
    local keys = { "Q", "E", "R", "F" }
    for i, key in ipairs(keys) do
        local btn = Instance.new("Frame")
        btn.Name              = "Ability_" .. key
        btn.Size              = UDim2.new(0, 70, 0, 70)
        btn.Position          = UDim2.new(0.5, (i - 2.5) * 80, 1, -90)
        btn.BackgroundColor3  = abilityColors[key]
        btn.Parent            = gui
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

        local label = Instance.new("TextLabel")
        label.Size        = UDim2.new(1, 0, 1, 0)
        label.Text        = key
        label.TextColor3  = Color3.fromRGB(255, 255, 255)
        label.Font        = Enum.Font.GothamBold
        label.TextScaled  = true
        label.BackgroundTransparency = 1
        label.ZIndex      = 2
        label.Parent      = btn

        -- Warrior ability name below button
        if warrior and warrior.abilities[key] then
            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size        = UDim2.new(0, 80, 0, 20)
            nameLabel.Position    = UDim2.new(0.5, -40, 1, 2)
            nameLabel.Text        = warrior.abilities[key].name
            nameLabel.TextColor3  = Color3.fromRGB(220, 220, 220)
            nameLabel.Font        = Enum.Font.Gotham
            nameLabel.TextScaled  = true
            nameLabel.BackgroundTransparency = 1
            nameLabel.Parent      = gui
        end
    end

    -- Store references for updating
    _G.CombatHUDRefs = {
        timer     = timerLabel,
        myHPFill  = myHPFill,
        myHPLabel = myHPLabel,
        oppHPFill = oppHPFill,
        oppHPLabel= oppHPLabel,
        maxMyHP   = data.myHealth,
        maxOppHP  = data.oppHealth,
    }
end

-- ── Show match result ─────────────────────────────────────────
function CombatClient.showMatchResult(data)
    -- Remove combat HUD
    local combatHUD = PlayerGui:FindFirstChild("CombatHUD")
    if combatHUD then combatHUD:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name        = "MatchResultGui"
    gui.ResetOnSpawn = false
    gui.Parent      = PlayerGui

    local bg = Instance.new("Frame")
    bg.Size              = UDim2.new(0, 400, 0, 300)
    bg.Position          = UDim2.new(0.5, -200, 0.5, -150)
    bg.BackgroundColor3  = Color3.fromRGB(15, 15, 15)
    bg.BackgroundTransparency = 0.1
    bg.Parent            = gui
    Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 16)

    local isWin = data.result == "WIN"

    -- Result banner
    local banner = Instance.new("Frame")
    banner.Size              = UDim2.new(1, 0, 0, 80)
    banner.BackgroundColor3  = isWin and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(180, 50, 50)
    banner.Parent            = bg
    Instance.new("UICorner", banner).CornerRadius = UDim.new(0, 16)

    local resultText = Instance.new("TextLabel")
    resultText.Size        = UDim2.new(1, 0, 1, 0)
    resultText.Text        = isWin and "⚔️ VICTORY!" or "💀 DEFEAT"
    resultText.TextColor3  = Color3.fromRGB(255, 255, 255)
    resultText.Font        = Enum.Font.GothamBold
    resultText.TextScaled  = true
    resultText.BackgroundTransparency = 1
    resultText.Parent      = banner

    -- Stats
    local stats = {
        { label = "ELO Change",    value = data.eloChange   },
        { label = "Coins Earned",  value = "+" .. tostring(data.coinsEarned) },
        { label = "New ELO",       value = tostring(data.newELO) },
    }
    for i, stat in ipairs(stats) do
        local row = Instance.new("TextLabel")
        row.Size        = UDim2.new(0.9, 0, 0, 40)
        row.Position    = UDim2.new(0.05, 0, 0, 80 + (i - 1) * 50)
        row.Text        = stat.label .. ": " .. stat.value
        row.TextColor3  = Color3.fromRGB(220, 220, 220)
        row.Font        = Enum.Font.Gotham
        row.TextScaled  = true
        row.BackgroundTransparency = 1
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.Parent      = bg
    end

    -- Close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size              = UDim2.new(0.6, 0, 0, 44)
    closeBtn.Position          = UDim2.new(0.2, 0, 1, -60)
    closeBtn.Text              = "Continue"
    closeBtn.TextColor3        = Color3.fromRGB(255, 255, 255)
    closeBtn.Font              = Enum.Font.GothamBold
    closeBtn.TextScaled        = true
    closeBtn.BackgroundColor3  = Color3.fromRGB(50, 100, 220)
    closeBtn.Parent            = bg
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 10)

    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
        -- Update state
        if _G.ClientState then
            _G.ClientState.inMatch = false
        end
    end)

    -- Auto-close after 8 seconds
    task.delay(8, function()
        if gui and gui.Parent then gui:Destroy() end
    end)
end

local CombatClient = {}
CombatClient.buildCombatHUD  = CombatClient.buildCombatHUD  or function() end
CombatClient.showMatchResult  = CombatClient.showMatchResult  or function() end
CombatClient.flashDamage      = CombatClient.flashDamage      or function() end
CombatClient.playHitEffect    = CombatClient.playHitEffect    or function() end

_G.CombatClient = CombatClient
return CombatClient
