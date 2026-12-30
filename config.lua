Config = {}

-- Distance thresholds for low-resmon ped streaming & shop access validation
Config.PedStreamDist   = 42.0 -- Spawn local clerk peds when within this distance
Config.PedDespawnDist  = 58.0 -- Despawn local clerk peds beyond this distance
Config.MaxPurchaseDist = 6.5  -- Server-side anti-exploit max distance to shop coords

-- Diverse freemode retail uniforms used for convenience / liquor clerks instead of `mp_m_shopkeep_01`
Config.RetailUniforms = {
    ['247'] = {
        male   = { arms = { 0, 0 },  shirt = { 15, 0 }, top = { 9, 2 },  pants = { 10, 0 }, shoes = { 1, 0 } },
        female = { arms = { 14, 0 }, shirt = { 15, 0 }, top = { 14, 2 }, pants = { 6, 0 },  shoes = { 1, 0 } },
    },
    ['ltd'] = {
        male   = { arms = { 0, 0 },  shirt = { 15, 0 }, top = { 9, 0 },  pants = { 10, 0 }, shoes = { 1, 0 } },
        female = { arms = { 14, 0 }, shirt = { 15, 0 }, top = { 14, 0 }, pants = { 6, 0 },  shoes = { 1, 0 } },
    },
    ['liquor'] = {
        male   = { arms = { 0, 0 },  shirt = { 15, 0 }, top = { 9, 1 },  pants = { 4, 0 },  shoes = { 1, 0 } },
        female = { arms = { 14, 0 }, shirt = { 15, 0 }, top = { 14, 1 }, pants = { 4, 0 },  shoes = { 1, 0 } },
    },
}

-- =============================================================================
-- CUSTOM SHOP ITEMS DYNAMICALLY REGISTERED IN `ewe-inventory`
-- =============================================================================
-- Built-in `ewe-inventory` items (`apple`, `water`, `cellphone`, `sim_card`,
-- `laptop`, `pistol`, `rifle`, `ammo_9mm`, `ammo_rifle`, `suppressor`, `armour`,
-- `mask`, `glasses`, `hat`, `watch`, `small_backpack`, `satchel`,
-- `medium_backpack`, `large_backpack`, `hiking_backpack`, `duffel`) are NOT
-- redefined here; we reference them natively with their stock images!
Config.CustomItems = {
    -- Food & Drink (Consume = true fires ewe-inventory:consumed)
    ['sandwich'] = {
        Label = 'Sandwich', Description = 'Fresh deli sandwich wrapped in paper.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 10, Consume = true,
    },
    ['tosti'] = {
        Label = 'Grilled Cheese', Description = 'Warm toasted cheese sandwich.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 10, Consume = true,
    },
    ['cola'] = {
        Label = 'eCola', Description = 'Chilled fizzy cola can.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 10, Consume = true,
    },
    ['coffee'] = {
        Label = 'Bean Machine Coffee', Description = 'Hot takeaway cup of strong roast.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 8, Consume = true,
    },
    ['chocolate'] = {
        Label = 'Meteorite Bar', Description = 'Sweet chocolate snack bar.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 15, Consume = true,
    },
    ['chips'] = {
        Label = 'P&Qs Crisps', Description = 'Crunchy salted potato chips.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 10, Consume = true,
    },
    ['beer'] = {
        Label = 'Pißwasser', Description = 'Cold lager bottle.',
        Width = 1, Height = 2, Stackable = true, MaxStack = 6, Consume = true,
    },
    ['whiskey'] = {
        Label = 'Mount Whiskey', Description = 'Aged single malt bottle.',
        Width = 1, Height = 2, Stackable = true, MaxStack = 4, Consume = true,
    },
    ['vodka'] = {
        Label = 'Cherenkov Vodka', Description = 'Distilled spirit bottle.',
        Width = 1, Height = 2, Stackable = true, MaxStack = 4, Consume = true,
    },

    -- Medical
    ['bandage'] = {
        Label = 'Bandage', Description = 'Sterile gauze dressing for minor wounds.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 15, Consume = true,
    },
    ['medkit'] = {
        Label = 'First Aid Kit', Description = 'Compact trauma kit with dressings and antiseptic.',
        Width = 2, Height = 2, Stackable = true, MaxStack = 3, Consume = true,
    },

    -- Convenience / Misc
    ['lighter'] = {
        Label = 'Lighter', Description = 'Disposable butane pocket lighter.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 5,
    },
    ['rolling_paper'] = {
        Label = 'Rolling Papers', Description = 'Thin unbleached rolling papers.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 25,
    },
    ['joint'] = {
        Label = 'Pre-Roll Joint', Description = 'Hand-rolled herbal cigarette.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 15, Consume = true,
    },
    ['empty_weed_bag'] = {
        Label = 'Resealable Bags', Description = 'Small clear zip bags.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 50,
    },
    ['weed_nutrition'] = {
        Label = 'Plant Nutrient', Description = 'Concentrated botanical fertiliser.',
        Width = 1, Height = 2, Stackable = true, MaxStack = 10,
    },

    -- Hardware, Tools & Robbery / Vehicle Gear
    ['lockpick'] = {
        Label = 'Lockpick Set', Description = 'Tension wrench and picks for locked doors.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 10,
    },
    ['zip_tie'] = {
        Label = 'Zip Ties', Description = 'Heavy-duty nylon ties to restrain clerks and witnesses.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 10,
    },
    ['sticky_bomb'] = {
        Label = 'Sticky Bomb', Description = 'Remote C4 explosive capable of blowing open safes.',
        Width = 2, Height = 1, Stackable = true, MaxStack = 5,
    },
    ['radio'] = {
        Label = 'Handheld Radio', Description = 'Encrypted two-way walkie-talkie.',
        Width = 1, Height = 2, Stackable = false,
    },
    ['binoculars'] = {
        Label = 'Binoculars', Description = 'Long-range optical field glasses.',
        Width = 2, Height = 1, Stackable = false,
    },
    ['repairkit'] = {
        Label = 'Vehicle Repair Kit', Description = 'Basic roadside tools for engine repairs.',
        Width = 2, Height = 2, Stackable = true, MaxStack = 3,
    },
    ['advancedrepairkit'] = {
        Label = 'Master Mechanic Kit', Description = 'Full diagnostic and heavy repair kit.',
        Width = 2, Height = 2, Stackable = true, MaxStack = 2,
    },
    ['tirerepairkit'] = {
        Label = 'Tyre Patch Kit', Description = 'Plug kit and CO2 inflator for punctures.',
        Width = 2, Height = 1, Stackable = true, MaxStack = 5,
    },
    ['cleaningkit'] = {
        Label = 'Microfibre Detailing Kit', Description = 'Wash mitt and spray wax.',
        Width = 1, Height = 1, Stackable = true, MaxStack = 5,
    },
    ['diving_gear'] = {
        Label = 'Scuba Gear', Description = 'Wetsuit, mask, and compressed air cylinder.',
        Width = 2, Height = 2, Stackable = false,
    },
    ['jerry_can'] = {
        Label = 'Jerry Can', Description = '20L portable petrol canister.',
        Width = 2, Height = 2, Stackable = false,
    },
    ['parachute'] = {
        Label = 'Parachute', Description = 'Packed reserve chute for base jumping.',
        Width = 2, Height = 2, Stackable = false,
    },
    ['radioscanner'] = {
        Label = 'Police Scanner', Description = 'Compact receiver tuned to emergency dispatch bands.',
        Width = 1, Height = 2, Stackable = false,
    },
}

