-- =============================================================================
-- gem_shops :: Curated Clothing Stores, SQL Wardrobe & Saved Outfits
-- =============================================================================

local useOxMySQL        = false
local FALLBACK_JSON     = 'data/gem_wardrobe.json'
local fallbackStore     = { wardrobe = {}, outfits = {}, nextOutfitId = 1 }
local MAX_SAVED_OUTFITS = 8
local SHOWROOM_BUCKET_BASE = 41000
local showroomSessions  = {} -- [src] = { storeId = id, prevBucket = bucket }

local OUTFIT_ALLOWED_KEYS = {
    top = true, topTexture = true,
    arms = true, armsTexture = true,
    shirt = true, shirtTexture = true,
    pants = true, pantsTexture = true,
    shoes = true, shoesTexture = true,
    decal = true, decalTexture = true,
    hat = true, hatTexture = true,
    glasses = true, glassesTexture = true,
    watch = true, watchTexture = true,
    accessory = true, accessoryTexture = true,
}

local function loadJsonFallback()
    local raw = LoadResourceFile(GetCurrentResourceName(), FALLBACK_JSON)
    if not raw or raw == '' then return end
    local ok, parsed = pcall(json.decode, raw)
    if ok and type(parsed) == 'table' then
        fallbackStore.wardrobe     = type(parsed.wardrobe) == 'table' and parsed.wardrobe or {}
        fallbackStore.outfits      = type(parsed.outfits) == 'table' and parsed.outfits or {}
        fallbackStore.nextOutfitId = tonumber(parsed.nextOutfitId) or 1
    end
end

local function saveJsonFallback()
    if useOxMySQL then return end
    local ok, encoded = pcall(json.encode, fallbackStore)
    if ok and encoded then
        SaveResourceFile(GetCurrentResourceName(), FALLBACK_JSON, encoded, -1)
    end
end

local function initWardrobeStorage()
    if GetResourceState('oxmysql') == 'started' then
        local okW = pcall(function()
            exports.oxmysql:execute_async([[
                CREATE TABLE IF NOT EXISTS gem_wardrobe (
                    character_id VARCHAR(64) NOT NULL,
                    item_id      VARCHAR(64) NOT NULL,
                    texture      INT NOT NULL DEFAULT 0,
                    purchased_at INT NOT NULL DEFAULT 0,
                    PRIMARY KEY (character_id, item_id, texture),
                    INDEX idx_gem_wardrobe_char (character_id)
                )
            ]], {})
            exports.oxmysql:execute_async([[
                CREATE TABLE IF NOT EXISTS gem_outfits (
                    id           INT AUTO_INCREMENT PRIMARY KEY,
                    character_id VARCHAR(64) NOT NULL,
                    name         VARCHAR(40) NOT NULL,
                    appearance   TEXT NOT NULL,
                    created_at   INT NOT NULL DEFAULT 0,
                    INDEX idx_gem_outfits_char (character_id)
                )
            ]], {})
        end)
        if okW then
            useOxMySQL = true
            print('^2[gem_shops]^7 Clothing wardrobe & saved outfits SQL tables ready (oxmysql).')
            return
        end
    end
    useOxMySQL = false
    loadJsonFallback()
    print('^3[gem_shops]^7 oxmysql unavailable — using JSON fallback for clothing wardrobe.')
end

CreateThread(function()
    Wait(500)
    initWardrobeStorage()
end)

AddEventHandler('onResourceStart', function(res)
    if res == 'oxmysql' then
        SetTimeout(400, initWardrobeStorage)
    end
end)

-- =============================================================================
-- WARDROBE & OUTFIT PERSISTENCE HELPERS
-- =============================================================================
local function getCharacterInfo(src)
    if GetResourceState('ewe-core') ~= 'started' then return nil end
    local ok, char = pcall(function() return exports['ewe-core']:GetCharacter(src) end)
    if not ok or type(char) ~= 'table' or type(char.appearance) ~= 'table' then return nil end
    local charId = tostring(char.id or char.citizenid or src)
    local gender = (char.appearance.model == 'female') and 'female' or 'male'
    return {
        id         = charId,
        gender     = gender,
        appearance = char.appearance,
    }
end

