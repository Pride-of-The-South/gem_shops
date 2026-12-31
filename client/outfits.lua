-- =============================================================================
-- Core-Ready 1-Slot Outfit Item System (client/outfits.lua)
-- =============================================================================
-- Self-contained client counterpart to `server/outfits.lua`. Handles the brief
-- clothing-change animation, safety guards (dead/cuffed/in-vehicle/ragdoll),
-- progress feedback, and notifications with 0.00 ms idle resmon.
-- =============================================================================

local isChangingOutfit = false

local function showOutfitNotify(msg, kind)
    if GetResourceState('ewe-ui') == 'started' then
        local ok = pcall(function()
            exports['ewe-ui']:Notify({
                title    = 'Outfit',
                message  = tostring(msg or ''),
                type     = kind or 'info',
                duration = 3200,
            })
        end)
        if ok then return end
    end
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(tostring(msg or ''))
    EndTextCommandThefeedPostTicker(false, true)
end

local function canChangeOutfit(ped)
    if not ped or ped == 0 or not DoesEntityExist(ped) then
        return false, 'Cannot change outfit right now.'
    end
    if IsEntityDead(ped) or IsPedFatallyInjured(ped) then
        return false, 'Cannot change outfit while incapacitated.'
    end
    if IsPedCuffed(ped) then
        return false, 'Cannot change outfit while cuffed.'
    end
    if IsPedInAnyVehicle(ped, false) then
        return false, 'Step out of the vehicle to change outfits.'
    end
    if IsPedSwimming(ped) or IsPedSwimmingUnderWater(ped) then
        return false, 'Cannot change outfit in water.'
    end
    if IsPedRagdoll(ped) or IsPedFalling(ped) then
        return false, 'Stand still to change outfits.'
    end
    return true, nil
end

RegisterNetEvent('gem_outfits:notify', function(msg, kind)
    showOutfitNotify(msg, kind)
end)

RegisterNetEvent('gem_outfits:changeComplete', function()
    PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
end)

RegisterNetEvent('gem_outfits:beginChange', function(token, outfitName)
    if isChangingOutfit then
        TriggerServerEvent('gem_outfits:finishChange', token, false, 'Already changing outfit.')
        return
    end

    local ped = PlayerPedId()
    local allowed, reason = canChangeOutfit(ped)
    if not allowed then
        TriggerServerEvent('gem_outfits:finishChange', token, false, reason)
        return
    end

    isChangingOutfit = true
    CreateThread(function()
        local completed = false
        local failReason = nil

        local okRun, err = pcall(function()
            local p = PlayerPedId()
            local dict = 'clothingshirt'
            local anim = 'try_shirt_positive_d'

            RequestAnimDict(dict)
            local cap = GetGameTimer() + 1800
            while not HasAnimDictLoaded(dict) and GetGameTimer() < cap do
                Wait(10)
            end

            if HasAnimDictLoaded(dict) then
                TaskPlayAnim(p, dict, anim, 4.0, -4.0, 2200, 48, 0.0, false, false, false)
            end

            local dur = 2000
            local label = ('Changing into %s...'):format(tostring(outfitName or 'Outfit'))
            local okBar = true

            if GetResourceState('ewe-ui') == 'started' then
                local pOk, res = pcall(function()
                    return exports['ewe-ui']:ProgressBar({
                        label    = label,
                        duration = dur,
                    })
                end)
                if pOk then
                    okBar = (res == true)
                end
            else
                local endAt = GetGameTimer() + dur
                while GetGameTimer() < endAt do
                    Wait(50)
                    local okStill = canChangeOutfit(PlayerPedId())
                    if not okStill then
                        okBar = false
                        break
                    end
                end
            end

            p = PlayerPedId()
            if HasAnimDictLoaded(dict) then
                StopAnimTask(p, dict, anim, 2.0)
                RemoveAnimDict(dict)
            end

            if not okBar then
                failReason = 'Outfit change cancelled.'
                return
            end

            local stillOk, whyNot = canChangeOutfit(p)
            if not stillOk then
                failReason = whyNot
                return
            end

            completed = true
        end)

        if not okRun then
            print(('^3[gem_outfits]^7 client change error: %s'):format(tostring(err)))
            failReason = 'Outfit change failed.'
            completed = false
        end

        isChangingOutfit = false
        TriggerServerEvent('gem_outfits:finishChange', token, completed, failReason)
    end)
end)
