-- ============================================================
--  WARRIOR CLASH | Config.lua
--  Central configuration for the entire game.
--  Edit values here to tune gameplay without touching logic.
-- ============================================================

local Config = {}

-- ── Game Identity ────────────────────────────────────────────
Config.GAME_NAME    = "WARRIOR CLASH"
Config.VERSION      = "1.0.0"
Config.SEASON       = "Winter Season 1"

-- ── Currency ─────────────────────────────────────────────────
Config.CURRENCY_NAME        = "Coins"
Config.STARTING_COINS       = 500
Config.WIN_COINS            = 150
Config.LOSS_COINS           = 30
Config.DAILY_BONUS_COINS    = 200
Config.TOURNAMENT_WIN_COINS = 1000
Config.VIP_COIN_MULTIPLIER  = 2.0

-- ── Gamepass IDs (replace with real IDs after publishing) ────
Config.GAMEPASS = {
    VIP             = 000000001,  -- $399 Robux — 2x coins, VIP warrior, exclusive border
    TOURNAMENT_PASS = 000000002,  -- $99  Robux  — enter exclusive tournaments
    STARTER_PACK    = 000000003,  -- $199 Robux  — 3 Rare warriors + 1000 coins on first join
}

-- ── Dev Product IDs (replace after publishing) ────────────────
Config.PRODUCTS = {
    PACK_BASIC      = 000000010,  -- 150 Robux  — 5 warriors, up to Rare
    PACK_PREMIUM    = 000000011,  -- 299 Robux  — 5 warriors, up to Epic
    PACK_LEGENDARY  = 000000012,  -- 499 Robux  — 5 warriors, guaranteed 1 Legendary
    PACK_LIMITED    = 000000013,  -- 799 Robux  — 3 warriors, chance at Limited Christmas
    COINS_SMALL     = 000000014,  -- 75  Robux  — +500 coins
    COINS_MEDIUM    = 000000015,  -- 149 Robux  — +1200 coins
    COINS_LARGE     = 000000016,  -- 299 Robux  — +3000 coins
}

-- ── Combat ───────────────────────────────────────────────────
Config.COMBAT = {
    MATCH_DURATION          = 180,   -- seconds before sudden death
    SUDDEN_DEATH_DURATION   = 60,
    RESPAWN_TIME            = 3,
    ARENA_COUNT             = 6,
    MAX_PLAYERS_PER_ARENA   = 2,
    ABILITY_Q_BASE_DMG      = 15,
    ABILITY_E_BASE_DMG      = 30,
    ABILITY_R_BASE_DMG      = 55,
    ABILITY_F_BASE_DMG      = 80,
    HIT_RADIUS              = 6,     -- studs
    KNOCKBACK_FORCE         = 60,
    CRIT_CHANCE             = 0.1,   -- 10%
    CRIT_MULTIPLIER         = 1.5,
}

-- ── Matchmaking / Rank ───────────────────────────────────────
Config.RANK = {
    TIERS = {
        { name = "Bronze",   minELO = 0,    maxELO = 999,  color = Color3.fromRGB(180,100,50)  },
        { name = "Silver",   minELO = 1000, maxELO = 1499, color = Color3.fromRGB(180,180,180) },
        { name = "Gold",     minELO = 1500, maxELO = 1999, color = Color3.fromRGB(255,215,0)   },
        { name = "Platinum", minELO = 2000, maxELO = 2499, color = Color3.fromRGB(100,220,220) },
        { name = "Diamond",  minELO = 2500, maxELO = 2999, color = Color3.fromRGB(80,120,255)  },
        { name = "Champion", minELO = 3000, maxELO = math.huge, color = Color3.fromRGB(255,50,50) },
    },
    STARTING_ELO        = 500,
    WIN_ELO_GAIN        = 25,
    LOSS_ELO_LOSS       = 20,
    MATCHMAKING_RANGE   = 300,  -- search ±300 ELO
    QUEUE_TIMEOUT       = 60,   -- expand range after 60s
}

-- ── Trading ──────────────────────────────────────────────────
Config.TRADE = {
    MAX_WARRIORS_PER_TRADE  = 5,
    TRADE_TIMEOUT           = 120,  -- seconds to accept
    FAIR_TRADE_CHECK        = true, -- warn if trade is unbalanced
}

-- ── Pack Rarity Weights ──────────────────────────────────────
-- Sum of each pack's weights must equal 1000 (per-mille)
Config.PACK_WEIGHTS = {
    BASIC = {
        COMMON    = 650,
        RARE      = 300,
        EPIC      = 50,
        LEGENDARY = 0,
        LIMITED   = 0,
    },
    PREMIUM = {
        COMMON    = 350,
        RARE      = 450,
        EPIC      = 170,
        LEGENDARY = 30,
        LIMITED   = 0,
    },
    LEGENDARY = {
        COMMON    = 100,
        RARE      = 300,
        EPIC      = 400,
        LEGENDARY = 190,
        LIMITED   = 10,
    },
    LIMITED = {
        COMMON    = 0,
        RARE      = 100,
        EPIC      = 500,
        LEGENDARY = 300,
        LIMITED   = 100,
    },
}

-- ── DataStore ────────────────────────────────────────────────
Config.DATA_STORE_NAME    = "WarriorClash_v1"
Config.DATA_SAVE_INTERVAL = 60   -- auto-save every 60 seconds

-- ── Tournament ───────────────────────────────────────────────
Config.TOURNAMENT = {
    BRACKET_SIZE    = 8,          -- must be power of 2
    START_HOUR      = 20,         -- 8 PM UTC on weekends
    DAYS            = {6, 7},     -- Saturday, Sunday
    ENTRY_FEE_COINS = 500,
    PRIZE_COINS     = {4000, 2000, 1000},  -- 1st, 2nd, 3rd
}

return Config
