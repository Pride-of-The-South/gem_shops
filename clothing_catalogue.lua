-- =============================================================================
-- gem_shops :: Curated GTA 6-Style Clothing Catalogue (Zero Clipping)
-- =============================================================================
-- Every top automatically pairs its exact matching `arms` (Component 3) and
-- safe default `shirt` (Component 8) so players NEVER touch raw arm sliders
-- or deal with disappearing elbows / chest clipping.
--
-- Brands:
--   'discount'  -> Discount Store (budget basics, workwear, trainers)
--   'binco'     -> Binco (everyday casual wear, hoodies, jeans, boots)
--   'suburban'  -> Suburban (streetwear, bombers, leather, cargos, high-tops)
--   'ponsonbys' -> Ponsonbys (suits, blazers, overcoats, tailored slacks, dress shoes)
-- =============================================================================

Config = Config or {}

Config.BrandMeta = {
    discount  = { name = 'Discount Store', tagline = 'Everyday Basics & Workwear', accent = '#60a5fa' },
    binco     = { name = 'Binco',          tagline = 'Casual Street & Basics',     accent = '#f59e0b' },
    suburban  = { name = 'Suburban',       tagline = 'Streetwear & Outerwear',     accent = '#a855f7' },
    ponsonbys = { name = 'Ponsonbys',      tagline = 'Luxury Tailoring & Formal',  accent = '#eab308' },
}

-- Safe blank undershirt per gender (used automatically for all closed tops)
Config.BlankUndershirt = {
    male   = 15,
    female = 14,
}

-- Optional gloves mapped safely from the current top's `armType` (zero elbow clipping!)
-- armType: 'short' | 'long' | 'suit' | 'bare'
Config.GloveStyles = {
    { id = 'none',       label = 'No Gloves',      price = 0  },
    { id = 'driving',    label = 'Leather Gloves', price = 45 },
    { id = 'fingerless', label = 'Fingerless',     price = 35 },
    { id = 'tactical',   label = 'Tactical Gloves',price = 60 },
}

Config.GloveArmMap = {
    male = {
        none       = { short = { 0, 0 },  long = { 1, 0 },  suit = { 4, 0 },  bare = { 15, 0 } },
        driving    = { short = { 19, 0 }, long = { 20, 0 }, suit = { 23, 0 }, bare = { 19, 0 } },
        fingerless = { short = { 52, 0 }, long = { 53, 0 }, suit = { 56, 0 }, bare = { 52, 0 } },
        tactical   = { short = { 30, 0 }, long = { 31, 0 }, suit = { 34, 0 }, bare = { 30, 0 } },
    },
    female = {
        none       = { short = { 14, 0 }, long = { 3, 0 },  suit = { 1, 0 },  bare = { 15, 0 } },
        driving    = { short = { 20, 0 }, long = { 22, 0 }, suit = { 20, 0 }, bare = { 20, 0 } },
        fingerless = { short = { 59, 0 }, long = { 60, 0 }, suit = { 59, 0 }, bare = { 59, 0 } },
        tactical   = { short = { 33, 0 }, long = { 34, 0 }, suit = { 33, 0 }, bare = { 33, 0 } },
    },
}

