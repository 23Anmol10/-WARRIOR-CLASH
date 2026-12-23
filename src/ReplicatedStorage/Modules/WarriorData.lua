-- ============================================================
--  WARRIOR CLASH | WarriorData.lua
--  Full roster of 40 warriors across 5 rarities.
--  Each warrior has: stats, 4 abilities, element, lore.
-- ============================================================

local WarriorData = {}

-- Rarity constants
WarriorData.RARITY = {
    COMMON    = "Common",
    RARE      = "Rare",
    EPIC      = "Epic",
    LEGENDARY = "Legendary",
    LIMITED   = "Limited",
}

-- Rarity display colours
WarriorData.RARITY_COLOR = {
    Common    = Color3.fromRGB(180, 180, 180),
    Rare      = Color3.fromRGB(50,  120, 255),
    Epic      = Color3.fromRGB(160, 50,  255),
    Legendary = Color3.fromRGB(255, 170, 0),
    Limited   = Color3.fromRGB(255, 50,  80),
}

-- Rarity base stat multipliers
WarriorData.RARITY_MULTIPLIER = {
    Common    = 1.0,
    Rare      = 1.25,
    Epic      = 1.55,
    Legendary = 2.0,
    Limited   = 2.3,
}

-- ── Full Warrior Roster ──────────────────────────────────────
WarriorData.WARRIORS = {

    -- ═══════════════════ COMMON (8) ══════════════════════════

    {
        id       = "iron_fist",
        name     = "Iron Fist",
        rarity   = "Common",
        element  = "Earth",
        lore     = "A street brawler who turned his rage into power.",
        stats    = { health = 120, attack = 18, defense = 12, speed = 14 },
        abilities = {
            Q = { name="Heavy Punch",   damage=15, cooldown=1.5, range=5,  type="melee",    desc="A powerful straight punch."         },
            E = { name="Ground Slam",   damage=28, cooldown=6,   range=7,  type="aoe",      desc="Slams the ground, shaking enemies." },
            R = { name="Boulder Crush", damage=50, cooldown=14,  range=6,  type="melee",    desc="Summons rock armour then explodes." },
            F = { name="Iron Mode",     damage=0,  cooldown=45,  range=0,  type="buff",     desc="Doubles defense for 10 seconds."    },
        },
    },
    {
        id       = "wind_archer",
        name     = "Wind Archer",
        rarity   = "Common",
        element  = "Wind",
        lore     = "Silent as the breeze, deadly as the storm.",
        stats    = { health = 90, attack = 22, defense = 8, speed = 20 },
        abilities = {
            Q = { name="Arrow Shot",   damage=18, cooldown=1.2, range=40, type="projectile", desc="Fires a quick wind arrow."           },
            E = { name="Gust Volley",  damage=12, cooldown=5,   range=35, type="multi",      desc="Fires 3 arrows in rapid succession." },
            R = { name="Tornado Shot", damage=55, cooldown=15,  range=50, type="projectile", desc="A spiraling arrow that stuns."       },
            F = { name="Eagle Eye",    damage=0,  cooldown=45,  range=0,  type="buff",       desc="+50% range and +20% damage for 8s."  },
        },
    },
    {
        id       = "stone_guard",
        name     = "Stone Guard",
        rarity   = "Common",
        element  = "Earth",
        lore     = "An ancient golem reborn as a warrior.",
        stats    = { health = 150, attack = 14, defense = 20, speed = 10 },
        abilities = {
            Q = { name="Shield Bash",   damage=12, cooldown=2,   range=5,  type="melee",    desc="Bashes with a stone shield."           },
            E = { name="Rock Wall",     damage=0,  cooldown=8,   range=0,  type="shield",   desc="Creates a barrier that blocks shots."  },
            R = { name="Quake Stomp",   damage=45, cooldown=16,  range=10, type="aoe",      desc="Massive stomp stuns nearby enemies."   },
            F = { name="Fortress Mode", damage=0,  cooldown=50,  range=0,  type="buff",     desc="Becomes immovable, +100% defense 10s." },
        },
    },
    {
        id       = "flame_rookie",
        name     = "Flame Rookie",
        rarity   = "Common",
        element  = "Fire",
        lore     = "A young warrior who just discovered his inner fire.",
        stats    = { health = 100, attack = 20, defense = 10, speed = 16 },
        abilities = {
            Q = { name="Ember Punch",  damage=16, cooldown=1.5, range=5,  type="melee",    desc="A punch laced with small flames."  },
            E = { name="Fire Ball",    damage=30, cooldown=6,   range=30, type="projectile",desc="Lobs a fireball that explodes."    },
            R = { name="Flame Burst",  damage=52, cooldown=14,  range=8,  type="aoe",      desc="Erupts in a ring of fire."         },
            F = { name="Ignite",       damage=5,  cooldown=40,  range=0,  type="dot_buff", desc="Burns all nearby enemies for 12s." },
        },
    },
    {
        id       = "frost_scout",
        name     = "Frost Scout",
        rarity   = "Common",
        element  = "Ice",
        lore     = "A nimble spy from the frozen north.",
        stats    = { health = 95, attack = 17, defense = 9, speed = 22 },
        abilities = {
            Q = { name="Ice Dagger",   damage=14, cooldown=1.3, range=25, type="projectile", desc="Throws a sharp ice dagger."         },
            E = { name="Frost Step",   damage=0,  cooldown=7,   range=0,  type="dash",       desc="Dashes forward, freezing footsteps."},
            R = { name="Blizzard",     damage=48, cooldown=15,  range=12, type="aoe",        desc="Summons a local blizzard."          },
            F = { name="Freeze Cloak", damage=0,  cooldown=45,  range=0,  type="stealth",    desc="Turns invisible in cold mist for 5s."},
        },
    },
    {
        id       = "vine_warrior",
        name     = "Vine Warrior",
        rarity   = "Common",
        element  = "Nature",
        lore     = "Born deep in the jungle, one with the plants.",
        stats    = { health = 110, attack = 16, defense = 14, speed = 15 },
        abilities = {
            Q = { name="Vine Whip",   damage=14, cooldown=1.5, range=12, type="melee",    desc="Lashes with a thorned vine."          },
            E = { name="Root Trap",   damage=10, cooldown=7,   range=15, type="control",  desc="Roots the enemy in place for 2s."     },
            R = { name="Thorn Burst", damage=46, cooldown=15,  range=10, type="aoe",      desc="Erupts thorns in all directions."     },
            F = { name="Regen",       damage=0,  cooldown=50,  range=0,  type="heal",     desc="Regenerates 40% health over 10s."     },
        },
    },
    {
        id       = "sand_drifter",
        name     = "Sand Drifter",
        rarity   = "Common",
        element  = "Earth",
        lore     = "A desert wanderer with mastery over sand.",
        stats    = { health = 100, attack = 19, defense = 11, speed = 18 },
        abilities = {
            Q = { name="Sand Slash",   damage=15, cooldown=1.4, range=6,  type="melee",    desc="Slashes with a sand-coated blade."  },
            E = { name="Sandstorm",    damage=25, cooldown=6,   range=10, type="aoe",      desc="Creates a blinding sandstorm."      },
            R = { name="Quicksand",    damage=40, cooldown=14,  range=12, type="control",  desc="Traps enemy in quicksand 3s."       },
            F = { name="Sand Form",    damage=0,  cooldown=45,  range=0,  type="evade",    desc="Turns into sand — immune 4s."       },
        },
    },
    {
        id       = "storm_fist",
        name     = "Storm Fist",
        rarity   = "Common",
        element  = "Lightning",
        lore     = "His punches carry the charge of a thundercloud.",
        stats    = { health = 105, attack = 21, defense = 10, speed = 17 },
        abilities = {
            Q = { name="Zap Jab",     damage=17, cooldown=1.3, range=5,  type="melee",    desc="A fast punch with a small shock."   },
            E = { name="Static Field",damage=24, cooldown=6,   range=8,  type="aoe",      desc="Charges the ground around you."     },
            R = { name="Thunder Clap", damage=50,cooldown=14,  range=7,  type="aoe",      desc="Huge clap that stuns in all dirs."  },
            F = { name="Overdrive",   damage=0,  cooldown=45,  range=0,  type="buff",     desc="+60% attack speed for 8s."          },
        },
    },

    -- ═══════════════════ RARE (8) ════════════════════════════

    {
        id       = "shadow_striker",
        name     = "Shadow Striker",
        rarity   = "Rare",
        element  = "Dark",
        lore     = "An assassin who blends into the darkness itself.",
        stats    = { health = 115, attack = 30, defense = 12, speed = 26 },
        abilities = {
            Q = { name="Shadow Slash",  damage=22, cooldown=1.2, range=6,  type="melee",   desc="A swift cut from shadow."                },
            E = { name="Vanish",        damage=0,  cooldown=8,   range=0,  type="stealth", desc="Turns invisible for 4s."                 },
            R = { name="Dark Ambush",   damage=72, cooldown=16,  range=5,  type="melee",   desc="Ambush from shadows — massive damage."   },
            F = { name="Shadow Realm",  damage=10, cooldown=50,  range=15, type="aoe",     desc="Pulls all nearby into shadow dimension." },
        },
    },
    {
        id       = "thunder_monk",
        name     = "Thunder Monk",
        rarity   = "Rare",
        element  = "Lightning",
        lore     = "A disciplined monk who channels thunder through his body.",
        stats    = { health = 125, attack = 27, defense = 16, speed = 22 },
        abilities = {
            Q = { name="Lightning Kick",  damage=20, cooldown=1.4, range=6,  type="melee",    desc="A fast kick that sparks electricity."     },
            E = { name="Chain Lightning", damage=35, cooldown=7,   range=20, type="chain",    desc="Lightning jumps to 3 nearby enemies."     },
            R = { name="Thunder Strike",  damage=65, cooldown=15,  range=8,  type="aoe",      desc="Calls a bolt from above — wide radius."   },
            F = { name="Ascend",          damage=0,  cooldown=50,  range=0,  type="buff",     desc="Rises into the air, full immunity for 3s."},
        },
    },
    {
        id       = "blaze_knight",
        name     = "Blaze Knight",
        rarity   = "Rare",
        element  = "Fire",
        lore     = "A knight whose sword was forged in a volcano.",
        stats    = { health = 135, attack = 28, defense = 18, speed = 18 },
        abilities = {
            Q = { name="Flame Slash",    damage=24, cooldown=1.5, range=6,  type="melee",    desc="Slashes with a burning blade."       },
            E = { name="Fire Charge",    damage=38, cooldown=7,   range=15, type="dash",     desc="Charges forward engulfed in fire."   },
            R = { name="Inferno Spin",   damage=68, cooldown=16,  range=9,  type="aoe",      desc="Spins sword in a ring of fire."      },
            F = { name="Volcano Armour", damage=15, cooldown=50,  range=5,  type="buff_aoe", desc="Armour erupts — burns all nearby."   },
        },
    },
    {
        id       = "glacier_mage",
        name     = "Glacier Mage",
        rarity   = "Rare",
        element  = "Ice",
        lore     = "A mage who can freeze time itself... almost.",
        stats    = { health = 110, attack = 32, defense = 14, speed = 16 },
        abilities = {
            Q = { name="Ice Bolt",     damage=22, cooldown=1.3, range=35, type="projectile", desc="Fires a bolt of ice."                 },
            E = { name="Frost Nova",   damage=30, cooldown=7,   range=12, type="aoe",        desc="Freezes all in a small radius."       },
            R = { name="Ice Lance",    damage=70, cooldown=16,  range=40, type="projectile", desc="A massive spear of ice."              },
            F = { name="Absolute Zero", damage=0, cooldown=55,  range=20, type="control",    desc="Freezes all nearby enemies for 3s."   },
        },
    },
    {
        id       = "storm_ranger",
        name     = "Storm Ranger",
        rarity   = "Rare",
        element  = "Wind",
        lore     = "A ranger who rides storms across the battlefield.",
        stats    = { health = 120, attack = 29, defense = 13, speed = 24 },
        abilities = {
            Q = { name="Wind Shot",    damage=20, cooldown=1.2, range=45, type="projectile", desc="Quick wind-propelled arrow."           },
            E = { name="Gale Force",   damage=25, cooldown=7,   range=15, type="knockback",  desc="Powerful wind pushes enemies back."    },
            R = { name="Storm Arrow",  damage=65, cooldown=15,  range=50, type="projectile", desc="A storm-empowered arrow that pierces." },
            F = { name="Eye of Storm", damage=0,  cooldown=50,  range=0,  type="buff",       desc="Doubles speed, immune to knockback 8s."},
        },
    },
    {
        id       = "iron_paladin",
        name     = "Iron Paladin",
        rarity   = "Rare",
        element  = "Light",
        lore     = "A holy warrior blessed with divine protection.",
        stats    = { health = 145, attack = 24, defense = 22, speed = 15 },
        abilities = {
            Q = { name="Holy Strike",  damage=20, cooldown=1.6, range=6,  type="melee",   desc="A strike blessed with holy light."     },
            E = { name="Divine Shield",damage=0,  cooldown=8,   range=0,  type="shield",  desc="Blocks all damage for 2.5s."           },
            R = { name="Light Beam",   damage=60, cooldown=16,  range=35, type="beam",    desc="Fires a piercing beam of light."       },
            F = { name="Consecrate",   damage=0,  cooldown=55,  range=0,  type="heal_aoe",desc="Heals self 30% HP, allies 15%."        },
        },
    },
    {
        id       = "magma_brawler",
        name     = "Magma Brawler",
        rarity   = "Rare",
        element  = "Fire",
        lore     = "A brutal fighter whose skin runs hot as lava.",
        stats    = { health = 130, attack = 31, defense = 15, speed = 16 },
        abilities = {
            Q = { name="Lava Fist",    damage=22, cooldown=1.4, range=5,  type="melee",    desc="Punches leaving scorching craters."  },
            E = { name="Magma Leap",   damage=40, cooldown=7,   range=20, type="dash_aoe", desc="Leaps and lands with magma splash."  },
            R = { name="Eruption",     damage=70, cooldown=16,  range=10, type="aoe",      desc="Erupts magma from the ground."       },
            F = { name="Molten Form",  damage=8,  cooldown=50,  range=5,  type="dot_buff", desc="Coats in lava — burns nearby foes."  },
        },
    },
    {
        id       = "tide_caller",
        name     = "Tide Caller",
        rarity   = "Rare",
        element  = "Water",
        lore     = "A shaman who bends water to destroy his foes.",
        stats    = { health = 115, attack = 28, defense = 15, speed = 20 },
        abilities = {
            Q = { name="Water Slash",  damage=20, cooldown=1.3, range=7,  type="melee",    desc="Swings water like a blade."          },
            E = { name="Tidal Wave",   damage=35, cooldown=7,   range=18, type="aoe",      desc="A wave that knocks enemies back."    },
            R = { name="Whirlpool",    damage=65, cooldown=16,  range=12, type="vortex",   desc="Sucks enemies into a deadly vortex." },
            F = { name="Tsunami",      damage=90, cooldown=60,  range=25, type="aoe",      desc="Massive wave floods the arena."      },
        },
    },

    -- ═══════════════════ EPIC (8) ════════════════════════════

    {
        id       = "death_reaper",
        name     = "Death Reaper",
        rarity   = "Epic",
        element  = "Dark",
        lore     = "He came back from death and brought its power with him.",
        stats    = { health = 140, attack = 45, defense = 18, speed = 24 },
        abilities = {
            Q = { name="Reaper Slash",   damage=32, cooldown=1.2, range=7,  type="melee",    desc="Dark scythe slash that drains life." },
            E = { name="Soul Rip",       damage=50, cooldown=8,   range=10, type="drain",    desc="Rips a fragment of enemy's soul."   },
            R = { name="Death Sentence", damage=95, cooldown=18,  range=6,  type="execute",  desc="Instant-kill if enemy below 20% HP."},
            F = { name="Undying",        damage=0,  cooldown=60,  range=0,  type="revive",   desc="Revives once with 50% HP if killed." },
        },
    },
    {
        id       = "volcano_titan",
        name     = "Volcano Titan",
        rarity   = "Epic",
        element  = "Fire",
        lore     = "An ancient titan awakened by the eruption.",
        stats    = { health = 190, attack = 40, defense = 28, speed = 12 },
        abilities = {
            Q = { name="Titan Slam",    damage=35, cooldown=1.8, range=7,  type="melee",    desc="Slams with a fist that shakes the earth."},
            E = { name="Lava Pool",     damage=20, cooldown=8,   range=15, type="aoe_dot",  desc="Creates a lava pool lasting 5s."         },
            R = { name="Meteor Strike", damage=100,cooldown=20,  range=12, type="aoe",      desc="Calls a meteor from above."              },
            F = { name="Eruption Body", damage=15, cooldown=60,  range=8,  type="dot_aura", desc="Body erupts — continuous fire damage."   },
        },
    },
    {
        id       = "lightning_samurai",
        name     = "Lightning Samurai",
        rarity   = "Epic",
        element  = "Lightning",
        lore     = "His blade moves faster than the eye can see.",
        stats    = { health = 145, attack = 48, defense = 16, speed = 32 },
        abilities = {
            Q = { name="Iaijutsu",       damage=35, cooldown=1.0, range=7,  type="melee",    desc="Instant draw-and-slash technique."   },
            E = { name="Thunder Step",   damage=40, cooldown=7,   range=20, type="dash",     desc="Teleports behind enemy in a flash."  },
            R = { name="Thousand Cuts",  damage=90, cooldown=18,  range=6,  type="multi",    desc="10 rapid slashes in 2 seconds."      },
            F = { name="Lightning God",  damage=0,  cooldown=60,  range=0,  type="buff",     desc="+80% speed and attack for 10s."      },
        },
    },
    {
        id       = "arctic_phoenix",
        name     = "Arctic Phoenix",
        rarity   = "Epic",
        element  = "Ice",
        lore     = "A mystical phoenix born from the coldest blizzard.",
        stats    = { health = 155, attack = 42, defense = 20, speed = 28 },
        abilities = {
            Q = { name="Frost Wing",    damage=30, cooldown=1.3, range=10, type="melee",    desc="Strikes with an ice-feather wing."    },
            E = { name="Blizzard Dash", damage=35, cooldown=7,   range=18, type="dash_aoe", desc="Dashes, leaving blizzard in trail."   },
            R = { name="Ice Storm",     damage=88, cooldown=18,  range=14, type="aoe",      desc="Summons a massive ice storm."         },
            F = { name="Phoenix Revive",damage=0,  cooldown=70,  range=0,  type="revive",   desc="Revives with full HP, freezes nearby."},
        },
    },
    {
        id       = "void_walker",
        name     = "Void Walker",
        rarity   = "Epic",
        element  = "Dark",
        lore     = "He exists between dimensions — here, then gone.",
        stats    = { health = 135, attack = 46, defense = 15, speed = 30 },
        abilities = {
            Q = { name="Void Slash",    damage=33, cooldown=1.1, range=6,  type="melee",    desc="Strikes from between dimensions."      },
            E = { name="Blink",         damage=0,  cooldown=5,   range=25, type="teleport", desc="Teleports to cursor position."          },
            R = { name="Void Rift",     damage=85, cooldown=18,  range=10, type="aoe",      desc="Opens a rift that pulls and damages."   },
            F = { name="Dimension Lock",damage=50, cooldown=65,  range=12, type="control",  desc="Locks enemies in place for 4s."         },
        },
    },
    {
        id       = "solar_crusader",
        name     = "Solar Crusader",
        rarity   = "Epic",
        element  = "Light",
        lore     = "Blessed by the sun itself, a walking flare.",
        stats    = { health = 160, attack = 43, defense = 24, speed = 20 },
        abilities = {
            Q = { name="Solar Slash",  damage=32, cooldown=1.4, range=7,  type="melee",   desc="A blade cut filled with solar energy." },
            E = { name="Radiant Burst",damage=45, cooldown=8,   range=12, type="aoe",     desc="Blinding explosion of light."          },
            R = { name="Solar Flare",  damage=95, cooldown=20,  range=15, type="beam",    desc="Channels solar energy into a beam."    },
            F = { name="Supernova",    damage=70, cooldown=70,  range=20, type="aoe",     desc="Goes supernova — massive area damage." },
        },
    },
    {
        id       = "storm_serpent",
        name     = "Storm Serpent",
        rarity   = "Epic",
        element  = "Wind",
        lore     = "A serpentine warrior who rides the wind itself.",
        stats    = { health = 140, attack = 44, defense = 17, speed = 28 },
        abilities = {
            Q = { name="Serpent Strike",damage=30, cooldown=1.2, range=8,  type="melee",    desc="Strikes like a coiled serpent."       },
            E = { name="Cyclone",       damage=40, cooldown=7,   range=12, type="vortex",   desc="Spins into a mini-cyclone."           },
            R = { name="Hurricane",     damage=90, cooldown=19,  range=18, type="aoe",      desc="Creates a hurricane in the arena."    },
            F = { name="Wind Form",     damage=0,  cooldown=65,  range=0,  type="evade",    desc="Becomes wind — untargetable for 4s."  },
        },
    },
    {
        id       = "iron_behemoth",
        name     = "Iron Behemoth",
        rarity   = "Epic",
        element  = "Earth",
        lore     = "A mountain given legs and a grudge.",
        stats    = { health = 220, attack = 38, defense = 35, speed = 10 },
        abilities = {
            Q = { name="Crush",         damage=30, cooldown=2.0, range=6,  type="melee",    desc="Crushes with enormous stone hands."   },
            E = { name="Tremor",        damage=42, cooldown=8,   range=14, type="aoe",      desc="Causes a localised earthquake."       },
            R = { name="Rockslide",     damage=88, cooldown=20,  range=16, type="aoe",      desc="Sends boulders rolling at enemies."   },
            F = { name="Mountain Form", damage=0,  cooldown=70,  range=0,  type="buff",     desc="+200% defense, immune to knockback 12s."},
        },
    },

    -- ═══════════════════ LEGENDARY (8) ═══════════════════════

    {
        id       = "dragon_samurai",
        name     = "Dragon Samurai",
        rarity   = "Legendary",
        element  = "Fire",
        lore     = "He made a pact with the last fire dragon. It cost him everything — except his blade.",
        stats    = { health = 200, attack = 65, defense = 28, speed = 30 },
        abilities = {
            Q = { name="Dragon Slash",    damage=45, cooldown=1.1, range=8,  type="melee",    desc="Blazing katana slash from a dragon pact."  },
            E = { name="Dragon Rush",     damage=60, cooldown=8,   range=20, type="dash",     desc="Charges as a dragon — burns everything."   },
            R = { name="Dragon Fang",     damage=130,cooldown=20,  range=10, type="execute",  desc="Dragon bites through armour."              },
            F = { name="Dragon Awakening",damage=50, cooldown=75,  range=18, type="transform",desc="Becomes a dragon for 15s — all stats x2."  },
        },
    },
    {
        id       = "thunder_god",
        name     = "Thunder God",
        rarity   = "Legendary",
        element  = "Lightning",
        lore     = "They say when he shouts, cities lose power.",
        stats    = { health = 190, attack = 68, defense = 25, speed = 32 },
        abilities = {
            Q = { name="Godspeed Strike", damage=48, cooldown=1.0, range=7,  type="melee",    desc="Strike faster than lightning itself."  },
            E = { name="Storm Summon",    damage=55, cooldown=8,   range=20, type="aoe",      desc="Summons storm clouds — rains lightning." },
            R = { name="Zeus Bolt",       damage=135,cooldown=22,  range=40, type="beam",     desc="Calls down a divine bolt of lightning." },
            F = { name="God of Thunder",  damage=30, cooldown=80,  range=25, type="aoe_buff", desc="Electrifies the entire arena for 12s."  },
        },
    },
    {
        id       = "frost_emperor",
        name     = "Frost Emperor",
        rarity   = "Legendary",
        element  = "Ice",
        lore     = "He ruled a kingdom of ice for a thousand years.",
        stats    = { health = 195, attack = 62, defense = 32, speed = 26 },
        abilities = {
            Q = { name="Emperor Slash",  damage=44, cooldown=1.2, range=8,  type="melee",    desc="A regal slash coated in permafrost."    },
            E = { name="Ice Domain",     damage=35, cooldown=8,   range=20, type="aoe",      desc="Covers area in lethal ice spikes."      },
            R = { name="Glacial Throne", damage=125,cooldown=22,  range=14, type="aoe",      desc="Encases everyone nearby in ice."        },
            F = { name="Absolute Reign", damage=0,  cooldown=80,  range=25, type="control",  desc="Freezes entire arena for 5s."           },
        },
    },
    {
        id       = "shadow_sovereign",
        name     = "Shadow Sovereign",
        rarity   = "Legendary",
        element  = "Dark",
        lore     = "He rules the dark side of every shadow you've ever cast.",
        stats    = { health = 180, attack = 72, defense = 22, speed = 36 },
        abilities = {
            Q = { name="Sovereign Cut",   damage=50, cooldown=1.0, range=7,  type="melee",    desc="A shadow-infused slash so fast it echoes." },
            E = { name="Dark Matter",     damage=58, cooldown=7,   range=12, type="aoe",      desc="Implodes shadow energy outward."           },
            R = { name="Void Annihilate", damage=140,cooldown=22,  range=8,  type="execute",  desc="Erases target from reality briefly."       },
            F = { name="Shadow World",    damage=25, cooldown=80,  range=25, type="aoe_control",desc="Everyone fights in complete darkness 10s." },
        },
    },
    {
        id       = "nature_goddess",
        name     = "Nature Goddess",
        rarity   = "Legendary",
        element  = "Nature",
        lore     = "The last goddess of a forgotten civilisation.",
        stats    = { health = 185, attack = 60, defense = 30, speed = 28 },
        abilities = {
            Q = { name="Petal Blade",    damage=42, cooldown=1.3, range=8,  type="melee",    desc="Strikes with razor-sharp petals."      },
            E = { name="Nature's Wrath", damage=55, cooldown=8,   range=18, type="aoe",      desc="Nature itself attacks the enemy."      },
            R = { name="World Tree",     damage=120,cooldown=22,  range=16, type="aoe",      desc="A giant tree erupts, crushing enemies." },
            F = { name="Goddess Form",   damage=0,  cooldown=80,  range=0,  type="transform",desc="All stats +100%, heals 50% HP."         },
        },
    },
    {
        id       = "solar_emperor",
        name     = "Solar Emperor",
        rarity   = "Legendary",
        element  = "Light",
        lore     = "He carries the energy of a dying sun.",
        stats    = { health = 192, attack = 66, defense = 26, speed = 30 },
        abilities = {
            Q = { name="Star Strike",   damage=46, cooldown=1.1, range=8,  type="melee",   desc="Strikes with stellar force."           },
            E = { name="Solar Wind",    damage=52, cooldown=8,   range=20, type="aoe",     desc="Releases intense solar wind wave."     },
            R = { name="Corona Blast",  damage=130,cooldown=22,  range=15, type="beam",    desc="Channels a solar corona beam."        },
            F = { name="Star Collapse", damage=100,cooldown=85,  range=22, type="aoe",     desc="Implodes like a star — huge damage."   },
        },
    },
    {
        id       = "tide_sovereign",
        name     = "Tide Sovereign",
        rarity   = "Legendary",
        element  = "Water",
        lore     = "The ocean bends to his will.",
        stats    = { health = 188, attack = 63, defense = 28, speed = 27 },
        abilities = {
            Q = { name="Trident Slash",  damage=44, cooldown=1.2, range=8,  type="melee",   desc="Slashes with the golden trident."      },
            E = { name="Maelstrom",      damage=56, cooldown=8,   range=16, type="vortex",  desc="A spinning water vortex."              },
            R = { name="Tidal God",      damage=128,cooldown=22,  range=20, type="aoe",     desc="Waves obey — massive tidal attack."    },
            F = { name="Ocean's Fury",   damage=80, cooldown=85,  range=25, type="aoe",     desc="The ocean attacks the arena itself."   },
        },
    },
    {
        id       = "chaos_lord",
        name     = "Chaos Lord",
        rarity   = "Legendary",
        element  = "Dark",
        lore     = "Before order there was chaos. He embodies it all.",
        stats    = { health = 210, attack = 70, defense = 24, speed = 25 },
        abilities = {
            Q = { name="Chaos Slash",   damage=48, cooldown=1.1, range=8,  type="melee",    desc="A strike that defies physics."          },
            E = { name="Chaos Ball",    damage=60, cooldown=8,   range=25, type="projectile",desc="Unpredictable ball of pure chaos."      },
            R = { name="Pandemonium",   damage=130,cooldown=22,  range=18, type="aoe",      desc="Everything explodes. Everywhere."       },
            F = { name="True Chaos",    damage=0,  cooldown=90,  range=0,  type="random",   desc="Random massive buff — unpredictable."   },
        },
    },

    -- ═══════════════════ LIMITED (8) — Seasonal / Event ══════

    {
        id       = "frost_king_noel",
        name     = "Frost King Noel",
        rarity   = "Limited",
        element  = "Ice",
        lore     = "The holiday king who brings gifts — and frostbite.",
        stats    = { health = 220, attack = 75, defense = 35, speed = 28 },
        abilities = {
            Q = { name="Gift Slam",      damage=52, cooldown=1.0, range=8,  type="melee",    desc="Slams with a glowing gift box."           },
            E = { name="Candy Blizzard", damage=65, cooldown=8,   range=16, type="aoe",      desc="Rains candy canes that freeze enemies."   },
            R = { name="North Star",     damage=145,cooldown=22,  range=20, type="beam",     desc="Channels light from the North Star."      },
            F = { name="Winter Kingdom", damage=50, cooldown=90,  range=25, type="aoe_control",desc="Transforms arena into frozen tundra 15s."},
        },
        limited_until = "2027-01-05",
        limited_event = "Winter Festival 2026",
    },
    {
        id       = "new_year_phoenix",
        name     = "New Year Phoenix",
        rarity   = "Limited",
        element  = "Fire",
        lore     = "Born from the midnight fireworks. Gone by dawn.",
        stats    = { health = 215, attack = 72, defense = 30, speed = 34 },
        abilities = {
            Q = { name="Firework Strike",  damage=50, cooldown=1.0, range=8,  type="melee",    desc="Hits with a firework explosion."          },
            E = { name="Celebration Burst",damage=62, cooldown=8,   range=14, type="aoe",      desc="Fireworks explode around the arena."      },
            R = { name="Midnight Blaze",   damage=140,cooldown=22,  range=18, type="transform",desc="Transforms into pure fireworks energy."   },
            F = { name="New Year's Dawn",  damage=100,cooldown=90,  range=22, type="aoe",      desc="A dawn explosion erases the battlefield." },
        },
        limited_until = "2027-01-10",
        limited_event = "New Year 2027",
    },
    {
        id       = "sakura_empress",
        name     = "Sakura Empress",
        rarity   = "Limited",
        element  = "Nature",
        lore     = "She only appears when cherry blossoms fall.",
        stats    = { health = 200, attack = 70, defense = 32, speed = 32 },
        abilities = {
            Q = { name="Petal Storm",    damage=48, cooldown=1.1, range=9,  type="melee",    desc="A flurry of razor-sharp petals."           },
            E = { name="Blossom Burst",  damage=60, cooldown=8,   range=15, type="aoe",      desc="Petals explode in a beautiful barrage."    },
            R = { name="Sakura Rain",    damage=138,cooldown=22,  range=20, type="aoe",      desc="Sakura petals fall — each one deadly."     },
            F = { name="Spring's End",   damage=80, cooldown=90,  range=25, type="aoe",      desc="All petals detonate at once."              },
        },
        limited_event = "Spring Festival",
    },
    {
        id       = "halloween_wraith",
        name     = "Halloween Wraith",
        rarity   = "Limited",
        element  = "Dark",
        lore     = "He only exists on the night when the veil is thin.",
        stats    = { health = 185, attack = 78, defense = 25, speed = 36 },
        abilities = {
            Q = { name="Soul Swipe",     damage=54, cooldown=1.0, range=7,  type="melee",   desc="Swipes with a ghostly claw."              },
            E = { name="Terror",         damage=0,  cooldown=8,   range=12, type="control", desc="Stuns all nearby with paralyzing fear."   },
            R = { name="Haunt",          damage=142,cooldown=22,  range=8,  type="drain",   desc="Drains enemy health to full."             },
            F = { name="Nightmare Realm",damage=60, cooldown=90,  range=20, type="aoe_control",desc="Traps everyone in nightmares for 6s."  },
        },
        limited_event = "Halloween 2026",
    },
    {
        id       = "summer_titan",
        name     = "Summer Titan",
        rarity   = "Limited",
        element  = "Fire",
        lore     = "Born from the hottest day on record.",
        stats    = { health = 230, attack = 68, defense = 38, speed = 22 },
        abilities = {
            Q = { name="Heat Wave",     damage=50, cooldown=1.2, range=9,  type="melee",    desc="A punch that sends a heat wave."         },
            E = { name="Solar Eruption",damage=65, cooldown=8,   range=18, type="aoe",      desc="Erupts with intense summer heat."        },
            R = { name="Sun Crash",     damage=140,cooldown=22,  range=20, type="aoe",      desc="Calls the full power of the sun down."   },
            F = { name="Inferno World", damage=20, cooldown=90,  range=30, type="aoe_dot",  desc="Burns the entire map for 15s."           },
        },
        limited_event = "Summer Bash",
    },
    {
        id       = "lunar_guardian",
        name     = "Lunar Guardian",
        rarity   = "Limited",
        element  = "Light",
        lore     = "Guardian of the full moon festival.",
        stats    = { health = 205, attack = 73, defense = 33, speed = 30 },
        abilities = {
            Q = { name="Moon Slash",    damage=52, cooldown=1.1, range=8,  type="melee",   desc="Slash that glows like moonlight."        },
            E = { name="Lunar Beam",    damage=62, cooldown=8,   range=35, type="beam",    desc="A focused beam of moon energy."          },
            R = { name="Full Moon",     damage=140,cooldown=22,  range=22, type="aoe",     desc="Full moon appears — massive aoe burst."  },
            F = { name="Eclipse",       damage=90, cooldown=90,  range=25, type="aoe",     desc="A solar eclipse — blinds and damages."   },
        },
        limited_event = "Lunar Festival",
    },
    {
        id       = "storm_oni",
        name     = "Storm Oni",
        rarity   = "Limited",
        element  = "Lightning",
        lore     = "An Oni spirit summoned during a festival storm.",
        stats    = { health = 210, attack = 76, defense = 28, speed = 32 },
        abilities = {
            Q = { name="Oni Strike",    damage=53, cooldown=1.0, range=8,  type="melee",    desc="A strike with an electrified club."      },
            E = { name="Thunder Drum",  damage=60, cooldown=8,   range=18, type="aoe",      desc="Beats drum — thunder destroys radius."   },
            R = { name="Festival Storm",damage=145,cooldown=22,  range=20, type="aoe",      desc="A festival of deadly lightning strikes." },
            F = { name="Oni Rampage",   damage=0,  cooldown=90,  range=0,  type="transform",desc="All stats x2.5 for 12s."                 },
        },
        limited_event = "Storm Festival",
    },
    {
        id       = "void_sovereign",
        name     = "Void Sovereign",
        rarity   = "Limited",
        element  = "Dark",
        lore     = "The final boss. Somehow, he's available in a pack.",
        stats    = { health = 250, attack = 85, defense = 40, speed = 30 },
        abilities = {
            Q = { name="Void Rend",     damage=58, cooldown=1.0, range=9,  type="melee",    desc="Tears reality with each strike."         },
            E = { name="Black Hole",    damage=70, cooldown=8,   range=20, type="vortex",   desc="Summons a mini black hole."              },
            R = { name="Annihilation",  damage=160,cooldown=25,  range=12, type="execute",  desc="Annihilates everything in the area."     },
            F = { name="End of All",    damage=120,cooldown=100, range=30, type="aoe",      desc="Triggers the apocalypse. Almost."        },
        },
        limited_event = "Void Awakening Event",
    },
}

-- ── Helper: get warrior by ID ─────────────────────────────────
function WarriorData.getById(id)
    for _, w in ipairs(WarriorData.WARRIORS) do
        if w.id == id then return w end
    end
    return nil
end

-- ── Helper: get all warriors of a rarity ─────────────────────
function WarriorData.getByRarity(rarity)
    local result = {}
    for _, w in ipairs(WarriorData.WARRIORS) do
        if w.rarity == rarity then
            table.insert(result, w)
        end
    end
    return result
end

-- ── Helper: get scaled stats based on level ──────────────────
function WarriorData.getScaledStats(warrior, level)
    level = level or 1
    local mult = WarriorData.RARITY_MULTIPLIER[warrior.rarity] or 1
    local lvlBonus = 1 + (level - 1) * 0.08  -- +8% per level
    return {
        health  = math.floor(warrior.stats.health  * mult * lvlBonus),
        attack  = math.floor(warrior.stats.attack  * mult * lvlBonus),
        defense = math.floor(warrior.stats.defense * mult * lvlBonus),
        speed   = math.floor(warrior.stats.speed   * mult * lvlBonus),
    }
end

return WarriorData
