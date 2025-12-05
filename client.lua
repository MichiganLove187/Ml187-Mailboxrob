local QBCore = exports['qb-core']:GetCoreObject()
local mailboxes = {}
local debug = false -- Set to true to show debug prints
local currentMailbox = nil
local showingInteraction = false

local function DebugPrint(msg)
    if debug then
        print("[ML187Mailbox Debug] " .. msg)
    end
end

Citizen.CreateThread(function()
    DebugPrint("Initializing mailboxes...")
    for i = 1, #Config.Mailboxes do
        mailboxes[i] = {
            coords = Config.Mailboxes[i].coords,
            model = Config.Mailboxes[i].model,
            heading = Config.Mailboxes[i].heading,
            searched = false,
            cooldown = 0,
            entity = nil
        }
    end
    
    SpawnMailboxes()
    
    -- Setup Press E interaction if not using target
    if not Config.UseTarget then
        SetupPressEInteraction()
    end
end)

function SpawnMailboxes()
    DebugPrint("Spawning mailbox objects...")
    for i = 1, #mailboxes do
        local model = GetHashKey(mailboxes[i].model)
        DebugPrint("Loading model: " .. mailboxes[i].model .. " (hash: " .. model .. ")")
        
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(10)
        end
        
        local coords = mailboxes[i].coords
        DebugPrint("Creating object at: " .. coords.x .. ", " .. coords.y .. ", " .. coords.z)
        
        local obj = CreateObject(model, coords.x, coords.y, coords.z - 1.0, false, false, false)
        SetEntityHeading(obj, mailboxes[i].heading)
        FreezeEntityPosition(obj, true)
        SetEntityAsMissionEntity(obj, true, true)
        
        mailboxes[i].entity = obj
        DebugPrint("Mailbox " .. i .. " spawned with entity ID: " .. obj)
        
        -- Add target if configured
        if Config.UseTarget then
            AddMailboxTarget(i, obj)
        end
    end
    
    Wait(1000)
    DebugPrint("Mailbox spawning complete")
end

function AddMailboxTarget(mailboxId, entity)
    if not exports['qb-target'] then
        DebugPrint("WARNING: qb-target not found, falling back to Press E")
        return
    end
    
    DebugPrint("Adding target for mailbox " .. mailboxId .. " (entity: " .. entity .. ")")
    
    exports['qb-target']:AddTargetEntity(entity, {
        options = {
            {
                icon = "fas fa-search",
                label = "Search Mailbox",
                canInteract = function()
                    return not mailboxes[mailboxId].searched
                end,
                action = function()
                    DebugPrint("Target action triggered for mailbox " .. mailboxId)
                    SearchMailbox(mailboxId)
                end,
            }
        },
        distance = 2.5
    })
end

function SetupPressEInteraction()
    DebugPrint("Setting up Press [E] interaction system")
    
    Citizen.CreateThread(function()
        while true do
            local wait = 1000
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local foundMailbox = false
            
            for i = 1, #mailboxes do
                if mailboxes[i].entity and DoesEntityExist(mailboxes[i].entity) then
                    local mailboxCoords = GetEntityCoords(mailboxes[i].entity)
                    local distance = #(playerCoords - mailboxCoords)
                    
                    if distance < 2.0 then
                        foundMailbox = i
                        wait = 0
                        
                        if not mailboxes[i].searched then
                            if not showingInteraction then
                                showingInteraction = true
                                exports['qb-core']:DrawText("[E] Search Mailbox", "left")
                            end
                            
                            if IsControlJustReleased(0, 38) then -- E key
                                SearchMailbox(i)
                                exports['qb-core']:HideText()
                                showingInteraction = false
                                Wait(500) -- Prevent double trigger
                            end
                        end
                        break
                    end
                end
            end
            
            if not foundMailbox and showingInteraction then
                exports['qb-core']:HideText()
                showingInteraction = false
            end
            
            Wait(wait)
        end
    end)
end

function SearchMailbox(mailboxId)
    DebugPrint("Starting search process for mailbox ID: " .. mailboxId)
    
    if not mailboxes[mailboxId] then
        DebugPrint("ERROR: Invalid mailbox ID")
        return
    end
    
    local mailbox = mailboxes[mailboxId]
    
    if mailbox.searched then
        QBCore.Functions.Notify(Config.Messages.alreadySearched, "error")
        DebugPrint("Mailbox already searched")
        return
    end
    
    if Config.Cooldown.enabled and mailbox.cooldown > GetGameTimer() then
        local timeLeft = math.ceil((mailbox.cooldown - GetGameTimer()) / 1000 / 60)
        QBCore.Functions.Notify(string.format(Config.Messages.cooldownActive, timeLeft), "error")
        DebugPrint("Mailbox on cooldown: " .. timeLeft .. " minutes left")
        return
    end
    
    -- Start search animation
    DebugPrint("Starting search animation")
    QBCore.Functions.Notify(Config.Messages.searchingMailbox, "primary")
    TaskStartScenarioInPlace(PlayerPedId(), "PROP_HUMAN_BUM_BIN", 0, true)
    
    -- Simple progress bar (you can replace with your preferred progress system)
    local progressTime = 3000 -- 3 seconds
    local startTime = GetGameTimer()
    
    while GetGameTimer() - startTime < progressTime do
        Wait(0)
    end
    
    ClearPedTasks(PlayerPedId())
    
    -- Mark as searched and set cooldown
    mailboxes[mailboxId].searched = true
    
    if Config.Cooldown.enabled then
        mailboxes[mailboxId].cooldown = GetGameTimer() + (Config.Cooldown.duration * 60 * 1000)
    end
    
    -- Give parcel
    DebugPrint("Search successful, giving parcel")
    TriggerServerEvent('ml187-mailboxrob:server:giveParcel')
    
    -- Reset searched status after cooldown (for visual only, cooldown still applies)
    if Config.Cooldown.enabled then
        Citizen.SetTimeout(Config.Cooldown.duration * 60 * 1000, function()
            mailboxes[mailboxId].searched = false
        end)
    end
end

-- Test command
RegisterCommand('mailboxtest', function(source, args)
    local id = tonumber(args[1]) or 1
    DebugPrint("Test command triggered for mailbox " .. id)
    SearchMailbox(id)
end)

-- Clean up on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        if showingInteraction then
            exports['qb-core']:HideText()
        end
    end
end)

RegisterNetEvent('ml187-mailboxrob:client:useParcel')
AddEventHandler('ml187-mailboxrob:client:useParcel', function()
    DebugPrint("Using parcel item")
    TriggerServerEvent('ml187-mailboxrob:server:openParcel')
end)