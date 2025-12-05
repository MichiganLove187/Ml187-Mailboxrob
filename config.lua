Config = {}

-- Interaction Method
Config.UseTarget = true -- Set to false for Press [E] interaction, true for qb-target

-- Mailbox Properties
Config.Mailboxes = {
    {
        coords = vector3(117.35, -1927.47, 20.74),
        model = "prop_letterbox_01", -- Default mailbox model
        heading = 324.16,
    },
    {
        coords = vector3(112.65, -1956.35, 20.75),
        model = "prop_letterbox_02",
        heading = 70.0, 
    },
    {
        coords = vector3(90.53, -1953.18, 20.81),
        model = "prop_letterbox_03",
        heading = 250.0,
    },
    {
        coords = vector3(85.51, -1942.01, 20.74),
        model = "prop_letterbox_04",
        heading = 340.0,
    },
    -- Add more mailbox locations as needed
}

-- Available mailbox models
Config.MailboxModels = {
    "prop_letterbox_01",  
    "prop_letterbox_02",  
    "prop_letterbox_03",  
    "prop_letterbox_04",    
}

-- Cooldown Settings
Config.Cooldown = {
    enabled = true,                 -- Enable/disable cooldown
    duration = 30,                  -- Cooldown duration in minutes
}

-- Police Settings
Config.Police = {
    alertChance = 35,               -- Chance to alert police (percentage)
    requiredCops = 0,               -- Minimum cops required for robbery to be available
}

-- Reward Settings
Config.Rewards = {
    minItems = 1,                   -- Minimum items per parcel
    maxItems = 3,                   -- Maximum items per parcel
    
    -- Items that can be found in parcels
    parcelItems = {
        { item = "phone", chance = 30, min = 1, max = 1 },
        { item = "rolling_paper", chance = 70, min = 1, max = 3 },
        { item = "rolex", chance = 10, min = 1, max = 1 },
        { item = "goldchain", chance = 20, min = 1, max = 2 },
        { item = "diamond_ring", chance = 5, min = 1, max = 1 },
        { item = "cryptostick", chance = 5, min = 1, max = 1 },
        { item = "10kgoldchain", chance = 15, min = 1, max = 1 },
        { item = "cash", chance = 80, min = 50, max = 500 }
        -- Add more items as needed
    },
    
    -- Ensure at least one item if nothing was received
    fallbackReward = {
        type = "cash",              -- Type of fallback reward (cash/item)
        min = 10,                   -- Minimum amount
        max = 100,                  -- Maximum amount
    }
}

-- Animation Settings
Config.Animations = {
    dict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@",
    anim = "machinic_loop_mechandplayer",
    flags = 49,
}

-- Notification Messages
Config.Messages = {
    alreadySearched = "This mailbox has already been searched.",
    cooldownActive = "This mailbox was recently searched. Try again in %s minutes.",
    receivedParcel = "You found a suspicious parcel!",
    parcelOpened = "You opened the parcel and found: %s",
    fallbackReward = "You found $%s in the parcel!",
    notEnoughCops = "There aren't enough police in the city...",
    searchingMailbox = "Searching mailbox...",
}