-- =============================================================================
-- UI DISPLAY METADATA (CATEGORY, ACCENT TONE, ICON & IMAGE SOURCE)
-- =============================================================================
-- `eweImg`   -> served from `https://cfx-nui-ewe-inventory/web/images/<file>`
-- `localImg` -> served from `gem_shops/web/images/<file>` (and registered in
--               ewe-inventory for custom items via `cfx-nui-gem_shops`)
Config.ItemMeta = {
    -- Built-in ewe-inventory items with stock artwork
    ['apple']             = { label = 'Apple',             desc = 'A fresh crisp apple.',                   cat = 'Food & Drink', icon = 'apple',      tone = '#4ade80', eweImg = 'apple.png',      w = 1, h = 1 },
    ['water']             = { label = 'Water Bottle',      desc = 'Chilled spring water.',                  cat = 'Food & Drink', icon = 'droplet',    tone = '#38bdf8', eweImg = 'water.svg',      w = 1, h = 2 },
    ['cellphone']         = { label = 'Cellphone',         desc = 'Smartphone with SIM slot.',              cat = 'Electronics',  icon = 'smartphone', tone = '#60a5fa', eweImg = 'cellphone.png',  w = 1, h = 2 },
    ['sim_card']          = { label = 'SIM Card',          desc = 'Prepaid mobile network SIM.',            cat = 'Electronics',  icon = 'cpu',        tone = '#818cf8', eweImg = 'sim_card.png',   w = 1, h = 1 },
    ['laptop']            = { label = 'Laptop',            desc = 'Portable notebook computer.',            cat = 'Electronics',  icon = 'laptop',     tone = '#60a5fa', eweImg = 'laptop.png',     w = 2, h = 2 },
    ['pistol']            = { label = '9mm Pistol',        desc = 'Standard semi-automatic sidearm.',       cat = 'Weapons',      icon = 'crosshair',  tone = '#f87171', eweImg = 'pistol.svg',     w = 2, h = 1 },
    ['rifle']             = { label = 'Carbine Rifle',     desc = 'Tactical 5.56mm rifle.',                 cat = 'Weapons',      icon = 'crosshair',  tone = '#ef4444', eweImg = 'rifle.svg',      w = 4, h = 2 },
    ['suppressor']        = { label = 'Suppressor',        desc = 'Threaded muzzle sound suppressor.',      cat = 'Weapons',      icon = 'volume-x',   tone = '#f97316', eweImg = 'suppressor.svg', w = 1, h = 2 },

    -- Built-in ewe-inventory items without stock artwork (custom SVG icons in gem_shops/web/images/)
    ['ammo_9mm']          = { label = '9mm Ammo',          desc = 'Single 9mm cartridge (buy in stacks).',  cat = 'Ammo',         icon = 'zap',        tone = '#fb923c', localImg = 'ammo_9mm.svg',   w = 1, h = 1 },
    ['ammo_rifle']        = { label = 'Rifle Ammo',        desc = 'Single 5.56mm round (buy in stacks).',   cat = 'Ammo',         icon = 'zap',        tone = '#fb923c', localImg = 'ammo_rifle.svg', w = 1, h = 1 },
    ['armour']            = { label = 'Body Armour',       desc = 'Ballistic protective vest (100%).',      cat = 'Gear',         icon = 'shield',     tone = '#38bdf8', localImg = 'armour.svg',     w = 2, h = 2 },
    ['mask']              = { label = 'Face Mask',         desc = 'Conceals facial identity.',              cat = 'Gear',         icon = 'eye-off',    tone = '#a78bfa', localImg = 'mask.svg',       w = 1, h = 1 },
    ['glasses']           = { label = 'Sunglasses',        desc = 'Polarised shades.',                      cat = 'Gear',         icon = 'sun',        tone = '#fbbf24', localImg = 'glasses.svg',    w = 1, h = 1 },
    ['hat']               = { label = 'Cap',               desc = 'Everyday baseball cap.',                 cat = 'Gear',         icon = 'award',      tone = '#94a3b8', localImg = 'hat.svg',        w = 1, h = 1 },
    ['watch']             = { label = 'Wristwatch',        desc = 'Classic everyday timepiece.',            cat = 'Gear',         icon = 'clock',      tone = '#cbd5e1', localImg = 'watch.svg',      w = 1, h = 1 },
    ['small_backpack']    = { label = 'Small Backpack',    desc = 'Compact 4×2 storage pack (8 cells).',    cat = 'Bags',         icon = 'briefcase',  tone = '#c084fc', localImg = 'backpack.svg',   w = 2, h = 2 },
    ['satchel']           = { label = 'Satchel',           desc = 'Shoulder 5×2 bag (10 cells).',           cat = 'Bags',         icon = 'briefcase',  tone = '#c084fc', localImg = 'backpack.svg',   w = 2, h = 2 },
    ['medium_backpack']   = { label = 'Medium Backpack',   desc = '4×3 storage pack (12 cells).',           cat = 'Bags',         icon = 'briefcase',  tone = '#a855f7', localImg = 'backpack.svg',   w = 2, h = 2 },
    ['large_backpack']    = { label = 'Large Backpack',    desc = '5×4 storage pack (20 cells).',           cat = 'Bags',         icon = 'briefcase',  tone = '#a855f7', localImg = 'backpack.svg',   w = 2, h = 2 },
    ['hiking_backpack']   = { label = 'Hiking Backpack',   desc = '6×5 expedition pack (30 cells).',        cat = 'Bags',         icon = 'briefcase',  tone = '#9333ea', localImg = 'backpack.svg',   w = 2, h = 2 },
    ['duffel']            = { label = 'Duffel Bag',        desc = 'Heavy-duty 8×4 heist bag (32 cells).',   cat = 'Bags',         icon = 'briefcase',  tone = '#7c3aed', localImg = 'duffel.svg',     w = 2, h = 2 },

    -- Custom shop & robbery items (custom SVG icons in gem_shops/web/images/)
    ['sandwich']          = { label = 'Sandwich',          desc = 'Fresh deli sandwich.',                   cat = 'Food & Drink', icon = 'utensils',   tone = '#4ade80', localImg = 'sandwich.svg',          w = 1, h = 1 },
    ['tosti']             = { label = 'Grilled Cheese',    desc = 'Warm toasted cheese sandwich.',          cat = 'Food & Drink', icon = 'utensils',   tone = '#facc15', localImg = 'tosti.svg',             w = 1, h = 1 },
    ['cola']              = { label = 'eCola',             desc = 'Chilled fizzy cola can.',                cat = 'Food & Drink', icon = 'cup-soda',   tone = '#f87171', localImg = 'cola.svg',              w = 1, h = 1 },
    ['coffee']            = { label = 'Coffee',            desc = 'Hot Bean Machine roast.',                cat = 'Food & Drink', icon = 'coffee',     tone = '#d97706', localImg = 'coffee.svg',            w = 1, h = 1 },
    ['chocolate']         = { label = 'Meteorite Bar',     desc = 'Sweet chocolate bar.',                   cat = 'Food & Drink', icon = 'candy',      tone = '#fb923c', localImg = 'chocolate.svg',         w = 1, h = 1 },
    ['chips']             = { label = 'P&Qs Crisps',       desc = 'Salted potato crisps.',                  cat = 'Food & Drink', icon = 'package',    tone = '#facc15', localImg = 'chips.svg',             w = 1, h = 1 },
    ['beer']              = { label = 'Pißwasser',         desc = 'Cold bottled lager.',                    cat = 'Alcohol',      icon = 'wine',       tone = '#fbbf24', localImg = 'beer.svg',              w = 1, h = 2 },
    ['whiskey']           = { label = 'Mount Whiskey',     desc = 'Aged single malt whiskey.',              cat = 'Alcohol',      icon = 'wine',       tone = '#f59e0b', localImg = 'whiskey.svg',           w = 1, h = 2 },
    ['vodka']             = { label = 'Cherenkov Vodka',   desc = 'Distilled spirit bottle.',               cat = 'Alcohol',      icon = 'wine',       tone = '#93c5fd', localImg = 'vodka.svg',             w = 1, h = 2 },
    ['bandage']           = { label = 'Bandage',           desc = 'Sterile gauze dressing.',                cat = 'Medical',      icon = 'heart-pulse',tone = '#fb7185', localImg = 'bandage.svg',           w = 1, h = 1 },
    ['medkit']            = { label = 'First Aid Kit',     desc = 'Compact trauma kit.',                    cat = 'Medical',      icon = 'plus-square',tone = '#f43f5e', localImg = 'medkit.svg',            w = 2, h = 2 },
    ['lighter']           = { label = 'Lighter',           desc = 'Disposable butane lighter.',             cat = 'Misc',         icon = 'flame',      tone = '#fb923c', localImg = 'lighter.svg',           w = 1, h = 1 },
    ['rolling_paper']     = { label = 'Rolling Papers',    desc = 'Unbleached rolling papers.',             cat = 'Misc',         icon = 'file-text',  tone = '#e2e8f0', localImg = 'rolling_paper.svg',     w = 1, h = 1 },
    ['joint']             = { label = 'Pre-Roll Joint',    desc = 'Hand-rolled herbal cigarette.',          cat = 'Herbal',       icon = 'flame',      tone = '#4ade80', localImg = 'joint.svg',             w = 1, h = 1 },
    ['empty_weed_bag']    = { label = 'Resealable Bags',   desc = 'Small clear zip bags.',                  cat = 'Herbal',       icon = 'package',    tone = '#86efac', localImg = 'empty_weed_bag.svg',    w = 1, h = 1 },
    ['weed_nutrition']    = { label = 'Plant Nutrient',    desc = 'Concentrated botanical fertiliser.',     cat = 'Herbal',       icon = 'droplet',    tone = '#22c55e', localImg = 'weed_nutrition.svg',    w = 1, h = 2 },
    ['lockpick']          = { label = 'Lockpick Set',      desc = 'Tension wrench & picks for doors.',      cat = 'Tools',        icon = 'key',        tone = '#fbbf24', localImg = 'lockpick.svg',          w = 1, h = 1 },
    ['zip_tie']           = { label = 'Zip Ties',          desc = 'Heavy-duty nylon restraint ties.',       cat = 'Tools',        icon = 'link',       tone = '#e2e8f0', localImg = 'zip_tie.svg',           w = 1, h = 1 },
    ['sticky_bomb']       = { label = 'Sticky Bomb',       desc = 'Remote C4 safe-breaching charge.',       cat = 'Black Market', icon = 'flame',      tone = '#ef4444', localImg = 'sticky_bomb.svg',       w = 2, h = 1 },
    ['radio']             = { label = 'Handheld Radio',    desc = 'Encrypted two-way radio.',               cat = 'Electronics',  icon = 'radio',      tone = '#60a5fa', localImg = 'radio.svg',             w = 1, h = 2 },
    ['binoculars']        = { label = 'Binoculars',        desc = 'Long-range field optics.',               cat = 'Gear',         icon = 'eye',        tone = '#38bdf8', localImg = 'binoculars.svg',        w = 2, h = 1 },
    ['repairkit']         = { label = 'Repair Kit',        desc = 'Roadside engine repair tools.',          cat = 'Tools',        icon = 'wrench',     tone = '#f59e0b', localImg = 'repairkit.svg',         w = 2, h = 2 },
    ['advancedrepairkit'] = { label = 'Master Repair Kit', desc = 'Heavy-duty workshop repair kit.',        cat = 'Tools',        icon = 'wrench',     tone = '#fb923c', localImg = 'advancedrepairkit.svg', w = 2, h = 2 },
    ['tirerepairkit']     = { label = 'Tyre Patch Kit',    desc = 'Puncture plug & inflator kit.',          cat = 'Tools',        icon = 'wrench',     tone = '#94a3b8', localImg = 'tirerepairkit.svg',     w = 2, h = 1 },
    ['cleaningkit']       = { label = 'Detailing Kit',     desc = 'Wash mitt and spray wax.',               cat = 'Tools',        icon = 'sparkles',   tone = '#38bdf8', localImg = 'cleaningkit.svg',       w = 1, h = 1 },
    ['diving_gear']       = { label = 'Scuba Gear',        desc = 'Wetsuit, mask, and air tank.',           cat = 'Gear',         icon = 'waves',      tone = '#06b6d4', localImg = 'diving_gear.svg',       w = 2, h = 2 },
    ['jerry_can']         = { label = 'Jerry Can',         desc = '20L portable petrol canister.',          cat = 'Gear',         icon = 'fuel',       tone = '#f87171', localImg = 'jerry_can.svg',         w = 2, h = 2 },
    ['parachute']         = { label = 'Parachute',         desc = 'Packed reserve chute.',                  cat = 'Gear',         icon = 'wind',       tone = '#a78bfa', localImg = 'parachute.svg',         w = 2, h = 2 },
    ['radioscanner']      = { label = 'Police Scanner',    desc = 'Monitors emergency dispatch bands.',     cat = 'Black Market', icon = 'radio',      tone = '#c084fc', localImg = 'radioscanner.svg',      w = 1, h = 2 },
}

