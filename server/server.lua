local PlayerTokens = {}
local GraveCooldowns = {}

Framework.CreateCallback('sirius_graves:getToken', function(source, cb)
    local Player = Framework.GetPlayer(source)
    if not Player then
        cb(nil)
        return
    end

    local license = Framework.GetPlayerLicense(Player)
    local token = GenerateSecureToken(source, license)
    PlayerTokens[source] = {
        token = token,
        license = license,
        citizenid = Framework.GetPlayerCitizenId(Player),
        name = Framework.GetPlayerName(Player),
        timestamp = os.time(),
    }

    cb(token)
end)

RegisterNetEvent('sirius_graves:getToken', function()
    local src = source
    local Player = Framework.GetPlayer(src)
    if not Player then
        return
    end

    local license = Framework.GetPlayerLicense(Player)
    local token = GenerateSecureToken(src, license)
    PlayerTokens[src] = {
        token = token,
        license = license,
        citizenid = Framework.GetPlayerCitizenId(Player),
        name = Framework.GetPlayerName(Player),
        timestamp = os.time(),
    }

    TriggerClientEvent('sirius_graves:receiveToken', src, token)
end)

function GenerateSecureToken(source, license)
    local random = math.random(100000, 999999)
    local timestamp = os.time()
    local combined = tostring(source) .. license .. tostring(timestamp) .. tostring(random)
    local hash = 5381
    for i = 1, #combined do
        local char = string.byte(combined, i)
        hash = ((hash * 33) + char) % 2147483647
    end
    return tostring(math.abs(hash)) .. tostring(random)
end

function ValidateToken(source, providedToken)
    if not Config.AntiExploit.enabled then
        return true
    end

    if not providedToken or providedToken == nil then
        return false
    end

    local playerData = PlayerTokens[source]
    if not playerData then
        return false
    end

    if playerData.token ~= providedToken then
        return false
    end

    if os.time() - playerData.timestamp > 86400 then
        return false
    end

    return true
end

function BanPlayer(source, reason)
    local Player = Framework.GetPlayer(source)
    if not Player then
        return
    end

    local banReason = Config.AntiExploit.banReason .. ' - ' .. reason
    local playerName = Framework.GetPlayerName(Player)
    local license = Framework.GetPlayerLicense(Player)

    local banData = {
        license = license,
        identifier = license,
        liveid = license or 'none',
        xblid = license or 'none',
        discord = GetIdentifiers(source, 'discord'),
        playerip = GetPlayerEP(source) or '0.0.0.0',
        playername = playerName,
        reason = banReason,
        expire = os.time() + Config.AntiExploit.banDuration,
        timestamp = os.time(),
    }

    local success, err = pcall(function()
        MySQL.insert('INSERT INTO bans (license, identifier, liveid, xblid, discord, playerip, playername, reason, expire, timestamp) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)', {
            banData.license,
            banData.identifier,
            banData.liveid,
            banData.xblid,
            banData.discord,
            banData.playerip,
            banData.playername,
            banData.reason,
            banData.expire,
            banData.timestamp,
        })
    end)

    if not success then
        print('[GRAVE DIGGING] Failed to insert ban: ' .. tostring(err))
        print('[GRAVE DIGGING] Attempting alternative ban method...')
        
        local altSuccess = pcall(function()
            MySQL.insert('INSERT INTO bans (license, playername, reason, expire) VALUES (?, ?, ?, ?)', {
                banData.license,
                banData.playername,
                banData.reason,
                banData.expire,
            })
        end)
        
        if not altSuccess then
            print('[GRAVE DIGGING] Alternative ban method also failed. Player will still be kicked.')
        end
    end

    DropPlayer(source, banReason)

    SendDiscordLog('BAN', 'Player Banned', {
        {
            name = 'Player',
            value = playerName,
            inline = true,
        },
        {
            name = 'License',
            value = license,
            inline = true,
        },
        {
            name = 'Reason',
            value = banReason,
            inline = false,
        },
        {
            name = 'Expires',
            value = os.date('%Y-%m-%d %H:%M:%S', os.time() + Config.AntiExploit.banDuration),
            inline = true,
        },
    }, Config.DiscordWebhook.color)
