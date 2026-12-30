-- =============================================================================
-- gem_shops :: Clothing Stores (3D Live Fitting Room + ewe-core Persistence)
-- =============================================================================

local clothingBlips     = {}
local streamedClothing  = {} -- [storeId] = gemId
local openClothingId    = nil
local origAppearance    = nil
local previewAppearance = nil
local previewCam        = nil
local camPreset         = 'full'
local camYawOffset      = 0.0
local baseHeading       = 0.0
local buySeq            = 0
local pendingBuys       = {}

local CLOTHING_SLOTS = {
    { key = 'top',       label = 'Top & Jacket',     prop = false, cam = 'upper' },
    { key = 'shirt',     label = 'Undershirt',       prop = false, cam = 'upper' },
    { key = 'arms',      label = 'Arms & Gloves',    prop = false, cam = 'upper' },
    { key = 'pants',     label = 'Trousers',         prop = false, cam = 'lower' },
    { key = 'shoes',     label = 'Shoes',            prop = false, cam = 'shoes' },
    { key = 'decal',     label = 'Decals & Badges',  prop = false, cam = 'upper' },
    { key = 'hat',       label = 'Hat',              prop = true,  cam = 'upper' },
    { key = 'glasses',   label = 'Glasses',          prop = true,  cam = 'upper' },
    { key = 'mask',      label = 'Mask',             prop = false, cam = 'upper' },
    { key = 'ears',      label = 'Earrings',         prop = true,  cam = 'upper' },
    { key = 'watch',     label = 'Watch',            prop = true,  cam = 'upper' },
    { key = 'bracelet',  label = 'Bracelet',         prop = true,  cam = 'upper' },
    { key = 'accessory', label = 'Neck Accessory',   prop = false, cam = 'upper' },
}

local CAM_PRESETS = {
    full  = { dist = 2.45, zOff =  0.10, lookZ =  0.02, fov = 42.0 },
    upper = { dist = 1.48, zOff =  0.42, lookZ =  0.32, fov = 40.0 },
    lower = { dist = 1.62, zOff = -0.25, lookZ = -0.35, fov = 40.0 },
    shoes = { dist = 1.32, zOff = -0.62, lookZ = -0.78, fov = 38.0 },
}

local function shallowCopy(t)
    local out = {}
    if type(t) == 'table' then
        for k, v in pairs(t) do out[k] = v end
    end
    return out
end

local function refreshClothingBlips()
    for id, b in pairs(clothingBlips) do
        if b and DoesBlipExist(b) then RemoveBlip(b) end
        clothingBlips[id] = nil
    end
    for storeId, store in pairs(Config.ClothingStores or {}) do
        if store.showBlip == true then
            local blip = AddBlipForCoord(store.coords.x, store.coords.y, store.coords.z)
            SetBlipSprite(blip, store.blipSprite or 73)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, store.blipScale or 0.68)
            SetBlipColour(blip, store.blipColor or 47)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(store.label or 'Clothing Store')
            EndTextCommandSetBlipName(blip)
            clothingBlips[storeId] = blip
        end
    end
end

local function despawnClothingStore(storeId)
    local gemId = streamedClothing[storeId]
    if gemId and GetResourceState('gem_interaction') == 'started' then
        pcall(function() exports.gem_interaction:Remove(gemId) end)
    end
    streamedClothing[storeId] = nil
end

local function spawnClothingStore(storeId, store)
    if GetResourceState('gem_interaction') ~= 'started' then return end
    local c = store.coords
    streamedClothing[storeId] = exports.gem_interaction:AddPoint({
        coords       = vector3(c.x, c.y, c.z + 0.12),
        viewDist     = 5.5,
        interactDist = 2.8,
        priority     = 3,
        requireLos   = false,
        label        = 'Browse Clothing',
        canInteract  = function()
            if openClothingId ~= nil or IsNuiFocused() then return false end
            local ped = PlayerPedId()
            return not IsPedInAnyVehicle(ped, false) and not IsEntityDead(ped)
        end,
        onSelect = function()
            TriggerServerEvent('gem_shops:requestOpenClothing', storeId)
        end,
    })
end

-- =============================================================================
-- 3D FITTING ROOM CAMERA
-- =============================================================================
local function destroyFittingCam()
    if previewCam and DoesCamExist(previewCam) then
        RenderScriptCams(false, true, 220, true, false)
        DestroyCam(previewCam, false)
    end
    previewCam = nil
end