-- =============================================================================
-- SHOP PRODUCT CATALOGUES
-- =============================================================================
Config.Products = {
    ['normal'] = {
        { name = 'water',          price = 5   },
        { name = 'apple',          price = 4   },
        { name = 'sandwich',       price = 8   },
        { name = 'tosti',          price = 7   },
        { name = 'cola',           price = 5   },
        { name = 'coffee',         price = 6   },
        { name = 'chocolate',      price = 4   },
        { name = 'chips',          price = 5   },
        { name = 'bandage',        price = 45  },
        { name = 'lighter',        price = 4   },
        { name = 'rolling_paper',  price = 5   },
        { name = 'cellphone',      price = 450 },
        { name = 'sim_card',       price = 35  },
        { name = 'small_backpack', price = 180 },
    },
    ['liquor'] = {
        { name = 'beer',           price = 9   },
        { name = 'whiskey',        price = 28  },
        { name = 'vodka',          price = 24  },
        { name = 'water',          price = 5   },
        { name = 'chips',          price = 5   },
        { name = 'lighter',        price = 4   },
        { name = 'rolling_paper',  price = 5   },
    },
    ['hardware'] = {
        { name = 'lockpick',        price = 175 },
        { name = 'zip_tie',         price = 65  },
        { name = 'repairkit',       price = 250 },
        { name = 'tirerepairkit',   price = 120 },
        { name = 'cleaningkit',     price = 60  },
        { name = 'radio',           price = 220 },
        { name = 'binoculars',      price = 95  },
        { name = 'cellphone',       price = 450 },
        { name = 'sim_card',        price = 35  },
        { name = 'medium_backpack', price = 320 },
        { name = 'large_backpack',  price = 550 },
    },
    ['weedshop'] = {
        { name = 'joint',          price = 25  },
        { name = 'rolling_paper',  price = 5   },
        { name = 'lighter',        price = 4   },
        { name = 'empty_weed_bag', price = 3   },
        { name = 'weed_nutrition', price = 40  },
        { name = 'water',          price = 5   },
    },
    ['gearshop'] = {
        { name = 'diving_gear',    price = 850 },
        { name = 'jerry_can',      price = 120 },
        { name = 'binoculars',     price = 95  },
        { name = 'satchel',        price = 240 },
    },
    ['leisureshop'] = {
        { name = 'parachute',       price = 950 },
        { name = 'binoculars',      price = 95  },
        { name = 'diving_gear',     price = 850 },
        { name = 'hiking_backpack', price = 780 },
        { name = 'glasses',         price = 65  },
        { name = 'hat',             price = 45  },
    },
    ['weapons'] = {
        { name = 'pistol',         price = 1800 },
        { name = 'ammo_9mm',       price = 6    },
        { name = 'armour',         price = 650  },
        { name = 'glasses',        price = 65   },
    },
    ['police'] = {
        { name = 'pistol',         price = 150 },
        { name = 'rifle',          price = 400 },
        { name = 'ammo_9mm',       price = 2   },
        { name = 'ammo_rifle',     price = 3   },
        { name = 'suppressor',     price = 120 },
        { name = 'armour',         price = 100 },
        { name = 'medkit',         price = 60  },
        { name = 'bandage',        price = 15  },
        { name = 'radio',          price = 50  },
        { name = 'binoculars',     price = 40  },
    },
    ['ambulance'] = {
        { name = 'medkit',         price = 40  },
        { name = 'bandage',        price = 10  },
        { name = 'water',          price = 2   },
        { name = 'coffee',         price = 3   },
        { name = 'radio',          price = 50  },
    },
    ['mechanic'] = {
        { name = 'repairkit',         price = 120 },
        { name = 'advancedrepairkit', price = 280 },
        { name = 'tirerepairkit',     price = 65  },
        { name = 'cleaningkit',       price = 30  },
        { name = 'jerry_can',         price = 60  },
    },
    ['prison'] = {
        { name = 'water',          price = 3   },
        { name = 'apple',          price = 3   },
        { name = 'sandwich',       price = 5   },
        { name = 'chips',          price = 4   },
    },
    ['blackmarket'] = {
        { name = 'sticky_bomb',    price = 1250 },
        { name = 'lockpick',       price = 150  },
        { name = 'zip_tie',        price = 55   },
        { name = 'mask',           price = 120  },
        { name = 'duffel',         price = 950  },
        { name = 'suppressor',     price = 1600 },
        { name = 'radioscanner',   price = 1400 },
        { name = 'laptop',         price = 2200 },
    },
    ['masks'] = {
        { name = 'mask',            price = 60  },
        { name = 'hat',             price = 45  },
        { name = 'glasses',         price = 55  },
        { name = 'watch',           price = 120 },
        { name = 'small_backpack',  price = 180 },
        { name = 'satchel',         price = 260 },
        { name = 'medium_backpack', price = 350 },
        { name = 'large_backpack',  price = 520 },
        { name = 'hiking_backpack', price = 780 },
    },
}

