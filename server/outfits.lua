-- =============================================================================
-- Core-Ready 1-Slot Outfit Item System (server/outfits.lua)
-- =============================================================================
-- Self-contained module living under `gem_shops` for easy future extraction into
-- `ewe-core` or a dedicated resource. Has ZERO dependency on gem_shops stores or
-- catalogues — only talks to `ewe-core`, `ewe-inventory`, `oxmysql` (with JSON
-- fallback), and optional `ewe-ui`.
--
-- Item: `clothing_outfit` (Width = 1, Height = 1 — 1 inventory slot, non-stackable)
--   • Public tooltip metadata: `outfit` (name), `fit` ('Male' | 'Female')
--   • Private server metadata: `gender` ('male' | 'female'), `appearance` (12 keys)
--   • Using the item plays a short changing animation, applies the stored outfit
--     via `ewe-core:UpdateAppearance`, and folds the player's previous clothes
--     back into that exact same 1×1 item (so nothing is ever lost).
--   • Auto-provisions a Starter Outfit on join (`ewe-inventory:loaded`) for any
--     character that doesn't yet have one, storing it and issuing a 1×1 item.
-- =============================================================================

local OUTFIT_ITEM_NAME    = 'clothing_outfit'
local DEFAULT_OUTFIT_NAME = 'Starter Outfit'
local FALLBACK_META_JSON  = 'data/gem_outfit_meta.json'
local CHANGE_TIMEOUT_MS   = 8000

local OUTFIT_KEYS = {
    'top', 'topTexture',
    'arms', 'armsTexture',
    'shirt', 'shirtTexture',
    'pants', 'pantsTexture',
    'shoes', 'shoesTexture',
    'decal', 'decalTexture',
}

local OUTFIT_KEY_SET = {}
for i = 1, #OUTFIT_KEYS do
    OUTFIT_KEY_SET[OUTFIT_KEYS[i]] = true
end

local useOxMySQL        = false
local storageReady      = false
local itemRegistered    = false
local fallbackMeta      = {} -- [charId] = { currentOutfit = str, starterIssued = bool, updatedAt = int }
local charMetaCache     = {} -- [charId] = { currentOutfit = str, starterIssued = bool }
local pendingSwaps      = {} -- [src] = { token, itemId, targetName, targetPatch, targetGender, expiresAt }
local ensuringPlayers   = {} -- [src] = true
local swapTokenSeq      = 0

-- Global hook table (also exposed via exports below) so gem_shops or future core
-- scripts can integrate saved-wardrobe tables cleanly without tight coupling.
GemOutfits = GemOutfits or {}
GemOutfits.ITEM_NAME = OUTFIT_ITEM_NAME

-- Optional external hooks (registered by server/clothing.lua if present)
--   GemOutfits.OnEnsureSavedStarter(charId, outfitName, patch) -> called when auto-creating starter outfit
GemOutfits.OnEnsureSavedStarter = GemOutfits.OnEnsureSavedStarter or nil

-- =============================================================================
-- HELPERS: INVENTORY, CORE, NOTIFICATIONS & SANITIZATION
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

local function getCharacter(src)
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

local function notifyPlayer(src, message, kind)
    TriggerClientEvent('gem_outfits:notify', src, tostring(message or ''), kind or 'info')
end

local function formatFitLabel(gender)
    return (gender == 'female') and 'Female' or 'Male'
end

local function sanitizeOutfitName(raw, fallback)
    local clean = tostring(raw or ''):gsub('[%c<>]', ''):match('^%s*(.-)%s*$') or ''
    if #clean < 1 then
        return fallback or DEFAULT_OUTFIT_NAME
    end
    if #clean > 32 then
        clean = clean:sub(1, 32)
    end
    return clean
end

local function cleanOutfitPatch(raw)
    if type(raw) ~= 'table' then return nil end
    local patch = {}
    local count = 0
    for i = 1, #OUTFIT_KEYS do
        local k = OUTFIT_KEYS[i]
        local v = tonumber(raw[k])
        if v ~= nil then
            patch[k] = math.max(0, math.floor(v))
            count = count + 1
        end
    end
    if count == 0 then return nil end
    return patch
end

local function extractCurrentOutfitPatch(appearance)
    local patch = cleanOutfitPatch(appearance)
    if not patch then return nil end
    -- Ensure all 12 keys are explicitly populated for clean swaps
    for i = 1, #OUTFIT_KEYS do
        local k = OUTFIT_KEYS[i]
        if patch[k] == nil then
            patch[k] = 0
        end
    end
    return patch
end