local function updateFittingCam()
    if not openClothingId or not previewCam or not DoesCamExist(previewCam) then return end
    local ped = PlayerPedId()
    local pPos = GetEntityCoords(ped)
    local p = CAM_PRESETS[camPreset] or CAM_PRESETS.full

    -- Place camera slightly offset to the right so the ped sits cleanly in the left 65% viewport
    local rad = math.rad(baseHeading)
    local fwdX = -math.sin(rad)
    local fwdY =  math.cos(rad)
    local rightX =  math.cos(rad)
    local rightY =  math.sin(rad)

    local shiftRight = 0.42 * (p.dist / 2.45)
    local camX = pPos.x + (fwdX * p.dist) + (rightX * shiftRight)
    local camY = pPos.y + (fwdY * p.dist) + (rightY * shiftRight)
    local camZ = pPos.z + p.zOff

    local lookX = pPos.x + (rightX * shiftRight * 0.72)
    local lookY = pPos.y + (rightY * shiftRight * 0.72)
    local lookZ = pPos.z + p.lookZ

    SetCamCoord(previewCam, camX, camY, camZ)
    PointCamAtCoord(previewCam, lookX, lookY, lookZ)
    SetCamFov(previewCam, p.fov)
end

local function startFittingCam()
    local ped = PlayerPedId()
    baseHeading = GetEntityHeading(ped)
    camYawOffset = 0.0
    camPreset = 'full'

    FreezeEntityPosition(ped, true)
    ClearPedTasksImmediately(ped)

    previewCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    updateFittingCam()
    RenderScriptCams(true, true, 260, true, false)

    CreateThread(function()
        while openClothingId ~= nil do
            DisableAllControlActions(0)
            HideHudAndRadarThisFrame()
            updateFittingCam()
            Wait(0)
        end
    end)
end

local function closeClothingUi(revertToSaved)
    if openClothingId == nil then return end
    local ped = PlayerPedId()
    local saved = origAppearance

    openClothingId    = nil
    previewAppearance = nil
    origAppearance    = nil

    destroyFittingCam()
    FreezeEntityPosition(ped, false)
    SetEntityHeading(ped, baseHeading)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeClothing' })

    if revertToSaved and saved and GetResourceState('ewe-core') == 'started' then
        pcall(function() exports['ewe-core']:ApplyAppearance(ped, saved) end)
        TriggerEvent('ewe:appearance:applied', saved)
    end
end

-- =============================================================================
-- OPEN FITTING ROOM & LIVE PREVIEW
-- =============================================================================
RegisterNetEvent('gem_shops:openClothingUi', function(payload)
    if type(payload) ~= 'table' or not payload.storeId or type(payload.appearance) ~= 'table' then return end
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) then return end

    local opts = nil
    if GetResourceState('ewe-core') == 'started' then
        local ok, res = pcall(function() return exports['ewe-core']:GetAppearanceOptions(ped) end)
        if ok and type(res) == 'table' then opts = res end
    end
    local texturesMap = (opts and opts.textures) or {}
    local eqBlocked = GlobalState.eweEquipmentFields or {}
    local prices = payload.prices or Config.ClothingPrices or {}

    local slots = {}
    for i = 1, #CLOTHING_SLOTS do
        local s = CLOTHING_SLOTS[i]
        if not eqBlocked[s.key] then
            local texCounts = texturesMap[s.key]
            local maxStyle = (type(texCounts) == 'table' and #texCounts > 0) and (#texCounts - 1) or 0
            local minStyle = s.prop and -1 or 0
            if maxStyle >= 0 then
                local curVal = tonumber(payload.appearance[s.key])
                if curVal == nil then curVal = minStyle end
                local curTex = tonumber(payload.appearance[s.key .. 'Texture']) or 0
                slots[#slots + 1] = {
                    key       = s.key,
                    label     = s.label,
                    prop      = s.prop,
                    cam       = s.cam,
                    price     = math.max(0, math.floor(tonumber(prices[s.key]) or 35)),
                    minStyle  = minStyle,
                    maxStyle  = maxStyle,
                    texCounts = texCounts or {},
                    origVal   = curVal,
                    origTex   = curTex,
                    val       = curVal,
                    tex       = curTex,
                }
            end
        end
    end

    openClothingId    = payload.storeId
    origAppearance    = shallowCopy(payload.appearance)
    previewAppearance = shallowCopy(payload.appearance)

    local accent = '#795cf5'
    if GetResourceState('ewe-ui') == 'started' then
        pcall(function()
            local c = exports['ewe-ui']:GetPrimaryColour()
            if type(c) == 'string' and c ~= '' then accent = c end
        end)
    end

    startFittingCam()
    SetNuiFocus(true, true)
    SendNUIMessage({
        action  = 'openClothing',
        accent  = accent,
        storeId = payload.storeId,
        label   = payload.label or 'Clothing Store',
        cash    = payload.cash or 0,
        slots   = slots,
    })
end)