-- =============================================================================
-- ALL 45 SHOP LOCATIONS (IMPORTED FROM qb-shops/config.lua)
-- =============================================================================
-- The 9 vanilla 24/7 stores link via `robberyStoreId` to `gem_robbery` so they
-- share the exact same clerk ped, respect 2-4h SQL robbery lockdowns, close
-- during active holdups, and never create duplicate map blips!
Config.Locations = {
    -- 24/7 Supermarkets (9 locations — synced with gem_robbery!)
    ['strawberry_247'] = {
        label          = '24/7 Supermarket — Innocence Blvd',
        coords         = vector4(24.47, -1346.62, 29.50, 271.66),
        robberyStoreId = 'strawberry_247',
        uniform        = '247',
        scenario       = 'WORLD_HUMAN_STAND_IMPATIENT',
        targetLabel    = 'Open Shop',
        products       = 'normal',
        showBlip       = true,
        blipSprite     = 52,
        blipScale      = 0.72,
        blipColor      = 2,
    },
    ['banham_247'] = {
        label          = '24/7 Supermarket — Ineseno Rd',
        coords         = vector4(-3039.54, 584.38, 7.91, 17.27),
        robberyStoreId = 'banham_247',
        uniform        = '247',
        scenario       = 'WORLD_HUMAN_STAND_IMPATIENT',
        targetLabel    = 'Open Shop',
        products       = 'normal',
        showBlip       = true,
        blipSprite     = 52,
        blipScale      = 0.72,
        blipColor      = 2,
    },
    ['chumash_247'] = {
        label          = '24/7 Supermarket — Barbareno Rd',
        coords         = vector4(-3242.97, 1000.01, 12.83, 357.57),
        robberyStoreId = 'chumash_247',
        uniform        = '247',
        scenario       = 'WORLD_HUMAN_STAND_IMPATIENT',
        targetLabel    = 'Open Shop',
        products       = 'normal',
        showBlip       = true,
        blipSprite     = 52,
        blipScale      = 0.72,
        blipColor      = 2,
    },
    ['chiliad_247'] = {
        label          = '24/7 Supermarket — Senora Fwy (Chiliad)',
        coords         = vector4(1728.07, 6415.63, 35.04, 242.95),
        robberyStoreId = 'chiliad_247',
        uniform        = '247',
        scenario       = 'WORLD_HUMAN_STAND_IMPATIENT',
        targetLabel    = 'Open Shop',
        products       = 'normal',
        showBlip       = true,
        blipSprite     = 52,
        blipScale      = 0.72,
        blipColor      = 2,
    },
    ['sandy_247'] = {
        label          = '24/7 Supermarket — Niland Ave',
        coords         = vector4(1959.82, 3740.48, 32.34, 301.57),
        robberyStoreId = 'sandy_247',
        uniform        = '247',
        scenario       = 'WORLD_HUMAN_STAND_IMPATIENT',
        targetLabel    = 'Open Shop',
        products       = 'normal',
        showBlip       = true,
        blipSprite     = 52,
        blipScale      = 0.72,
        blipColor      = 2,
    },
    ['harmony_247'] = {
        label          = '24/7 Supermarket — Route 68',
        coords         = vector4(549.13, 2670.85, 42.16, 99.39),
        robberyStoreId = 'harmony_247',
        uniform        = '247',
        scenario       = 'WORLD_HUMAN_STAND_IMPATIENT',
        targetLabel    = 'Open Shop',
        products       = 'normal',
        showBlip       = true,
        blipSprite     = 52,
        blipScale      = 0.72,
        blipColor      = 2,
    },
    ['senora_247'] = {
        label          = '24/7 Supermarket — Senora Fwy (Desert)',
        coords         = vector4(2677.47, 3279.76, 55.24, 335.08),
        robberyStoreId = 'senora_247',
        uniform        = '247',
        scenario       = 'WORLD_HUMAN_STAND_IMPATIENT',
        targetLabel    = 'Open Shop',
        products       = 'normal',
        showBlip       = true,
        blipSprite     = 52,
        blipScale      = 0.72,
        blipColor      = 2,
    },
    ['tataviam_247'] = {
        label          = '24/7 Supermarket — Palomino Fwy',
        coords         = vector4(2556.66, 380.84, 108.62, 356.67),
        robberyStoreId = 'tataviam_247',
        uniform        = '247',
        scenario       = 'WORLD_HUMAN_STAND_IMPATIENT',
        targetLabel    = 'Open Shop',
        products       = 'normal',
        showBlip       = true,
        blipSprite     = 52,
        blipScale      = 0.72,
        blipColor      = 2,
    },
    ['vinewood_247'] = {
        label          = '24/7 Supermarket — Clinton Ave',
        coords         = vector4(372.66, 326.98, 103.57, 253.73),
        robberyStoreId = 'vinewood_247',
        uniform        = '247',
        scenario       = 'WORLD_HUMAN_STAND_IMPATIENT',
        targetLabel    = 'Open Shop',
        products       = 'normal',
        showBlip       = true,
        blipSprite     = 52,
        blipScale      = 0.72,
        blipColor      = 2,
    },

    -- LTD Gasoline (5 locations)
    ['ltdgasoline'] = {
        label = 'LTD Gasoline', coords = vector4(-47.02, -1758.23, 29.42, 45.05),
        uniform = 'ltd', scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetLabel = 'Open Shop', products = 'normal', showBlip = true, blipSprite = 52, blipScale = 0.65, blipColor = 0,
    },
    ['ltdgasoline2'] = {
        label = 'LTD Gasoline', coords = vector4(-706.06, -913.97, 19.22, 88.04),
        uniform = 'ltd', scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetLabel = 'Open Shop', products = 'normal', showBlip = true, blipSprite = 52, blipScale = 0.65, blipColor = 0,
    },
    ['ltdgasoline3'] = {
        label = 'LTD Gasoline', coords = vector4(-1820.02, 794.03, 138.09, 135.45),
        uniform = 'ltd', scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetLabel = 'Open Shop', products = 'normal', showBlip = true, blipSprite = 52, blipScale = 0.65, blipColor = 0,
    },
    ['ltdgasoline4'] = {
        label = 'LTD Gasoline', coords = vector4(1164.71, -322.94, 69.21, 101.72),
        uniform = 'ltd', scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetLabel = 'Open Shop', products = 'normal', showBlip = true, blipSprite = 52, blipScale = 0.65, blipColor = 0,
    },
    ['ltdgasoline5'] = {
        label = 'LTD Gasoline', coords = vector4(1697.87, 4922.96, 42.06, 324.71),
        uniform = 'ltd', scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetLabel = 'Open Shop', products = 'normal', showBlip = true, blipSprite = 52, blipScale = 0.65, blipColor = 0,
    },

    -- Rob's Liquor (5 locations)
    ['robsliquor'] = {
        label = "Rob's Liquor", coords = vector4(-1221.58, -908.15, 12.33, 35.49),
        uniform = 'liquor', scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetLabel = 'Open Liquor Store', products = 'liquor', showBlip = true, blipSprite = 52, blipScale = 0.65, blipColor = 0,
    },
    ['robsliquor2'] = {
        label = "Rob's Liquor", coords = vector4(-1486.59, -377.68, 40.16, 139.51),
        uniform = 'liquor', scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetLabel = 'Open Liquor Store', products = 'liquor', showBlip = true, blipSprite = 52, blipScale = 0.65, blipColor = 0,
    },
    ['robsliquor3'] = {
        label = "Rob's Liquor", coords = vector4(-2966.39, 391.42, 15.04, 87.48),
        uniform = 'liquor', scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetLabel = 'Open Liquor Store', products = 'liquor', showBlip = true, blipSprite = 52, blipScale = 0.65, blipColor = 0,
    },
    ['robsliquor4'] = {
        label = "Rob's Liquor", coords = vector4(1165.17, 2710.88, 38.16, 179.43),
        uniform = 'liquor', scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetLabel = 'Open Liquor Store', products = 'liquor', showBlip = true, blipSprite = 52, blipScale = 0.65, blipColor = 0,
    },
    ['robsliquor5'] = {
        label = "Rob's Liquor", coords = vector4(1134.20, -982.91, 46.42, 277.24),
        uniform = 'liquor', scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetLabel = 'Open Liquor Store', products = 'liquor', showBlip = true, blipSprite = 52, blipScale = 0.65, blipColor = 0,
    },

    -- Hardware Stores (3 locations)
    ['hardware'] = {
        label = 'Hardware Store', coords = vector4(45.68, -1749.04, 29.61, 53.13),
        ped = `mp_m_waremech_01`, scenario = 'WORLD_HUMAN_CLIPBOARD',
        targetLabel = 'Open Hardware Store', products = 'hardware', showBlip = true, blipSprite = 402, blipScale = 0.78, blipColor = 0,
    },
    ['hardware2'] = {
        label = 'Hardware Store', coords = vector4(2747.71, 3472.85, 55.67, 255.08),
        ped = `mp_m_waremech_01`, scenario = 'WORLD_HUMAN_CLIPBOARD',
        targetLabel = 'Open Hardware Store', products = 'hardware', showBlip = true, blipSprite = 402, blipScale = 0.78, blipColor = 0,
    },
    ['hardware3'] = {
        label = 'Hardware Store', coords = vector4(-421.83, 6136.13, 31.88, 228.20),
        ped = `mp_m_waremech_01`, scenario = 'WORLD_HUMAN_CLIPBOARD',
        targetLabel = 'Open Hardware Store', products = 'hardware', showBlip = true, blipSprite = 402, blipScale = 0.78, blipColor = 0,
    },

    -- Ammu-Nation (11 locations)
    ['ammunation']   = { label = 'Ammu-Nation', coords = vector4(-661.96,  -933.53,  21.83, 177.05), ped = `s_m_y_ammucity_01`, scenario = 'WORLD_HUMAN_COP_IDLES', targetLabel = 'Open Ammu-Nation', products = 'weapons', showBlip = true, blipSprite = 110, blipScale = 0.65, blipColor = 0 },
    ['ammunation2']  = { label = 'Ammu-Nation', coords = vector4( 809.68, -2159.13,  29.62,   1.43), ped = `s_m_y_ammucity_01`, scenario = 'WORLD_HUMAN_COP_IDLES', targetLabel = 'Open Ammu-Nation', products = 'weapons', showBlip = true, blipSprite = 110, blipScale = 0.65, blipColor = 0 },
    ['ammunation3']  = { label = 'Ammu-Nation', coords = vector4(1692.67,  3761.38,  34.71, 227.65), ped = `s_m_y_ammucity_01`, scenario = 'WORLD_HUMAN_COP_IDLES', targetLabel = 'Open Ammu-Nation', products = 'weapons', showBlip = true, blipSprite = 110, blipScale = 0.65, blipColor = 0 },
    ['ammunation4']  = { label = 'Ammu-Nation', coords = vector4(-331.23,  6085.37,  31.45, 228.02), ped = `s_m_y_ammucity_01`, scenario = 'WORLD_HUMAN_COP_IDLES', targetLabel = 'Open Ammu-Nation', products = 'weapons', showBlip = true, blipSprite = 110, blipScale = 0.65, blipColor = 0 },
    ['ammunation5']  = { label = 'Ammu-Nation', coords = vector4( 253.63,   -51.02,  69.94,  72.91), ped = `s_m_y_ammucity_01`, scenario = 'WORLD_HUMAN_COP_IDLES', targetLabel = 'Open Ammu-Nation', products = 'weapons', showBlip = true, blipSprite = 110, blipScale = 0.65, blipColor = 0 },
    ['ammunation6']  = { label = 'Ammu-Nation', coords = vector4(  23.00, -1105.67,  29.80, 162.91), ped = `s_m_y_ammucity_01`, scenario = 'WORLD_HUMAN_COP_IDLES', targetLabel = 'Open Ammu-Nation', products = 'weapons', showBlip = true, blipSprite = 110, blipScale = 0.65, blipColor = 0 },
    ['ammunation7']  = { label = 'Ammu-Nation', coords = vector4(2567.48,   292.59, 108.73, 349.68), ped = `s_m_y_ammucity_01`, scenario = 'WORLD_HUMAN_COP_IDLES', targetLabel = 'Open Ammu-Nation', products = 'weapons', showBlip = true, blipSprite = 110, blipScale = 0.65, blipColor = 0 },
    ['ammunation8']  = { label = 'Ammu-Nation', coords = vector4(-1118.59, 2700.05,  18.55, 221.89), ped = `s_m_y_ammucity_01`, scenario = 'WORLD_HUMAN_COP_IDLES', targetLabel = 'Open Ammu-Nation', products = 'weapons', showBlip = true, blipSprite = 110, blipScale = 0.65, blipColor = 0 },
    ['ammunation9']  = { label = 'Ammu-Nation', coords = vector4( 841.92, -1035.32,  28.19,   1.56), ped = `s_m_y_ammucity_01`, scenario = 'WORLD_HUMAN_COP_IDLES', targetLabel = 'Open Ammu-Nation', products = 'weapons', showBlip = true, blipSprite = 110, blipScale = 0.65, blipColor = 0 },
    ['ammunation10'] = { label = 'Ammu-Nation', coords = vector4(-1304.19, -395.12,  36.70,  75.03), ped = `s_m_y_ammucity_01`, scenario = 'WORLD_HUMAN_COP_IDLES', targetLabel = 'Open Ammu-Nation', products = 'weapons', showBlip = true, blipSprite = 110, blipScale = 0.65, blipColor = 0 },
    ['ammunation11'] = { label = 'Ammu-Nation', coords = vector4(-3173.31, 1088.85,  20.84, 244.18), ped = `s_m_y_ammucity_01`, scenario = 'WORLD_HUMAN_COP_IDLES', targetLabel = 'Open Ammu-Nation', products = 'weapons', showBlip = true, blipSprite = 110, blipScale = 0.65, blipColor = 0 },

    -- Specialty Shops
    ['weedshop'] = {
        label = 'Smoke On The Water', coords = vector4(-1168.26, -1573.20, 4.66, 105.24),
        ped = `a_m_y_hippy_01`, scenario = 'WORLD_HUMAN_AA_SMOKE',
        targetLabel = 'Open Smoke Shop', products = 'weedshop', showBlip = true, blipSprite = 140, blipScale = 0.78, blipColor = 2,
    },
    ['seaword'] = {
        label = 'Sea Word', coords = vector4(-1687.03, -1072.18, 13.15, 52.93),
        ped = `a_m_y_beach_01`, scenario = 'WORLD_HUMAN_STAND_IMPATIENT',
        targetLabel = 'Open Sea Word', products = 'gearshop', showBlip = true, blipSprite = 52, blipScale = 0.75, blipColor = 3,
    },
    ['leisureshop'] = {
        label = 'Leisure Shop', coords = vector4(-1505.91, 1511.95, 115.29, 257.13),
        ped = `a_m_y_beach_01`, scenario = 'WORLD_HUMAN_STAND_MOBILE_CLUBHOUSE',
        targetLabel = 'Open Leisure Shop', products = 'leisureshop', showBlip = true, blipSprite = 52, blipScale = 0.75, blipColor = 2,
    },

    -- Job-Gated Armories & Workshops (no public map blips)
    ['police'] = {
        label = 'Police Armory', coords = vector4(461.85, -981.07, 30.69, 91.59),
        ped = `mp_m_securoguard_01`, scenario = 'WORLD_HUMAN_COP_IDLES',
        targetLabel = 'Open Police Armory', products = 'police', requiredJob = 'police', showBlip = false,
    },
    ['ambulance'] = {
        label = 'Medical Supply', coords = vector4(309.93, -602.94, 43.29, 71.08),
        ped = `s_m_m_doctor_01`, scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetLabel = 'Open Medical Supply', products = 'ambulance', requiredJob = 'ambulance', showBlip = false,
    },
    ['mechanic'] = {
        label = 'Mechanic Supply', coords = vector4(-343.66, -140.78, 39.02, 0.0),
        ped = false, targetLabel = 'Open Mechanic Supply', products = 'mechanic', requiredJob = 'mechanic', showBlip = false,
    },
    ['mechanic2'] = {
        label = 'Mechanic Supply', coords = vector4(1189.36, 2641.00, 38.44, 0.0),
        ped = false, targetLabel = 'Open Mechanic Supply', products = 'mechanic', requiredJob = 'mechanic', showBlip = false,
    },
    ['mechanic3'] = {
        label = 'Mechanic Supply', coords = vector4(-1156.56, -1999.85, 13.19, 0.0),
        ped = false, targetLabel = 'Open Mechanic Supply', products = 'mechanic', requiredJob = 'mechanic', showBlip = false,
    },
    ['bennys'] = {
        label = "Benny's Supply", coords = vector4(-195.80, -1318.24, 31.08, 0.0),
        ped = false, targetLabel = 'Open Mechanic Supply', products = 'mechanic', requiredJob = 'mechanic', showBlip = false,
    },
    ['beeker'] = {
        label = "Beeker's Supply", coords = vector4(100.92, 6616.00, 32.47, 0.0),
        ped = false, targetLabel = 'Open Mechanic Supply', products = 'mechanic', requiredJob = 'mechanic', showBlip = false,
    },

    -- Prison Canteen, Vespucci Masks & Black Market
    ['prison'] = {
        label = 'Prison Canteen', coords = vector4(1777.59, 2560.52, 44.62, 187.83),
        ped = false, targetLabel = 'Open Canteen', products = 'prison', showBlip = true, blipSprite = 52, blipScale = 0.72, blipColor = 0,
    },
    ['vespuccimasks'] = {
        label = 'Vespucci Movie Masks', coords = vector4(-1207.65, -1456.88, 4.38, 36.0),
        ped = false, targetLabel = 'Browse Masks & Gear', products = 'masks', showBlip = true, blipSprite = 362, blipScale = 0.72, blipColor = 0,
    },
    ['blackmarket'] = {
        label = 'Black Market', coords = vector4(-594.70, -1616.36, 33.01, 170.68),
        ped = `a_m_y_smartcaspat_01`, scenario = 'WORLD_HUMAN_AA_SMOKE',
        targetLabel = 'Browse Goods', products = 'blackmarket', showBlip = false,
    },
}