-- =============================================================================
-- PERSISTENT CHARACTER OUTFIT METADATA (CURRENT OUTFIT NAME & STARTER FLAG)
-- =============================================================================
local function loadFallbackMeta()
    local raw = LoadResourceFile(GetCurrentResourceName(), FALLBACK_META_JSON)
    if not raw or raw == '' then return end
    local ok, parsed = pcall(json.decode, raw)
    if ok and type(parsed) == 'table' then
        fallbackMeta = parsed
    end
end

local function saveFallbackMeta()
    if useOxMySQL then return end
    local ok, encoded = pcall(json.encode, fallbackMeta)
    if ok and encoded then
        SaveResourceFile(GetCurrentResourceName(), FALLBACK_META_JSON, encoded, -1)
    end
end

local function initOutfitMetaStorage()
    if GetResourceState('oxmysql') == 'started' then
        local okSql = pcall(function()
            exports.oxmysql:execute_async([[
                CREATE TABLE IF NOT EXISTS gem_outfit_meta (
                    character_id   VARCHAR(64) NOT NULL PRIMARY KEY,
                    current_outfit VARCHAR(40) NOT NULL DEFAULT 'Starter Outfit',
                    starter_issued TINYINT(1) NOT NULL DEFAULT 0,
                    updated_at     INT NOT NULL DEFAULT 0
                )
            ]], {})
        end)
        if okSql then
            useOxMySQL = true
            storageReady = true
            print('^2[gem_outfits]^7 Outfit metadata SQL table ready (oxmysql).')
            return
        end
    end
    useOxMySQL = false
    loadFallbackMeta()
    storageReady = true
    print('^3[gem_outfits]^7 oxmysql unavailable — using JSON fallback for outfit metadata.')
end

local function getCharOutfitMeta(charId)
    if charMetaCache[charId] then
        return charMetaCache[charId]
    end
    local rec = { currentOutfit = DEFAULT_OUTFIT_NAME, starterIssued = false }
    if useOxMySQL then
        local rows = exports.oxmysql:query_async(
            'SELECT current_outfit, starter_issued FROM gem_outfit_meta WHERE character_id = ? LIMIT 1',
            { charId }
        ) or {}
        if rows[1] then
            rec.currentOutfit = sanitizeOutfitName(rows[1].current_outfit, DEFAULT_OUTFIT_NAME)
            rec.starterIssued = (tonumber(rows[1].starter_issued) or 0) == 1
        end
    else
        local fb = fallbackMeta[charId]
        if type(fb) == 'table' then
            rec.currentOutfit = sanitizeOutfitName(fb.currentOutfit, DEFAULT_OUTFIT_NAME)
            rec.starterIssued = (fb.starterIssued == true)
        end
    end
    charMetaCache[charId] = rec
    return rec
end