-- Curated catalogue indexed by gender ('male' | 'female')
-- Each entry has a stable `id` used for SQL `gem_wardrobe` ownership!
Config.ClothingCatalogue = {
    male = {
        -- =====================================================================
        -- TOPS (Component 11) — Auto-paired with arms + safe undershirt!
        -- =====================================================================
        tops = {
            -- Discount Store (Basics & Workwear)
            { id = 'm_top_basic_tee',    label = 'Classic Crew Tee',       cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 25,  drawable = 0,  arms = 0,  armType = 'short', shirt = 15, open = false },
            { id = 'm_top_fitted_tee',   label = 'Fitted Pocket Tee',      cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 30,  drawable = 1,  arms = 0,  armType = 'short', shirt = 15, open = false },
            { id = 'm_top_tank',         label = 'Athletic Tank Top',      cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 20,  drawable = 5,  arms = 15, armType = 'bare',  shirt = 15, open = false },
            { id = 'm_top_polo',         label = 'Classic Polo Shirt',     cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 45,  drawable = 9,  arms = 0,  armType = 'short', shirt = 15, open = false },
            { id = 'm_top_work_polo',    label = 'Utility Work Polo',      cat = 'T-Shirts', brands = { 'discount' },          price = 40,  drawable = 22, arms = 0,  armType = 'short', shirt = 15, open = false },
            { id = 'm_top_henley',       label = 'Long-Sleeve Henley',     cat = 'Hoodies',  brands = { 'discount', 'binco' }, price = 50,  drawable = 12, arms = 1,  armType = 'long',  shirt = 15, open = false },
            { id = 'm_top_work_jacket',  label = 'Canvas Work Jacket',     cat = 'Jackets',  brands = { 'discount', 'binco' }, price = 85,  drawable = 56, arms = 1,  armType = 'long',  shirt = 15, open = false },

            -- Binco (Casual Street & Basics)
            { id = 'm_top_casual_tee',   label = 'Everyday Graphic Tee',   cat = 'T-Shirts', brands = { 'binco', 'suburban' }, price = 45,  drawable = 16, arms = 0,  armType = 'short', shirt = 15, open = false },
            { id = 'm_top_pullover',     label = 'Everyday Hoodie',        cat = 'Hoodies',  brands = { 'binco', 'discount' }, price = 65,  drawable = 42, arms = 1,  armType = 'long',  shirt = 15, open = false },
            { id = 'm_top_zip_hoodie',   label = 'Open Zip Hoodie',        cat = 'Hoodies',  brands = { 'binco', 'suburban' }, price = 80,  drawable = 7,  arms = 1,  armType = 'long',  shirt = 0,  open = true  },
            { id = 'm_top_track_jkt',    label = 'Retro Track Jacket',     cat = 'Jackets',  brands = { 'binco', 'suburban' }, price = 95,  drawable = 57, arms = 1,  armType = 'long',  shirt = 15, open = false },

            -- Suburban (Streetwear, Flannels, Outerwear)
            { id = 'm_top_flannel',      label = 'Button-Down Flannel',    cat = 'Shirts',   brands = { 'suburban', 'binco' }, price = 75,  drawable = 13, arms = 11, armType = 'long',  shirt = 15, open = false },
            { id = 'm_top_short_shirt',  label = 'Patterned Camp Shirt',   cat = 'Shirts',   brands = { 'suburban' },          price = 85,  drawable = 26, arms = 0,  armType = 'short', shirt = 15, open = false },
            { id = 'm_top_street_hood',  label = 'Heavyweight Hoodie',     cat = 'Hoodies',  brands = { 'suburban' },          price = 115, drawable = 43, arms = 1,  armType = 'long',  shirt = 15, open = false },
            { id = 'm_top_bomber',       label = 'Street Bomber Jacket',   cat = 'Jackets',  brands = { 'suburban' },          price = 165, drawable = 14, arms = 1,  armType = 'long',  shirt = 15, open = false },
            { id = 'm_top_denim',        label = 'Denim Trucker Jacket',   cat = 'Jackets',  brands = { 'suburban' },          price = 185, drawable = 38, arms = 1,  armType = 'long',  shirt = 0,  open = true  },
            { id = 'm_top_biker',        label = 'Leather Biker Jacket',   cat = 'Jackets',  brands = { 'suburban' },          price = 260, drawable = 37, arms = 1,  armType = 'long',  shirt = 0,  open = true  },
            { id = 'm_top_varsity',      label = 'Varsity Bomber Jacket',  cat = 'Jackets',  brands = { 'suburban' },          price = 210, drawable = 64, arms = 1,  armType = 'long',  shirt = 0,  open = true  },

            -- Ponsonbys (Formal, Tailored Blazers, Overcoats)
            { id = 'm_top_dress_shirt',  label = 'Tailored Dress Shirt',   cat = 'Formal',   brands = { 'ponsonbys' },         price = 180, drawable = 28, arms = 11, armType = 'long',  shirt = 15, open = false },
            { id = 'm_top_suit_jkt',     label = 'Tailored Suit Jacket',   cat = 'Formal',   brands = { 'ponsonbys' },         price = 420, drawable = 3,  arms = 4,  armType = 'suit',  shirt = 4,  open = true, formal = true },
            { id = 'm_top_wool_blazer',  label = 'Classic Wool Blazer',    cat = 'Formal',   brands = { 'ponsonbys' },         price = 380, drawable = 4,  arms = 4,  armType = 'suit',  shirt = 10, open = true, formal = true },
            { id = 'm_top_fitted_suit',  label = 'Executive Suit Coat',    cat = 'Formal',   brands = { 'ponsonbys' },         price = 490, drawable = 10, arms = 4,  armType = 'suit',  shirt = 4,  open = true, formal = true },
            { id = 'm_top_dbl_breast',   label = 'Double-Breasted Suit',   cat = 'Formal',   brands = { 'ponsonbys' },         price = 540, drawable = 20, arms = 4,  armType = 'suit',  shirt = 31, open = true, formal = true },
            { id = 'm_top_dress_coat',   label = 'Open Dress Coat',        cat = 'Formal',   brands = { 'ponsonbys' },         price = 460, drawable = 31, arms = 4,  armType = 'suit',  shirt = 10, open = true, formal = true },
            { id = 'm_top_overcoat',     label = 'Cashmere Overcoat',      cat = 'Formal',   brands = { 'ponsonbys' },         price = 680, drawable = 72, arms = 1,  armType = 'long',  shirt = 4,  open = true, formal = true },
        },

        -- =====================================================================
        -- UNDERSHIRTS (Component 8) — Shown ONLY when wearing an open jacket!
        -- =====================================================================
        shirts = {
            { id = 'm_und_none',         label = 'None (Open)',            cat = 'Casual',   brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 0,   drawable = 15 },
            { id = 'm_und_fitted_tee',   label = 'Fitted Crew Under-Tee',  cat = 'Casual',   brands = { 'discount', 'binco', 'suburban' },              price = 25,  drawable = 0  },
            { id = 'm_und_classic_tee',  label = 'Soft Cotton Under-Tee',  cat = 'Casual',   brands = { 'discount', 'binco', 'suburban' },              price = 30,  drawable = 1  },
            { id = 'm_und_vneck',        label = 'Ribbed Under-Tee',       cat = 'Casual',   brands = { 'binco', 'suburban' },                          price = 35,  drawable = 2  },
            { id = 'm_und_graphic',      label = 'Street Under-Tee',       cat = 'Casual',   brands = { 'suburban' },                                   price = 45,  drawable = 23 },
            { id = 'm_und_dress',        label = 'Crisp Dress Shirt',      cat = 'Formal',   brands = { 'ponsonbys', 'suburban' },                      price = 95,  drawable = 4  },
            { id = 'm_und_open_collar',  label = 'Open-Collar Shirt',      cat = 'Formal',   brands = { 'ponsonbys', 'suburban' },                      price = 110, drawable = 10 },
            { id = 'm_und_tucked',       label = 'Tucked Formal Shirt',    cat = 'Formal',   brands = { 'ponsonbys' },                                  price = 125, drawable = 31 },
        },

        -- =====================================================================
        -- PANTS & SHORTS (Component 4)
        -- =====================================================================
        pants = {
            { id = 'm_pnt_classic_jean', label = 'Classic Straight Jeans', cat = 'Jeans',    brands = { 'discount', 'binco' }, price = 45,  drawable = 0  },
            { id = 'm_pnt_regular_jean', label = 'Everyday Denim Jeans',   cat = 'Jeans',    brands = { 'discount', 'binco' }, price = 50,  drawable = 1  },
            { id = 'm_pnt_sweats',       label = 'Relaxed Sweatpants',     cat = 'Casual',   brands = { 'discount', 'binco' }, price = 35,  drawable = 5  },
            { id = 'm_pnt_cargo_short',  label = 'Utility Cargo Shorts',   cat = 'Shorts',   brands = { 'discount', 'binco' }, price = 35,  drawable = 6  },
            { id = 'm_pnt_work_pants',   label = 'Heavy Work Trousers',    cat = 'Workwear', brands = { 'discount' },          price = 55,  drawable = 7  },
            { id = 'm_pnt_slim_jean',    label = 'Slim Fit Jeans',         cat = 'Jeans',    brands = { 'suburban', 'binco' }, price = 85,  drawable = 4  },
            { id = 'm_pnt_cargo',        label = 'Tactical Cargo Pants',   cat = 'Street',   brands = { 'suburban' },          price = 110, drawable = 9  },
            { id = 'm_pnt_chino_short',  label = 'Tailored Chino Shorts',  cat = 'Shorts',   brands = { 'suburban', 'binco' }, price = 60,  drawable = 15 },
            { id = 'm_pnt_board_short',  label = 'Board Shorts',           cat = 'Shorts',   brands = { 'suburban', 'discount'},price = 45, drawable = 16 },
            { id = 'm_pnt_chinos',       label = 'Streetwear Chinos',      cat = 'Street',   brands = { 'suburban' },          price = 95,  drawable = 26 },
            { id = 'm_pnt_suit',         label = 'Tailored Suit Trousers', cat = 'Formal',   brands = { 'ponsonbys' },         price = 220, drawable = 10 },
            { id = 'm_pnt_pleated',      label = 'Pleated Dress Slacks',   cat = 'Formal',   brands = { 'ponsonbys' },         price = 240, drawable = 24 },
            { id = 'm_pnt_slim_suit',    label = 'Slim Suit Trousers',     cat = 'Formal',   brands = { 'ponsonbys' },         price = 260, drawable = 25 },
            { id = 'm_pnt_formal',       label = 'Executive Dress Pants',  cat = 'Formal',   brands = { 'ponsonbys' },         price = 290, drawable = 28 },
        },

        -- =====================================================================
        -- FOOTWEAR (Component 6)
        -- =====================================================================
        shoes = {
            { id = 'm_sho_sneakers',     label = 'Everyday Sneakers',      cat = 'Sneakers', brands = { 'discount', 'binco' }, price = 45,  drawable = 1  },
            { id = 'm_sho_canvas',       label = 'Low Canvas Shoes',       cat = 'Sneakers', brands = { 'discount', 'binco' }, price = 40,  drawable = 5  },
            { id = 'm_sho_work_boots',   label = 'Steel-Cap Work Boots',   cat = 'Boots',    brands = { 'discount', 'binco' }, price = 75,  drawable = 12 },
            { id = 'm_sho_slides',       label = 'Casual Slides',          cat = 'Casual',   brands = { 'discount', 'binco' }, price = 25,  drawable = 16 },
            { id = 'm_sho_hightops',     label = 'High-Top Sneakers',      cat = 'Sneakers', brands = { 'suburban', 'binco' }, price = 115, drawable = 4  },
            { id = 'm_sho_trainers',     label = 'Street Trainers',        cat = 'Sneakers', brands = { 'suburban' },          price = 130, drawable = 7  },
            { id = 'm_sho_skate',        label = 'Low Skate Shoes',        cat = 'Sneakers', brands = { 'suburban' },          price = 95,  drawable = 9  },
            { id = 'm_sho_lace_boots',   label = 'Heavy Lace-Up Boots',    cat = 'Boots',    brands = { 'suburban' },          price = 155, drawable = 24 },
            { id = 'm_sho_runners',      label = 'Performance Runners',    cat = 'Sneakers', brands = { 'suburban' },          price = 140, drawable = 31 },
            { id = 'm_sho_oxfords',      label = 'Polished Oxfords',       cat = 'Formal',   brands = { 'ponsonbys' },         price = 210, drawable = 10 },
            { id = 'm_sho_loafers',      label = 'Italian Leather Loafers',cat = 'Formal',   brands = { 'ponsonbys' },         price = 260, drawable = 15 },
            { id = 'm_sho_dress',        label = 'Formal Dress Shoes',     cat = 'Formal',   brands = { 'ponsonbys' },         price = 240, drawable = 20 },
            { id = 'm_sho_chelsea',      label = 'Suede Chelsea Boots',    cat = 'Formal',   brands = { 'ponsonbys', 'suburban'},price = 230, drawable = 21 },
        },

        -- =====================================================================
        -- ONE-CLICK COORDINATED COMPLETE OUTFITS PER BRAND
        -- =====================================================================
        outfits = {
            { id = 'm_fit_work',     label = 'Depot Workwear',     brand = 'discount',  top = 'm_top_work_jacket', topTex = 0, pants = 'm_pnt_work_pants',   pantsTex = 0, shoes = 'm_sho_work_boots', shoesTex = 0 },
            { id = 'm_fit_basics',   label = 'Weekend Casual',     brand = 'binco',     top = 'm_top_pullover',    topTex = 0, pants = 'm_pnt_classic_jean', pantsTex = 0, shoes = 'm_sho_sneakers',   shoesTex = 0 },
            { id = 'm_fit_biker',    label = 'Vinewood Street',    brand = 'suburban',  top = 'm_top_biker',       topTex = 0, shirt = 'm_und_fitted_tee', shirtTex = 0, pants = 'm_pnt_slim_jean', pantsTex = 0, shoes = 'm_sho_lace_boots', shoesTex = 0 },
            { id = 'm_fit_bomber',   label = 'Del Perro Bomber',   brand = 'suburban',  top = 'm_top_bomber',      topTex = 0, pants = 'm_pnt_cargo',        pantsTex = 0, shoes = 'm_sho_hightops',   shoesTex = 0 },
            { id = 'm_fit_exec',     label = 'Rockford Executive', brand = 'ponsonbys', top = 'm_top_fitted_suit', topTex = 0, shirt = 'm_und_dress',      shirtTex = 0, pants = 'm_pnt_suit',      pantsTex = 0, shoes = 'm_sho_oxfords',    shoesTex = 0 },
            { id = 'm_fit_overcoat', label = 'Evening Overcoat',   brand = 'ponsonbys', top = 'm_top_overcoat',    topTex = 0, shirt = 'm_und_open_collar',shirtTex = 0, pants = 'm_pnt_slim_suit', pantsTex = 0, shoes = 'm_sho_chelsea',    shoesTex = 0 },
        },
    },

    female = {
        tops = {
            -- Discount Store & Binco
            { id = 'f_top_basic_tee',    label = 'Classic Crew Tee',       cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 25,  drawable = 0,  arms = 14, armType = 'short', shirt = 14, open = false },
            { id = 'f_top_scoop_tee',    label = 'Fitted Scoop Tee',       cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 30,  drawable = 2,  arms = 14, armType = 'short', shirt = 14, open = false },
            { id = 'f_top_tank',         label = 'Ribbed Tank Top',        cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 20,  drawable = 4,  arms = 15, armType = 'bare',  shirt = 14, open = false },
            { id = 'f_top_casual_shirt', label = 'Casual Short-Sleeve',    cat = 'Shirts',   brands = { 'discount', 'binco' }, price = 40,  drawable = 9,  arms = 14, armType = 'short', shirt = 14, open = false },
            { id = 'f_top_polo',         label = 'Classic Polo Shirt',     cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 45,  drawable = 14, arms = 14, armType = 'short', shirt = 14, open = false },
            { id = 'f_top_relaxed_tee',  label = 'Relaxed Everyday Tee',   cat = 'T-Shirts', brands = { 'binco', 'suburban' }, price = 45,  drawable = 16, arms = 14, armType = 'short', shirt = 14, open = false },
            { id = 'f_top_hoodie',       label = 'Everyday Hoodie',        cat = 'Hoodies',  brands = { 'binco', 'discount' }, price = 65,  drawable = 32, arms = 3,  armType = 'long',  shirt = 14, open = false },
            { id = 'f_top_work_shirt',   label = 'Utility Overshirt',      cat = 'Shirts',   brands = { 'discount', 'binco' }, price = 60,  drawable = 49, arms = 3,  armType = 'long',  shirt = 14, open = false },

            -- Suburban
            { id = 'f_top_denim',        label = 'Street Denim Jacket',    cat = 'Jackets',  brands = { 'suburban', 'binco' }, price = 145, drawable = 1,  arms = 3,  armType = 'long',  shirt = 2,  open = true  },
            { id = 'f_top_zip_hoodie',   label = 'Open Zip Hoodie',        cat = 'Hoodies',  brands = { 'suburban', 'binco' }, price = 85,  drawable = 3,  arms = 3,  armType = 'long',  shirt = 2,  open = true  },
            { id = 'f_top_crop',         label = 'Cropped Street Top',     cat = 'T-Shirts', brands = { 'suburban' },          price = 55,  drawable = 5,  arms = 15, armType = 'bare',  shirt = 14, open = false },
            { id = 'f_top_track',        label = 'Retro Track Jacket',     cat = 'Jackets',  brands = { 'suburban', 'binco' }, price = 95,  drawable = 10, arms = 3,  armType = 'long',  shirt = 14, open = false },
            { id = 'f_top_biker',        label = 'Leather Biker Jacket',   cat = 'Jackets',  brands = { 'suburban' },          price = 250, drawable = 25, arms = 3,  armType = 'long',  shirt = 2,  open = true  },
            { id = 'f_top_crop_hoodie',  label = 'Cropped Street Hoodie',  cat = 'Hoodies',  brands = { 'suburban' },          price = 105, drawable = 33, arms = 3,  armType = 'long',  shirt = 14, open = false },
            { id = 'f_top_bomber',       label = 'Street Bomber Jacket',   cat = 'Jackets',  brands = { 'suburban' },          price = 175, drawable = 44, arms = 3,  armType = 'long',  shirt = 3,  open = true  },
            { id = 'f_top_flannel',      label = 'Open Flannel Overshirt', cat = 'Shirts',   brands = { 'suburban', 'binco' }, price = 80,  drawable = 53, arms = 3,  armType = 'long',  shirt = 2,  open = true  },

            -- Ponsonbys
            { id = 'f_top_blouse',       label = 'Crisp Button-Up Blouse', cat = 'Formal',   brands = { 'ponsonbys' },         price = 170, drawable = 27, arms = 3,  armType = 'long',  shirt = 14, open = false },
            { id = 'f_top_blazer',       label = 'Tailored Blazer',        cat = 'Formal',   brands = { 'ponsonbys' },         price = 390, drawable = 6,  arms = 1,  armType = 'suit',  shirt = 15, open = true, formal = true },
            { id = 'f_top_exec_suit',    label = 'Executive Suit Jacket',  cat = 'Formal',   brands = { 'ponsonbys' },         price = 480, drawable = 7,  arms = 1,  armType = 'suit',  shirt = 20, open = true, formal = true },
            { id = 'f_top_office_coat',  label = 'Fitted Office Coat',     cat = 'Formal',   brands = { 'ponsonbys' },         price = 430, drawable = 24, arms = 1,  armType = 'suit',  shirt = 15, open = true, formal = true },
            { id = 'f_top_trench',       label = 'Luxury Trench Coat',     cat = 'Formal',   brands = { 'ponsonbys' },         price = 640, drawable = 57, arms = 1,  armType = 'suit',  shirt = 15, open = true, formal = true },
            { id = 'f_top_smart_blazer', label = 'Smart Casual Blazer',    cat = 'Formal',   brands = { 'ponsonbys' },         price = 410, drawable = 58, arms = 1,  armType = 'suit',  shirt = 15, open = true, formal = true },
        },

        shirts = {
            { id = 'f_und_none',         label = 'None (Open)',            cat = 'Casual',   brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 0,   drawable = 14 },
            { id = 'f_und_cami',         label = 'Fitted Camisole',        cat = 'Casual',   brands = { 'discount', 'binco', 'suburban' },              price = 25,  drawable = 2  },
            { id = 'f_und_scoop',        label = 'Basic Scoop Under-Tee',  cat = 'Casual',   brands = { 'discount', 'binco', 'suburban' },              price = 30,  drawable = 3  },
            { id = 'f_und_casual',       label = 'Soft Cotton Under-Tee',  cat = 'Casual',   brands = { 'binco', 'suburban' },                          price = 35,  drawable = 6  },
            { id = 'f_und_blouse',       label = 'Silk Dress Blouse',      cat = 'Formal',   brands = { 'ponsonbys', 'suburban' },                      price = 110, drawable = 15 },
            { id = 'f_und_dress',        label = 'Tailored Dress Shirt',   cat = 'Formal',   brands = { 'ponsonbys' },                                  price = 125, drawable = 20 },
        },

        pants = {
            { id = 'f_pnt_skinny',       label = 'Classic Skinny Jeans',   cat = 'Jeans',    brands = { 'discount', 'binco' }, price = 45,  drawable = 0  },
            { id = 'f_pnt_everyday',     label = 'Everyday Denim Jeans',   cat = 'Jeans',    brands = { 'discount', 'binco' }, price = 50,  drawable = 1  },
            { id = 'f_pnt_sweats',       label = 'Relaxed Sweatpants',     cat = 'Casual',   brands = { 'discount', 'binco' }, price = 35,  drawable = 3  },
            { id = 'f_pnt_denim_short',  label = 'Denim Shorts',           cat = 'Shorts',   brands = { 'discount', 'binco' }, price = 35,  drawable = 10 },
            { id = 'f_pnt_casual_short', label = 'Casual Lounge Shorts',   cat = 'Shorts',   brands = { 'discount', 'binco' }, price = 30,  drawable = 16 },
            { id = 'f_pnt_street_jean',  label = 'Fitted Street Jeans',    cat = 'Jeans',    brands = { 'suburban', 'binco' }, price = 85,  drawable = 4  },
            { id = 'f_pnt_leggings',     label = 'Athletic Leggings',      cat = 'Street',   brands = { 'suburban', 'binco' }, price = 60,  drawable = 11 },
            { id = 'f_pnt_cargo',        label = 'Utility Cargo Pants',    cat = 'Street',   brands = { 'suburban' },          price = 110, drawable = 12 },
            { id = 'f_pnt_chinos',       label = 'Cropped Chinos',         cat = 'Street',   brands = { 'suburban' },          price = 95,  drawable = 25 },
            { id = 'f_pnt_highwaist',    label = 'High-Waist Jeans',       cat = 'Jeans',    brands = { 'suburban' },          price = 95,  drawable = 27 },
            { id = 'f_pnt_suit',         label = 'Tailored Suit Trousers', cat = 'Formal',   brands = { 'ponsonbys' },         price = 220, drawable = 6  },
            { id = 'f_pnt_slacks',       label = 'Slim Dress Slacks',      cat = 'Formal',   brands = { 'ponsonbys' },         price = 240, drawable = 23 },
            { id = 'f_pnt_skirt',        label = 'Tailored Pencil Skirt',  cat = 'Formal',   brands = { 'ponsonbys' },         price = 210, drawable = 37 },
            { id = 'f_pnt_exec',         label = 'Executive Trousers',     cat = 'Formal',   brands = { 'ponsonbys' },         price = 280, drawable = 50 },
        },

        shoes = {
            { id = 'f_sho_sneakers',     label = 'Everyday Sneakers',      cat = 'Sneakers', brands = { 'discount', 'binco' }, price = 45,  drawable = 1  },
            { id = 'f_sho_flats',        label = 'Casual Flats',           cat = 'Casual',   brands = { 'discount', 'binco' }, price = 40,  drawable = 3  },
            { id = 'f_sho_flipflops',    label = 'Beach Sandals',          cat = 'Casual',   brands = { 'discount', 'binco' }, price = 25,  drawable = 5  },
            { id = 'f_sho_canvas',       label = 'Canvas Trainers',        cat = 'Sneakers', brands = { 'discount', 'binco' }, price = 45,  drawable = 10 },
            { id = 'f_sho_hightops',     label = 'High-Top Sneakers',      cat = 'Sneakers', brands = { 'suburban', 'binco' }, price = 115, drawable = 4  },
            { id = 'f_sho_boots',        label = 'Street Lace Boots',      cat = 'Boots',    brands = { 'suburban' },          price = 145, drawable = 9  },
            { id = 'f_sho_skate',        label = 'Low Skate Shoes',        cat = 'Sneakers', brands = { 'suburban' },          price = 95,  drawable = 11 },
            { id = 'f_sho_combat',       label = 'Heavy Combat Boots',     cat = 'Boots',    brands = { 'suburban' },          price = 160, drawable = 24 },
            { id = 'f_sho_runners',      label = 'Performance Runners',    cat = 'Sneakers', brands = { 'suburban' },          price = 135, drawable = 27 },
            { id = 'f_sho_heels',        label = 'Classic Dress Heels',    cat = 'Formal',   brands = { 'ponsonbys' },         price = 220, drawable = 0  },
            { id = 'f_sho_pumps',        label = 'Stiletto Pumps',         cat = 'Formal',   brands = { 'ponsonbys' },         price = 260, drawable = 6  },
            { id = 'f_sho_loafers',      label = 'Leather Dress Loafers',  cat = 'Formal',   brands = { 'ponsonbys' },         price = 230, drawable = 13 },
            { id = 'f_sho_ankle_boots',  label = 'Heel Ankle Boots',       cat = 'Formal',   brands = { 'ponsonbys', 'suburban'},price = 240, drawable = 19 },
        },

        outfits = {
            { id = 'f_fit_work',     label = 'Everyday Utility',   brand = 'discount',  top = 'f_top_work_shirt', topTex = 0, pants = 'f_pnt_everyday',   pantsTex = 0, shoes = 'f_sho_sneakers',    shoesTex = 0 },
            { id = 'f_fit_basics',   label = 'Weekend Casual',     brand = 'binco',     top = 'f_top_hoodie',     topTex = 0, pants = 'f_pnt_skinny',     pantsTex = 0, shoes = 'f_sho_canvas',      shoesTex = 0 },
            { id = 'f_fit_biker',    label = 'Vinewood Street',    brand = 'suburban',  top = 'f_top_biker',      topTex = 0, shirt = 'f_und_cami',      shirtTex = 0, pants = 'f_pnt_street_jean', pantsTex = 0, shoes = 'f_sho_combat', shoesTex = 0 },
            { id = 'f_fit_bomber',   label = 'Del Perro Bomber',   brand = 'suburban',  top = 'f_top_bomber',     topTex = 0, shirt = 'f_und_scoop',     shirtTex = 0, pants = 'f_pnt_cargo',       pantsTex = 0, shoes = 'f_sho_hightops', shoesTex = 0 },
            { id = 'f_fit_exec',     label = 'Rockford Executive', brand = 'ponsonbys', top = 'f_top_exec_suit',  topTex = 0, shirt = 'f_und_dress',     shirtTex = 0, pants = 'f_pnt_suit',        pantsTex = 0, shoes = 'f_sho_heels',  shoesTex = 0 },
            { id = 'f_fit_trench',   label = 'Evening Trench',     brand = 'ponsonbys', top = 'f_top_trench',     topTex = 0, shirt = 'f_und_blouse',    shirtTex = 0, pants = 'f_pnt_slacks',      pantsTex = 0, shoes = 'f_sho_ankle_boots', shoesTex = 0 },
        },
    },
}

-- Shared helper: find curated item by id across slots
function Config.FindClothingItem(gender, slotKey, itemId)
    local g = Config.ClothingCatalogue[gender]
    if not g or not itemId then return nil end
    local list = g[slotKey]
    if not list then return nil end
    for i = 1, #list do
        if list[i].id == itemId then return list[i] end
    end
    return nil
end

function Config.ItemHasBrand(item, brand)
    if not item or not item.brands then return false end
    for i = 1, #item.brands do
        if item.brands[i] == brand then return true end
    end
    return false
end

function Config.ResolveArmsForTop(gender, topItem, gloveId)
    local armType = (topItem and topItem.armType) or 'short'
    local gMap = Config.GloveArmMap[gender] or Config.GloveArmMap.male
    local styleMap = gMap[gloveId or 'none'] or gMap.none
    local pair = styleMap and styleMap[armType]
    if pair and (gloveId and gloveId ~= 'none') then
        return pair[1], pair[2] or 0
    end
    if topItem and topItem.arms ~= nil then
        return topItem.arms, 0
    end
    return (pair and pair[1]) or 0, 0
end
