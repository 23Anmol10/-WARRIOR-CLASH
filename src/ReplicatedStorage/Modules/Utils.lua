-- ============================================================
--  WARRIOR CLASH | Utils.lua
--  Shared utility functions used across server and client.
-- ============================================================

local Utils = {}

-- ── String ───────────────────────────────────────────────────

function Utils.trim(s)
    return s:match("^%s*(.-)%s*$")
end

function Utils.formatNumber(n)
    -- 1234567 → "1,234,567"
    local s = tostring(math.floor(n))
    return s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

function Utils.formatTime(seconds)
    local m = math.floor(seconds / 60)
    local s = seconds % 60
    return string.format("%d:%02d", m, s)
end

function Utils.capitalize(str)
    return str:sub(1,1):upper() .. str:sub(2):lower()
end

-- ── Table ────────────────────────────────────────────────────

function Utils.deepCopy(original)
    local copy = {}
    for k, v in pairs(original) do
        if type(v) == "table" then
            copy[k] = Utils.deepCopy(v)
        else
            copy[k] = v
        end
    end
    return copy
end

function Utils.tableContains(t, value)
    for _, v in ipairs(t) do
        if v == value then return true end
    end
    return false
end

function Utils.tableLength(t)
    local count = 0
    for _ in pairs(t) do count = count + 1 end
    return count
end

function Utils.shuffleTable(t)
    local n = #t
    for i = n, 2, -1 do
        local j = math.random(1, i)
        t[i], t[j] = t[j], t[i]
    end
    return t
end

-- ── ELO Calculation ──────────────────────────────────────────

function Utils.calculateELO(winnerELO, loserELO, kFactor)
    kFactor = kFactor or 32
    local expected = 1 / (1 + 10 ^ ((loserELO - winnerELO) / 400))
    local gain     = math.floor(kFactor * (1 - expected))
    local loss     = math.floor(kFactor * expected)
    return gain, loss
end

function Utils.getELORank(elo, rankTiers)
    local currentRank = rankTiers[1]
    for _, tier in ipairs(rankTiers) do
        if elo >= tier.minELO then
            currentRank = tier
        end
    end
    return currentRank
end

-- ── Distance / Spatial ───────────────────────────────────────

function Utils.getDistance(pos1, pos2)
    return (pos1 - pos2).Magnitude
end

function Utils.isInRange(pos1, pos2, range)
    return Utils.getDistance(pos1, pos2) <= range
end

-- ── Cooldown Manager ─────────────────────────────────────────

local cooldowns = {}

function Utils.startCooldown(key, duration)
    cooldowns[key] = tick() + duration
end

function Utils.isOnCooldown(key)
    if not cooldowns[key] then return false end
    return tick() < cooldowns[key]
end

function Utils.getCooldownRemaining(key)
    if not cooldowns[key] then return 0 end
    return math.max(0, cooldowns[key] - tick())
end

function Utils.clearCooldown(key)
    cooldowns[key] = nil
end

-- ── UI Helpers ───────────────────────────────────────────────

function Utils.lerp(a, b, t)
    return a + (b - a) * t
end

function Utils.lerpColor(c1, c2, t)
    return Color3.new(
        Utils.lerp(c1.R, c2.R, t),
        Utils.lerp(c1.G, c2.G, t),
        Utils.lerp(c1.B, c2.B, t)
    )
end

-- Create a tween-based "flash" effect on a UI element
function Utils.flashUI(guiObject, color, duration)
    local TweenService = game:GetService("TweenService")
    local original = guiObject.BackgroundColor3
    local info = TweenInfo.new(duration / 2, Enum.EasingStyle.Sine)
    TweenService:Create(guiObject, info, { BackgroundColor3 = color }):Play()
    task.delay(duration / 2, function()
        TweenService:Create(guiObject, info, { BackgroundColor3 = original }):Play()
    end)
end

-- ── Particle / Visual ────────────────────────────────────────

function Utils.createHitEffect(position, color)
    local effect = Instance.new("Part")
    effect.Size       = Vector3.new(1, 1, 1)
    effect.Position   = position
    effect.Anchored   = true
    effect.CanCollide = false
    effect.Material   = Enum.Material.Neon
    effect.Color      = color or Color3.fromRGB(255, 100, 0)
    effect.Parent     = workspace

    -- Expand and fade
    local TweenService = game:GetService("TweenService")
    local info = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(effect, info, {
        Size        = Vector3.new(4, 4, 4),
        Transparency = 1,
    }):Play()

    game:GetService("Debris"):AddItem(effect, 0.4)
end

function Utils.createDamageLabel(position, damage, color)
    -- Creates a floating damage number in world space
    local billboard = Instance.new("BillboardGui")
    billboard.Size         = UDim2.new(0, 80, 0, 40)
    billboard.StudsOffset  = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop  = true
    billboard.Adornee      = nil

    local part = Instance.new("Part")
    part.Size       = Vector3.new(0.1, 0.1, 0.1)
    part.Position   = position
    part.Anchored   = true
    part.CanCollide = false
    part.Transparency = 1
    part.Parent     = workspace
    billboard.Parent = part

    local label = Instance.new("TextLabel")
    label.Size            = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text            = "-" .. tostring(damage)
    label.TextColor3      = color or Color3.fromRGB(255, 50, 50)
    label.TextScaled      = true
    label.Font            = Enum.Font.GothamBold
    label.Parent          = billboard

    -- Float upward and fade
    local TweenService = game:GetService("TweenService")
    local info = TweenInfo.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(part, info, {
        Position = position + Vector3.new(0, 6, 0),
    }):Play()
    TweenService:Create(label, info, { TextTransparency = 1 }):Play()

    game:GetService("Debris"):AddItem(part, 1.1)
end

return Utils
