-- =============================================================================
-- gem_shops :: Server-Authoritative EWE-Inventory Shop Checkout & Robbery Sync
-- =============================================================================

local function getInventory()
    if GetResourceState('ewe-inventory') == 'started' then
        return exports['ewe-inventory']
    end
    if GetResourceState('ewe-core') == 'started' then
        local ok, provider = pcall(function() return exports['ewe-core']:GetInventoryProvider() end)
        if ok and provider and GetResourceState(provider) == 'started' then
            return exports[provider]
        end
    end
    return nil
end

local ROBBERY_OWNED_ITEMS = {
    sticky_bomb = true,
    zip_tie     = true,
}

local function registerShopItems()
    local inv = getInventory()
    if not inv then return end
    local resName = GetCurrentResourceName()
    local robberyRunning = (GetResourceState('gem_robbery') == 'started')
    local count = 0
    for name, def in pairs(Config.CustomItems or {}) do
        -- Avoid owner conflict with gem_robbery's dynamically registered items
        if not (robberyRunning and ROBBERY_OWNED_ITEMS[name]) then
            local payload = {}
            for k, v in pairs(def) do payload[k] = v end
            local meta = Config.ItemMeta[name]
            local localImg = (meta and meta.localImg) or (name .. '.svg')
            if not payload.Image then
                payload.Image = ('https://cfx-nui-%s/web/images/%s'):format(resName, localImg)
            end
            local ok = pcall(function() inv:RegisterItem(name, payload) end)
            if ok then count = count + 1 end
        end
    end
    print(('^2[gem_shops]^7 Registered %d shop item definition(s) with inventory.'):format(count))
end

AddEventHandler('ewe-inventory:ready', registerShopItems)
AddEventHandler('onResourceStart', function(res)
    if res == GetCurrentResourceName() or res == 'ewe-inventory' then
        SetTimeout(400, registerShopItems)
    end
end)

local function getPlayerJob(src)
    if GetResourceState('ewe-core') ~= 'started' then return nil end
    local ok, char = pcall(function() return exports['ewe-core']:GetCharacter(src) end)
    if not ok or type(char) ~= 'table' then return nil end
    if type(char.job) == 'table' then
        local n = char.job.name or char.job.Name
        return n and tostring(n):lower() or nil
    elseif type(char.job) == 'string' then
        return char.job:lower()
    end
    return nil
end

local function hasRequiredJob(src, req)
    if not req then return true end
    local job = getPlayerJob(src)
    if not job then return false end
    if type(req) == 'string' then
        return job == req:lower()
    elseif type(req) == 'table' then
        for i = 1, #req do
            if tostring(req[i]):lower() == job then return true end
        end
    end
    return false
end