-- =============================================================================
-- CLOTHING STORES (ALL 14 VANILLA GTA V LOCATIONS FROM qb-clothing)
-- =============================================================================
-- Integrates directly with `ewe-core:UpdateAppearance` & `ewe-inventory` cash,
-- automatically skipping fields claimed by `GlobalState.eweEquipmentFields`.
Config.ClothingMaxDist = 12.0

Config.ClothingPrices = {
    top       = 65, -- Tops & Jackets
    shirt     = 30, -- Undershirts
    arms      = 20, -- Arms & Gloves
    pants     = 55, -- Trousers / Pants
    shoes     = 50, -- Shoes
    decal     = 15, -- Decals & Badges
    hat       = 35, -- Fallback if not managed by ewe-inventory
    glasses   = 40,
    mask      = 45,
    ears      = 25,
    watch     = 75,
    bracelet  = 35,
    accessory = 35,
}

Config.ClothingStores = {
    -- Each store has `coords` (prompt/blip) + predetermined `showroom = vector4(x, y, z, heading)`
    -- sourced from verified vanilla interior fitting spots (clear backdrop & lighting).
    ['binco_strawberry']    = { label = 'Binco (Strawberry)',          brand = 'binco',     coords = vector3(   75.95, -1392.89, 29.38), showroom = vector4(   75.39, -1398.28, 29.38,   6.73), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['binco_textile']       = { label = 'Binco (Textile City)',        brand = 'binco',     coords = vector3(  425.24,  -806.01, 29.49), showroom = vector4(  425.91,  -801.03, 29.49, 177.79), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['binco_vespucci']      = { label = 'Binco (Vespucci Canals)',     brand = 'binco',     coords = vector3( -822.19, -1074.13, 11.33), showroom = vector4( -827.39, -1075.93, 11.33, 294.31), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['suburban_hawick']     = { label = 'Suburban (Hawick Ave)',       brand = 'suburban',  coords = vector3(  121.76,  -224.60, 54.56), showroom = vector4(  124.82,  -224.36, 54.56, 335.41), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['suburban_delperro']   = { label = 'Suburban (Del Perro)',        brand = 'suburban',  coords = vector3(-1192.94,  -772.69, 17.33), showroom = vector4(-1192.61,  -768.40, 17.32, 216.60), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['suburban_chumash']    = { label = 'Suburban (Chumash)',          brand = 'suburban',  coords = vector3(-3171.45,  1043.86, 20.86), showroom = vector4(-3171.32,  1043.56, 20.86, 334.30), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['suburban_harmony']    = { label = 'Suburban (Harmony)',          brand = 'suburban',  coords = vector3(  615.18,  2762.93, 42.09), showroom = vector4(  615.35,  2762.72, 42.09, 170.51), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['ponsonbys_rockford']  = { label = 'Ponsonbys (Rockford Hills)',  brand = 'ponsonbys', coords = vector3( -712.22,  -155.35, 37.42), showroom = vector4( -705.50,  -149.22, 37.42, 122.00), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['ponsonbys_burton']    = { label = 'Ponsonbys (Burton)',          brand = 'ponsonbys', coords = vector3( -162.66,  -303.40, 39.73), showroom = vector4( -168.73,  -301.41, 39.73, 238.67), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['ponsonbys_morningwd'] = { label = 'Ponsonbys (Morningwood)',     brand = 'ponsonbys', coords = vector3(-1450.71,  -236.83, 49.81), showroom = vector4(-1445.86,  -240.78, 49.82,  36.17), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['discount_grapeseed']  = { label = 'Discount Store (Grapeseed)',  brand = 'discount',  coords = vector3( 1693.32,  4823.48, 42.06), showroom = vector4( 1693.20,  4828.11, 42.07, 188.66), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['discount_paleto']     = { label = 'Discount Store (Paleto Bay)', brand = 'discount',  coords = vector3(    4.25,  6512.81, 31.88), showroom = vector4(    9.22,  6515.74, 31.88, 131.27), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['discount_senora']     = { label = 'Discount Store (Senora)',     brand = 'discount',  coords = vector3( 1196.79,  2709.56, 38.22), showroom = vector4( 1191.61,  2710.91, 38.22, 269.96), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
    ['discount_route68']    = { label = 'Discount Store (Route 68)',   brand = 'discount',  coords = vector3(-1100.96,  2710.21, 19.11), showroom = vector4(-1105.52,  2707.79, 19.11, 317.19), showBlip = true, blipSprite = 73, blipColor = 47, blipScale = 0.68 },
}
