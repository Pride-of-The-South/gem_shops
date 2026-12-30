-- =============================================================================
-- gem_shops :: Client Peds, Blips, gem_interaction Prompts & EWE-Style NUI
-- =============================================================================

local shopBlips     = {} -- [shopId] = blipHandle
local streamedShops = {} -- [shopId] = { ped = handle, gemId = id }
local openShopId    = nil
local playerJob     = nil
local checkoutSeq   = 0
local pendingChecks = {}

local function notify(msg, kind)
    if GetResourceState('ewe-ui') == 'started' then
        local ok = pcall(function()
            exports['ewe-ui']:Notify({
                title    = 'Shop',
                message  = tostring(msg):gsub('~[a-zA-Z]~', ''),
                type     = kind or 'info',
                duration = 3200,
            })
        end)
        if ok then return end
    end
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(tostring(msg))
    EndTextCommandThefeedPostTicker(false, true)
end

local function loadModel(mdl)
    if not mdl or not IsModelInCdimage(mdl) then return false end
    RequestModel(mdl)
    local cap = GetGameTimer() + 5000
    while not HasModelLoaded(mdl) and GetGameTimer() < cap do
        Wait(10)
    end
    return HasModelLoaded(mdl)
end

local function hashString(s)
    local h = 5381
    for i = 1, #s do
        h = ((h * 33) + string.byte(s, i)) % 2147483647
    end
    return h
end

local function matchesRequiredJob(req)
    if not req then return true end
    if not playerJob then return false end
    if type(req) == 'string' then
        return playerJob == req:lower()
    elseif type(req) == 'table' then
        for i = 1, #req do
            if tostring(req[i]):lower() == playerJob then return true end
        end
    end
    return false
end

local function isRobberyStoreBlocked(shop)
    if not shop or not shop.robberyStoreId then return false end
    if GetResourceState('gem_robbery') ~= 'started' then return false end
    local okC, closed = pcall(function() return exports.gem_robbery:IsStoreClosed(shop.robberyStoreId) end)
    if okC and closed == true then return true end
    local okA, active = pcall(function() return exports.gem_robbery:IsStoreRobberyActive(shop.robberyStoreId) end)
    if okA and active == true then return true end
    return false
end

-- =============================================================================
-- DIVERSE UNIFORMED FREEMODE RETAIL CLERK GENERATOR (DETERMINISTIC PER SHOP)
-- =============================================================================
local FATHERS      = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 42, 43, 44 }
local MOTHERS      = { 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 45 }
local MALE_HAIR    = { 1, 2, 3, 4, 6, 8, 9, 10, 11, 12, 14, 16, 18, 20, 21 }
local FEMALE_HAIR  = { 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 14, 15, 17, 18, 20 }
local HAIR_COLORS  = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 14, 15, 16, 17 }