local function fetchOwnedMap(charId)
    -- Returns { [itemId] = { ['0'] = true, ['2'] = true } } (string keys for clean JSON!)
    local owned = {}
    if useOxMySQL then
        local rows = exports.oxmysql:query_async(
            'SELECT item_id, texture FROM gem_wardrobe WHERE character_id = ?',
            { charId }
        ) or {}
        for i = 1, #rows do
            local r = rows[i]
            local id = tostring(r.item_id)
            local tex = tostring(tonumber(r.texture) or 0)
            owned[id] = owned[id] or {}
            owned[id][tex] = true
        end
    else
        local cMap = fallbackStore.wardrobe[charId] or {}
        for id, tMap in pairs(cMap) do
            owned[id] = {}
            for tex, v in pairs(tMap) do
                if v then owned[id][tostring(tex)] = true end
            end
        end
    end
    return owned
end

local function grantOwnedItem(charId, itemId, tex)
    tex = math.max(0, math.floor(tonumber(tex) or 0))
    if useOxMySQL then
        exports.oxmysql:execute(
            'INSERT IGNORE INTO gem_wardrobe (character_id, item_id, texture, purchased_at) VALUES (?, ?, ?, ?)',
            { charId, tostring(itemId), tex, os.time() }
        )
    else
        fallbackStore.wardrobe[charId] = fallbackStore.wardrobe[charId] or {}
        fallbackStore.wardrobe[charId][tostring(itemId)] = fallbackStore.wardrobe[charId][tostring(itemId)] or {}
        fallbackStore.wardrobe[charId][tostring(itemId)][tostring(tex)] = true
        saveJsonFallback()
    end
end

local function isOwned(ownedMap, itemId, tex)
    local tMap = ownedMap and ownedMap[tostring(itemId)]
    return (tMap and tMap[tostring(math.max(0, math.floor(tonumber(tex) or 0)))] == true) or false
end

