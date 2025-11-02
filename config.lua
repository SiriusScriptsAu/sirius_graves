Config = {}

Config.Framework = 'qb' -- Options r 'qb' or 'esx' | If you are QBOX use 'qb'

-- Shovel item required for digging
Config.RequiredItem = 'shovel'

Config.SkillCheck = {
    enabled = true,
    difficulty = { 'easy' }, -- Options r 'easy', 'medium', 'hard'
    inputs = 2,
    timeout = 3000,
}

Config.DiggingAnimation = {
    dict = 'amb@world_human_gardener_plant@male@base',
    anim = 'base',
    flags = 49, -- 49 = loop animation
    duration = 3500,
}

Config.ProgressBar = {
    duration = 8000,
    label = 'Digging Grave...',
    useWhileDead = false,
    canCancel = false,
    disable = {
        move = true,
        car = true,
        mouse = false,
        combat = true,
    },
}

Config.LootPool = {
    {
        item = 'weed_bud',
        minAmount = 1,
        maxAmount = 4,
        chance = 25,
    },
    {
        item = 'plastic',
        minAmount = 1,
        maxAmount = 15,
        chance = 45,
    },
    {
        item = 'aluminium',
        minAmount = 1,
        maxAmount = 15,
        chance = 45,
    },
    {
        item = 'money',
        minAmount = 1,
        maxAmount = 5000,
        chance = 15,
    },
    {
        item = 'black_money',
        minAmount = 1,
        maxAmount = 10000,
        chance = 15,
    },
}

-- Grave locations
Config.GraveLocations = {
    {
        coords = vector3(-1729.04, -232.72, 54.33),
        heading = 150.0,
        radius = 1.5,
        blip = {
            enabled = false,
            sprite = 466,
            color = 1,
            scale = 0.8,
            label = 'Grave Digging Site',
        },
    },
    {
        coords = vector3(-1731.30, -232.84, 54.25),
        heading = 150.0,
        radius = 1.5,
        blip = {
            enabled = false,
            sprite = 466,
            color = 1,
            scale = 0.8,
            label = 'Grave Digging Site',
        },
    },
    {
        coords = vector3(-1733.85, -232.54, 54.11),
        heading = 150.0,
        radius = 1.5,
        blip = {
            enabled = false,
            sprite = 466,
            color = 1,
            scale = 0.8,
            label = 'Grave Digging Site',
        },
    },
    {
        coords = vector3(-1722.17, -232.99, 54.34),
        heading = 150.0,
        radius = 1.5,
        blip = {
            enabled = false,
            sprite = 466,
            color = 1,
            scale = 0.8,
            label = 'Grave Digging Site',
        },
    },
    {
        coords = vector3(-1719.38, -233.35, 54.36),
        heading = 150.0,
        radius = 1.5,
        blip = {
            enabled = false,
            sprite = 466,
            color = 1,
            scale = 0.8,
            label = 'Grave Digging Site',
        },
    },
    {
        coords = vector3(-1714.90, -233.36, 54.46),
        heading = 150.0,
        radius = 1.5,
        blip = {
            enabled = false,
            sprite = 466,
            color = 1,
            scale = 0.8,
            label = 'Grave Digging Site',
        },
    },
    {
        coords = vector3(-1731.32, -224.12, 55.21),
        heading = 150.0,
        radius = 1.5,
        blip = {
            enabled = false,
            sprite = 466,
            color = 1,
            scale = 0.8,
            label = 'Grave Digging Site',
        },
    },
    {
        coords = vector3(-1726.95, -224.38, 55.33),
        heading = 150.0,
        radius = 1.5,
        blip = {
            enabled = false,
            sprite = 466,
            color = 1,
            scale = 0.8,
            label = 'Grave Digging Site',
        },
    },
    {
        coords = vector3(-1721.99, -224.48, 55.38),
        heading = 150.0,
        radius = 1.5,
        blip = {
            enabled = false,
            sprite = 466,
            color = 1,
            scale = 0.8,
            label = 'Grave Digging Site',
        },
    },
    {
        coords = vector3(-1719.28, -224.75, 55.38),
        heading = 150.0,
        radius = 1.5,
        blip = {
            enabled = false,
            sprite = 466,
            color = 1,
            scale = 0.8,
            label = 'Grave Digging Site',
        },
    },
    {
        coords = vector3(-1710.34, -225.41, 55.37),
        heading = 150.0,
        radius = 1.5,
        blip = {
            enabled = false,
            sprite = 466,
            color = 1,
            scale = 0.8,
            label = 'Grave Digging Site',
        },
    },
}

Config.Cooldown = {
    enabled = true,
    time = 10,
}

-- Anti-exploit configuration
Config.AntiExploit = {
    enabled = false,
    banDuration = 315360000, -- 10 years
    banReason = 'Grave Digging Exploit',
    checkInterval = 1000,
}

Config.DiscordWebhook = {
    enabled = true,
    url = 'YOUR_WEBHOOK_HERE',
    botName = 'Grave Digging Logs',
    botAvatar = '', -- Leave blank if you don't want an avatar
    color = 15158332, -- Red
    successColor = 3066993, -- Green
}