local function applyRetailClerkAppearance(ped, shopId, uniformKey, isFemale)
    SetPedDefaultComponentVariation(ped)
    local seed = hashString(shopId)
    local father = FATHERS[(seed % #FATHERS) + 1]
    local mother = MOTHERS[(math.floor(seed / 7) % #MOTHERS) + 1]
    local shapeMix = isFemale and (0.2 + ((seed % 30) / 100.0)) or (0.55 + ((seed % 30) / 100.0))
    local skinMix  = ((seed % 97) / 97.0)
    SetPedHeadBlendData(ped, mother, father, 0, mother, father, 0, shapeMix, skinMix, 0.0, false)

    local hairList = isFemale and FEMALE_HAIR or MALE_HAIR
    local hairCol  = HAIR_COLORS[(math.floor(seed / 13) % #HAIR_COLORS) + 1]
    SetPedComponentVariation(ped, 2, hairList[(math.floor(seed / 3) % #hairList) + 1], 0, 0)
    SetPedHairColor(ped, hairCol, hairCol)
    SetPedEyeColor(ped, seed % 8)
    SetPedHeadOverlay(ped, 2, seed % 12, 0.85)
    SetPedHeadOverlayColor(ped, 2, 1, hairCol, hairCol)
    if not isFemale and (seed % 5) < 2 then
        SetPedHeadOverlay(ped, 1, seed % 10, 0.65)
        SetPedHeadOverlayColor(ped, 1, 1, hairCol, hairCol)
    end

    local uGroup = Config.RetailUniforms and Config.RetailUniforms[uniformKey]
    local uni = uGroup and (isFemale and uGroup.female or uGroup.male)
    if type(uni) == 'table' then
        if uni.arms  then SetPedComponentVariation(ped, 3,  uni.arms[1],  uni.arms[2]  or 0, 0) end
        if uni.pants then SetPedComponentVariation(ped, 4,  uni.pants[1], uni.pants[2] or 0, 0) end
        if uni.shoes then SetPedComponentVariation(ped, 6,  uni.shoes[1], uni.shoes[2] or 0, 0) end
        if uni.shirt then SetPedComponentVariation(ped, 8,  uni.shirt[1], uni.shirt[2] or 0, 0) end
        if uni.vest  then SetPedComponentVariation(ped, 9,  uni.vest[1],  uni.vest[2]  or 0, 0) end
        if uni.top   then SetPedComponentVariation(ped, 11, uni.top[1],   uni.top[2]   or 0, 0) end
    end
    ClearPedProp(ped, 0)
    ClearPedProp(ped, 1)
end

-- =============================================================================
-- MAP BLIPS (SKIPS 24/7 BLIPS WHEN gem_robbery IS OWNING DYNAMIC OPEN/CLOSED BLIPS)
-- =============================================================================
local function removeAllBlips()
    for id, b in pairs(shopBlips) do
        if b and DoesBlipExist(b) then RemoveBlip(b) end
        shopBlips[id] = nil
    end
end

local function refreshBlips()
    removeAllBlips()
    local robberyRunning = (GetResourceState('gem_robbery') == 'started')

    for shopId, shop in pairs(Config.Locations) do
        if shop.showBlip == true then
            -- Let gem_robbery own the 9 dynamic green/muted-grey 24/7 blips when running
            if not (robberyRunning and shop.robberyStoreId) then
                local blip = AddBlipForCoord(shop.coords.x, shop.coords.y, shop.coords.z)
                SetBlipSprite(blip, shop.blipSprite or 52)
                SetBlipDisplay(blip, 4)
                SetBlipScale(blip, shop.blipScale or 0.68)
                SetBlipColour(blip, shop.blipColor or 0)
                SetBlipAsShortRange(blip, true)
                BeginTextCommandSetBlipName('STRING')
                AddTextComponentSubstringPlayerName(shop.label or 'Shop')
                EndTextCommandSetBlipName(blip)
                shopBlips[shopId] = blip
            end
        end
    end
end

-- =============================================================================
-- STREAMED SHOP PEDS & gem_interaction PROMPTS
-- =============================================================================
local function despawnShop(shopId)
    local rt = streamedShops[shopId]
    if not rt then return end
    if rt.gemId and GetResourceState('gem_interaction') == 'started' then
        pcall(function() exports.gem_interaction:Remove(rt.gemId) end)
    end
    if rt.ped and rt.ped ~= 0 and DoesEntityExist(rt.ped) then
        DeleteEntity(rt.ped)
    end
    streamedShops[shopId] = nil
end

local function spawnShop(shopId, shop)
    local rt = { ped = 0, gemId = nil }
    streamedShops[shopId] = rt

    local robberyOwnsClerk = (shop.robberyStoreId ~= nil) and (GetResourceState('gem_robbery') == 'started')

    -- Spawn local clerk ped only if not owned by gem_robbery and shop has a ped
    if not robberyOwnsClerk and shop.ped ~= false then
        local isUniformed = (shop.ped == nil and shop.uniform ~= nil)
        local isFemale    = isUniformed and ((hashString(shopId) % 2) == 1)
        local mdl         = shop.ped or (isFemale and `mp_f_freemode_01` or `mp_m_freemode_01`)

        if loadModel(mdl) then
            local c = shop.coords
            local okG, gz = GetGroundZFor_3dCoord(c.x, c.y, c.z + 1.5, false)
            local spawnZ = (okG and math.abs(gz - c.z) <= 1.5) and gz or (c.z - 0.98)
            local ped = CreatePed(4, mdl, c.x, c.y, spawnZ, c.w or 0.0, false, false)
            if ped and ped ~= 0 and DoesEntityExist(ped) then
                if isUniformed then
                    applyRetailClerkAppearance(ped, shopId, shop.uniform, isFemale)
                end
                SetEntityAsMissionEntity(ped, true, true)
                SetEntityInvincible(ped, true)
                SetEntityProofs(ped, true, true, true, true, true, true, true, true)
                SetBlockingOfNonTemporaryEvents(ped, true)
                SetPedFleeAttributes(ped, 0, false)
                FreezeEntityPosition(ped, true)
                if shop.scenario then
                    TaskStartScenarioInPlace(ped, shop.scenario, 0, true)
                end
                rt.ped = ped
            end
            SetModelAsNoLongerNeeded(mdl)
        end
    end

    if GetResourceState('gem_interaction') ~= 'started' then return end

    local function canUseShop()
        if openShopId ~= nil then return false end
        local p = PlayerPedId()
        if IsPedInAnyVehicle(p, false) or IsEntityDead(p) then return false end
        -- When holding a weapon at a robbable 24/7, defer cleanly to gem_robbery's holdup prompts!
        if shop.robberyStoreId and GetSelectedPedWeapon(p) ~= `WEAPON_UNARMED` then
            return false
        end
        if not matchesRequiredJob(shop.requiredJob) then return false end
        if isRobberyStoreBlocked(shop) then return false end
        return true
    end

    local function onOpenShop()
        TriggerServerEvent('gem_shops:requestOpen', shopId)
    end

    if rt.ped ~= 0 and DoesEntityExist(rt.ped) then
        rt.gemId = exports.gem_interaction:AddBone(rt.ped, 'SKEL_Spine3', {
            viewDist     = 4.2,
            interactDist = 2.4,
            priority     = 3,
            requireLos   = true,
            label        = shop.targetLabel or 'Open Shop',
            canInteract  = canUseShop,
            onSelect     = onOpenShop,
        })
    else
        -- Shared clerk (gem_robbery) or ped-less counter: anchor cleanly at chest height on counter/clerk
        local c = shop.coords
        rt.gemId = exports.gem_interaction:AddPoint({
            coords       = vector3(c.x, c.y, c.z + 0.15),
            viewDist     = 4.2,
            interactDist = 2.5,
            priority     = 3,
            requireLos   = true,
            label        = shop.targetLabel or 'Open Shop',
            canInteract  = canUseShop,
            onSelect     = onOpenShop,
        })
    end
end

-- Low-resmon proximity streaming loop
CreateThread(function()
    Wait(600)
    TriggerServerEvent('gem_shops:requestJob')
    refreshBlips()

    local streamDist  = Config.PedStreamDist or 42.0
    local despawnDist = Config.PedDespawnDist or 58.0

    while true do
        local pPos = GetEntityCoords(PlayerPedId())
        for shopId, shop in pairs(Config.Locations) do
            if not shop.externalOnly then
                local sc = vector3(shop.coords.x, shop.coords.y, shop.coords.z)
                local d = #(pPos - sc)
                if d <= streamDist and not streamedShops[shopId] then
                    spawnShop(shopId, shop)
                elseif d >= despawnDist and streamedShops[shopId] then
                    despawnShop(shopId)
                end
            end
        end
        Wait(650)
    end
end)

-- =============================================================================
-- NUI BRIDGE & SERVER EVENTS
-- =============================================================================
local function closeShopUi()
    if openShopId == nil then return end
    openShopId = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

RegisterNetEvent('gem_shops:syncJob', function(job)
    playerJob = job
end)

AddEventHandler('ewe:player:ready', function()
    TriggerServerEvent('gem_shops:requestJob')
end)

RegisterNetEvent('gem_shops:openDenied', function(reason)
    notify(reason or 'Shop unavailable.', 'warning')
end)

RegisterNetEvent('gem_shops:openUi', function(payload)
    if type(payload) ~= 'table' or not payload.shopId then return end
    openShopId = payload.shopId

    local accent = '#795cf5'
    if GetResourceState('ewe-ui') == 'started' then
        pcall(function()
            local c = exports['ewe-ui']:GetPrimaryColour()
            if type(c) == 'string' and c ~= '' then accent = c end
        end)
    end

    SetNuiFocus(true, true)
    SendNUIMessage({
        action   = 'open',
        accent   = accent,
        shopId   = payload.shopId,
        label    = payload.label,
        cash     = payload.cash or 0,
        items    = payload.items or {},
        invSpace = payload.invSpace,
    })
end)

RegisterNetEvent('gem_shops:checkoutResult', function(reqId, ok, msg, cash, invSpace)
    local p = pendingChecks[reqId]
    if p then
        p.done     = true
        p.ok       = (ok == true)
        p.msg      = msg
        p.cash     = cash
        p.invSpace = invSpace
    end
    if ok then
        PlaySoundFrontend(-1, 'PICK_UP', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
        TriggerEvent('gem_shops:client:purchaseComplete', openShopId)
    else
        PlaySoundFrontend(-1, 'ERROR', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    end
end)

RegisterNetEvent('gem_shops:forceCloseRobberyStore', function(robberyStoreId)
    if not openShopId then return end
    local shop = Config.Locations[openShopId]
    if shop and shop.robberyStoreId == robberyStoreId then
        closeShopUi()
        notify('Shop closed — robbery in progress!', 'warning')
    end
end)

RegisterNUICallback('close', function(_, cb)
    closeShopUi()
    cb({ ok = true })
end)

RegisterNUICallback('purchase', function(data, cb)
    if not openShopId or type(data) ~= 'table' or type(data.basket) ~= 'table' then
        cb({ ok = false, message = 'Invalid purchase request.' })
        return
    end
    checkoutSeq = checkoutSeq + 1
    local reqId = checkoutSeq
    local p = { done = false, ok = false, msg = 'Timed out.', cash = nil }
    pendingChecks[reqId] = p

    TriggerServerEvent('gem_shops:checkout', reqId, openShopId, data.basket)

    CreateThread(function()
        local cap = GetGameTimer() + 4000
        while not p.done and GetGameTimer() < cap do
            Wait(15)
        end
        pendingChecks[reqId] = nil
        cb({
            ok       = p.ok,
            message  = p.msg,
            cash     = p.cash,
            invSpace = p.invSpace,
        })
    end)
end)

-- Refresh blips & prompts cleanly when gem_interaction or gem_robbery restarts
AddEventHandler('onClientResourceStart', function(res)
    if res == 'gem_interaction' or res == 'gem_robbery' then
        Wait(350)
        refreshBlips()
        for shopId in pairs(streamedShops) do
            despawnShop(shopId)
        end
    end
end)

AddEventHandler('onClientResourceStop', function(res)
    if res == 'gem_robbery' then
        Wait(200)
        refreshBlips()
    elseif res == GetCurrentResourceName() then
        closeShopUi()
        removeAllBlips()
        for shopId in pairs(streamedShops) do
            despawnShop(shopId)
        end
    end
end)