end

function GetIdentifiers(source, type)
    local identifiers = {}
    local numIds = GetNumPlayerIdentifiers(source)
    for i = 0, numIds - 1 do
        local id = GetPlayerIdentifier(source, i)
        if string.find(id, type .. ':') then
            return string.gsub(id, type .. ':', '')
        end
    end
    return 'none'
end

function LogExploit(source, exploitType, details)
    local Player = Framework.GetPlayer(source)
    if not Player then
        return
    end

    local logData = {
        playerName = Framework.GetPlayerName(Player),
        license = Framework.GetPlayerLicense(Player),
        citizenid = Framework.GetPlayerCitizenId(Player),
        steam = GetIdentifiers(source, 'steam'),
        discord = GetIdentifiers(source, 'discord'),
        ip = GetPlayerEP(source),
        exploitType = exploitType,
        details = details,
        timestamp = os.date('%Y-%m-%d %H:%M:%S', os.time()),
    }

    print(string.format('[GRAVE DIGGING EXPLOIT] %s (%s) - %s: %s', logData.playerName, logData.license, exploitType, details))

    SendDiscordLog('EXPLOIT', 'Exploit Detected', {
        {
            name = 'Player',
            value = logData.playerName,
            inline = true,
        },
        {
            name = 'License',
            value = logData.license,
            inline = true,
        },
        {
            name = 'CitizenID',
            value = logData.citizenid,
            inline = true,
        },
        {
            name = 'Steam',
            value = logData.steam or 'N/A',
            inline = true,
        },
        {
            name = 'Discord',
            value = logData.discord or 'N/A',
            inline = true,
        },
        {
            name = 'IP Address',
            value = logData.ip,
            inline = true,
        },
        {
            name = 'Exploit Type',
            value = exploitType,
            inline = false,
        },
        {
            name = 'Details',
            value = details,
            inline = false,
        },
        {
            name = 'Timestamp',
            value = logData.timestamp,
            inline = false,
        },
    }, Config.DiscordWebhook.color)
end

function ValidateGraveLocation(coords)
    for _, location in ipairs(Config.GraveLocations) do
        local distance = #(coords - location.coords)
        if distance <= location.radius then
            return true
        end
    end
    return false
end

function IsGraveOnCooldownServer(graveId)
    if not Config.Cooldown.enabled then
        return false
    end

    if GraveCooldowns[graveId] then
        local timeSince = os.time() - GraveCooldowns[graveId]
        return timeSince < Config.Cooldown.time
    end
    return false
end

function GenerateLoot()
    local loot = {}
    
    for _, item in ipairs(Config.LootPool) do
        local chance = math.random(1, 100)
        if chance <= item.chance then
            local amount = math.random(item.minAmount, item.maxAmount)
            local itemLabel = item.item
            
            -- Try to get item label from inventory system
            if Config.Framework == 'qb' then
                local itemData = exports.ox_inventory:Items(item.item)
                if itemData then
                    itemLabel = itemData.label or item.item
                end
            elseif Config.Framework == 'esx' then
                -- ESX item labels are typically handled differently
                itemLabel = item.item
            end
            
            table.insert(loot, {
                item = item.item,
                amount = amount,
                label = itemLabel,
            })
        end
    end

    return loot
end