local function fetchSavedOutfits(charId)
    local list = {}
    if useOxMySQL then
        local rows = exports.oxmysql:query_async(
            'SELECT id, name, appearance, created_at FROM gem_outfits WHERE character_id = ? ORDER BY id DESC',
            { charId }
        ) or {}
        for i = 1, #rows do
            local r = rows[i]
            local ok, patch = pcall(json.decode, r.appearance or '{}')
            if ok and type(patch) == 'table' then
                list[#list + 1] = {
                    id         = tonumber(r.id),
                    name       = tostring(r.name or 'Outfit'),
                    appearance = patch,
                    createdAt  = tonumber(r.created_at) or 0,
                }
            end
        end
    else
        local cList = fallbackStore.outfits[charId] or {}
        for i = #cList, 1, -1 do
            list[#list + 1] = cList[i]
        end
    end
    return list
end

local function hasEquippedBodyArmour(src)
    local inv = GemShopsServer and GemShopsServer.getInventory and GemShopsServer.getInventory()
    if inv then
        local ok, vest = pcall(function() return inv:GetEquippedItem(src, 'armour') end)
        if ok and type(vest) == 'table' and vest.id ~= nil then
            return true
        end
    end
    local ped = GetPlayerPed(src)
    if ped and ped ~= 0 and DoesEntityExist(ped) and GetPedArmour(ped) > 0 then
        return true
    end
    return false
end

local function enterShowroomSession(src, storeId)
    if showroomSessions[src] then
        showroomSessions[src].storeId = storeId
        return
    end
    local prevBucket = GetPlayerRoutingBucket(src) or 0
    local privBucket = SHOWROOM_BUCKET_BASE + src
    showroomSessions[src] = { storeId = storeId, prevBucket = prevBucket }
    SetPlayerRoutingBucket(src, privBucket)
    SetRoutingBucketPopulationEnabled(privBucket, false)
end

local function leaveShowroomSession(src)
    local sess = showroomSessions[src]
    if not sess then return end
    showroomSessions[src] = nil
    if GetPlayerEndpoint(src) then
        SetPlayerRoutingBucket(src, sess.prevBucket or 0)
    end
end

AddEventHandler('playerDropped', function()
    showroomSessions[source] = nil
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for src in pairs(showroomSessions) do
        leaveShowroomSession(src)
    end
end)

RegisterNetEvent('gem_shops:exitClothing', function()
    leaveShowroomSession(source)
end)

local function checkClothingStoreAccess(src, storeId)
    local store = Config.ClothingStores and Config.ClothingStores[storeId]
    if not store then return nil, 'Clothing store not found.' end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or not DoesEntityExist(ped) then
        return nil, 'Player not ready.'
    end
    local pPos = GetEntityCoords(ped)
    local refPos = store.showroom and vector3(store.showroom.x, store.showroom.y, store.showroom.z) or store.coords
    local maxD = Config.ClothingMaxDist or 12.0
    if #(pPos - store.coords) > maxD and #(pPos - refPos) > maxD then
        return nil, 'You are too far from the clothing store.'
    end
    return store, nil
end

local function getGloveDef(gloveId)
    for i = 1, #(Config.GloveStyles or {}) do
        if Config.GloveStyles[i].id == gloveId then
            return Config.GloveStyles[i]
        end
    end
    return Config.GloveStyles[1]
end

local function cleanOutfitPatch(raw)
    if type(raw) ~= 'table' then return nil end
    local out = {}
    local count = 0
    for k, v in pairs(raw) do
        if OUTFIT_ALLOWED_KEYS[k] and type(v) == 'number' then
            local n = math.floor(v)
            local minN = (k == 'hat' or k == 'glasses' or k == 'watch') and -1 or 0
            if n >= minN and n <= 65535 then
                out[k] = n
                count = count + 1
            end
        end
    end
    return count > 0 and out or nil
end

-- =============================================================================
-- OPEN CURATED CLOTHING STORE
-- =============================================================================
RegisterNetEvent('gem_shops:requestOpenClothing', function(storeId)
    local src = source
    local store, err = checkClothingStoreAccess(src, storeId)
    if not store then
        TriggerClientEvent('gem_shops:openDenied', src, err)
        return
    end

    local char = getCharacterInfo(src)
    if not char then
        TriggerClientEvent('gem_shops:openDenied', src, 'Character appearance is not loaded yet.')
        return
    end

    -- Block entering fitting room while wearing body armour (prevents vest/jacket clipping)
    if hasEquippedBodyArmour(src) then
        TriggerClientEvent('gem_shops:openDenied', src, 'Unequip your body armour before trying on clothes.')
        return
    end

    -- Isolate player in a private empty routing bucket so nobody walks in front of the showroom camera
    enterShowroomSession(src, storeId)

    local brand = store.brand or 'binco'
    local brandMeta = (Config.BrandMeta and Config.BrandMeta[brand]) or { name = store.label, tagline = 'Clothing Store' }
    local owned = fetchOwnedMap(char.id)
    local outfits = fetchSavedOutfits(char.id)

    TriggerClientEvent('gem_shops:openClothingUi', src, {
        storeId    = storeId,
        label      = store.label,
        brand      = brand,
        brandMeta  = brandMeta,
        showroom   = store.showroom,
        gender     = char.gender,
        cash       = GemShopsServer.getPlayerCash(src),
        appearance = char.appearance,
        owned      = owned,
        outfits    = outfits,
    })
end)

-- =============================================================================
-- BUY & WEAR CURATED GARMENTS (BUY ONCE -> OWNED FOREVER)
-- =============================================================================
RegisterNetEvent('gem_shops:buyCuratedClothing', function(reqId, storeId, sel)
    local src = source
    local store, err = checkClothingStoreAccess(src, storeId)
    if not store then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, err, GemShopsServer.getPlayerCash(src), nil, nil)
        return
    end

    local char = getCharacterInfo(src)
    if not char then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Character unavailable.', GemShopsServer.getPlayerCash(src), nil, nil)
        return
    end

    if type(sel) ~= 'table' then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Invalid selection.', GemShopsServer.getPlayerCash(src), nil, nil)
        return
    end

    local brand = store.brand or 'binco'
    local gender = char.gender
    local owned = fetchOwnedMap(char.id)
    local curLook = char.appearance
    local patch = {}
    local toGrant = {}
    local totalCost = 0
    local changed = false

    -- 1. Top + auto-paired arms & safe undershirt
    local topItem = nil
    if type(sel.top) == 'table' and type(sel.top.id) == 'string' then
        topItem = Config.FindClothingItem(gender, 'tops', sel.top.id)
        local tex = math.max(0, math.floor(tonumber(sel.top.tex) or 0))
        if not topItem or not Config.IsTextureAllowed(topItem, tex) then
            TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Invalid top selection.', GemShopsServer.getPlayerCash(src), nil, nil)
            return
        end
        local alreadyOwned = isOwned(owned, topItem.id, tex)
        if not alreadyOwned and not Config.ItemHasBrand(topItem, brand) then
            TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'That top is not sold at this brand store.', GemShopsServer.getPlayerCash(src), nil, nil)
            return
        end
        if not alreadyOwned then
            totalCost = totalCost + (topItem.price or 0)
            toGrant[#toGrant + 1] = { id = topItem.id, tex = tex }
        end

        local gloveId = (type(sel.gloves) == 'string') and sel.gloves or 'none'
        local gloveDef = getGloveDef(gloveId)
        if gloveDef and gloveDef.id ~= 'none' then
            local gloveKey = 'glove_' .. gloveDef.id
            if not isOwned(owned, gloveKey, 0) then
                totalCost = totalCost + (gloveDef.price or 0)
                toGrant[#toGrant + 1] = { id = gloveKey, tex = 0 }
            end
        end

        local armsDr, armsTx = Config.ResolveArmsForTop(gender, topItem, gloveDef and gloveDef.id or 'none')
        patch.top         = topItem.drawable
        patch.topTexture  = tex
        patch.arms        = armsDr
        patch.armsTexture = armsTx
        patch.decal       = 0
        patch.decalTexture = 0

        if topItem.open then
            if type(sel.shirt) == 'table' and type(sel.shirt.id) == 'string' then
                local shirtItem = Config.FindClothingItem(gender, 'shirts', sel.shirt.id)
                local sTex = math.max(0, math.floor(tonumber(sel.shirt.tex) or 0))
                if shirtItem then
                    local sOwned = isOwned(owned, shirtItem.id, sTex) or (shirtItem.price or 0) <= 0
                    if sOwned or Config.ItemHasBrand(shirtItem, brand) then
                        if not sOwned then
                            totalCost = totalCost + (shirtItem.price or 0)
                            toGrant[#toGrant + 1] = { id = shirtItem.id, tex = sTex }
                        end
                        patch.shirt        = shirtItem.drawable
                        patch.shirtTexture = sTex
                    end
                end
            end
            if patch.shirt == nil then
                patch.shirt        = topItem.shirt or Config.BlankUndershirt[gender]
                patch.shirtTexture = 0
            end
        else
            patch.shirt        = topItem.shirt or Config.BlankUndershirt[gender]
            patch.shirtTexture = 0
        end
        changed = true
    elseif type(sel.gloves) == 'string' and sel.gloves ~= '' then
        -- Glove change without switching top: match current top if it's in catalogue, else fallback
        local curTopItem = nil
        local gCat = Config.ClothingCatalogue[gender]
        for i = 1, #(gCat and gCat.tops or {}) do
            if gCat.tops[i].drawable == curLook.top then
                curTopItem = gCat.tops[i]
                break
            end
        end
        local gloveDef = getGloveDef(sel.gloves)
        if gloveDef then
            if gloveDef.id ~= 'none' then
                local gloveKey = 'glove_' .. gloveDef.id
                if not isOwned(owned, gloveKey, 0) then
                    totalCost = totalCost + (gloveDef.price or 0)
                    toGrant[#toGrant + 1] = { id = gloveKey, tex = 0 }
                end
            end
            local armsDr, armsTx = Config.ResolveArmsForTop(gender, curTopItem, gloveDef.id)
            patch.arms        = armsDr
            patch.armsTexture = armsTx
            changed = true
        end
    end

    -- 2. Pants
    if type(sel.pants) == 'table' and type(sel.pants.id) == 'string' then
        local pItem = Config.FindClothingItem(gender, 'pants', sel.pants.id)
        local tex = math.max(0, math.floor(tonumber(sel.pants.tex) or 0))
        if not pItem or not Config.IsTextureAllowed(pItem, tex) then
            TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Invalid trousers selection.', GemShopsServer.getPlayerCash(src), nil, nil)
            return
        end
        local alreadyOwned = isOwned(owned, pItem.id, tex)
        if not alreadyOwned and not Config.ItemHasBrand(pItem, brand) then
            TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Those trousers are not sold at this brand store.', GemShopsServer.getPlayerCash(src), nil, nil)
            return
        end
        if not alreadyOwned then
            totalCost = totalCost + (pItem.price or 0)
            toGrant[#toGrant + 1] = { id = pItem.id, tex = tex }
        end
        patch.pants        = pItem.drawable
        patch.pantsTexture = tex
        changed = true
    end

    -- 3. Shoes
    if type(sel.shoes) == 'table' and type(sel.shoes.id) == 'string' then
        local sItem = Config.FindClothingItem(gender, 'shoes', sel.shoes.id)
        local tex = math.max(0, math.floor(tonumber(sel.shoes.tex) or 0))
        if not sItem or not Config.IsTextureAllowed(sItem, tex) then
            TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Invalid footwear selection.', GemShopsServer.getPlayerCash(src), nil, nil)
            return
        end
        local alreadyOwned = isOwned(owned, sItem.id, tex)
        if not alreadyOwned and not Config.ItemHasBrand(sItem, brand) then
            TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Those shoes are not sold at this brand store.', GemShopsServer.getPlayerCash(src), nil, nil)
            return
        end
        if not alreadyOwned then
            totalCost = totalCost + (sItem.price or 0)
            toGrant[#toGrant + 1] = { id = sItem.id, tex = tex }
        end
        patch.shoes        = sItem.drawable
        patch.shoesTexture = tex
        changed = true
    end

    -- 4. Hats, Glasses, Watches & Neck Accessories
    local extraSlots = {
        { selKey = 'hat',       catKey = 'hats',        field = 'hat',       texField = 'hatTexture',       label = 'hat'       },
        { selKey = 'glasses',   catKey = 'glasses',     field = 'glasses',   texField = 'glassesTexture',   label = 'glasses'   },
        { selKey = 'watch',     catKey = 'watches',     field = 'watch',     texField = 'watchTexture',     label = 'watch'     },
        { selKey = 'accessory', catKey = 'accessories', field = 'accessory', texField = 'accessoryTexture', label = 'accessory' },
    }
    for i = 1, #extraSlots do
        local ex = extraSlots[i]
        local entry = sel[ex.selKey]
        if type(entry) == 'table' and type(entry.id) == 'string' then
            local eItem = Config.FindClothingItem(gender, ex.catKey, entry.id)
            local tex = math.max(0, math.floor(tonumber(entry.tex) or 0))
            if not eItem or not Config.IsTextureAllowed(eItem, tex) then
                TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, ('Invalid %s selection.'):format(ex.label), GemShopsServer.getPlayerCash(src), nil, nil)
                return
            end
            local isFreeRemove = (eItem.price or 0) <= 0
            local alreadyOwned = isFreeRemove or isOwned(owned, eItem.id, tex)
            if not alreadyOwned and not Config.ItemHasBrand(eItem, brand) then
                TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, ('That %s is not sold at this brand store.'):format(ex.label), GemShopsServer.getPlayerCash(src), nil, nil)
                return
            end
            if not alreadyOwned then
                totalCost = totalCost + (eItem.price or 0)
                toGrant[#toGrant + 1] = { id = eItem.id, tex = tex }
            end
            patch[ex.field]    = eItem.drawable
            patch[ex.texField] = eItem.drawable < 0 and 0 or tex
            changed = true
        end
    end

    if not changed then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'No clothing changes selected.', GemShopsServer.getPlayerCash(src), curLook, owned)
        return
    end

    local cash = GemShopsServer.getPlayerCash(src)
    if cash < totalCost then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, ('Not enough cash (need $%d).'):format(totalCost), cash, nil, owned)
        return
    end

    if totalCost > 0 and not GemShopsServer.takePlayerCash(src, totalCost) then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Could not process cash payment.', GemShopsServer.getPlayerCash(src), nil, owned)
        return
    end

    local okUpd, saved = pcall(function() return exports['ewe-core']:UpdateAppearance(src, patch) end)
    if not okUpd or saved ~= true then
        if totalCost > 0 then
            local inv = GemShopsServer.getInventory()
            if inv then pcall(function() inv:AddItem(src, 'cash', totalCost) end) end
        end
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Could not save outfit — payment refunded.', GemShopsServer.getPlayerCash(src), nil, owned)
        return
    end

    for i = 1, #toGrant do
        grantOwnedItem(char.id, toGrant[i].id, toGrant[i].tex)
        local g = toGrant[i]
        owned[g.id] = owned[g.id] or {}
        owned[g.id][tostring(g.tex)] = true
    end

    local updatedChar = getCharacterInfo(src)
    local newCash = GemShopsServer.getPlayerCash(src)
    local msg = totalCost > 0
        and ('Purchased %d new item%s for $%d & saved to wardrobe!'):format(#toGrant, #toGrant == 1 and '' or 's', totalCost)
        or 'Equipped owned outfit from your wardrobe!'

    TriggerClientEvent('gem_shops:clothingResult', src, reqId, true, msg, newCash, updatedChar and updatedChar.appearance or curLook, owned)
end)

-- =============================================================================
-- SAVED OUTFITS (SAVE / WEAR / DELETE)
-- =============================================================================
RegisterNetEvent('gem_shops:saveOutfit', function(reqId, storeId, rawName)
    local src = source
    local store, err = checkClothingStoreAccess(src, storeId)
    if not store then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, err, nil, nil)
        return
    end

    local char = getCharacterInfo(src)
    if not char then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, 'Character unavailable.', nil, nil)
        return
    end

    local name = tostring(rawName or ''):gsub('[%c<>]', ''):match('^%s*(.-)%s*$') or ''
    if #name < 2 or #name > 32 then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, 'Outfit name must be 2–32 characters.', nil, nil)
        return
    end

    local existing = fetchSavedOutfits(char.id)
    if #existing >= MAX_SAVED_OUTFITS then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, ('Maximum %d saved outfits reached — delete one first.'):format(MAX_SAVED_OUTFITS), nil, existing)
        return
    end

    -- Save current persisted base clothing (so players cannot save unpurchased previews!)
    local patch = cleanOutfitPatch(char.appearance)
    if not patch then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, 'Nothing to save.', nil, existing)
        return
    end

    if useOxMySQL then
        exports.oxmysql:insert_async(
            'INSERT INTO gem_outfits (character_id, name, appearance, created_at) VALUES (?, ?, ?, ?)',
            { char.id, name, json.encode(patch), os.time() }
        )
    else
        local id = fallbackStore.nextOutfitId
        fallbackStore.nextOutfitId = id + 1
        fallbackStore.outfits[char.id] = fallbackStore.outfits[char.id] or {}
        table.insert(fallbackStore.outfits[char.id], {
            id = id, name = name, appearance = patch, createdAt = os.time(),
        })
        saveJsonFallback()
    end

    local updated = fetchSavedOutfits(char.id)
    TriggerClientEvent('gem_shops:outfitResult', src, reqId, true, ('Saved outfit "%s".'):format(name), updated, char.appearance)
end)