-- Built-in ewe-inventory item spatial/stack rules (mirrors [ewe]/ewe-inventory/config/*.lua)
local BUILTIN_SPECS = {
    apple           = { w = 1, h = 1, maxStack = 10,  rotatable = true,  isBag = false },
    water           = { w = 1, h = 2, maxStack = 5,   rotatable = true,  isBag = false },
    cash            = { w = 1, h = 1, maxStack = 1000000, rotatable = true, isBag = false },
    paperclip       = { w = 1, h = 1, maxStack = 100, rotatable = true,  isBag = false },
    laptop          = { w = 2, h = 2, maxStack = 1,   rotatable = true,  isBag = false },
    sim_card        = { w = 1, h = 1, maxStack = 1,   rotatable = true,  isBag = false },
    cellphone       = { w = 1, h = 2, maxStack = 1,   rotatable = true,  isBag = false },
    pistol          = { w = 2, h = 1, maxStack = 1,   rotatable = true,  isBag = false },
    rifle           = { w = 4, h = 2, maxStack = 1,   rotatable = true,  isBag = false },
    suppressor      = { w = 1, h = 2, maxStack = 1,   rotatable = true,  isBag = false },
    ammo_9mm        = { w = 1, h = 1, maxStack = 100, rotatable = true,  isBag = false },
    ammo_rifle      = { w = 1, h = 1, maxStack = 100, rotatable = true,  isBag = false },
    armour          = { w = 2, h = 2, maxStack = 1,   rotatable = true,  isBag = false },
    mask            = { w = 1, h = 1, maxStack = 1,   rotatable = true,  isBag = false },
    glasses         = { w = 1, h = 1, maxStack = 1,   rotatable = true,  isBag = false },
    hat             = { w = 1, h = 1, maxStack = 1,   rotatable = true,  isBag = false },
    watch           = { w = 1, h = 1, maxStack = 1,   rotatable = true,  isBag = false },
    small_backpack  = { w = 2, h = 2, maxStack = 1,   rotatable = true,  isBag = true  },
    satchel         = { w = 2, h = 2, maxStack = 1,   rotatable = true,  isBag = true  },
    medium_backpack = { w = 2, h = 2, maxStack = 1,   rotatable = true,  isBag = true  },
    large_backpack  = { w = 2, h = 2, maxStack = 1,   rotatable = true,  isBag = true  },
    hiking_backpack = { w = 2, h = 2, maxStack = 1,   rotatable = true,  isBag = true  },
    duffel          = { w = 2, h = 2, maxStack = 1,   rotatable = true,  isBag = true  },
}

local function getItemSpec(name)
    local b = BUILTIN_SPECS[name]
    if b then return b end
    local def  = Config.CustomItems[name]
    local meta = Config.ItemMeta[name]
    local w = (def and def.Width)  or (meta and meta.w) or 1
    local h = (def and def.Height) or (meta and meta.h) or 1
    local maxStack = (def and def.Stackable and (def.MaxStack or 1)) or 1
    local rotatable = not (def and def.Rotatable == false)
    local isBag = (def and def.Equipment == 'backpack') or false
    return { w = w, h = h, maxStack = maxStack, rotatable = rotatable, isBag = isBag }
end

local function isPlainMeta(meta)
    if type(meta) ~= 'table' then return true end
    return next(meta) == nil
end

local function extractGridSnapshot(node)
    local gw = tonumber(node and node.w) or 4
    local gh = tonumber(node and node.h) or 2
    local placed = {}
    for _, item in ipairs((node and node.items) or {}) do
        -- Ignore equipped items (they occupy equipment slots, not grid cells)
        if not item.slot and item.x and item.y then
            local iw = tonumber(item.w) or 1
            local ih = tonumber(item.h) or 1
            if item.r then iw, ih = ih, iw end
            local spec = getItemSpec(item.name)
            placed[#placed + 1] = {
                name     = item.name,
                x        = tonumber(item.x) or 1,
                y        = tonumber(item.y) or 1,
                w        = iw,
                h        = ih,
                qty      = tonumber(item.qty) or 1,
                canMerge = (spec.maxStack > 1) and isPlainMeta(item.meta),
            }
        end
    end
    return { w = gw, h = gh, items = placed }
end

-- Reads the player's live pockets + equipped backpack/duffel snapshot from ewe-inventory
local function buildInventorySnapshot(src)
    local inv = getInventory()
    if not inv then return nil end

    local ok, root = pcall(function() return inv:GetInventory(src) end)
    if not ok or type(root) ~= 'table' then return nil end

    local pockets = extractGridSnapshot(root)
    local bag = nil
    for _, item in ipairs(root.items or {}) do
        if item.slot == 'backpack' and type(item.inside) == 'table' and (item.inside.w or 0) > 0 and (item.inside.h or 0) > 0 then
            local meta = Config.ItemMeta[item.name]
            local g = extractGridSnapshot(item.inside)
            bag = {
                id    = item.id,
                name  = item.name,
                label = (meta and meta.label) or item.name or 'Backpack',
                w     = g.w,
                h     = g.h,
                items = g.items,
            }
            break
        end
    end

    return {
        pockets = pockets,
        bag     = bag,
    }
end

local function cloneGrid(g)
    if not g then return nil end
    local copy = { id = g.id, w = g.w, h = g.h, items = {} }
    for i = 1, #(g.items or {}) do
        local it = g.items[i]
        copy.items[i] = {
            name = it.name, x = it.x, y = it.y, w = it.w, h = it.h,
            qty = it.qty, canMerge = it.canMerge,
        }
    end
    return copy
end

local function gridOverlaps(g, x, y, w, h)
    if x < 1 or y < 1 or (x + w - 1) > g.w or (y + h - 1) > g.h then return true end
    for i = 1, #g.items do
        local o = g.items[i]
        if x < (o.x + o.w) and (x + w) > o.x and y < (o.y + o.h) and (y + h) > o.y then
            return true
        end
    end
    return false
end

local function placeStackInGrid(g, name, qty, spec)
    local rem = qty
    -- 1. Merge into existing compatible stacks
    if spec.maxStack > 1 then
        for i = 1, #g.items do
            local o = g.items[i]
            if o.name == name and o.canMerge and o.qty < spec.maxStack then
                local add = math.min(rem, spec.maxStack - o.qty)
                o.qty = o.qty + add
                rem = rem - add
                if rem <= 0 then return 0 end
            end
        end
    end
    -- 2. Place remaining units as new grid stacks (matches ewe-inventory grid.lua scan order)
    local orientations = { { spec.w, spec.h } }
    if spec.rotatable and spec.w ~= spec.h then
        orientations[2] = { spec.h, spec.w }
    end
    while rem > 0 do
        local chunk = math.min(rem, spec.maxStack)
        local placed = false
        for oi = 1, #orientations do
            local rw, rh = orientations[oi][1], orientations[oi][2]
            for y = 1, g.h do
                for x = 1, g.w do
                    if not gridOverlaps(g, x, y, rw, rh) then
                        g.items[#g.items + 1] = {
                            name     = name,
                            x        = x,
                            y        = y,
                            w        = rw,
                            h        = rh,
                            qty      = chunk,
                            canMerge = (spec.maxStack > 1),
                        }
                        placed = true
                        break
                    end
                end
                if placed then break end
            end
            if placed then break end
        end
        if not placed then return rem end
        rem = rem - chunk
    end
    return 0
end

-- Simulates placing an entire basket across pockets (+ equipped backpack/duffel for non-bags).
-- Returns: ok (boolean), plan ({ { name, pocketQty, bagQty, bagId, unitPrice } }), failedName
local function simulateBasketFit(snap, entries)
    if not snap or not snap.pockets then return false, nil, nil end
    local pockets = cloneGrid(snap.pockets)
    local bag     = snap.bag and cloneGrid(snap.bag) or nil
    local plan    = {}

    for i = 1, #entries do
        local e = entries[i]
        local spec = getItemSpec(e.name)
        local total = math.floor(tonumber(e.qty) or 0)
        if total > 0 then
            local remAfterPockets = placeStackInGrid(pockets, e.name, total, spec)
            local pocketQty = total - remAfterPockets
            local bagQty = 0
            local rem = remAfterPockets
            if rem > 0 and bag and not spec.isBag then
                local remAfterBag = placeStackInGrid(bag, e.name, rem, spec)
                bagQty = rem - remAfterBag
                rem = remAfterBag
            end
            if rem > 0 then
                return false, nil, e.name
            end
            plan[#plan + 1] = {
                name      = e.name,
                qty       = total,
                pocketQty = pocketQty,
                bagQty    = bagQty,
                bagId     = bag and bag.id or nil,
                unitPrice = e.unitPrice or 0,
            }
        end
    end

    return true, plan, nil
end

local function canFitAnyShopItem(snap, shop)
    if not snap then return true end
    local list = Config.Products[shop.products] or {}
    for i = 1, #list do
        local ok = simulateBasketFit(snap, { { name = list[i].name, qty = 1 } })
        if ok then return true end
    end
    return false
end

local function getPlayerCash(src)
    local inv = getInventory()
    if not inv then return 0 end
    local ok, count = pcall(function() return inv:GetItemCount(src, 'cash', nil, 'carried') end)
    return (ok and tonumber(count)) or 0
end

local function takePlayerCash(src, amount)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return true end
    local inv = getInventory()
    if not inv then return false end

    local total = getPlayerCash(src)
    if total < amount then return false end

    local okP, pocketCash = pcall(function() return inv:GetItemCount(src, 'cash', nil, 'pockets') end)
    pocketCash = (okP and tonumber(pocketCash)) or 0

    local fromPockets = math.min(pocketCash, amount)
    local fromBag = amount - fromPockets

    if fromPockets > 0 then
        local okR, resR = pcall(function() return inv:RemoveItem(src, 'cash', fromPockets, nil, 'pockets') end)
        if not okR or resR ~= true then return false end
    end
    if fromBag > 0 then
        -- ewe-inventory requires the actual equipped backpack container item ID for removals
        local okEq, bagItem = pcall(function() return inv:GetEquippedItem(src, 'backpack') end)
        local bagId = (okEq and type(bagItem) == 'table' and bagItem.id) or nil
        local okB, resB = false, false
        if bagId then
            okB, resB = pcall(function() return inv:RemoveItem(src, 'cash', fromBag, nil, bagId) end)
        end
        if not okB or resB ~= true then
            -- Refund pockets if backpack removal failed
            if fromPockets > 0 then
                pcall(function() inv:AddItem(src, 'cash', fromPockets) end)
            end
            return false
        end
    end
    return true
end

local function checkShopAvailability(src, shopId, shop)
    if not shop then return false, 'Shop not found.' end

    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or not DoesEntityExist(ped) then
        return false, 'Player not ready.'
    end
    local pPos = GetEntityCoords(ped)
    local sPos = vector3(shop.coords.x, shop.coords.y, shop.coords.z)
    if #(pPos - sPos) > (Config.MaxPurchaseDist or 6.5) then
        return false, 'You are too far from the counter.'
    end

    if shop.requiredJob and not hasRequiredJob(src, shop.requiredJob) then
        return false, 'Authorised personnel only.'
    end

    if shop.robberyStoreId and GetResourceState('gem_robbery') == 'started' then
        local okC, closed = pcall(function() return exports.gem_robbery:IsStoreClosed(shop.robberyStoreId) end)
        if okC and closed == true then
            return false, 'Store is closed due to an incident.'
        end
        local okA, active = pcall(function() return exports.gem_robbery:IsStoreRobberyActive(shop.robberyStoreId) end)
        if okA and active == true then
            return false, 'The clerk is terrified — store unavailable during a robbery.'
        end
    end

    return true, nil
end

local function buildClientCatalogue(shop)
    local list = Config.Products[shop.products] or {}
    local out = {}
    for i = 1, #list do
        local p = list[i]
        local meta = Config.ItemMeta[p.name] or {}
        local def  = Config.CustomItems[p.name] or {}
        local spec = getItemSpec(p.name)
        local imgUrl = nil
        if meta.eweImg then
            imgUrl = 'https://cfx-nui-ewe-inventory/web/images/' .. meta.eweImg
        elseif meta.localImg then
            imgUrl = 'images/' .. meta.localImg
        else
            imgUrl = 'images/' .. p.name .. '.svg'
        end
        out[#out + 1] = {
            name      = p.name,
            price     = math.max(0, math.floor(tonumber(p.price) or 0)),
            label     = meta.label or def.Label or p.name,
            desc      = meta.desc  or def.Description or '',
            cat       = meta.cat   or 'General',
            icon      = meta.icon  or 'package',
            tone      = meta.tone  or '#795cf5',
            imgUrl    = imgUrl,
            w         = spec.w,
            h         = spec.h,
            maxStack  = spec.maxStack,
            rotatable = spec.rotatable,
            isBag     = spec.isBag,
        }
    end
    return out
end

-- Sync local job name so client can hide job-only shop prompts cleanly
RegisterNetEvent('gem_shops:requestJob', function()
    local src = source
    TriggerClientEvent('gem_shops:syncJob', src, getPlayerJob(src))
end)

-- Open shop UI (pre-checks inventory space before opening!)
RegisterNetEvent('gem_shops:requestOpen', function(shopId)
    local src = source
    local shop = Config.Locations[shopId]
    local ok, err = checkShopAvailability(src, shopId, shop)
    if not ok then
        TriggerClientEvent('gem_shops:openDenied', src, err)
        return
    end

    local snap = buildInventorySnapshot(src)
    if not snap then
        TriggerClientEvent('gem_shops:openDenied', src, 'Inventory is still loading — try again in a moment.')
        return
    end
    if not canFitAnyShopItem(snap, shop) then
        TriggerClientEvent('gem_shops:openDenied', src, 'Your inventory is full — make space before shopping.')
        return
    end

    TriggerClientEvent('gem_shops:openUi', src, {
        shopId   = shopId,
        label    = shop.label,
        cash     = getPlayerCash(src),
        items    = buildClientCatalogue(shop),
        invSpace = snap,
    })
end)

-- Atomic basket checkout
RegisterNetEvent('gem_shops:checkout', function(reqId, shopId, basket)
    local src = source
    local shop = Config.Locations[shopId]
    local okAvail, errAvail = checkShopAvailability(src, shopId, shop)
    if not okAvail then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, errAvail, getPlayerCash(src), buildInventorySnapshot(src))
        return
    end

    local inv = getInventory()
    if not inv then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Inventory system unavailable.', 0, nil)
        return
    end

    local snap = buildInventorySnapshot(src)
    if type(basket) ~= 'table' or #basket == 0 then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Basket is empty.', getPlayerCash(src), snap)
        return
    end

    -- Build authoritative price lookup from shop catalogue
    local priceByName = {}
    for _, p in ipairs(Config.Products[shop.products] or {}) do
        priceByName[p.name] = math.max(0, math.floor(tonumber(p.price) or 0))
    end

    local validated = {}
    local totalCost = 0
    for i = 1, #basket do
        local entry = basket[i]
        if type(entry) == 'table' and type(entry.name) == 'string' then
            local unitPrice = priceByName[entry.name]
            local qty = math.floor(tonumber(entry.qty) or 0)
            if not unitPrice or qty < 1 or qty > 99 then
                TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Invalid item in basket.', getPlayerCash(src), snap)
                return
            end
            validated[#validated + 1] = { name = entry.name, qty = qty, unitPrice = unitPrice }
            totalCost = totalCost + (unitPrice * qty)
        end
    end

    if #validated == 0 then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Basket is empty.', getPlayerCash(src), snap)
        return
    end

    local cash = getPlayerCash(src)
    if cash < totalCost then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, ('Not enough cash (need $%d).'):format(totalCost), cash, snap)
        return
    end

    -- Validate the ENTIRE basket together against live pockets + equipped backpack/duffel
    local okFit, plan, failedName = simulateBasketFit(snap, validated)
    if not okFit or not plan then
        local meta = failedName and Config.ItemMeta[failedName]
        local label = (meta and meta.label) or failedName or 'these items'
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, ('Not enough inventory space for %s.'):format(label), cash, snap)
        return
    end

    if not takePlayerCash(src, totalCost) then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Could not process cash payment.', getPlayerCash(src), buildInventorySnapshot(src))
        return
    end

    local addedCount = 0
    local refund = 0
    for i = 1, #plan do
        local step = plan[i]
        local addedForStep = 0
        if step.pocketQty > 0 then
            local okAdd, resAdd = pcall(function() return inv:AddItem(src, step.name, step.pocketQty) end)
            if okAdd and resAdd == true then
                addedForStep = addedForStep + step.pocketQty
            end
        end
        if step.bagQty > 0 and step.bagId then
            local okBag, resBag = pcall(function() return inv:AddItem(src, step.name, step.bagQty, nil, step.bagId) end)
            if okBag and resBag == true then
                addedForStep = addedForStep + step.bagQty
            end
        end
        addedCount = addedCount + addedForStep
        local missed = step.qty - addedForStep
        if missed > 0 then
            refund = refund + (step.unitPrice * missed)
        end
    end

    if refund > 0 then
        pcall(function() inv:AddItem(src, 'cash', refund) end)
    end

    local spent = totalCost - refund
    local newCash = getPlayerCash(src)
    local freshSnap = buildInventorySnapshot(src)
    if addedCount <= 0 then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Inventory full — payment refunded.', newCash, freshSnap)
        return
    end

    local msg = refund > 0
        and ('Partially purchased (%d items for $%d — $%d refunded, space full).'):format(addedCount, spent, refund)
        or ('Purchased %d item%s for $%d.'):format(addedCount, addedCount == 1 and '' or 's', spent)

    TriggerClientEvent('gem_shops:checkoutResult', src, reqId, true, msg, newCash, freshSnap)
end)

-- Force-close any player's shop UI if a robbery starts or store locks down in gem_robbery
AddEventHandler('gem_robbery:robberyStarted', function(storeId)
    TriggerClientEvent('gem_shops:forceCloseRobberyStore', -1, storeId)
end)

AddEventHandler('gem_robbery:storeClosed', function(storeId)
    TriggerClientEvent('gem_shops:forceCloseRobberyStore', -1, storeId)
end)

-- =============================================================================
-- CLOTHING STORES :: SERVER-AUTHORITATIVE EWE-CORE APPEARANCE CHECKOUT
-- =============================================================================
local ALLOWED_CLOTHING_KEYS = {
    top       = { prop = false },
    shirt     = { prop = false },
    arms      = { prop = false },
    pants     = { prop = false },
    shoes     = { prop = false },
    decal     = { prop = false },
    hat       = { prop = true  },
    glasses   = { prop = true  },
    mask      = { prop = false },
    ears      = { prop = true  },
    watch     = { prop = true  },
    bracelet  = { prop = true  },
    accessory = { prop = false },
}

local function checkClothingStoreAccess(src, storeId)
    local store = Config.ClothingStores and Config.ClothingStores[storeId]
    if not store then return nil, 'Clothing store not found.' end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or not DoesEntityExist(ped) then
        return nil, 'Player not ready.'
    end
    local pPos = GetEntityCoords(ped)
    if #(pPos - store.coords) > (Config.ClothingMaxDist or 12.0) then
        return nil, 'You are too far from the clothing store.'
    end
    return store, nil
end

local function getCharacterAppearance(src)
    if GetResourceState('ewe-core') ~= 'started' then return nil end
    local ok, char = pcall(function() return exports['ewe-core']:GetCharacter(src) end)
    if not ok or type(char) ~= 'table' or type(char.appearance) ~= 'table' then return nil end
    return char.appearance
end

RegisterNetEvent('gem_shops:requestOpenClothing', function(storeId)
    local src = source
    local store, err = checkClothingStoreAccess(src, storeId)
    if not store then
        TriggerClientEvent('gem_shops:openDenied', src, err)
        return
    end

    local look = getCharacterAppearance(src)
    if not look then
        TriggerClientEvent('gem_shops:openDenied', src, 'Character appearance is not loaded yet.')
        return
    end

    TriggerClientEvent('gem_shops:openClothingUi', src, {
        storeId    = storeId,
        label      = store.label,
        cash       = getPlayerCash(src),
        appearance = look,
        prices     = Config.ClothingPrices or {},
    })
end)

RegisterNetEvent('gem_shops:buyClothing', function(reqId, storeId, patch)
    local src = source
    local store, err = checkClothingStoreAccess(src, storeId)
    if not store then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, err, getPlayerCash(src), nil)
        return
    end

    if type(patch) ~= 'table' then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Invalid clothing selection.', getPlayerCash(src), nil)
        return
    end

    local curLook = getCharacterAppearance(src)
    if not curLook then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Character appearance unavailable.', getPlayerCash(src), nil)
        return
    end

    local eqBlocked = GlobalState.eweEquipmentFields or {}
    local cleanPatch = {}
    local changedSlots = 0
    local totalCost = 0
    local prices = Config.ClothingPrices or {}

    for key, info in pairs(ALLOWED_CLOTHING_KEYS) do
        if not eqBlocked[key] then
            local texKey = key .. 'Texture'
            local newVal = patch[key]
            local newTex = patch[texKey]

            if newVal ~= nil or newTex ~= nil then
                local minVal = info.prop and -1 or 0
                local curVal = tonumber(curLook[key]) or minVal
                local curTex = tonumber(curLook[texKey]) or 0

                local finalVal = (newVal ~= nil) and math.floor(tonumber(newVal) or curVal) or curVal
                local finalTex = (newTex ~= nil) and math.floor(tonumber(newTex) or curTex) or curTex

                if finalVal < minVal or finalVal > 65535 or finalTex < 0 or finalTex > 65535 then
                    TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Invalid clothing style value.', getPlayerCash(src), nil)
                    return
                end
                if finalVal < 0 then finalTex = 0 end

                if finalVal ~= curVal or finalTex ~= curTex then
                    cleanPatch[key]    = finalVal
                    cleanPatch[texKey] = finalTex
                    changedSlots = changedSlots + 1
                    totalCost = totalCost + math.max(0, math.floor(tonumber(prices[key]) or 35))
                end
            end
        end
    end

    if changedSlots == 0 then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'No clothing changes selected.', getPlayerCash(src), curLook)
        return
    end

    local cash = getPlayerCash(src)
    if cash < totalCost then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, ('Not enough cash (need $%d).'):format(totalCost), cash, nil)
        return
    end

    if totalCost > 0 and not takePlayerCash(src, totalCost) then
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Could not process cash payment.', getPlayerCash(src), nil)
        return
    end

    local okUpd, saved = pcall(function() return exports['ewe-core']:UpdateAppearance(src, cleanPatch) end)
    if not okUpd or saved ~= true then
        if totalCost > 0 then
            local inv = getInventory()
            if inv then pcall(function() inv:AddItem(src, 'cash', totalCost) end) end
        end
        TriggerClientEvent('gem_shops:clothingResult', src, reqId, false, 'Could not save outfit — payment refunded.', getPlayerCash(src), nil)
        return
    end

    local updatedLook = getCharacterAppearance(src) or curLook
    local newCash = getPlayerCash(src)
    local msg = ('Bought %d item%s for $%d.'):format(changedSlots, changedSlots == 1 and '' or 's', totalCost)
    TriggerClientEvent('gem_shops:clothingResult', src, reqId, true, msg, newCash, updatedLook)
end)

-- Public server exports
exports('GetLocations', function()
    return Config.Locations
end)

exports('GetClothingStores', function()
    return Config.ClothingStores
end)
