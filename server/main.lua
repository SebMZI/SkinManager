RegisterNetEvent("smzi_skinmanager:server:saveSkin", function(skin)
    assert(type(skin) == "table", "SaveSkin - skin must be a table!")
    assert(next(skin), "SaveSkin - skin is empty!")

    local _source <const> = source
end)

function SaveSkin(src, skin)
    assert(math.type(src) == "integer", "SaveSkin - Source must be an integer")
    assert(type(skin) == "table", "SaveSkin - skin must be a table")
    assert(next(skin), "SaveSkin - skin is empty")

    if GetResourceState('es_extended') == 'started' then
        local ESX <const> = exports["es_extended"]:getSharedObject()
        local xPlayer <const> = ESX.GetPlayerFromId(src)
        local identifier <const> = xPlayer.getIdentifier()

        MySQL.update("UPDATE `users` SET `skin` = ? WHERE `identifier` = ?", {
            json.encode(skin), identifier
        }, function(affectedRow)
            if affectedRow then 
                sendDebugMessage("debug", "Skin correctly updated")
            end
        end)
        return
    elseif GetResourceState('qbcore') == 'started' then
        local QBCore <const> = exports['qb-core']:GetCoreObject()
        local player <const> =  QBCore.Functions.GetPlayer(src)
        local citizenId <const> = player.citizenid

        MySQL.update("UPDATE `playerskins` SET `skin` = ? WHERE `citizenid` = ?", {
            json.encode(skin), citizenId
        }, function(affectedRow)
            if affectedRow then 
                sendDebugMessage("debug", "Skin correctly updated")
            end
        end)

        return
    end

    MySQL.update("UPDATE `users` SET `skin` = ? WHERE `source` = ?", {
        json.encode(skin), src
    }, function(affectedRow)
        if affectedRow then 
            sendDebugMessage("debug", "Skin correctly updated")
        end
    end)
end