RegisterNetEvent('gem_shops:wearOutfit', function(reqId, storeId, outfitId)
    local src = source
    local store, err = checkClothingStoreAccess(src, storeId)
    if not store then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, err, nil, nil)
        return
    end

    local char = getCharacterInfo(src)
    if not char then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, 'Character unavailable.', nil, nil)
        return
    end

    outfitId = tonumber(outfitId)
    local outfits = fetchSavedOutfits(char.id)
    local target = nil
    for i = 1, #outfits do
        if outfits[i].id == outfitId then
            target = outfits[i]
            break
        end
    end
    if not target then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, 'Saved outfit not found.', outfits, nil)
        return
    end

    local patch = cleanOutfitPatch(target.appearance)
    if not patch then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, 'Outfit data invalid.', outfits, nil)
        return
    end

    local okUpd, saved = pcall(function() return exports['ewe-core']:UpdateAppearance(src, patch) end)
    if not okUpd or saved ~= true then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, 'Could not apply saved outfit.', outfits, nil)
        return
    end

    local updatedChar = getCharacterInfo(src)
    TriggerClientEvent('gem_shops:outfitResult', src, reqId, true, ('Equipped "%s".'):format(target.name), outfits, updatedChar and updatedChar.appearance or char.appearance)
end)

RegisterNetEvent('gem_shops:deleteOutfit', function(reqId, storeId, outfitId)
    local src = source
    local store, err = checkClothingStoreAccess(src, storeId)
    if not store then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, err, nil, nil)
        return
    end

    local char = getCharacterInfo(src)
    if not char then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, 'Character unavailable.', nil, nil)
        return
    end

    outfitId = tonumber(outfitId)
    if not outfitId then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, 'Invalid outfit.', nil, nil)
        return
    end

    if useOxMySQL then
        exports.oxmysql:execute_async(
            'DELETE FROM gem_outfits WHERE id = ? AND character_id = ?',
            { outfitId, char.id }
        )
    else
        local cList = fallbackStore.outfits[char.id] or {}
        for i = #cList, 1, -1 do
            if cList[i].id == outfitId then
                table.remove(cList, i)
                break
            end
        end
        saveJsonFallback()
    end

    local updated = fetchSavedOutfits(char.id)
    TriggerClientEvent('gem_shops:outfitResult', src, reqId, true, 'Outfit deleted.', updated, nil)
end)
