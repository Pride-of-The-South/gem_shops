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
}

-- Wearable categories managed as real physical items in `ewe-inventory` equipment slots
local INVENTORY_WEARABLE_SLOTS = {
    { selKey = 'hat',       catKey = 'hats',        equipSlot = 'hat',      field = 'hat',       texField = 'hatTexture',       clearVal = -1, icon = 'wear_hat.svg',      label = 'hat'       },
    { selKey = 'glasses',   catKey = 'glasses',     equipSlot = 'glasses',  field = 'glasses',   texField = 'glassesTexture',   clearVal = -1, icon = 'wear_glasses.svg',  label = 'glasses'   },
    { selKey = 'watch',     catKey = 'watches',     equipSlot = 'wrist',    field = 'watch',     texField = 'watchTexture',     clearVal = -1, icon = 'wear_watch.svg',    label = 'watch'     },
    { selKey = 'accessory', catKey = 'accessories', equipSlot = 'necklace', field = 'accessory', texField = 'accessoryTexture', clearVal =  0, icon = 'wear_necklace.svg', label = 'accessory' },
}

local function wearableInvName(itemId, tex)
    return ('cw_%s_%d'):format(tostring(itemId), math.max(0, math.floor(tonumber(tex) or 0)))
end

local function registerClothingWearables()
    local inv = GemShopsServer and GemShopsServer.getInventory and GemShopsServer.getInventory()
    if not inv then return end
    local resName = GetCurrentResourceName()
    local count = 0

    for _, gender in ipairs({ 'male', 'female' }) do
        local gCat = Config.ClothingCatalogue and Config.ClothingCatalogue[gender]
        if gCat then
            for si = 1, #INVENTORY_WEARABLE_SLOTS do
                local slot = INVENTORY_WEARABLE_SLOTS[si]
                local list = gCat[slot.catKey] or {}
                for i = 1, #list do
                    local item = list[i]
                    if (item.price or 0) > 0 and (item.drawable or -1) >= 0 then
                        local texList = (type(item.textures) == 'table' and #item.textures > 0) and item.textures or { 0 }
                        for ti = 1, #texList do
                            local tex = texList[ti]
                            local invName = wearableInvName(item.id, tex)
                            local lbl = (#texList > 1) and ('%s (#%d)'):format(item.label, ti) or item.label
                            local payload = {
                                Label       = lbl,
                                Description = 'Equip in your inventory slot to wear or take off anytime.',
                                Equipment   = slot.equipSlot,
                                Width       = 1,
                                Height      = 1,
                                Image       = ('https://cfx-nui-%s/web/images/%s'):format(resName, slot.icon),
                                Appearance  = {
                                    Male   = { Drawable = item.drawable, Texture = tex },
                                    Female = { Drawable = item.drawable, Texture = tex },
                                },
                            }
                            local ok = pcall(function() inv:RegisterItem(invName, payload) end)
                            if ok then count = count + 1 end
                        end
                    end
                end
            end
        end
    end

    print(('^2[gem_shops]^7 Registered %d wearable clothing item(s) with ewe-inventory.'):format(count))
end

AddEventHandler('ewe-inventory:ready', registerClothingWearables)
AddEventHandler('onResourceStart', function(res)
    if res == GetCurrentResourceName() or res == 'ewe-inventory' then
        SetTimeout(600, registerClothingWearables)
    end
end)

-- Scans player's carried inventory (pockets, equipped slots, equipped bag) for gem_shops wearables
local function getCarriedWearablesMap(src)
    local carried = {} -- [itemId] = { [tostring(tex)] = 'equipped' | 'carried' }
    local inv = GemShopsServer and GemShopsServer.getInventory and GemShopsServer.getInventory()
    if not inv then return carried end

    local ok, root = pcall(function() return inv:GetInventory(src) end)
    if not ok or type(root) ~= 'table' then return carried end

    local function record(name, status)
        if type(name) ~= 'string' or name:sub(1, 3) ~= 'cw_' then return end
        local itemId, texStr = name:match('^cw_(.+)_(%d+)$')
        if not itemId or not texStr then return end
        carried[itemId] = carried[itemId] or {}
        if carried[itemId][texStr] ~= 'equipped' then
            carried[itemId][texStr] = status
        end
    end

    for _, it in ipairs(root.items or {}) do
        if it.slot then
            record(it.name, 'equipped')
            if it.slot == 'backpack' and type(it.inside) == 'table' then
                for _, sub in ipairs(it.inside.items or {}) do
                    record(sub.name, 'carried')
                end
            end
        else
            record(it.name, 'carried')
        end
    end

    return carried
end

-- Overlay currently equipped ewe-inventory wearables onto base appearance for accurate showroom preview
local function buildEffectiveAppearance(src, baseLook, gender)
    local out = {}
    for k, v in pairs(baseLook or {}) do out[k] = v end
    local inv = GemShopsServer and GemShopsServer.getInventory and GemShopsServer.getInventory()
    if not inv then return out end

    local sexKey = (gender == 'female') and 'Female' or 'Male'
    local gCat = Config.ClothingCatalogue and Config.ClothingCatalogue[gender]

    for si = 1, #INVENTORY_WEARABLE_SLOTS do
        local slot = INVENTORY_WEARABLE_SLOTS[si]
        local ok, eq = pcall(function() return inv:GetEquippedItem(src, slot.equipSlot) end)
        if ok and type(eq) == 'table' and type(eq.name) == 'string' then
            local itemId, texStr = eq.name:match('^cw_(.+)_(%d+)$')
            if itemId and texStr and gCat then
                local catItem = Config.FindClothingItem(gender, slot.catKey, itemId)
                if catItem then
                    out[slot.field]    = catItem.drawable
                    out[slot.texField] = tonumber(texStr) or 0
                end
            end
        end
    end

    return out
end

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

-- Hook into the standalone core-ready `server/outfits.lua` module so any character
-- auto-provisioned with a starter outfit also has it stored in `gem_outfits`.
if GemOutfits then
    GemOutfits.OnEnsureSavedStarter = function(charId, outfitName, patch)
        if not charId or type(patch) ~= 'table' then return end
        local existing = fetchSavedOutfits(charId)
        if #existing > 0 then return end
        local safeName = tostring(outfitName or 'Starter Outfit'):sub(1, 32)
        if useOxMySQL then
            exports.oxmysql:insert_async(
                'INSERT INTO gem_outfits (character_id, name, appearance, created_at) VALUES (?, ?, ?, ?)',
                { charId, safeName, json.encode(patch), os.time() }
            )
        else
            local id = fallbackStore.nextOutfitId
            fallbackStore.nextOutfitId = id + 1
            fallbackStore.outfits[charId] = fallbackStore.outfits[charId] or {}
            table.insert(fallbackStore.outfits[charId], {
                id = id, name = safeName, appearance = patch, createdAt = os.time(),
            })
            saveJsonFallback()
        end
    end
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

    -- Ensure character has a starter outfit stored & packed if they haven't had one yet
    if GemOutfits and GemOutfits.EnsureCharacterOutfit then
        GemOutfits.EnsureCharacterOutfit(src)
    end

    local brand = store.brand or 'binco'
    local brandMeta = (Config.BrandMeta and Config.BrandMeta[brand]) or { name = store.label, tagline = 'Clothing Store' }
    local owned = fetchOwnedMap(char.id)
    local outfits = fetchSavedOutfits(char.id)
    local carriedWearables = getCarriedWearablesMap(src)
    local effectiveLook = buildEffectiveAppearance(src, char.appearance, char.gender)

    TriggerClientEvent('gem_shops:openClothingUi', src, {
        storeId          = storeId,
        label            = store.label,
        brand            = brand,
        brandMeta        = brandMeta,
        showroom         = store.showroom,
        gender           = char.gender,
        cash             = GemShopsServer.getPlayerCash(src),
        appearance       = effectiveLook,
        owned            = owned,
        carriedWearables = carriedWearables,
        outfits          = outfits,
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

    -- Ensure character has a starter outfit stored & packed if they haven't had one yet
    if GemOutfits and GemOutfits.EnsureCharacterOutfit then
        GemOutfits.EnsureCharacterOutfit(src)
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

    -- 4. Hats, Glasses, Watches & Neck Accessories -> Linked directly to ewe-inventory wearables!
    local inv = GemShopsServer and GemShopsServer.getInventory and GemShopsServer.getInventory()
    local carriedWearables = getCarriedWearablesMap(src)
    local wearableActions = {} -- { action = 'unequip' | 'equip_existing' | 'buy_and_equip', slot = ..., invName = ..., price = ..., itemId = ..., tex = ... }

    for i = 1, #INVENTORY_WEARABLE_SLOTS do
        local ex = INVENTORY_WEARABLE_SLOTS[i]
        local entry = sel[ex.selKey]
        if type(entry) == 'table' and type(entry.id) == 'string' then
            local eItem = Config.FindClothingItem(gender, ex.catKey, entry.id)
            local tex = math.max(0, math.floor(tonumber(entry.tex) or 0))
            if not eItem or not Config.IsTextureAllowed(eItem, tex) then
                TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, ('Invalid %s selection.'):format(ex.label), GemShopsServer.getPlayerCash(src), nil, nil, carriedWearables)
                return
            end

            local isRemove = ((eItem.price or 0) <= 0) or (eItem.drawable == ex.clearVal)
            if isRemove then
                wearableActions[#wearableActions + 1] = { action = 'unequip', slot = ex }
                patch[ex.field]    = ex.clearVal
                patch[ex.texField] = 0
                changed = true
            else
                local invName = wearableInvName(eItem.id, tex)
                local status  = carriedWearables[eItem.id] and carriedWearables[eItem.id][tostring(tex)] or nil
                if status == 'equipped' then
                    -- Already equipped in ewe-inventory slot; just ensure base appearance doesn't shadow it
                    patch[ex.field]    = ex.clearVal
                    patch[ex.texField] = 0
                    changed = true
                elseif status == 'carried' then
                    wearableActions[#wearableActions + 1] = {
                        action = 'equip_existing', slot = ex, invName = invName, itemId = eItem.id, tex = tex,
                    }
                    patch[ex.field]    = ex.clearVal
                    patch[ex.texField] = 0
                    changed = true
                else
                    if not Config.ItemHasBrand(eItem, brand) then
                        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, ('That %s is not sold at this brand store.'):format(ex.label), GemShopsServer.getPlayerCash(src), nil, nil, carriedWearables)
                        return
                    end
                    if not inv then
                        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Inventory system unavailable for wearables.', GemShopsServer.getPlayerCash(src), nil, nil, carriedWearables)
                        return
                    end
                    local okFit, canFit = pcall(function() return inv:CanCarryItem(src, invName, 1) end)
                    if not okFit or canFit ~= true then
                        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, ('Not enough pocket space for %s (1×1 required).'):format(eItem.label), GemShopsServer.getPlayerCash(src), nil, nil, carriedWearables)
                        return
                    end
                    totalCost = totalCost + (eItem.price or 0)
                    wearableActions[#wearableActions + 1] = {
                        action = 'buy_and_equip', slot = ex, invName = invName, price = eItem.price or 0, itemId = eItem.id, tex = tex, label = eItem.label,
                    }
                    patch[ex.field]    = ex.clearVal
                    patch[ex.texField] = 0
                    changed = true
                end
            end
        end
    end

    if not changed then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'No clothing changes selected.', GemShopsServer.getPlayerCash(src), buildEffectiveAppearance(src, curLook, gender), owned, carriedWearables)
        return
    end

    local cash = GemShopsServer.getPlayerCash(src)
    if cash < totalCost then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, ('Not enough cash (need $%d).'):format(totalCost), cash, nil, owned, carriedWearables)
        return
    end

    if totalCost > 0 and not GemShopsServer.takePlayerCash(src, totalCost) then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Could not process cash payment.', GemShopsServer.getPlayerCash(src), nil, owned, carriedWearables)
        return
    end

    if next(patch) ~= nil then
        local okUpd, saved = pcall(function() return exports['ewe-core']:UpdateAppearance(src, patch) end)
        if not okUpd or saved ~= true then
            if totalCost > 0 and inv then
                pcall(function() inv:AddItem(src, 'cash', totalCost) end)
            end
            TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Could not save outfit — payment refunded.', GemShopsServer.getPlayerCash(src), nil, owned, carriedWearables)
            return
        end
        if (patch.top ~= nil or patch.pants ~= nil or patch.shoes ~= nil) and GemOutfits and GemOutfits.SetCurrentOutfitName then
            GemOutfits.SetCurrentOutfitName(src, 'Custom Outfit')
        end
    end

    -- Apply ewe-inventory wearable equipment actions (add/equip/unequip)
    local refundWearables = 0
    local invBoughtCount  = 0
    if inv and #wearableActions > 0 then
        for i = 1, #wearableActions do
            local wa = wearableActions[i]
            if wa.action == 'unequip' then
                local okEq, curEq = pcall(function() return inv:GetEquippedItem(src, wa.slot.equipSlot) end)
                if okEq and type(curEq) == 'table' and curEq.id then
                    pcall(function() inv:UnequipItem(src, wa.slot.equipSlot) end)
                end
            elseif wa.action == 'equip_existing' then
                local okF, found = pcall(function() return inv:FindItems(src, wa.invName, nil, 'carried') end)
                if okF and type(found) == 'table' and found[1] and found[1].id then
                    pcall(function() inv:EquipItem(src, found[1].id, wa.slot.equipSlot) end)
                end
            elseif wa.action == 'buy_and_equip' then
                local okAdd, added = pcall(function() return inv:AddItem(src, wa.invName, 1) end)
                if okAdd and added == true then
                    invBoughtCount = invBoughtCount + 1
                    local okF, found = pcall(function() return inv:FindItems(src, wa.invName, nil, 'pockets') end)
                    if okF and type(found) == 'table' and #found > 0 then
                        local newest = found[#found]
                        if newest and newest.id then
                            pcall(function() inv:EquipItem(src, newest.id, wa.slot.equipSlot) end)
                        end
                    end
                else
                    refundWearables = refundWearables + (wa.price or 0)
                end
            end
        end
        if refundWearables > 0 then
            pcall(function() inv:AddItem(src, 'cash', refundWearables) end)
        end
    end

    for i = 1, #toGrant do
        grantOwnedItem(char.id, toGrant[i].id, toGrant[i].tex)
        local g = toGrant[i]
        owned[g.id] = owned[g.id] or {}
        owned[g.id][tostring(g.tex)] = true
    end

    local updatedChar = getCharacterInfo(src)
    local newCash = GemShopsServer.getPlayerCash(src)
    local freshCarried = getCarriedWearablesMap(src)
    local effectiveLook = buildEffectiveAppearance(src, updatedChar and updatedChar.appearance or curLook, gender)
    local totalNewItems = #toGrant + invBoughtCount
    local netSpent = math.max(0, totalCost - refundWearables)

    local msg
    if netSpent > 0 and invBoughtCount > 0 and #toGrant > 0 then
        msg = ('Purchased %d item%s for $%d (accessories equipped in inventory)!'):format(totalNewItems, totalNewItems == 1 and '' or 's', netSpent)
    elseif netSpent > 0 and invBoughtCount > 0 then
        msg = ('Purchased %d wearable%s for $%d & equipped in inventory!'):format(invBoughtCount, invBoughtCount == 1 and '' or 's', netSpent)
    elseif netSpent > 0 then
        msg = ('Purchased %d new item%s for $%d & saved to wardrobe!'):format(#toGrant, #toGrant == 1 and '' or 's', netSpent)
    else
        msg = 'Equipped selected clothing & inventory wearables!'
    end

    TriggerClientEvent('gem_shops:clothingResult', src, reqId, true, msg, newCash, effectiveLook, owned, freshCarried)
end)

-- =============================================================================
-- SAVED OUTFITS (SAVE / WEAR / PACK 1-SLOT ITEM / DELETE)
-- =============================================================================
RegisterNetEvent('gem_shops:saveOutfit', function(reqId, storeId, rawName, packItem)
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

    if GemOutfits and GemOutfits.SetCurrentOutfitName then
        GemOutfits.SetCurrentOutfitName(src, name)
    end

    local updated = fetchSavedOutfits(char.id)
    if packItem == true and GemOutfits and GemOutfits.GiveOutfitItem then
        local okPack, whereOrErr = GemOutfits.GiveOutfitItem(src, name, patch, char.gender)
        if okPack then
            TriggerClientEvent('gem_shops:outfitResult', src, reqId, true, ('Saved "%s" & packed 1-slot item into your %s!'):format(name, tostring(whereOrErr)), updated, char.appearance)
        else
            TriggerClientEvent('gem_shops:outfitResult', src, reqId, true, ('Saved "%s", but could not pack item: %s'):format(name, tostring(whereOrErr)), updated, char.appearance)
        end
        return
    end

    TriggerClientEvent('gem_shops:outfitResult', src, reqId, true, ('Saved outfit "%s".'):format(name), updated, char.appearance)
end)

RegisterNetEvent('gem_shops:packOutfit', function(reqId, storeId, outfitId)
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

    if not GemOutfits or not GemOutfits.GiveOutfitItem then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, 'Outfit item system unavailable.', nil, nil)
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

    local okPack, whereOrErr = GemOutfits.GiveOutfitItem(src, target.name, patch, char.gender)
    if not okPack then
        TriggerClientEvent('gem_shops:outfitResult', src, reqId, false, tostring(whereOrErr or 'Not enough space (1 slot required).'), outfits, nil)
        return
    end

    TriggerClientEvent('gem_shops:outfitResult', src, reqId, true, ('Packed "%s" (1-slot item) into your %s!'):format(target.name, tostring(whereOrErr)), outfits, nil)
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

    if GemOutfits and GemOutfits.SetCurrentOutfitName then
        GemOutfits.SetCurrentOutfitName(src, target.name)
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
