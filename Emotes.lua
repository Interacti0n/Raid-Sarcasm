local _, ns = ...

-- Keep IDs stable. Saved preferences and custom lines use them.
ns.categories = {
    { id = "losttank", command = "/losttank" },
    { id = "lowdps", command = "/badplay" },
    { id = "nothreat", command = "/nothreat" },
    { id = "fire", command = "/rsfire" },
    { id = "interrupt", command = "/rsinterrupt" },
    { id = "earlypull", command = "/rspull" },
    { id = "floor", command = "/rsdead" },
    { id = "tourist", command = "/rstourist" },
    { id = "mechanic", command = "/rsmechanic" },
    { id = "afk", command = "/rsafk" },
    { id = "healer", command = "/rsheal" },
    { id = "loot", command = "/rsloot" },
    { id = "target", command = "/rstarget" },
    { id = "buff", command = "/rsbuff" },
    { id = "accident", command = "/rsoops" },
    { id = "excuse", command = "/rsexcuse" },
    { id = "gear", command = "/rsgear" },
    { id = "leader", command = "/rsleader" },
}