local function saveCharOutfitMeta(charId, currentOutfit, starterIssued)
    local rec = getCharOutfitMeta(charId)
    if currentOutfit ~= nil then
        rec.currentOutfit = sanitizeOutfitName(currentOutfit, DEFAULT_OUTFIT_NAME)
    end
    if starterIssued ~= nil then
        rec.starterIssued = (starterIssued == true)
    end
    charMetaCache[charId] = rec

    local now = os.time()
    if useOxMySQL then
        exports.oxmysql:execute_async([[
            INSERT INTO gem_outfit_meta (character_id, current_outfit, starter_issued, updated_at)
            VALUES (?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                current_outfit = VALUES(current_outfit),
                starter_issued = VALUES(starter_issued),
                updated_at     = VALUES(updated_at)
        ]], { charId, rec.currentOutfit, rec.starterIssued and 1 or 0, now })
    else
        fallbackMeta[charId] = {
            currentOutfit = rec.currentOutfit,
            starterIssued = rec.starterIssued,
            updatedAt     = now,
        }
        saveFallbackMeta()
    end
    return rec
end

-- =============================================================================
-- INVENTORY ITEM HELPERS (1×1 SLOT `clothing_outfit`)
-- =============================================================================
local function buildOutfitItemMeta(name, appearancePatch, gender)
    local cleanPatch = cleanOutfitPatch(appearancePatch)
    if not cleanPatch then return nil end
    local g = (gender == 'female') and 'female' or 'male'
    local safeName = sanitizeOutfitName(name, DEFAULT_OUTFIT_NAME)
    return {
        outfit     = safeName,
        fit        = formatFitLabel(g),
        gender     = g,
        appearance = cleanPatch,
    }
end

local function tryAddOutfitItem(src, meta, preferredContainer)
    local inv = getInventory()
    if not inv then return false, 'Inventory system unavailable.' end

    -- Explicit container target
    if preferredContainer then
        local okFit, canFit = pcall(function()
            return inv:CanCarryItem(src, OUTFIT_ITEM_NAME, 1, meta, preferredContainer)
        end)
        if not okFit or canFit ~= true then
            return false, 'Not enough inventory space (1 slot required).'
        end
        local okAdd, added = pcall(function()
            return inv:AddItem(src, OUTFIT_ITEM_NAME, 1, meta, preferredContainer)
        end)
        if okAdd and added == true then
            return true, 'pockets'
        end
        return false, 'Could not store outfit item.'
    end

    -- Try pockets first
    local okFitP, canFitP = pcall(function()
        return inv:CanCarryItem(src, OUTFIT_ITEM_NAME, 1, meta)
    end)
    if okFitP and canFitP == true then
        local okAddP, addedP = pcall(function()
            return inv:AddItem(src, OUTFIT_ITEM_NAME, 1, meta)
        end)
        if okAddP and addedP == true then
            return true, 'pockets'
        end
    end

    -- Fallback: try equipped backpack / duffel if pockets are full
    local okBag, bag = pcall(function() return inv:GetEquippedItem(src, 'backpack') end)
    if okBag and type(bag) == 'table' and bag.id then
        local okFitB, canFitB = pcall(function()
            return inv:CanCarryItem(src, OUTFIT_ITEM_NAME, 1, meta, bag.id)
        end)
        if okFitB and canFitB == true then
            local okAddB, addedB = pcall(function()
                return inv:AddItem(src, OUTFIT_ITEM_NAME, 1, meta, bag.id)
            end)
            if okAddB and addedB == true then
                return true, 'backpack'
            end
        end
    end

    return false, 'Not enough inventory space (1 slot required).'
end

local function giveOutfitItem(src, name, appearancePatch, gender, container)
    local char = getCharacter(src)
    local useGender = gender or (char and char.gender) or 'male'
    local meta = buildOutfitItemMeta(name, appearancePatch, useGender)
    if not meta then
        return false, 'Invalid outfit appearance data.'
    end
    return tryAddOutfitItem(src, meta, container)
end

local function packCurrentOutfit(src, name, container)
    local char = getCharacter(src)
    if not char then
        return false, 'Character unavailable.'
    end
    local patch = extractCurrentOutfitPatch(char.appearance)
    if not patch then
        return false, 'Could not read current clothing.'
    end
    local metaRec = getCharOutfitMeta(char.id)
    local safeName = sanitizeOutfitName(name, metaRec.currentOutfit or DEFAULT_OUTFIT_NAME)
    local ok, whereOrErr = giveOutfitItem(src, safeName, patch, char.gender, container)
    if not ok then
        return false, whereOrErr
    end
    saveCharOutfitMeta(char.id, safeName, nil)
    return true, whereOrErr
end

-- =============================================================================
-- USABLE ITEM FLOW: SWAP WORN CLOTHES <-> 1-SLOT OUTFIT ITEM
-- =============================================================================
local function handleUseOutfitItem(src, item)
    if type(item) ~= 'table' or not item.id then return end

    local now = GetGameTimer()
    local existing = pendingSwaps[src]
    if existing and now < existing.expiresAt then
        notifyPlayer(src, 'Already changing outfit...', 'info')
        return
    end

    local char = getCharacter(src)
    if not char then
        notifyPlayer(src, 'Character unavailable.', 'error')
        return
    end

    local meta = type(item.meta) == 'table' and item.meta or {}
    local targetPatch = cleanOutfitPatch(meta.appearance)
    if not targetPatch then
        notifyPlayer(src, 'This outfit bag is empty or damaged.', 'error')
        return
    end

    local targetGender = (meta.gender == 'female' or meta.fit == 'Female') and 'female'
        or ((meta.gender == 'male' or meta.fit == 'Male') and 'male' or char.gender)
    if targetGender ~= char.gender then
        notifyPlayer(src, ('This outfit is tailored for a %s frame.'):format(targetGender), 'error')
        return
    end

    local targetName = sanitizeOutfitName(meta.outfit, 'Outfit')

    swapTokenSeq = swapTokenSeq + 1
    local token = swapTokenSeq
    pendingSwaps[src] = {
        token        = token,
        itemId       = item.id,
        targetName   = targetName,
        targetPatch  = targetPatch,
        targetGender = targetGender,
        expiresAt    = now + CHANGE_TIMEOUT_MS,
    }

    TriggerClientEvent('gem_outfits:beginChange', src, token, targetName)
end

RegisterNetEvent('gem_outfits:finishChange', function(token, completed, failReason)
    local src = source
    local req = pendingSwaps[src]
    if not req or req.token ~= token then return end
    pendingSwaps[src] = nil

    if not completed then
        if failReason and failReason ~= '' then
            notifyPlayer(src, failReason, 'error')
        end
        return
    end

    local inv = getInventory()
    local char = getCharacter(src)
    if not inv or not char then
        notifyPlayer(src, 'Could not swap outfit right now.', 'error')
        return
    end

    if req.targetGender ~= char.gender then
        notifyPlayer(src, 'Outfit size no longer matches character.', 'error')
        return
    end

    -- Re-verify the exact item is still in the player's inventory (anti-dupe/anti-drop)
    local okFind, liveItem = pcall(function() return inv:GetItemById(src, req.itemId) end)
    if not okFind or type(liveItem) ~= 'table' or liveItem.name ~= OUTFIT_ITEM_NAME then
        notifyPlayer(src, 'Outfit item is no longer in your inventory.', 'error')
        return
    end

    local prevPatch = extractCurrentOutfitPatch(char.appearance)
    if not prevPatch then
        notifyPlayer(src, 'Could not capture your current clothes.', 'error')
        return
    end

    local metaRec = getCharOutfitMeta(char.id)
    local prevName = sanitizeOutfitName(metaRec.currentOutfit, DEFAULT_OUTFIT_NAME)

    -- Apply the target outfit authoritatively through ewe-core
    local okApply, applied = pcall(function()
        return exports['ewe-core']:UpdateAppearance(src, req.targetPatch)
    end)
    if not okApply or applied ~= true then
        notifyPlayer(src, 'Could not change into that outfit right now.', 'error')
        return
    end

    -- Fold the player's previous clothes right back into the same 1-slot item!
    local swappedMeta = {
        outfit     = prevName,
        fit        = formatFitLabel(char.gender),
        gender     = char.gender,
        appearance = prevPatch,
    }
    local okSet = pcall(function()
        return inv:SetMetadata(src, req.itemId, swappedMeta)
    end)

    saveCharOutfitMeta(char.id, req.targetName, nil)
    TriggerClientEvent('gem_outfits:changeComplete', src, req.targetName, prevName)

    if okSet then
        notifyPlayer(src, ('Changed into %s (%s folded into bag).'):format(req.targetName, prevName), 'success')
    else
        notifyPlayer(src, ('Changed into %s.'):format(req.targetName), 'success')
    end
end)

-- =============================================================================
-- REGISTER 1-SLOT OUTFIT ITEM WITH EWE-INVENTORY
-- =============================================================================
local function registerOutfitItem()
    local inv = getInventory()
    if not inv then return false end

    local resName = GetCurrentResourceName()
    local okDef = pcall(function()
        inv:RegisterItem(OUTFIT_ITEM_NAME, {
            Label       = 'Outfit',
            Description = 'Folded 1-slot outfit. Use to swap clothes (packs your current clothes into this slot).',
            Width       = 1,
            Height      = 1,
            Stackable   = false,
            Image       = ('https://cfx-nui-%s/web/images/outfit.svg'):format(resName),
            Public      = { 'outfit', 'fit' },
        })
    end)

    local okUse = pcall(function()
        inv:RegisterUsableItem(OUTFIT_ITEM_NAME, handleUseOutfitItem)
    end)

    if okDef and okUse then
        if not itemRegistered then
            print(('^2[gem_outfits]^7 Registered 1-slot usable item "%s" with ewe-inventory.'):format(OUTFIT_ITEM_NAME))
        end
        itemRegistered = true
        return true
    end
    return false
end

-- =============================================================================
-- AUTO-CREATE & STORE STARTER OUTFIT IF CHARACTER DOESN'T HAVE ONE
-- =============================================================================
local function ensureCharacterOutfit(src)
    src = tonumber(src)
    if not src or src <= 0 or ensuringPlayers[src] then return false end
    if not storageReady then return false end

    local inv = getInventory()
    if not inv then return false end

    local okReady, ready = pcall(function() return inv:IsReady(src) end)
    if not okReady or ready ~= true then return false end

    if not itemRegistered then
        registerOutfitItem()
    end

    local char = getCharacter(src)
    if not char then return false end

    ensuringPlayers[src] = true
    local okRun, res = pcall(function()
        local metaRec = getCharOutfitMeta(char.id)
        local okHas, hasItem = pcall(function()
            return inv:HasItem(src, OUTFIT_ITEM_NAME, 1, nil, 'all')
        end)
        local alreadyCarrying = (okHas and hasItem == true)

        local curPatch = extractCurrentOutfitPatch(char.appearance)
        if not curPatch then return false end

        -- Also ensure a saved wardrobe record exists (if hook is wired, e.g. gem_shops)
        if type(GemOutfits.OnEnsureSavedStarter) == 'function' then
            pcall(GemOutfits.OnEnsureSavedStarter, char.id, metaRec.currentOutfit or DEFAULT_OUTFIT_NAME, curPatch)
        end

        if metaRec.starterIssued then
            return true
        end

        if alreadyCarrying then
            saveCharOutfitMeta(char.id, metaRec.currentOutfit or DEFAULT_OUTFIT_NAME, true)
            return true
        end

        -- Character has no outfit yet -> create one from their current worn clothes and store it!
        local starterName = sanitizeOutfitName(metaRec.currentOutfit, DEFAULT_OUTFIT_NAME)
        local okAdd, whereOrErr = giveOutfitItem(src, starterName, curPatch, char.gender)
        if okAdd then
            saveCharOutfitMeta(char.id, starterName, true)
            print(('^2[gem_outfits]^7 Created & stored 1-slot "%s" for char %s (%s).'):format(starterName, char.id, tostring(whereOrErr)))
            return true
        else
            print(('^3[gem_outfits]^7 Could not store starter outfit for char %s (%s) — will retry next load.'):format(char.id, tostring(whereOrErr)))
            return false
        end
    end)
    ensuringPlayers[src] = nil

    if not okRun then
        print(('^1[gem_outfits]^7 ensureCharacterOutfit error: %s'):format(tostring(res)))
        return false
    end
    return res == true
end

-- =============================================================================
-- LIFECYCLE HOOKS
-- =============================================================================
AddEventHandler('ewe-inventory:ready', function()
    itemRegistered = false
    registerOutfitItem()
end)

AddEventHandler('ewe-inventory:loaded', function(src)
    SetTimeout(600, function()
        if GetPlayerName(src) then
            ensureCharacterOutfit(src)
        end
    end)
end)

AddEventHandler('onResourceStart', function(res)
    if res == GetCurrentResourceName() or res == 'ewe-inventory' then
        itemRegistered = false
        SetTimeout(450, function()
            registerOutfitItem()
            -- Ensure any already-connected players get their starter outfit on hot-restart
            SetTimeout(700, function()
                for _, pid in ipairs(GetPlayers()) do
                    ensureCharacterOutfit(tonumber(pid))
                end
            end)
        end)
    elseif res == 'oxmysql' then
        SetTimeout(350, function()
            charMetaCache = {}
            initOutfitMetaStorage()
        end)
    end
end)

AddEventHandler('playerDropped', function()
    pendingSwaps[source] = nil
    ensuringPlayers[source] = nil
end)

CreateThread(function()
    Wait(350)
    initOutfitMetaStorage()
    registerOutfitItem()
    Wait(700)
    for _, pid in ipairs(GetPlayers()) do
        ensureCharacterOutfit(tonumber(pid))
    end
end)

-- =============================================================================
-- PUBLIC LUA TABLE + FIVEM EXPORTS (CORE-READY API)
-- =============================================================================
GemOutfits.CleanOutfitPatch      = cleanOutfitPatch
GemOutfits.ExtractCurrentPatch   = extractCurrentOutfitPatch
GemOutfits.GiveOutfitItem        = giveOutfitItem
GemOutfits.PackCurrentOutfit     = packCurrentOutfit
GemOutfits.EnsureCharacterOutfit = ensureCharacterOutfit
GemOutfits.GetCurrentOutfitName  = function(src)
    local char = getCharacter(src)
    if not char then return DEFAULT_OUTFIT_NAME end
    return getCharOutfitMeta(char.id).currentOutfit or DEFAULT_OUTFIT_NAME
end
GemOutfits.SetCurrentOutfitName  = function(src, name)
    local char = getCharacter(src)
    if not char then return false end
    saveCharOutfitMeta(char.id, name, nil)
    return true
end

exports('GiveOutfitItem',        giveOutfitItem)
exports('PackCurrentOutfit',     packCurrentOutfit)
exports('EnsureCharacterOutfit', ensureCharacterOutfit)
exports('CleanOutfitPatch',      cleanOutfitPatch)
exports('GetCurrentOutfitName',  GemOutfits.GetCurrentOutfitName)
exports('SetCurrentOutfitName',  GemOutfits.SetCurrentOutfitName)
