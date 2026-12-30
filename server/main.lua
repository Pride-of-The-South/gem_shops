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
        local okB, resB = pcall(function() return inv:RemoveItem(src, 'cash', fromBag, nil, 'backpack') end)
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
        local imgUrl = nil
        if meta.eweImg then
            imgUrl = 'https://cfx-nui-ewe-inventory/web/images/' .. meta.eweImg
        elseif meta.localImg then
            imgUrl = 'images/' .. meta.localImg
        else
            imgUrl = 'images/' .. p.name .. '.svg'
        end
        out[#out + 1] = {
            name   = p.name,
            price  = math.max(0, math.floor(tonumber(p.price) or 0)),
            label  = meta.label or def.Label or p.name,
            desc   = meta.desc  or def.Description or '',
            cat    = meta.cat   or 'General',
            icon   = meta.icon  or 'package',
            tone   = meta.tone  or '#795cf5',
            imgUrl = imgUrl,
            w      = meta.w or def.Width or 1,
            h      = meta.h or def.Height or 1,
        }
    end
    return out
end

-- Sync local job name so client can hide job-only shop prompts cleanly
RegisterNetEvent('gem_shops:requestJob', function()
    local src = source
    TriggerClientEvent('gem_shops:syncJob', src, getPlayerJob(src))
end)

-- Open shop UI
RegisterNetEvent('gem_shops:requestOpen', function(shopId)
    local src = source
    local shop = Config.Locations[shopId]
    local ok, err = checkShopAvailability(src, shopId, shop)
    if not ok then
        TriggerClientEvent('gem_shops:openDenied', src, err)
        return
    end

    TriggerClientEvent('gem_shops:openUi', src, {
        shopId = shopId,
        label  = shop.label,
        cash   = getPlayerCash(src),
        items  = buildClientCatalogue(shop),
    })
end)

-- Atomic basket checkout
RegisterNetEvent('gem_shops:checkout', function(reqId, shopId, basket)
    local src = source
    local shop = Config.Locations[shopId]
    local okAvail, errAvail = checkShopAvailability(src, shopId, shop)
    if not okAvail then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, errAvail, getPlayerCash(src))
        return
    end

    local inv = getInventory()
    if not inv then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Inventory system unavailable.', 0)
        return
    end

    if type(basket) ~= 'table' or #basket == 0 then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Basket is empty.', getPlayerCash(src))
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
                TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Invalid item in basket.', getPlayerCash(src))
                return
            end
            validated[#validated + 1] = { name = entry.name, qty = qty, unitPrice = unitPrice }
            totalCost = totalCost + (unitPrice * qty)
        end
    end

    if #validated == 0 then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Basket is empty.', getPlayerCash(src))
        return
    end

    local cash = getPlayerCash(src)
    if cash < totalCost then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, ('Not enough cash (need $%d).'):format(totalCost), cash)
        return
    end

    -- Pre-check carry capacity per line item before taking cash
    for i = 1, #validated do
        local v = validated[i]
        local okCarry, canCarry = pcall(function() return inv:CanCarryItem(src, v.name, v.qty) end)
        if not okCarry or canCarry ~= true then
            local meta = Config.ItemMeta[v.name]
            local label = (meta and meta.label) or v.name
            TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, ('Not enough inventory space for %s.'):format(label), cash)
            return
        end
    end

    if not takePlayerCash(src, totalCost) then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Could not process cash payment.', getPlayerCash(src))
        return
    end

    local addedCount = 0
    local refund = 0
    for i = 1, #validated do
        local v = validated[i]
        local okAdd, resAdd = pcall(function() return inv:AddItem(src, v.name, v.qty) end)
        if okAdd and resAdd == true then
            addedCount = addedCount + v.qty
        else
            refund = refund + (v.unitPrice * v.qty)
        end
    end

    if refund > 0 then
        pcall(function() inv:AddItem(src, 'cash', refund) end)
    end

    local spent = totalCost - refund
    local newCash = getPlayerCash(src)
    if addedCount <= 0 then
        TriggerClientEvent('gem_shops:checkoutResult', src, reqId, false, 'Inventory full — payment refunded.', newCash)
        return
    end

    local msg = refund > 0
        and ('Partially purchased (%d items for $%d — $%d refunded, space full).'):format(addedCount, spent, refund)
        or ('Purchased %d item%s for $%d.'):format(addedCount, addedCount == 1 and '' or 's', spent)

    TriggerClientEvent('gem_shops:checkoutResult', src, reqId, true, msg, newCash)
end)

-- Force-close any player's shop UI if a robbery starts or store locks down in gem_robbery
AddEventHandler('gem_robbery:robberyStarted', function(storeId)
    TriggerClientEvent('gem_shops:forceCloseRobberyStore', -1, storeId)
end)

AddEventHandler('gem_robbery:storeClosed', function(storeId)
    TriggerClientEvent('gem_shops:forceCloseRobberyStore', -1, storeId)
end)

-- Public server exports
exports('GetLocations', function()
    return Config.Locations
end)
