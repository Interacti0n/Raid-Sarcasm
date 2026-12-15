local _, ns = ...

-- IDs and the legacy slot map are immutable. Reorder only the display order.
ns.groups = { "roles", "mechanics", "raid", "social", "packs", "personal" }
ns.categories = {
    {
        id = "losttank", command = "/losttank", group = "roles", icon = "Ability_Warrior_DefensiveStance",
        order = { "map", "wall", "search", "coins", "raid", "quest", "mark", "shortcut", "snacks", "summon" },
        gentle = { "map", "wall", "coins", "quest", "summon" },
        legacy = { "map", "wall", "search", "coins", "raid", "quest", "mark", "shortcut", "snacks", "summon" },
    },
    {
        id = "lowdps", command = "/badplay", group = "roles", icon = "Ability_Warrior_SavageBlow",
        order = { "fishing", "tickle", "meter", "cooldowns", "second", "massage", "minute", "alive", "keybind", "surcharge" },
        gentle = { "fishing", "tickle", "massage", "alive" },
        legacy = { "fishing", "tickle", "meter", "cooldowns", "second", "massage", "minute", "alive", "keybind", "surcharge" },
    },
    {
        id = "nothreat", command = "/nothreat", group = "roles", icon = "Spell_Nature_Reincarnation",
        order = { "meet", "healer", "sign", "distance", "stealth", "talent", "wave", "chance", "shield", "hot" },
        gentle = { "meet", "sign", "wave", "shield" },
        legacy = { "meet", "healer", "sign", "distance", "stealth", "talent", "wave", "chance", "shield", "hot" },
    },
    {
        id = "fire", command = "/rsfire", group = "mechanics", icon = "Spell_Fire_Fire",
        order = { "chair", "loyalty", "snacks", "haste", "parking", "stack", "mana", "safe", "reserve", "rent" },
        gentle = { "chair", "loyalty", "snacks", "haste", "reserve" },
        legacy = { "chair", "loyalty", "snacks", "haste", "parking", "stack", "mana", "safe", "reserve", "rent" },
    },
    {
        id = "interrupt", command = "/rsinterrupt", group = "mechanics", icon = "Ability_Kick",
        order = { "bank", "talk", "ornament", "speech", "calendar", "letter", "demo", "mint", "bell", "personal" },
        gentle = { "bank", "talk", "speech", "personal" },
        legacy = { "bank", "talk", "ornament", "speech", "calendar", "letter", "demo", "mint", "bell", "personal" },
    },
    {
        id = "earlypull", command = "/rspull", group = "raid", icon = "Ability_Hunter_MarkedForDeath",
        order = { "prep", "five", "ready", "cost", "race", "timer", "panic", "drink", "countdown", "explain" },
        gentle = { "five", "race", "drink", "countdown" },
        legacy = { "prep", "five", "ready", "cost", "race", "timer", "panic", "drink", "countdown", "explain" },
    },
    {
        id = "floor", command = "/rsdead", group = "raid", icon = "Spell_Shadow_RaiseDead",
        order = { "inspect", "textures", "pillow", "uptime", "loot", "move", "rotation", "marker", "blanket", "tips" },
        gentle = { "textures", "pillow", "loot", "blanket" },
        legacy = { "inspect", "textures", "pillow", "uptime", "loot", "move", "rotation", "marker", "blanket", "tips" },
    },
    {
        id = "tourist", command = "/rstourist", group = "raid", icon = "INV_Misc_Map_01",
        order = { "souvenir", "photos", "ticket", "ceiling", "brochure", "rate", "shop", "view", "interact", "habitat" },
        gentle = { "souvenir", "photos", "brochure", "rate", "shop" },
        legacy = { "souvenir", "photos", "ticket", "ceiling", "brochure", "rate", "shop", "view", "interact", "habitat" },
    },
    {
        id = "mechanic", command = "/rsmechanic", group = "mechanics", icon = "Spell_Arcane_Blink",
        order = { "arrow", "learn", "move", "catch", "spread", "marks", "tactic", "debuffs", "mute", "grade" },
        gentle = { "arrow", "spread", "marks", "grade" },
        legacy = { "arrow", "learn", "move", "catch", "spread", "marks", "tactic", "debuffs", "mute", "grade" },
    },
    {
        id = "afk", command = "/rsafk", group = "social", icon = "Spell_Nature_Sleep",
        order = { "wave", "key", "meditate", "loading", "mind", "continent", "keyboard", "buffer", "fixed", "alarm" },
        gentle = { "wave", "meditate", "loading", "alarm" },
        legacy = { "wave", "key", "meditate", "loading", "mind", "continent", "keyboard", "buffer", "fixed", "alarm" },
    },
    {
        id = "healer", command = "/rsheal", group = "roles", icon = "Spell_Holy_FlashHeal",
        order = { "appointment", "queue", "bars", "pet", "spirit", "post", "stamp", "bar", "waiting", "delivery" },
        gentle = { "appointment", "queue", "stamp", "waiting" },
        legacy = { "appointment", "queue", "bars", "pet", "spirit" },
    },
    {
        id = "loot", command = "/rsloot", group = "social", icon = "INV_Misc_Bag_10",
        order = { "speed", "need", "specs", "welcome", "macro", "radar", "receipt", "pass", "bags", "dice" },
        gentle = { "speed", "welcome", "bags", "dice" },
        legacy = { "speed", "need", "specs", "welcome", "macro" },
    },
    {
        id = "target", command = "/rstarget", group = "mechanics", icon = "Ability_Hunter_SniperShot",
        order = { "bigger", "critter", "skull", "dummy", "tab", "arrow", "sheep", "solo", "highlight", "vote" },
        gentle = { "critter", "arrow", "sheep", "solo" },
        legacy = { "bigger", "critter", "skull", "dummy", "tab" },
    },
    {
        id = "buff", command = "/rsbuff", group = "mechanics", icon = "Spell_Holy_WordFortitude",
        order = { "reset", "corkscrew", "fasting", "food", "reimburse", "timer", "gift", "empty", "rent", "free" },
        gentle = { "corkscrew", "food", "gift", "free" },
        legacy = { "reset", "corkscrew", "fasting", "food", "reimburse" },
    },
    {
        id = "accident", command = "/rsoops", group = "raid", icon = "Ability_Rogue_Trip",
        order = { "bringing", "room", "distance", "clear", "leave", "tour", "invite", "discount", "parade", "magnet" },
        gentle = { "bringing", "tour", "invite", "parade" },
        legacy = { "bringing", "room", "distance", "clear", "leave" },
    },
    {
        id = "excuse", command = "/rsexcuse", group = "social", icon = "INV_Misc_QuestionMark",
        order = { "cat", "lag", "cooldown", "keyboard", "originality", "bingo", "ping", "patch", "season", "book" },
        gentle = { "cat", "cooldown", "keyboard", "season" },
        legacy = { "cat", "lag", "cooldown", "keyboard", "originality" },
    },
    {
        id = "gear", command = "/rsgear", group = "social", icon = "INV_Chest_Plate04",
        order = { "mail", "repair", "suit", "sockets", "enchant", "fashion", "museum", "lucky", "gems", "vintage" },
        gentle = { "mail", "lucky", "gems", "vintage" },
        legacy = { "mail", "repair", "suit", "sockets", "enchant" },
    },
    {
        id = "leader", command = "/rsleader", group = "roles", icon = "INV_Misc_Book_09",
        order = { "explain", "left", "water", "exam", "timer", "mute", "summary", "map", "patience", "last" },
        gentle = { "left", "water", "map", "patience" },
        legacy = { "explain", "left", "water", "exam", "timer" },
    },
    {
        id = "rez", command = "/rsrez", group = "roles", icon = "Spell_Nature_Reincarnation",
        order = { "plan", "return", "ticket", "offer", "cooldown", "seconds", "receipt", "safe", "exit", "warranty" },
        gentle = { "return", "ticket", "safe", "warranty" },
    },
    {
        id = "ready", command = "/rsready", group = "raid", icon = "INV_Misc_PocketWatch_01",
        order = { "green", "poll", "essay", "two", "future", "ink", "suspense", "maybe", "confirm", "referendum" },
        gentle = { "poll", "two", "maybe", "suspense" },
    },
    {
        id = "summon", command = "/rssummon", group = "raid", icon = "Spell_Shadow_Twilight",
        order = { "bus", "taxi", "bags", "click", "vip", "meter", "gate", "return", "customs", "flight" },
        gentle = { "bus", "bags", "vip", "flight" },
    },
    {
        id = "dc", command = "/rsdc", group = "social", icon = "Spell_Arcane_PortalOrgrimmar",
        order = { "bill", "router", "signal", "post", "lag", "cable", "freeze", "door", "packets", "comeback" },
        gentle = { "signal", "lag", "door", "comeback" },
    },
    {
        id = "food", command = "/rsfood", group = "mechanics", icon = "INV_Misc_Food_14",
        order = { "bread", "smell", "table", "glass", "menu", "diet", "sniff", "seconds", "napkin", "pocket" },
        gentle = { "bread", "table", "glass", "napkin" },
    },
    {
        id = "ninja", command = "/rsninja", group = "raid", icon = "Ability_Stealth",
        order = { "solo", "shadow", "pet", "finger", "tank", "accident", "keys", "cam", "trial", "whistle" },
        gentle = { "tank", "cam", "trial", "whistle" },
    },
    {
        id = "wipe", command = "/rswipe", group = "raid", icon = "Spell_Shadow_DeathPact",
        order = { "seat", "practice", "record", "progress", "meeting", "again", "unity", "phase", "version", "close" },
        gentle = { "seat", "practice", "progress", "unity" },
    },
    {
        id = "repair", command = "/rsrepair", group = "social", icon = "Trade_BlackSmithing",
        order = { "smith", "paint", "points", "house", "tape", "budget", "bill", "bubble", "paper", "vip" },
        gentle = { "smith", "tape", "bubble", "vip" },
    },
}

