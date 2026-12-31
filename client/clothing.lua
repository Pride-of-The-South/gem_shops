-- =============================================================================
-- gem_shops :: Curated GTA 6-Style Clothing Fitting Room & Wardrobe (Client)
-- =============================================================================

local clothingBlips     = {}
local streamedClothing  = {} -- [storeId] = gemId
local openClothingId    = nil
local openGender        = 'male'
local origAppearance    = nil
local previewAppearance = nil
local previewCam        = nil
local camPreset         = 'full'
local camYawOffset      = 0.0
local baseHeading       = 0.0
local showroomOrigin    = nil
local savedReturnCoords = nil
local savedReturnHead   = 0.0
local reqSeq            = 0
local pendingReqs       = {}

local CAM_PRESETS = {
    full  = { dist = 2.45, zOff =  0.10, lookZ =  0.02, fov = 42.0 },
    head  = { dist = 0.94, zOff =  0.65, lookZ =  0.62, fov = 36.0 },
    upper = { dist = 1.48, zOff =  0.42, lookZ =  0.32, fov = 40.0 },
    lower = { dist = 1.62, zOff = -0.25, lookZ = -0.35, fov = 40.0 },
    shoes = { dist = 1.32, zOff = -0.62, lookZ = -0.78, fov = 38.0 },
}
local curCamState = nil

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
            -- Group map legend entries cleanly by brand (Binco, Suburban, Ponsonbys, Discount Store)
            local brandInfo = Config.BrandMeta and Config.BrandMeta[store.brand or 'binco']
            local blipName = (brandInfo and brandInfo.name) or 'Clothing Store'
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(blipName)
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
    local brandInfo = Config.BrandMeta and Config.BrandMeta[store.brand or 'binco']
    local promptLabel = brandInfo and ('Browse ' .. brandInfo.name) or 'Browse Clothing'
    streamedClothing[storeId] = exports.gem_interaction:AddPoint({
        coords       = vector3(c.x, c.y, c.z + 0.12),
        viewDist     = 5.5,
        interactDist = 2.8,
        priority     = 3,
        requireLos   = false,
        label        = promptLabel,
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

local function updateFittingCam(dt)
    if not openClothingId or not previewCam or not DoesCamExist(previewCam) then return end
    local pPos = showroomOrigin or GetEntityCoords(PlayerPedId())
    local target = CAM_PRESETS[camPreset] or CAM_PRESETS.full

    if not curCamState or not dt then
        curCamState = { dist = target.dist, zOff = target.zOff, lookZ = target.lookZ, fov = target.fov }
    else
        local k = math.min(1.0, dt * 8.5)
        curCamState.dist  = curCamState.dist  + (target.dist  - curCamState.dist)  * k
        curCamState.zOff  = curCamState.zOff  + (target.zOff  - curCamState.zOff)  * k
        curCamState.lookZ = curCamState.lookZ + (target.lookZ - curCamState.lookZ) * k
        curCamState.fov   = curCamState.fov   + (target.fov   - curCamState.fov)   * k
    end

    local p = curCamState
    local rad    = math.rad(baseHeading)
    local fwdX   = -math.sin(rad)
    local fwdY   =  math.cos(rad)
    local rightX =  math.cos(rad)
    local rightY =  math.sin(rad)

    local shiftRight = 0.44 * (p.dist / 2.45)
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

local function startFittingCam(showroomVec4)
    local ped = PlayerPedId()
    savedReturnCoords = GetEntityCoords(ped)
    savedReturnHead   = GetEntityHeading(ped)

    DoScreenFadeOut(140)
    Wait(160)

    if showroomVec4 then
        local sx, sy, sz, sh = showroomVec4.x, showroomVec4.y, showroomVec4.z, showroomVec4.w or 0.0
        local okG, gz = GetGroundZFor_3dCoord(sx, sy, sz + 1.0, false)
        local finalZ = (okG and math.abs(gz - sz) <= 2.0) and gz or (sz - 0.98)
        SetEntityCoords(ped, sx, sy, finalZ, false, false, false, false)
        SetEntityHeading(ped, sh)
        baseHeading = sh
    else
        baseHeading = savedReturnHead
    end

    camYawOffset = 0.0
    camPreset = 'full'
    curCamState = nil

    FreezeEntityPosition(ped, true)
    ClearPedTasksImmediately(ped)
    Wait(40)
    showroomOrigin = GetEntityCoords(ped)

    previewCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    updateFittingCam(nil)
    RenderScriptCams(true, false, 0, true, false)

    DoScreenFadeIn(180)

    CreateThread(function()
        local lastT = GetGameTimer()
        while openClothingId ~= nil do
            local now = GetGameTimer()
            local dt = math.min(0.1, math.max(0.001, (now - lastT) * 0.001))
            lastT = now
            DisableAllControlActions(0)
            HideHudAndRadarThisFrame()
            updateFittingCam(dt)

            -- Keep actively previewed hat/glasses intact against ewe-inventory's 450ms prop restore loop
            if previewAppearance then
                local p = PlayerPedId()
                local wantHat = tonumber(previewAppearance.hat)
                local wantHatTex = tonumber(previewAppearance.hatTexture) or 0
                if wantHat ~= nil then
                    if wantHat < 0 then
                        if GetPedPropIndex(p, 0) ~= -1 then ClearPedProp(p, 0) end
                    elseif GetPedPropIndex(p, 0) ~= wantHat or GetPedPropTextureIndex(p, 0) ~= wantHatTex then
                        SetPedPropIndex(p, 0, wantHat, wantHatTex, true)
                    end
                end
                local wantGls = tonumber(previewAppearance.glasses)
                local wantGlsTex = tonumber(previewAppearance.glassesTexture) or 0
                if wantGls ~= nil then
                    if wantGls < 0 then
                        if GetPedPropIndex(p, 1) ~= -1 then ClearPedProp(p, 1) end
                    elseif GetPedPropIndex(p, 1) ~= wantGls or GetPedPropTextureIndex(p, 1) ~= wantGlsTex then
                        SetPedPropIndex(p, 1, wantGls, wantGlsTex, true)
                    end
                end
            end

            Wait(0)
        end
    end)
end

local function closeClothingUi(revertToSaved, instant)
    if openClothingId == nil then return end
    local ped   = PlayerPedId()
    local saved = origAppearance
    local retP  = savedReturnCoords
    local retH  = savedReturnHead

    openClothingId    = nil
    previewAppearance = nil
    origAppearance    = nil
    showroomOrigin    = nil
    savedReturnCoords = nil

    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeClothing' })

    if not instant then
        DoScreenFadeOut(120)
        Wait(140)
    end

    destroyFittingCam()
    if retP then
        SetEntityCoordsNoOffset(ped, retP.x, retP.y, retP.z, false, false, false)
        SetEntityHeading(ped, retH or baseHeading)
    else
        SetEntityHeading(ped, baseHeading)
    end
    FreezeEntityPosition(ped, false)

    -- Exit private routing bucket back to the shared world
    TriggerServerEvent('gem_shops:exitClothing')

    if revertToSaved and saved and GetResourceState('ewe-core') == 'started' then
        pcall(function() exports['ewe-core']:ApplyAppearance(ped, saved) end)
        TriggerEvent('ewe:appearance:applied', saved)
    end

    if not instant then
        Wait(40)
        DoScreenFadeIn(160)
    end
end

-- =============================================================================
-- BUILD CURATED CLIENT CATALOGUE WITH REAL TEXTURE COUNTS FOR CURRENT PED
-- =============================================================================
local function buildClientSlotList(ped, compId, list, isProp)
    local maxDraw = (isProp and GetNumberOfPedPropDrawableVariations(ped, compId) or GetNumberOfPedDrawableVariations(ped, compId)) - 1
    local out = {}
    for i = 1, #(list or {}) do
        local item = list[i]
        if item.drawable == -1 or (item.drawable >= 0 and item.drawable <= maxDraw) then
            local validTex = {}
            if item.drawable == -1 then
                validTex = { 0 }
            else
                local rawMax = math.max(1, isProp and GetNumberOfPedPropTextureVariations(ped, compId, item.drawable) or GetNumberOfPedTextureVariations(ped, compId, item.drawable)) - 1
                if type(item.textures) == 'table' and #item.textures > 0 then
                    for ti = 1, #item.textures do
                        local t = item.textures[ti]
                        if t >= 0 and t <= rawMax then
                            validTex[#validTex + 1] = t
                        end
                    end
                end
                if #validTex == 0 then
                    for t = 0, rawMax do
                        validTex[#validTex + 1] = t
                    end
                end
            end

            out[#out + 1] = {
                id       = item.id,
                label    = item.label,
                cat      = item.cat or 'General',
                brands   = item.brands or {},
                price    = item.price or 0,
                drawable = item.drawable,
                validTex = validTex,
                arms     = item.arms,
                shirt    = item.shirt,
                open     = item.open == true,
            }
        end
    end
    return out
end

local function applyPreviewPatch(patch)
    if not previewAppearance or type(patch) ~= 'table' then return end
    local prev = shallowCopy(previewAppearance)
    for k, v in pairs(patch) do
        previewAppearance[k] = v
    end
    if GetResourceState('ewe-core') == 'started' then
        pcall(function() exports['ewe-core']:ApplyAppearance(PlayerPedId(), previewAppearance, prev) end)
    end
end

-- =============================================================================
-- SERVER EVENTS
-- =============================================================================
RegisterNetEvent('gem_shops:openClothingUi', function(payload)
    if type(payload) ~= 'table' or not payload.storeId or type(payload.appearance) ~= 'table' then return end
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) then return end

    local gender = (payload.gender == 'female') and 'female' or 'male'
    local gCat = Config.ClothingCatalogue and Config.ClothingCatalogue[gender]
    if not gCat then return end

    openClothingId    = payload.storeId
    openGender        = gender
    origAppearance    = shallowCopy(payload.appearance)
    previewAppearance = shallowCopy(payload.appearance)

    local brand = payload.brand or 'binco'
    local brandMeta = payload.brandMeta or (Config.BrandMeta and Config.BrandMeta[brand]) or { name = payload.label, tagline = 'Clothing Store' }

    local accent = brandMeta.accent or '#795cf5'
    if not brandMeta.accent and GetResourceState('ewe-ui') == 'started' then
        pcall(function()
            local c = exports['ewe-ui']:GetPrimaryColour()
            if type(c) == 'string' and c ~= '' then accent = c end
        end)
    end

    local catalogue = {
        tops        = buildClientSlotList(ped, 11, gCat.tops,        false),
        shirts      = buildClientSlotList(ped, 8,  gCat.shirts,      false),
        pants       = buildClientSlotList(ped, 4,  gCat.pants,       false),
        shoes       = buildClientSlotList(ped, 6,  gCat.shoes,       false),
        hats        = buildClientSlotList(ped, 0,  gCat.hats,        true),
        glasses     = buildClientSlotList(ped, 1,  gCat.glasses,     true),
        watches     = buildClientSlotList(ped, 6,  gCat.watches,     true),
        accessories = buildClientSlotList(ped, 7,  gCat.accessories, false),
        outfits     = gCat.outfits or {},
        gloves      = Config.GloveStyles or {},
    }

    startFittingCam(payload.showroom or (Config.ClothingStores[payload.storeId] and Config.ClothingStores[payload.storeId].showroom))
    SetNuiFocus(true, true)
    SendNUIMessage({
        action           = 'openClothing',
        accent           = accent,
        storeId          = payload.storeId,
        label            = payload.label or 'Clothing Store',
        brand            = brand,
        brandMeta        = brandMeta,
        gender           = gender,
        cash             = payload.cash or 0,
        appearance       = payload.appearance,
        catalogue        = catalogue,
        owned            = payload.owned or {},
        carriedWearables = payload.carriedWearables or {},
        outfits          = payload.outfits or {},
    })
end)

RegisterNetEvent('gem_shops:clothingResult', function(reqId, ok, msg, cash, appearance, owned, carriedWearables)
    local p = pendingReqs[reqId]
    if p then
        p.done             = true
        p.ok               = (ok == true)
        p.msg              = msg
        p.cash             = cash
        p.appearance       = appearance
        p.owned            = owned
        p.carriedWearables = carriedWearables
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

RegisterNetEvent('gem_shops:outfitResult', function(reqId, ok, msg, outfits, appearance)
    local p = pendingReqs[reqId]
    if p then
        p.done       = true
        p.ok         = (ok == true)
        p.msg        = msg
        p.outfits    = outfits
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

-- =============================================================================
-- NUI CALLBACKS
-- =============================================================================
RegisterNUICallback('clothingPreviewSelection', function(sel, cb)
    if not openClothingId or not origAppearance or type(sel) ~= 'table' then
        cb({ ok = false })
        return
    end

    -- Start from origAppearance and layer the player's current curated selections cleanly
    local nextLook = shallowCopy(origAppearance)
    local gender = openGender

    local topItem = nil
    if type(sel.top) == 'table' and type(sel.top.id) == 'string' then
        topItem = Config.FindClothingItem(gender, 'tops', sel.top.id)
        if topItem then
            local tex = math.max(0, math.floor(tonumber(sel.top.tex) or 0))
            local armsDr, armsTx = Config.ResolveArmsForTop(gender, topItem, sel.gloves or 'none')
            nextLook.top          = topItem.drawable
            nextLook.topTexture   = tex
            nextLook.arms         = armsDr
            nextLook.armsTexture  = armsTx
            nextLook.decal        = 0
            nextLook.decalTexture = 0

            if topItem.open then
                local appliedShirt = false
                if type(sel.shirt) == 'table' and type(sel.shirt.id) == 'string' then
                    local sItem = Config.FindClothingItem(gender, 'shirts', sel.shirt.id)
                    if sItem then
                        nextLook.shirt        = sItem.drawable
                        nextLook.shirtTexture = math.max(0, math.floor(tonumber(sel.shirt.tex) or 0))
                        appliedShirt = true
                    end
                end
                if not appliedShirt then
                    nextLook.shirt        = topItem.shirt or Config.BlankUndershirt[gender]
                    nextLook.shirtTexture = 0
                end
            else
                nextLook.shirt        = topItem.shirt or Config.BlankUndershirt[gender]
                nextLook.shirtTexture = 0
            end
        end
    elseif type(sel.gloves) == 'string' and sel.gloves ~= '' then
        local gCat = Config.ClothingCatalogue[gender]
        local curTop = nil
        for i = 1, #(gCat and gCat.tops or {}) do
            if gCat.tops[i].drawable == origAppearance.top then
                curTop = gCat.tops[i]
                break
            end
        end
        local armsDr, armsTx = Config.ResolveArmsForTop(gender, curTop, sel.gloves)
        nextLook.arms        = armsDr
        nextLook.armsTexture = armsTx
    end

    if type(sel.pants) == 'table' and type(sel.pants.id) == 'string' then
        local pItem = Config.FindClothingItem(gender, 'pants', sel.pants.id)
        if pItem then
            nextLook.pants        = pItem.drawable
            nextLook.pantsTexture = math.max(0, math.floor(tonumber(sel.pants.tex) or 0))
        end
    end

    if type(sel.shoes) == 'table' and type(sel.shoes.id) == 'string' then
        local sItem = Config.FindClothingItem(gender, 'shoes', sel.shoes.id)
        if sItem then
            nextLook.shoes        = sItem.drawable
            nextLook.shoesTexture = math.max(0, math.floor(tonumber(sel.shoes.tex) or 0))
        end
    end

    local extraPreview = {
        { selKey = 'hat',       catKey = 'hats',        field = 'hat',       texField = 'hatTexture'       },
        { selKey = 'glasses',   catKey = 'glasses',     field = 'glasses',   texField = 'glassesTexture'   },
        { selKey = 'watch',     catKey = 'watches',     field = 'watch',     texField = 'watchTexture'     },
        { selKey = 'accessory', catKey = 'accessories', field = 'accessory', texField = 'accessoryTexture' },
    }
    for i = 1, #extraPreview do
        local ex = extraPreview[i]
        local entry = sel[ex.selKey]
        if type(entry) == 'table' and type(entry.id) == 'string' then
            local eItem = Config.FindClothingItem(gender, ex.catKey, entry.id)
            if eItem then
                nextLook[ex.field]    = eItem.drawable
                nextLook[ex.texField] = eItem.drawable < 0 and 0 or math.max(0, math.floor(tonumber(entry.tex) or 0))
            end
        end
    end

    applyPreviewPatch(nextLook)
    cb({ ok = true })
end)

RegisterNUICallback('clothingPreviewOutfitPatch', function(data, cb)
    if not openClothingId or not origAppearance or type(data) ~= 'table' or type(data.appearance) ~= 'table' then
        cb({ ok = false })
        return
    end
    local nextLook = shallowCopy(origAppearance)
    for k, v in pairs(data.appearance) do
        if type(v) == 'number' then nextLook[k] = math.floor(v) end
    end
    applyPreviewPatch(nextLook)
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

local function awaitServerRequest(eventName, args, cb)
    reqSeq = reqSeq + 1
    local reqId = reqSeq
    local p = { done = false, ok = false, msg = 'Timed out.' }
    pendingReqs[reqId] = p

    TriggerServerEvent(eventName, reqId, openClothingId, table.unpack(args))

    CreateThread(function()
        local cap = GetGameTimer() + 4500
        while not p.done and GetGameTimer() < cap do
            Wait(15)
        end
        pendingReqs[reqId] = nil
        cb({
            ok               = p.ok,
            message          = p.msg,
            cash             = p.cash,
            appearance       = p.appearance,
            owned            = p.owned,
            carriedWearables = p.carriedWearables,
            outfits          = p.outfits,
        })
    end)
end

RegisterNUICallback('clothingBuyCurated', function(data, cb)
    if not openClothingId or type(data) ~= 'table' then
        cb({ ok = false, message = 'Invalid selection.' })
        return
    end
    awaitServerRequest('gem_shops:buyCuratedClothing', { data.selection or {} }, cb)
end)

RegisterNUICallback('outfitSave', function(data, cb)
    if not openClothingId or type(data) ~= 'table' then
        cb({ ok = false, message = 'Invalid outfit name.' })
        return
    end
    awaitServerRequest('gem_shops:saveOutfit', { data.name or '', data.pack == true }, cb)
end)

RegisterNUICallback('outfitPack', function(data, cb)
    if not openClothingId or type(data) ~= 'table' then
        cb({ ok = false, message = 'Invalid outfit.' })
        return
    end
    awaitServerRequest('gem_shops:packOutfit', { data.id }, cb)
end)

RegisterNUICallback('outfitWear', function(data, cb)
    if not openClothingId or type(data) ~= 'table' then
        cb({ ok = false, message = 'Invalid outfit.' })
        return
    end
    awaitServerRequest('gem_shops:wearOutfit', { data.id }, cb)
end)

RegisterNUICallback('outfitDelete', function(data, cb)
    if not openClothingId or type(data) ~= 'table' then
        cb({ ok = false, message = 'Invalid outfit.' })
        return
    end
    awaitServerRequest('gem_shops:deleteOutfit', { data.id }, cb)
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
        closeClothingUi(true, true)
        for id, b in pairs(clothingBlips) do
            if b and DoesBlipExist(b) then RemoveBlip(b) end
            clothingBlips[id] = nil
        end
        for storeId in pairs(streamedClothing) do
            despawnClothingStore(storeId)
        end
    end
end)
