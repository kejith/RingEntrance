local _, ns = ...

-- All twenty are invented for this add-on. The position in the list is also the
-- number of the intro file (sounds/introNN.ogg), so keep the order.
-- move: a key of ns.Moves; sex: "m" or "f", picks the kind of figure.
ns.Roster = {
    { name = "Rocco Ramrod", title = "The Freight Train", move = "spear", finisher = "Midnight Express", color = { 1.0, 0.3, 0.2 }, sex = "m" },
    { name = "Gravedigger Gus", title = "Six Feet of Trouble", move = "piledriver", finisher = "Last Shovel", color = { 0.6, 0.4, 0.9 }, sex = "m" },
    { name = "Vic Voltage", title = "The Live Wire", move = "boot", finisher = "Short Circuit", color = { 0.2, 0.8, 1.0 }, sex = "m" },
    { name = "Big Barnaby", title = "The Mountain Baker", move = "press", finisher = "Dough Puncher", color = { 1.0, 0.8, 0.4 }, sex = "m" },
    { name = "Lady Havoc", title = "Queen of the Ruckus", move = "cutter", finisher = "Crown Breaker", color = { 1.0, 0.2, 0.6 }, sex = "f" },
    { name = "El Cometa", title = "The Flying Lantern", move = "dive", finisher = "Falling Star", color = { 0.3, 1.0, 0.5 }, sex = "m" },
    { name = "Sledge Sorensen", title = "The Quarry King", move = "press", finisher = "Rockslide", color = { 0.7, 0.7, 0.7 }, sex = "m" },
    { name = "Dizzy Delgado", title = "The Human Top", move = "spin", finisher = "Merry Go Down", color = { 1.0, 0.6, 0.1 }, sex = "m" },
    { name = "Baroness Blitz", title = "First Class Mayhem", move = "suplex", finisher = "Royal Delivery", color = { 0.8, 0.3, 1.0 }, sex = "f" },
    { name = "Hammerhead Hank", title = "The Harbor Menace", move = "chokeslam", finisher = "Anchor Drop", color = { 0.2, 0.5, 1.0 }, sex = "m" },
    { name = "Nova Nightingale", title = "The Encore", move = "combo", finisher = "High Note", color = { 0.9, 0.9, 0.3 }, sex = "f" },
    { name = "Professor Pain", title = "Doctor of Holds", move = "sleeper", finisher = "Final Exam", color = { 0.4, 1.0, 0.9 }, sex = "m" },
    { name = "Tundra Tova", title = "The Cold Snap", move = "piledriver", finisher = "Permafrost", color = { 0.7, 0.9, 1.0 }, sex = "f" },
    { name = "Maverick Moss", title = "The Backwoods Outlaw", move = "cutter", finisher = "Timber", color = { 0.4, 0.8, 0.2 }, sex = "m" },
    { name = "Golden Gideon", title = "Seven Time Self Declared", move = "dive", finisher = "Trophy Shelf", color = { 1.0, 0.85, 0.0 }, sex = "m" },
    { name = "Kira Kaboom", title = "The Short Fuse", move = "spin", finisher = "Chain Reaction", color = { 1.0, 0.4, 0.0 }, sex = "f" },
    { name = "Iron Ingrid", title = "The Anvil", move = "suplex", finisher = "Forge Hammer", color = { 0.8, 0.5, 0.4 }, sex = "f" },
    { name = "Silent Sable", title = "Nobody Saw It Coming", move = "combo", finisher = "Lights Out", color = { 0.6, 0.6, 1.0 }, sex = "f" },
    { name = "Captain Clothesline", title = "Hero of Laundry Day", move = "spear", finisher = "Spin Cycle", color = { 0.3, 0.6, 1.0 }, sex = "m" },
    { name = "The Accountant", title = "Undefeated in Audits", move = "chokeslam", finisher = "Tax Return", color = { 0.5, 0.9, 0.5 }, sex = "m" },
}
