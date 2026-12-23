# ⚔️ WARRIOR CLASH

> A competitive Roblox arena fighter with warrior collection, trading, ranked matchmaking, and tournaments.  
> Built for real Robux monetization — packs, gamepasses, limited seasonal warriors.

---

## 🎮 Gameplay

- **Combat** — Real-time 1v1 arena fights. WASD movement + Q/E/R/F abilities. Each warrior has 4 unique skills.
- **Collection** — 40 warriors across 5 rarities: Common → Rare → Epic → Legendary → Limited (seasonal).
- **Trading** — Trade warriors player-to-player with a fair-trade warning system.
- **Ranked** — ELO-based matchmaking. Bronze → Silver → Gold → Platinum → Diamond → Champion.
- **Tournaments** — Weekend 8-player bracket tournaments with coin prizes.
- **Shop** — Robux packs, gamepasses, and in-game coin packs.

---

## 💰 Monetization

| Product | Robux | What You Get |
|---|---|---|
| Basic Pack | 150 | 5 warriors (up to Rare) |
| Premium Pack | 299 | 5 warriors (up to Epic) |
| Legendary Pack | 499 | 5 warriors (guaranteed Legendary) |
| Limited Pack | 799 | 3 warriors (chance at Limited/seasonal) |
| VIP Gamepass | 399 | 2x coins, VIP warrior, exclusive border |
| Tournament Pass | 99 | Enter exclusive bracket tournaments |
| Starter Pack | 199 | 3 Rare warriors + 1000 coins (one-time) |

---

## 🛠️ Setup — Rojo (Recommended)

### 1. Install Rojo
```bash
# Via Foreman
foreman install

# Or download from https://github.com/rojo-rbx/rojo/releases
```

### 2. Install Roblox Studio Plugin
In Roblox Studio → Plugin → Rojo (install from Roblox marketplace)

### 3. Sync the project
```bash
cd WARRIOR-CLASH
rojo serve
```
Then click **Connect** in the Rojo Studio plugin.

---

## 🛠️ Setup — Manual (No Rojo)

If you don't want to use Rojo, copy scripts manually:

| File | Studio Location |
|---|---|
| `src/ReplicatedStorage/Modules/*.lua` | ReplicatedStorage → Create Folder "Modules" → ModuleScript |
| `src/ServerScriptService/*.server.lua` | ServerScriptService → Script |
| `src/StarterPlayerScripts/*.client.lua` | StarterPlayer → StarterPlayerScripts → LocalScript |

**Script type mapping:**
- `*.server.lua` → Script (Server)
- `*.client.lua` → LocalScript
- `*.lua` (no prefix) → ModuleScript

---

## ⚙️ Configuration

Edit `src/ReplicatedStorage/Modules/Config.lua` to:
- Set real Gamepass IDs after publishing
- Set real Dev Product IDs after publishing
- Adjust pricing, ELO gain/loss, combat damage
- Change season name

**Replace these placeholder IDs before going live:**
```lua
Config.GAMEPASS = {
    VIP             = YOUR_VIP_PASS_ID,
    TOURNAMENT_PASS = YOUR_TOURNAMENT_PASS_ID,
    STARTER_PACK    = YOUR_STARTER_PACK_ID,
}

Config.PRODUCTS = {
    PACK_BASIC      = YOUR_BASIC_PACK_ID,
    PACK_PREMIUM    = YOUR_PREMIUM_PACK_ID,
    -- etc.
}
```

---

## 📁 Project Structure

```
WARRIOR-CLASH/
├── default.project.json          # Rojo config
├── src/
│   ├── ReplicatedStorage/
│   │   └── Modules/
│   │       ├── Config.lua        # All game settings
│   │       ├── WarriorData.lua   # 40 warriors with full stats & abilities
│   │       ├── RaritySystem.lua  # Pack opening & rarity roll logic
│   │       └── Utils.lua         # Shared utilities
│   ├── ServerScriptService/
│   │   ├── GameManager.server.lua      # Bootstrap, remotes, daily bonus
│   │   ├── DataManager.server.lua      # DataStore save/load
│   │   ├── CombatServer.server.lua     # Server-auth combat
│   │   ├── Matchmaking.server.lua      # ELO queue & pairing
│   │   ├── ShopServer.server.lua       # Robux purchases & packs
│   │   ├── TradeServer.server.lua      # Player trading
│   │   └── TournamentServer.server.lua # 8-player bracket
│   └── StarterPlayerScripts/
│       ├── ClientMain.client.lua       # Client bootstrap
│       ├── CombatClient.client.lua     # Abilities, animations, HUD
│       └── UIManager.client.lua        # All UI screens
```

---

## 🚀 Publishing Checklist

- [ ] Replace all gamepass/product IDs in `Config.lua`
- [ ] Create gamepasses in Roblox Studio (Game Settings → Monetization)
- [ ] Create developer products for packs and coins
- [ ] Build a map in Studio (6 arenas, lobby, shop area)
- [ ] Add warrior character models / animations
- [ ] Test combat in Studio Play mode
- [ ] Enable Studio API access for DataStore testing
- [ ] Publish game — set to Public
- [ ] Share game link on TikTok / social media for initial players

---

## 🗺️ Map Requirements

The game expects 6 arena areas in the workspace. The spawn positions are defined in `CombatServer.server.lua` under `ARENA_SPAWNS`. Adjust these to match your map layout.

---

## 📞 Support

Built for real Robux revenue. The pack opening + trading loop is the proven highest-spend category in Roblox.

Good luck — let the matches begin! ⚔️
