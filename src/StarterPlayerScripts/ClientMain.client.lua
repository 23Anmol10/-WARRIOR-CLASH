-- ============================================================
--  WARRIOR CLASH | ClientMain.client.lua
--  Bootstraps all client-side systems on player join.
-- ============================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui        = game:GetService("StarterGui")

local localPlayer = Players.LocalPlayer
local PlayerGui   = localPlayer:WaitForChild("PlayerGui")

-- Disable default Roblox elements for a clean UI
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)

-- Wait for Remotes folder
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 15)
if not Remotes then
    warn("ClientMain: Remotes folder not found!")
    return
end

local Modules = ReplicatedStorage:WaitForChild("Modules", 10)

-- ── Local player state ────────────────────────────────────────
local ClientState = {
    profile         = nil,
    coins           = 0,
    elo             = 0,
    warriors        = {},
    equippedWarrior = "",
    hasVIP          = false,
    inMatch         = false,
    arenaId         = nil,
    myHealth        = 0,
    oppHealth       = 0,
    opponentName    = "",
}
_G.ClientState = ClientState

-- ── Fetch initial profile ────────────────────────────────────
local RF_GetProfile = Remotes:WaitForChild("GetProfileRF")
local function fetchProfile()
    local ok, data = pcall(function()
        return RF_GetProfile:InvokeServer()
    end)
    if ok and data then
        ClientState.profile         = data
        ClientState.coins           = data.coins
        ClientState.elo             = data.elo
        ClientState.warriors        = data.warriors
        ClientState.equippedWarrior = data.equippedWarrior
        ClientState.hasVIP          = data.hasVIP
        return data
    end
    return nil
end

-- ── Listen for server data pushes ─────────────────────────────
local RE_PlayerDataUpdate = Remotes:WaitForChild("PlayerDataUpdate")
RE_PlayerDataUpdate.OnClientEvent:Connect(function(updates)
    for key, value in pairs(updates) do
        ClientState[key] = value
        if ClientState.profile then
            ClientState.profile[key] = value
        end
    end
    -- Notify UI
    if _G.UIManager then
        _G.UIManager.refreshHUD()
    end
end)

-- ── Wait and fetch ────────────────────────────────────────────
task.spawn(function()
    task.wait(2)
    local data = fetchProfile()
    if data then
        print("ClientMain: Profile loaded —", localPlayer.Name, "| ELO:", data.elo)
    else
        warn("ClientMain: Could not load profile, retrying...")
        task.wait(3)
        fetchProfile()
    end

    -- Load UI after data is ready
    if _G.UIManager then
        _G.UIManager.init()
    end
end)

print("ClientMain: Initialised for", localPlayer.Name)
