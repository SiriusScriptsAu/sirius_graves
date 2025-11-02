Framework = {}

if Config.Framework == 'esx' then
    ESX = nil
    
    CreateThread(function()
        if GetResourceState('es_extended') == 'started' then
            ESX = exports['es_extended']:getSharedObject()
        else
            while ESX == nil do
                TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
                Wait(100)
            end
        end
    end)

    Framework.GetPlayerData = function()
        if ESX then
            return ESX.GetPlayerData()
        end
        return {}
    end

    Framework.GetPlayer = function(source)
        if ESX then
            return ESX.GetPlayerFromId(source)
        end
        return nil
    end

    Framework.HasItem = function(itemName, count)
        count = count or 1
        if not ESX then return false end
        
        local playerData = ESX.GetPlayerData()
        if playerData and playerData.inventory then
            for _, item in ipairs(playerData.inventory) do
                if item.name == itemName and item.count >= count then
                    return true
                end
            end
        end
        return false
    end

    Framework.AddItem = function(source, itemName, amount, metadata)
        if not ESX then return false end
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return false end
        
        if itemName == 'money' then
            xPlayer.addMoney(amount)
            return true
        elseif itemName == 'black_money' then
            xPlayer.addAccountMoney('black_money', amount)
            return true
        else
            xPlayer.addInventoryItem(itemName, amount)
            return true
        end
    end

    Framework.GetItemCount = function(source, itemName)
        if not ESX then return 0 end
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return 0 end
        
        if itemName == 'money' then
            return xPlayer.getMoney()
        elseif itemName == 'black_money' then
            return xPlayer.getAccount('black_money').money
        else
            local item = xPlayer.getInventoryItem(itemName)
            return item and item.count or 0
        end
    end

    Framework.GetPlayerIdentifier = function(xPlayer)
        return xPlayer.identifier
    end

    Framework.GetPlayerName = function(xPlayer)
        return xPlayer.getName()
    end

    Framework.GetPlayerLicense = function(xPlayer)
        return xPlayer.identifier
    end

    Framework.GetPlayerCitizenId = function(xPlayer)
        -- ESX doesn't have citizenid by default, use identifier as fallback
        return xPlayer.identifier
    end

    Framework.CreateCallback = function(name, callback)
        if ESX then
            ESX.RegisterServerCallback(name, callback)
        end
    end

    Framework.PlayerLoadedEvent = 'esx:playerLoaded'
    Framework.PlayerUnloadEvent = 'esx:playerDropped'

elseif Config.Framework == 'qb' then
    local QBCore = exports['qb-core']:GetCoreObject()

    Framework.GetPlayerData = function()
        return QBCore.Functions.GetPlayerData()
    end

    Framework.GetPlayer = function(source)
        return QBCore.Functions.GetPlayer(source)
    end

    Framework.HasItem = function(itemName, count)
        count = count or 1
        return exports.ox_inventory:Search('count', itemName) >= count
    end

    Framework.AddItem = function(source, itemName, amount, metadata)
        return exports.ox_inventory:AddItem(source, itemName, amount, metadata)
    end

    Framework.GetItemCount = function(source, itemName)
        return exports.ox_inventory:GetItemCount(source, itemName)
    end

    Framework.GetPlayerIdentifier = function(Player)
        return Player.PlayerData.license
    end

    Framework.GetPlayerName = function(Player)
        return Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname
    end

    Framework.GetPlayerLicense = function(Player)
        return Player.PlayerData.license
    end

    Framework.GetPlayerCitizenId = function(Player)
        return Player.PlayerData.citizenid
    end

    Framework.CreateCallback = function(name, callback)
        QBCore.Functions.CreateCallback(name, callback)
    end

    Framework.PlayerLoadedEvent = 'QBCore:Client:OnPlayerLoaded'
    Framework.PlayerUnloadEvent = 'QBCore:Client:OnPlayerUnload'
else
    error('[GRAVE DIGGING] Invalid framework specified in config. Use "esx" or "qb"')
end

