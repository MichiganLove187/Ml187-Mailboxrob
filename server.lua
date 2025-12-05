local QBCore = exports['qb-core']:GetCoreObject()

RegisterNetEvent('ml187-mailboxrob:server:giveParcel')
AddEventHandler('ml187-mailboxrob:server:giveParcel', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if Player then
        Player.Functions.AddItem("parcel", 1)
        TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items["parcel"], "add")
        TriggerClientEvent('QBCore:Notify', src, Config.Messages.receivedParcel, "success")
    end
end)

RegisterNetEvent('ml187-mailboxrob:server:openParcel')
AddEventHandler('ml187-mailboxrob:server:openParcel', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if Player then
        if Player.Functions.RemoveItem("parcel", 1) then
            TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items["parcel"], "remove")
            
            local itemCount = math.random(Config.Rewards.minItems, Config.Rewards.maxItems)
            local receivedItems = {}
            
            for i = 1, itemCount do
                for _, itemData in pairs(Config.Rewards.parcelItems) do
                    if math.random(1, 100) <= itemData.chance then
                        local amount = math.random(itemData.min, itemData.max)
                        
                        if itemData.item == "cash" then
                            Player.Functions.AddMoney("cash", amount)
                            table.insert(receivedItems, "$" .. amount)
                        else
                            Player.Functions.AddItem(itemData.item, amount)
                            TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[itemData.item], "add")
                            table.insert(receivedItems, QBCore.Shared.Items[itemData.item].label .. " x" .. amount)
                        end
                    end
                end
            end
            
            if #receivedItems == 0 then
                local amount = math.random(Config.Rewards.fallbackReward.min, Config.Rewards.fallbackReward.max)
                
                if Config.Rewards.fallbackReward.type == "cash" then
                    Player.Functions.AddMoney("cash", amount)
                    TriggerClientEvent('QBCore:Notify', src, string.format(Config.Messages.fallbackReward, amount), "success")
                else
                    Player.Functions.AddItem(Config.Rewards.fallbackReward.type, amount)
                    TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[Config.Rewards.fallbackReward.type], "add")
                end
            else
                TriggerClientEvent('QBCore:Notify', src, string.format(Config.Messages.parcelOpened, table.concat(receivedItems, ", ")), "success")
            end
        end
    end
end)

QBCore.Functions.CreateUseableItem("parcel", function(source)
    TriggerClientEvent('ml187-mailboxrob:client:useParcel', source)
end)