RegisterNetEvent('gem_shops:clothingResult', function(reqId, ok, msg, cash, appearance)
    local p = pendingBuys[reqId]
    if p then
        p.done       = true
        p.ok         = (ok == true)
        p.msg        = msg
        p.cash       = cash
        p.appearance = appearance
    end
    if ok then
        if type(appearance) == 'table' then
            origAppearance    = shallowCopy(appearance)
            previewAppearance = shallowCopy(appearance)
        end
        PlaySoundFrontend(-1, 'PICK_UP', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    else
        PlaySoundFrontend(-1, 'ERROR', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    end
end)

RegisterNUICallback('clothingPreview', function(data, cb)
    if not openClothingId or not previewAppearance or type(data) ~= 'table' or type(data.key) ~= 'string' then
        cb({ ok = false })
        return
    end
    local prev = shallowCopy(previewAppearance)
    local key = data.key
    if data.val ~= nil then
        previewAppearance[key] = math.floor(tonumber(data.val) or 0)
    end
    if data.tex ~= nil then
        previewAppearance[key .. 'Texture'] = math.max(0, math.floor(tonumber(data.tex) or 0))
    end
    if GetResourceState('ewe-core') == 'started' then
        pcall(function() exports['ewe-core']:ApplyAppearance(PlayerPedId(), previewAppearance, prev) end)
    end
    cb({ ok = true })
end)

RegisterNUICallback('clothingReset', function(_, cb)
    if not openClothingId or not origAppearance then
        cb({ ok = false })
        return
    end
    previewAppearance = shallowCopy(origAppearance)
    if GetResourceState('ewe-core') == 'started' then
        pcall(function() exports['ewe-core']:ApplyAppearance(PlayerPedId(), previewAppearance) end)
        TriggerEvent('ewe:appearance:applied', previewAppearance)
    end
    cb({ ok = true })
end)

RegisterNUICallback('clothingCam', function(data, cb)
    if openClothingId and type(data) == 'table' and CAM_PRESETS[data.preset] then
        camPreset = data.preset
    end
    cb({ ok = true })
end)

RegisterNUICallback('clothingRotate', function(data, cb)
    if openClothingId and type(data) == 'table' then
        local delta = tonumber(data.delta) or 0.0
        camYawOffset = (camYawOffset + delta) % 360.0
        SetEntityHeading(PlayerPedId(), (baseHeading + camYawOffset) % 360.0)
    end
    cb({ ok = true })
end)

RegisterNUICallback('clothingClose', function(_, cb)
    closeClothingUi(true)
    cb({ ok = true })
end)

RegisterNUICallback('clothingBuy', function(data, cb)
    if not openClothingId or type(data) ~= 'table' or type(data.patch) ~= 'table' then
        cb({ ok = false, message = 'Invalid clothing selection.' })
        return
    end
    buySeq = buySeq + 1
    local reqId = buySeq
    local p = { done = false, ok = false, msg = 'Timed out.', cash = nil, appearance = nil }
    pendingBuys[reqId] = p

    TriggerServerEvent('gem_shops:buyClothing', reqId, openClothingId, data.patch)

    CreateThread(function()
        local cap = GetGameTimer() + 4500
        while not p.done and GetGameTimer() < cap do
            Wait(15)
        end
        pendingBuys[reqId] = nil
        cb({
            ok         = p.ok,
            message    = p.msg,
            cash       = p.cash,
            appearance = p.appearance,
        })
    end)
end)

-- Low-resmon proximity streaming for all 14 clothing stores
CreateThread(function()
    Wait(700)
    refreshClothingBlips()
    while true do
        local pPos = GetEntityCoords(PlayerPedId())
        for storeId, store in pairs(Config.ClothingStores or {}) do
            local d = #(pPos - store.coords)
            if d <= 36.0 and not streamedClothing[storeId] then
                spawnClothingStore(storeId, store)
            elseif d >= 52.0 and streamedClothing[storeId] then
                despawnClothingStore(storeId)
            end
        end
        Wait(650)
    end
end)

AddEventHandler('onClientResourceStart', function(res)
    if res == 'gem_interaction' then
        Wait(350)
        for storeId in pairs(streamedClothing) do
            despawnClothingStore(storeId)
        end
    end
end)

AddEventHandler('onClientResourceStop', function(res)
    if res == GetCurrentResourceName() then
        closeClothingUi(true)
        for id, b in pairs(clothingBlips) do
            if b and DoesBlipExist(b) then RemoveBlip(b) end
            clothingBlips[id] = nil
        end
        for storeId in pairs(streamedClothing) do
            despawnClothingStore(storeId)
        end
    end
end)
