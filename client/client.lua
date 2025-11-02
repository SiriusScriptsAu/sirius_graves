local PlayerData = {}
local isDigging = false
local dugGraves = {}
local token = nil

RegisterNetEvent(Framework.PlayerLoadedEvent, function()
    PlayerData = Framework.GetPlayerData()
    if Config.AntiExploit.enabled then
        TriggerServerEvent('sirius_graves:getToken')
    end
end)

RegisterNetEvent(Framework.PlayerUnloadEvent, function()
    PlayerData = {}
end)

if Config.Framework == 'esx' then
    RegisterNetEvent('esx:setPlayerData', function(val)
        PlayerData = val
    end)
elseif Config.Framework == 'qb' then
    RegisterNetEvent('QBCore:Player:SetPlayerData', function(val)
        PlayerData = val
    end)
end

RegisterNetEvent('sirius_graves:receiveToken', function(serverToken)
    token = serverToken
end)

CreateThread(function()
    for i, location in ipairs(Config.GraveLocations) do
        if location.blip and location.blip.enabled then
            local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
            SetBlipSprite(blip, location.blip.sprite)
            SetBlipColour(blip, location.blip.color)
            SetBlipScale(blip, location.blip.scale)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(location.blip.label)
            EndTextCommandSetBlipName(blip)
        end

        exports.ox_target:addSphereZone({
            coords = location.coords,
            radius = location.radius,
            debug = false,
            options = {
                {
                    name = 'gravedig_' .. i,
                    icon = 'fas fa-shovel',
                    label = 'Dig Grave',
                    onSelect = function()
                        if not isDigging then
                            AttemptDigGrave(i, location)
                        end
                    end,
                    canInteract = function()
                        return not isDigging and not IsGraveOnCooldown(i)
                    end,
                },
            },
        })
    end
end)

function IsGraveOnCooldown(graveId)
    if not Config.Cooldown.enabled then
        return false
    end
    
    if dugGraves[graveId] then
        local timeSince = GetGameTimer() - dugGraves[graveId]
        return timeSince < (Config.Cooldown.time * 1000)
    end
    return false
end

function AttemptDigGrave(graveId, location)
    local hasShovel = Framework.HasItem(Config.RequiredItem, 1)
    
    if not hasShovel then
        lib.notify({
            title = 'Grave Digging',
            description = 'You need a shovel to dig graves!',
            type = 'error',
        })
        return
    end

    if IsGraveOnCooldown(graveId) then
        local remainingTime = math.ceil((Config.Cooldown.time * 1000 - (GetGameTimer() - dugGraves[graveId])) / 1000)
        lib.notify({
            title = 'Grave Digging',
            description = 'This grave was recently dug. Wait ' .. remainingTime .. ' seconds.',
            type = 'error',
        })
        return
    end

    isDigging = true

    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    TaskTurnPedToFaceCoord(playerPed, location.coords.x, location.coords.y, location.coords.z, 2000)

    Wait(2000)

    if Config.SkillCheck.enabled then
        local success = lib.skillCheck(Config.SkillCheck.difficulty)
        
        if not success then
            isDigging = false
            lib.notify({
                title = 'Grave Digging',
                description = 'You failed the skill check!',
                type = 'error',
            })
            return
        end
    end

    local animDict = Config.DiggingAnimation.dict
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Wait(100)
    end

    TaskPlayAnim(playerPed, animDict, Config.DiggingAnimation.anim, 8.0, -8.0, -1, Config.DiggingAnimation.flags, 0, false, false, false)

    if lib.progressBar({
        duration = Config.ProgressBar.duration,
        label = Config.ProgressBar.label,
        useWhileDead = Config.ProgressBar.useWhileDead,
        canCancel = Config.ProgressBar.canCancel,
        disable = Config.ProgressBar.disable,
    }) then
        StopAnimTask(playerPed, animDict, Config.DiggingAnimation.anim, 1.0)
        RemoveAnimDict(animDict)

        if Config.AntiExploit.enabled and token then
            TriggerServerEvent('sirius_graves:digGrave', graveId, location.coords, token)
        else
            TriggerServerEvent('sirius_graves:digGrave', graveId, location.coords, token or nil)
        end

        dugGraves[graveId] = GetGameTimer()
    else
        StopAnimTask(playerPed, animDict, Config.DiggingAnimation.anim, 1.0)
        RemoveAnimDict(animDict)
        lib.notify({
            title = 'Grave Digging',
            description = 'Digging cancelled!',
            type = 'error',
        })
    end

    isDigging = false
end

RegisterNetEvent('sirius_graves:receiveLoot', function(loot)
    if loot and #loot > 0 then
        local lootText = 'You found: '
        for i, item in ipairs(loot) do
            if i > 1 then
                lootText = lootText .. ', '
            end
            lootText = lootText .. item.amount .. 'x ' .. item.label
        end
        lib.notify({
            title = 'Grave Digging',
            description = lootText,
            type = 'success',
        })
    else
        lib.notify({
            title = 'Grave Digging',
            description = 'You found nothing in this grave.',
            type = 'info',
        })
    end
end)

RegisterNetEvent('sirius_graves:exploitDetected', function()
    lib.notify({
        title = 'System',
        description = 'Invalid request detected.',
        type = 'error',
    })
end)

AddEventHandler('onResourceStop', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then
        return
    end
    
    for i = 1, #Config.GraveLocations do
        exports.ox_target:removeZone('gravedig_' .. i)
    end
end)