-- Optional raids are activated per profile. Their IDs stay valid when disabled.
ns.packs = {
    {
        id = "soo", command = "/rssoo", group = "packs", icon = "INV_BannerPVP_01",
        order = { "bucket", "protectors", "clean", "pride", "stairs", "mine", "shaman", "defense", "shield", "boxes", "teeth", "belt", "names", "last" },
        gentle = { "bucket", "clean", "pride", "shield", "boxes", "belt", "names", "last" },
        pack = true,
    },
    {
        id = "tot", command = "/rstot", group = "packs", icon = "Spell_Nature_ChainLightning",
        order = { "water", "gate", "council", "turtle", "heads", "nest", "maze", "evolve", "robots", "wind", "stars", "bill", "tries" },
        gentle = { "water", "gate", "council", "heads", "nest", "maze", "stars", "bill", "tries" },
        pack = true,
    },
}

ns.byID, ns.builtins, ns.legacyKeys, ns.gentle = {}, {}, {}, {}
for _, entry in ipairs(ns.categories) do table.insert(ns.builtins, entry) end
for _, entry in ipairs(ns.packs) do table.insert(ns.builtins, entry) end
for _, entry in ipairs(ns.builtins) do
    ns.byID[entry.id] = entry
    for i, id in ipairs(entry.legacy or {}) do
        ns.legacyKeys[entry.id .. ":" .. i] = entry.id .. ":" .. id
    end
    for _, id in ipairs(entry.gentle) do ns.gentle[entry.id .. ":" .. id] = true end
end