RegisterNetEvent('sirius_graves:digGrave', function(graveId, coords, token)
    local src = source
    local Player = Framework.GetPlayer(src)

    if not Player then
        return
    end

    if not ValidateToken(src, token) then
        if Config.AntiExploit.enabled then
            local playerData = PlayerTokens[src]
            if not playerData and Player then
                local license = Framework.GetPlayerLicense(Player)
                local newToken = GenerateSecureToken(src, license)
                PlayerTokens[src] = {
                    token = newToken,
                    license = license,
                    citizenid = Framework.GetPlayerCitizenId(Player),
                    name = Framework.GetPlayerName(Player),
                    timestamp = os.time(),
                }
                TriggerClientEvent('sirius_graves:receiveToken', src, newToken)
            end
            TriggerClientEvent('sirius_graves:exploitDetected', src)
        end
        return
    end

    if not ValidateGraveLocation(coords) then
        LogExploit(src, 'Invalid location', 'Player attempted to dig at invalid coordinates: ' .. tostring(coords))
        BanPlayer(src, 'Invalid location')
        return
    end

    local hasShovel = Framework.GetItemCount(src, Config.RequiredItem)
    if not hasShovel or hasShovel < 1 then
        LogExploit(src, 'No shovel', 'Player attempted to dig without required item')
        TriggerClientEvent('sirius_graves:exploitDetected', src)
        return
    end

    if IsGraveOnCooldownServer(graveId) then
        TriggerClientEvent('sirius_graves:exploitDetected', src)
        return
    end

    GraveCooldowns[graveId] = os.time()

    local loot = GenerateLoot()

    for _, item in ipairs(loot) do
        Framework.AddItem(src, item.item, item.amount)
    end

    TriggerClientEvent('sirius_graves:receiveLoot', src, loot)

    SendDiscordLog('SUCCESS', 'Grave Digging', {
        {
            name = 'Player',
            value = Framework.GetPlayerName(Player),
            inline = true,
        },
        {
            name = 'License',
            value = Framework.GetPlayerLicense(Player),
            inline = true,
        },
        {
            name = 'Location',
            value = string.format('Grave #%d (%.2f, %.2f, %.2f)', graveId, coords.x, coords.y, coords.z),
            inline = false,
        },
        {
            name = 'Loot Received',
            value = #loot > 0 and (
                function()
                    local lootList = {}
                    for _, item in ipairs(loot) do
                        table.insert(lootList, item.amount .. 'x ' .. item.label)
                    end
                    return table.concat(lootList, ', ')
                end
            )() or 'Nothing',
            inline = false,
        },
    }, Config.DiscordWebhook.successColor)
end)

function SendDiscordLog(type, title, fields, color)
    if not Config.DiscordWebhook.enabled or Config.DiscordWebhook.url == '' then
        return
    end

    local embed = {
        {
            ['title'] = title,
            ['type'] = 'rich',
            ['color'] = color or Config.DiscordWebhook.color,
            ['fields'] = fields,
            ['footer'] = {
                ['text'] = 'Grave Digging System • ' .. os.date('%Y-%m-%d %H:%M:%S'),
            },
            ['timestamp'] = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        },
    }

    PerformHttpRequest(Config.DiscordWebhook.url, function(err, text, headers) end, 'POST', json.encode({
        username = Config.DiscordWebhook.botName,
        avatar_url = Config.DiscordWebhook.botAvatar,
        embeds = embed,
    }), {
        ['Content-Type'] = 'application/json',
    })
end

AddEventHandler('playerDropped', function()
    local src = source
    PlayerTokens[src] = nil
end)

CreateThread(function()
    while true do
        Wait(Config.AntiExploit.checkInterval)
        
        for src, tokenData in pairs(PlayerTokens) do
            local Player = Framework.GetPlayer(src)
            if not Player then
                PlayerTokens[src] = nil
            elseif os.time() - tokenData.timestamp > 3600 then
                local license = Framework.GetPlayerLicense(Player)
                local newToken = GenerateSecureToken(src, license)
                PlayerTokens[src].token = newToken
                PlayerTokens[src].timestamp = os.time()
                TriggerClientEvent('sirius_graves:receiveToken', src, newToken)
            end
        end
    end
end)
