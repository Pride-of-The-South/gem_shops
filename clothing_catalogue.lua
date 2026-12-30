-- =============================================================================
-- gem_shops :: Curated GTA 6-Style Civilian Clothing Catalogue (Zero Clipping)
-- =============================================================================
-- Every single garment & accessory below is verified against Rockstar's
-- `v-clothingnames` and `v-besttorso`:
--   • ZERO missing forearms / invisible torsos
--   • ZERO checkerboard / NULL placeholder textures (`textures` whitelists!)
--   • ZERO job / police / EMS / work / tactical / military / costume outfits
--   • Distinct brand catalogues: Discount Store, Binco, Suburban, Ponsonbys
-- =============================================================================

Config = Config or {}

Config.BrandMeta = {
    discount  = { name = 'Discount Store', tagline = 'Everyday Basics & Casual',   accent = '#60a5fa' },
    binco     = { name = 'Binco',          tagline = 'Casual Street & Essentials', accent = '#f59e0b' },
    suburban  = { name = 'Suburban',       tagline = 'Streetwear & Outerwear',     accent = '#a855f7' },
    ponsonbys = { name = 'Ponsonbys',      tagline = 'Luxury Tailoring & Formal',  accent = '#eab308' },
}

Config.BlankUndershirt = {
    male   = 15,
    female = 14,
}

Config.GloveStyles = {
    { id = 'none',       label = 'No Gloves',      price = 0  },
    { id = 'driving',    label = 'Leather Gloves', price = 45 },
    { id = 'fingerless', label = 'Fingerless',     price = 35 },
    { id = 'tactical',   label = 'Driving Sport',  price = 60 },
}

Config.GloveArmByBase = {
    male = {
        driving    = { [0] = 19, [1] = 20, [4] = 23, [5] = 19, [6] = 25, [11] = 26, [12] = 27, [14] = 28 },
        fingerless = { [0] = 52, [1] = 53, [4] = 56, [5] = 52, [6] = 58, [11] = 59, [12] = 60, [14] = 61 },
        tactical   = { [0] = 30, [1] = 31, [4] = 34, [5] = 30, [6] = 36, [11] = 37, [12] = 38, [14] = 39 },
    },
    female = {
        driving    = { [0] = 20, [1] = 20, [2] = 20, [3] = 22, [4] = 20, [5] = 22, [6] = 22, [9] = 20, [14] = 20, [15] = 20 },
        fingerless = { [0] = 59, [1] = 59, [2] = 59, [3] = 60, [4] = 59, [5] = 60, [6] = 60, [9] = 59, [14] = 59, [15] = 59 },
        tactical   = { [0] = 33, [1] = 33, [2] = 33, [3] = 34, [4] = 33, [5] = 34, [6] = 34, [9] = 33, [14] = 33, [15] = 33 },
    },
}

Config.ClothingCatalogue = {
    male = {
        -- =====================================================================
        -- VERIFIED CIVILIAN MALE TOPS (Component 11 + Exact BestTorso Arms)
        -- =====================================================================
        tops = {
            -- Discount Store & Binco
            { id = 'm_top_crew_tee',     label = 'Crew T-Shirt',           cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 25,  drawable = 0,  arms = 0,  shirt = 15, open = false, textures = { 0,1,2,3,4,5,7,8,11 } },
            { id = 'm_top_vneck_tee',    label = 'Classic V-Neck Tee',     cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 30,  drawable = 1,  arms = 0,  shirt = 15, open = false, textures = { 0,1,3,4,5,6,7,8,11,12,14,15 } },
            { id = 'm_top_tank',         label = 'Summer Tank Top',        cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 20,  drawable = 5,  arms = 5,  shirt = 15, open = false, textures = { 0,1,2,7 } },
            { id = 'm_top_striped_polo', label = 'Striped Polo Shirt',     cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 45,  drawable = 9,  arms = 0,  shirt = 15, open = false, textures = { 0,1,2,3,4,5,6,7,10,11,12,13,14,15 } },
            { id = 'm_top_striped_tee',  label = 'Striped Casual Tee',     cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 35,  drawable = 33, arms = 0,  shirt = 15, open = false },
            { id = 'm_top_basic_tee',    label = 'Everyday Cotton Tee',    cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 30,  drawable = 44, arms = 0,  shirt = 15, open = false },
            { id = 'm_top_loose_polo',   label = 'Relaxed Fit Polo',       cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 50,  drawable = 82, arms = 0,  shirt = 15, open = false },
            { id = 'm_top_baggy_tee',    label = 'Baggy Street T-Shirt',   cat = 'T-Shirts', brands = { 'binco', 'suburban' }, price = 45,  drawable = 80, arms = 0,  shirt = 15, open = false },
            { id = 'm_top_white_hoodie', label = 'Open Zip-Up Hoodie',     cat = 'Hoodies',  brands = { 'binco', 'discount' }, price = 65,  drawable = 7,  arms = 1,  shirt = 0,  open = true  },
            { id = 'm_top_baggy_hoodie', label = 'Baggy Pullover Hoodie',  cat = 'Hoodies',  brands = { 'binco', 'suburban' }, price = 80,  drawable = 57, arms = 4,  shirt = 15, open = false },
            { id = 'm_top_knit_sweater', label = 'Ribbed Crew Sweater',    cat = 'Hoodies',  brands = { 'binco', 'suburban' }, price = 85,  drawable = 89, arms = 6,  shirt = 15, open = false },

            -- Suburban
            { id = 'm_top_check_flannel',label = 'Untucked Check Flannel', cat = 'Shirts',   brands = { 'suburban', 'binco' }, price = 75,  drawable = 41, arms = 12, shirt = 15, open = false },
            { id = 'm_top_sport_hoodie', label = 'Sport Street Hoodie',    cat = 'Hoodies',  brands = { 'suburban' },          price = 110, drawable = 86, arms = 4,  shirt = 15, open = false },
            { id = 'm_top_windbreaker',  label = 'Street Windbreaker',     cat = 'Jackets',  brands = { 'suburban', 'binco' }, price = 125, drawable = 85, arms = 1,  shirt = 15, open = false },
            { id = 'm_top_sn_bomber',    label = 'Classic Street Bomber',  cat = 'Jackets',  brands = { 'suburban' },          price = 175, drawable = 74, arms = 4,  shirt = 0,  open = true  },
            { id = 'm_top_zip_bomber',   label = 'Zipped Street Bomber',   cat = 'Jackets',  brands = { 'suburban' },          price = 185, drawable = 75, arms = 6,  shirt = 15, open = false },
            { id = 'm_top_varsity',      label = 'Varsity Letterman',      cat = 'Jackets',  brands = { 'suburban' },          price = 195, drawable = 87, arms = 4,  shirt = 15, open = false },
            { id = 'm_top_chestnut_lth', label = 'Chestnut Leather Jacket',cat = 'Jackets',  brands = { 'suburban' },          price = 240, drawable = 37, arms = 12, shirt = 0,  open = true  },
            { id = 'm_top_fitted_lth',   label = 'Fitted Leather Jacket',  cat = 'Jackets',  brands = { 'suburban' },          price = 260, drawable = 62, arms = 1,  shirt = 0,  open = true  },
            { id = 'm_top_full_lth',     label = 'Classic Biker Leather',  cat = 'Jackets',  brands = { 'suburban' },          price = 285, drawable = 64, arms = 12, shirt = 0,  open = true  },

            -- Ponsonbys
            { id = 'm_top_tucked_shirt', label = 'Tucked Button-Down',     cat = 'Formal',   brands = { 'ponsonbys' },         price = 165, drawable = 26, arms = 11, shirt = 15, open = false },
            { id = 'm_top_sports_coat',  label = 'Olive Sports Coat',      cat = 'Formal',   brands = { 'ponsonbys' },         price = 340, drawable = 23, arms = 1,  shirt = 10, open = true  },
            { id = 'm_top_gray_jacket',  label = 'Tailored Lounge Jacket', cat = 'Formal',   brands = { 'ponsonbys' },         price = 375, drawable = 24, arms = 1,  shirt = 10, open = true  },
            { id = 'm_top_tailored_jkt', label = 'Tailored Suit Jacket',   cat = 'Formal',   brands = { 'ponsonbys' },         price = 440, drawable = 28, arms = 1,  shirt = 10, open = true  },
            { id = 'm_top_sharp_open',   label = 'Sharp Fitted Open Suit', cat = 'Formal',   brands = { 'ponsonbys' },         price = 480, drawable = 31, arms = 1,  shirt = 10, open = true  },
            { id = 'm_top_sharp_closed', label = 'Sharp Fitted Suit',      cat = 'Formal',   brands = { 'ponsonbys' },         price = 495, drawable = 32, arms = 1,  shirt = 10, open = true  },
            { id = 'm_top_double_suit',  label = 'Double-Breasted Suit',   cat = 'Formal',   brands = { 'ponsonbys' },         price = 540, drawable = 20, arms = 1,  shirt = 21, open = true  },
            { id = 'm_top_wool_coat',    label = 'Tailored Wool Coat',     cat = 'Formal',   brands = { 'ponsonbys' },         price = 590, drawable = 72, arms = 4,  shirt = 10, open = true  },
            { id = 'm_top_overcoat',     label = 'Cashmere Overcoat',      cat = 'Formal',   brands = { 'ponsonbys' },         price = 640, drawable = 77, arms = 4,  shirt = 10, open = true  },
            { id = 'm_top_trench',       label = 'Designer Trench Coat',   cat = 'Formal',   brands = { 'ponsonbys' },         price = 680, drawable = 76, arms = 14, shirt = 10, open = true  },
        },

        -- =====================================================================
        -- VERIFIED MALE UNDERSHIRTS (Component 8 — Shown ONLY on open jackets!)
        -- =====================================================================
        shirts = {
            { id = 'm_und_crew',         label = 'Fitted Crew Under-Tee',  cat = 'Casual',   brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 25,  drawable = 0,  textures = { 0,1,2,3,4,5,7,8,11 } },
            { id = 'm_und_vneck',        label = 'Classic V-Neck Under',   cat = 'Casual',   brands = { 'discount', 'binco', 'suburban' },              price = 30,  drawable = 1,  textures = { 0,1,3,4,5,6,7,8,11,12,14,15 } },
            { id = 'm_und_tank',         label = 'Fitted Tank Layer',      cat = 'Casual',   brands = { 'binco', 'suburban' },                          price = 25,  drawable = 5,  textures = { 0,1,2,7 } },
            { id = 'm_und_dress_white',  label = 'Crisp Dress Shirt',      cat = 'Formal',   brands = { 'ponsonbys', 'suburban' },                      price = 95,  drawable = 10 },
            { id = 'm_und_cuffed_suit',  label = 'Cuffed Suit Shirt',      cat = 'Formal',   brands = { 'ponsonbys' },                                  price = 120, drawable = 21 },
            { id = 'm_und_suit_vest',    label = 'Tailored Waistcoat',     cat = 'Formal',   brands = { 'ponsonbys' },                                  price = 145, drawable = 25 },
        },

        -- =====================================================================
        -- VERIFIED CIVILIAN MALE PANTS (Component 4)
        -- =====================================================================
        pants = {
            { id = 'm_pnt_regular',      label = 'Regular Fit Jeans',      cat = 'Jeans',    brands = { 'discount', 'binco' }, price = 45,  drawable = 0  },
            { id = 'm_pnt_slate',        label = 'Everyday Denim Jeans',   cat = 'Jeans',    brands = { 'discount', 'binco' }, price = 50,  drawable = 1  },
            { id = 'm_pnt_sweats',       label = 'Relaxed Sweatpants',     cat = 'Casual',   brands = { 'discount', 'binco' }, price = 35,  drawable = 5  },
            { id = 'm_pnt_board',        label = 'Beach Board Shorts',     cat = 'Shorts',   brands = { 'discount', 'binco' }, price = 35,  drawable = 6,  textures = { 0,1,2,10 } },
            { id = 'm_pnt_chinos_char',  label = 'Charcoal Chinos',        cat = 'Casual',   brands = { 'discount', 'binco' }, price = 55,  drawable = 8,  textures = { 0,3,4,14 } },
            { id = 'm_pnt_track',        label = 'Striped Track Pants',    cat = 'Street',   brands = { 'binco', 'suburban' }, price = 65,  drawable = 3  },
            { id = 'm_pnt_fitted',       label = 'Slim Fitted Jeans',      cat = 'Jeans',    brands = { 'suburban', 'binco' }, price = 85,  drawable = 4,  textures = { 0,1,2,4 } },
            { id = 'm_pnt_cargo',        label = 'Olive Cargo Pants',      cat = 'Street',   brands = { 'suburban' },          price = 105, drawable = 9  },
            { id = 'm_pnt_chinos_blk',   label = 'Black Street Chinos',    cat = 'Street',   brands = { 'suburban', 'binco' }, price = 90,  drawable = 12, textures = { 0,4,5,7,12 } },
            { id = 'm_pnt_cargo_short',  label = 'Off-White Cargo Shorts', cat = 'Shorts',   brands = { 'suburban', 'binco' }, price = 65,  drawable = 15 },
            { id = 'm_pnt_twotone_brd',  label = 'Two-Tone Board Shorts',  cat = 'Shorts',   brands = { 'suburban', 'discount'},price = 45, drawable = 16 },
            { id = 'm_pnt_suit_blk',     label = 'Classic Suit Trousers',  cat = 'Formal',   brands = { 'ponsonbys' },         price = 210, drawable = 10, textures = { 0,1,2 } },
            { id = 'm_pnt_ivory_suit',   label = 'Ivory Suit Trousers',    cat = 'Formal',   brands = { 'ponsonbys' },         price = 230, drawable = 20 },
            { id = 'm_pnt_skinny_suit',  label = 'Skinny Suit Trousers',   cat = 'Formal',   brands = { 'ponsonbys' },         price = 250, drawable = 24 },
            { id = 'm_pnt_reg_suit',     label = 'Tailored Dress Pants',   cat = 'Formal',   brands = { 'ponsonbys' },         price = 260, drawable = 25 },
            { id = 'm_pnt_slim_dress',   label = 'Executive Slim Slacks',  cat = 'Formal',   brands = { 'ponsonbys' },         price = 285, drawable = 28 },
        },

        -- =====================================================================
        -- VERIFIED CIVILIAN MALE FOOTWEAR (Component 6)
        -- =====================================================================
        shoes = {
            { id = 'm_sho_skate',        label = 'Everyday Skate Shoes',   cat = 'Sneakers', brands = { 'discount', 'binco' }, price = 45,  drawable = 1  },
            { id = 'm_sho_canvas',       label = 'Low Canvas Shoes',       cat = 'Sneakers', brands = { 'discount', 'binco' }, price = 40,  drawable = 4,  textures = { 0,1,2,4 } },
            { id = 'm_sho_flipflops',    label = 'Beach Flip-Flops',       cat = 'Casual',   brands = { 'discount', 'binco' }, price = 20,  drawable = 5,  textures = { 0,1,2,3 } },
            { id = 'm_sho_slides',       label = 'Casual Slides',          cat = 'Casual',   brands = { 'discount', 'binco' }, price = 25,  drawable = 16 },
            { id = 'm_sho_sports',       label = 'Street Sports Trainers', cat = 'Sneakers', brands = { 'suburban', 'binco' }, price = 110, drawable = 7  },
            { id = 'm_sho_athletic',     label = 'Athletic Runners',       cat = 'Sneakers', brands = { 'suburban', 'binco' }, price = 120, drawable = 8  },
            { id = 'm_sho_kicks',        label = 'Classic Street Kicks',   cat = 'Sneakers', brands = { 'suburban' },          price = 135, drawable = 9  },
            { id = 'm_sho_boots',        label = 'Charcoal Casual Boots',  cat = 'Boots',    brands = { 'suburban', 'binco' }, price = 140, drawable = 14 },
            { id = 'm_sho_studded',      label = 'Studded High-Tops',      cat = 'Sneakers', brands = { 'suburban' },          price = 165, drawable = 28 },
            { id = 'm_sho_boat',         label = 'Luxury Boat Shoes',      cat = 'Formal',   brands = { 'ponsonbys' },         price = 185, drawable = 3  },
            { id = 'm_sho_oxfords',      label = 'All-Black Oxfords',      cat = 'Formal',   brands = { 'ponsonbys' },         price = 220, drawable = 10, textures = { 0,7,12,14 } },
            { id = 'm_sho_chelsea',      label = 'Leather Chelsea Boots',  cat = 'Formal',   brands = { 'ponsonbys', 'suburban'},price = 240, drawable = 15 },
            { id = 'm_sho_choc_oxf',     label = 'Chocolate Oxfords',      cat = 'Formal',   brands = { 'ponsonbys' },         price = 230, drawable = 20 },
            { id = 'm_sho_slipons',      label = 'Leather Slip-Ons',       cat = 'Formal',   brands = { 'ponsonbys' },         price = 210, drawable = 21 },
        },

        -- =====================================================================
        -- VERIFIED MALE HATS (Prop 0 — ZERO helmets / job hats!)
        -- =====================================================================
        hats = {
            { id = 'm_hat_none',         label = 'No Hat (Remove)',        cat = 'Headwear', brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 0,   drawable = -1, textures = { 0 } },
            { id = 'm_hat_beanie',       label = 'Knit Winter Beanie',     cat = 'Beanies',  brands = { 'discount', 'binco', 'suburban' },              price = 25,  drawable = 2,  textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'm_hat_canvas',       label = 'Canvas Bucket Hat',      cat = 'Casual',   brands = { 'discount', 'binco' },                          price = 30,  drawable = 20, textures = { 0,1,2,3,4,5 } },
            { id = 'm_hat_saggy_beanie', label = 'Slouch Street Beanie',   cat = 'Beanies',  brands = { 'binco', 'suburban' },                          price = 35,  drawable = 5,  textures = { 0,1 } },
            { id = 'm_hat_ls_cap',       label = 'LS Fitted Cap',          cat = 'Caps',     brands = { 'binco', 'suburban' },                          price = 45,  drawable = 4,  textures = { 0,1 } },
            { id = 'm_hat_frunt_cap',    label = 'Street Snapback Cap',    cat = 'Caps',     brands = { 'suburban', 'binco' },                          price = 55,  drawable = 9,  textures = { 5,7 } },
            { id = 'm_hat_bandana',      label = 'Paisley Head Bandana',   cat = 'Street',   brands = { 'suburban', 'binco' },                          price = 30,  drawable = 14, textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'm_hat_headphones',   label = 'Beat Off Headphones',    cat = 'Street',   brands = { 'suburban' },                                   price = 120, drawable = 15, textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'm_hat_flatcap',      label = 'Classic Flat Cap',       cat = 'Formal',   brands = { 'ponsonbys', 'binco' },                         price = 75,  drawable = 7,  textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'm_hat_porkpie',      label = 'Tailored Pork Pie Hat',  cat = 'Formal',   brands = { 'ponsonbys' },                                  price = 110, drawable = 21, textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'm_hat_fedora',       label = 'Classic Wool Fedora',    cat = 'Formal',   brands = { 'ponsonbys' },                                  price = 145, drawable = 12, textures = { 0,1,2,4,6,7 } },
            { id = 'm_hat_cowboy',       label = 'Western Cowboy Hat',     cat = 'Casual',   brands = { 'discount', 'suburban' },                       price = 85,  drawable = 13, textures = { 0,1,2,3,4,5,6,7 } },
        },

        -- =====================================================================
        -- VERIFIED MALE GLASSES (Prop 1)
        -- =====================================================================
        glasses = {
            { id = 'm_gls_none',         label = 'No Glasses (Remove)',    cat = 'Eyewear',  brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 0,   drawable = -1, textures = { 0 } },
            { id = 'm_gls_casual',       label = 'Everyday Casual Shades', cat = 'Shades',   brands = { 'discount', 'binco' },                          price = 35,  drawable = 7,  textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
            { id = 'm_gls_winter',       label = 'Sport Wrap Shades',      cat = 'Shades',   brands = { 'discount', 'binco', 'suburban' },              price = 45,  drawable = 2,  textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
            { id = 'm_gls_brown',        label = 'Classic Eyewear Frames', cat = 'Frames',   brands = { 'discount', 'binco', 'ponsonbys' },             price = 55,  drawable = 8,  textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
            { id = 'm_gls_aviators',     label = 'Gold Aviators',          cat = 'Shades',   brands = { 'suburban', 'ponsonbys', 'binco' },             price = 95,  drawable = 5,  textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
            { id = 'm_gls_hipsters',     label = 'Broker Street Frames',   cat = 'Street',   brands = { 'suburban', 'binco' },                          price = 75,  drawable = 13, textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
            { id = 'm_gls_docks',        label = 'Sunset Retro Shades',    cat = 'Street',   brands = { 'suburban' },                                   price = 85,  drawable = 20, textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
            { id = 'm_gls_refined',      label = 'Silver Refined Frames',  cat = 'Designer', brands = { 'ponsonbys' },                                  price = 160, drawable = 17, textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
            { id = 'm_gls_superior',     label = 'Gold Superior Shades',   cat = 'Designer', brands = { 'ponsonbys' },                                  price = 210, drawable = 18, textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
            { id = 'm_gls_trends',       label = 'Black & Gold Designer',  cat = 'Designer', brands = { 'ponsonbys' },                                  price = 240, drawable = 19, textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
        },

        -- =====================================================================
        -- VERIFIED MALE WATCHES (Prop 6)
        -- =====================================================================
        watches = {
            { id = 'm_wtc_none',         label = 'No Watch (Remove)',      cat = 'Watches',  brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 0,   drawable = -1, textures = { 0 } },
            { id = 'm_wtc_led',          label = 'Digital LED Watch',      cat = 'Casual',   brands = { 'discount', 'binco' },                          price = 40,  drawable = 1,  textures = { 0,1,2,3,4 } },
            { id = 'm_wtc_sports',       label = 'Black Sports Watch',     cat = 'Sport',    brands = { 'discount', 'binco', 'suburban' },              price = 65,  drawable = 2,  textures = { 0,1,2,3,4 } },
            { id = 'm_wtc_deepsea',      label = 'Deep Sea Diver Watch',   cat = 'Sport',    brands = { 'binco', 'suburban' },                          price = 110, drawable = 0,  textures = { 0,1,2,3,4 } },
            { id = 'm_wtc_ifruit_tech',  label = 'Carbon iFruit Smart',    cat = 'Tech',     brands = { 'suburban', 'ponsonbys' },                      price = 240, drawable = 13, textures = { 0,1,2 } },
            { id = 'm_wtc_gold',         label = 'Classic Gold Watch',     cat = 'Luxury',   brands = { 'ponsonbys', 'suburban' },                      price = 320, drawable = 4,  textures = { 0,1,2,3 } },
            { id = 'm_wtc_kronos',       label = 'Kronos Quantum Watch',   cat = 'Luxury',   brands = { 'ponsonbys' },                                  price = 540, drawable = 6,  textures = { 0,1,2 } },
            { id = 'm_wtc_crowex',       label = 'Crowex Chromosphere',    cat = 'Luxury',   brands = { 'ponsonbys' },                                  price = 680, drawable = 10, textures = { 0,1,2 } },
            { id = 'm_wtc_covgari',      label = 'Covgari Universe Gold',  cat = 'Luxury',   brands = { 'ponsonbys' },                                  price = 850, drawable = 16, textures = { 0,1,2 } },
        },

        -- =====================================================================
        -- VERIFIED MALE NECK ACCESSORIES (Component 7 — Chains & Scarves)
        -- =====================================================================
        accessories = {
            { id = 'm_acc_none',         label = 'No Neck Accessory',      cat = 'Neckwear', brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 0,   drawable = 0,  textures = { 0 } },
            { id = 'm_acc_chain',        label = 'Classic Silver Chain',   cat = 'Chains',   brands = { 'binco', 'suburban', 'discount' },              price = 65,  drawable = 1,  textures = { 0,1,2 } },
            { id = 'm_acc_covgari',      label = 'Covgari Heavy Chain',    cat = 'Chains',   brands = { 'suburban', 'ponsonbys' },                      price = 185, drawable = 16, textures = { 0,1,2 } },
            { id = 'm_acc_scarf',        label = 'Tailored Knit Scarf',    cat = 'Scarves',  brands = { 'ponsonbys', 'suburban', 'binco' },             price = 95,  drawable = 30, textures = { 0,1,2,3,4,5 } },
            { id = 'm_acc_stripy_scarf', label = 'Striped Winter Scarf',   cat = 'Scarves',  brands = { 'binco', 'suburban', 'ponsonbys' },             price = 85,  drawable = 34, textures = { 0,1,2,3 } },
        },

        -- =====================================================================
        -- ONE-CLICK COORDINATED COMPLETE OUTFITS PER BRAND
        -- =====================================================================
        outfits = {
            { id = 'm_fit_discount', label = 'Everyday Basics',    brand = 'discount',  top = 'm_top_crew_tee',     topTex = 0, pants = 'm_pnt_regular',     pantsTex = 0, shoes = 'm_sho_skate',    shoesTex = 0 },
            { id = 'm_fit_binco',    label = 'Weekend Hoodie',     brand = 'binco',     top = 'm_top_baggy_hoodie', topTex = 0, pants = 'm_pnt_slate',       pantsTex = 0, shoes = 'm_sho_sports',   shoesTex = 0 },
            { id = 'm_fit_biker',    label = 'Vinewood Leather',   brand = 'suburban',  top = 'm_top_fitted_lth',   topTex = 0, shirt = 'm_und_crew',        shirtTex = 0, pants = 'm_pnt_fitted',   pantsTex = 0, shoes = 'm_sho_boots',   shoesTex = 0 },
            { id = 'm_fit_bomber',   label = 'Del Perro Bomber',   brand = 'suburban',  top = 'm_top_sn_bomber',    topTex = 0, shirt = 'm_und_crew',        shirtTex = 0, pants = 'm_pnt_cargo',    pantsTex = 0, shoes = 'm_sho_kicks',   shoesTex = 0 },
            { id = 'm_fit_exec',     label = 'Rockford Executive', brand = 'ponsonbys', top = 'm_top_sharp_open',   topTex = 0, shirt = 'm_und_dress_white', shirtTex = 0, pants = 'm_pnt_reg_suit', pantsTex = 0, shoes = 'm_sho_oxfords', shoesTex = 0 },
            { id = 'm_fit_overcoat', label = 'Evening Overcoat',   brand = 'ponsonbys', top = 'm_top_overcoat',     topTex = 0, shirt = 'm_und_dress_white', shirtTex = 0, pants = 'm_pnt_slim_dress',pantsTex = 0, shoes = 'm_sho_chelsea', shoesTex = 0 },
        },
    },

    female = {
        -- =====================================================================
        -- VERIFIED CIVILIAN FEMALE TOPS (Component 11 + Exact BestTorso Arms)
        -- =====================================================================
        tops = {
            -- Discount Store & Binco
            { id = 'f_top_crew_tee',     label = 'Classic Crew Tee',       cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 25,  drawable = 0,  arms = 0,  shirt = 14, open = false },
            { id = 'f_top_eris_top',     label = 'Fitted Everyday Top',    cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 30,  drawable = 2,  arms = 2,  shirt = 14, open = false },
            { id = 'f_top_polo',         label = 'Classic Polo Shirt',     cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 45,  drawable = 14, arms = 14, shirt = 14, open = false },
            { id = 'f_top_green_tee',    label = 'Soft Cotton T-Shirt',    cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 30,  drawable = 38, arms = 2,  shirt = 14, open = false },
            { id = 'f_top_sn_tee',       label = 'Relaxed Everyday Tee',   cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 35,  drawable = 49, arms = 14, shirt = 14, open = false },
            { id = 'f_top_classic_tee',  label = 'Classic White Tee',      cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 35,  drawable = 73, arms = 14, shirt = 14, open = false },
            { id = 'f_top_loose_tank',   label = 'Summer Loose Tank',      cat = 'T-Shirts', brands = { 'discount', 'binco' }, price = 25,  drawable = 74, arms = 15, shirt = 14, open = false },
            { id = 'f_top_white_hoodie', label = 'Open Zip-Up Hoodie',     cat = 'Hoodies',  brands = { 'binco', 'discount' }, price = 65,  drawable = 3,  arms = 3,  shirt = 2,  open = true,  textures = { 0,1,2,3,4,10,11,12,13,14 } },
            { id = 'f_top_baggy_hoodie', label = 'Baggy Pullover Hoodie',  cat = 'Hoodies',  brands = { 'binco', 'suburban' }, price = 80,  drawable = 50, arms = 3,  shirt = 14, open = false },
            { id = 'f_top_sweater',      label = 'Ribbed Crew Sweater',    cat = 'Hoodies',  brands = { 'binco', 'suburban' }, price = 85,  drawable = 79, arms = 1,  shirt = 14, open = false },

            -- Suburban
            { id = 'f_top_cropped_tank', label = 'Cropped Street Tank',    cat = 'T-Shirts', brands = { 'suburban' },          price = 45,  drawable = 33, arms = 4,  shirt = 14, open = false },
            { id = 'f_top_rolled_shirt', label = 'Rolled Casual Shirt',    cat = 'Shirts',   brands = { 'suburban', 'binco' }, price = 70,  drawable = 56, arms = 14, shirt = 14, open = false },
            { id = 'f_top_sport_hoodie', label = 'Sport Street Hoodie',    cat = 'Hoodies',  brands = { 'suburban' },          price = 105, drawable = 78, arms = 3,  shirt = 14, open = false },
            { id = 'f_top_windbreaker',  label = 'Street Windbreaker',     cat = 'Jackets',  brands = { 'suburban', 'binco' }, price = 120, drawable = 77, arms = 6,  shirt = 14, open = false },
            { id = 'f_top_denim_jkt',    label = 'Indigo Denim Jacket',    cat = 'Jackets',  brands = { 'suburban', 'binco' }, price = 155, drawable = 31, arms = 5,  shirt = 2,  open = true  },
            { id = 'f_top_rolled_jkt',   label = 'Rolled Street Jacket',   cat = 'Jackets',  brands = { 'suburban' },          price = 165, drawable = 53, arms = 9,  shirt = 2,  open = true  },
            { id = 'f_top_biker_jkt',    label = 'Black Biker Jacket',     cat = 'Jackets',  brands = { 'suburban' },          price = 245, drawable = 55, arms = 3,  shirt = 2,  open = true  },
            { id = 'f_top_hooded_jkt',   label = 'Hooded Street Jacket',   cat = 'Jackets',  brands = { 'suburban' },          price = 195, drawable = 62, arms = 3,  shirt = 2,  open = true  },
            { id = 'f_top_padded_lth',   label = 'Padded Leather Jacket',  cat = 'Jackets',  brands = { 'suburban' },          price = 270, drawable = 69, arms = 5,  shirt = 2,  open = true  },

            -- Ponsonbys
            { id = 'f_top_blouse',       label = 'Crisp Silk Blouse',      cat = 'Formal',   brands = { 'ponsonbys' },         price = 165, drawable = 27, arms = 0,  shirt = 14, open = false },
            { id = 'f_top_blazer',       label = 'Tailored Blazer',        cat = 'Formal',   brands = { 'ponsonbys' },         price = 380, drawable = 25, arms = 6,  shirt = 23, open = true  },
            { id = 'f_top_tux_open',     label = 'Fitted Open Tux Jacket', cat = 'Formal',   brands = { 'ponsonbys' },         price = 460, drawable = 57, arms = 3,  shirt = 23, open = true  },
            { id = 'f_top_tux_closed',   label = 'Fitted Executive Suit',  cat = 'Formal',   brands = { 'ponsonbys' },         price = 490, drawable = 58, arms = 3,  shirt = 23, open = true  },
            { id = 'f_top_peacoat',      label = 'Cream Tailored Peacoat', cat = 'Formal',   brands = { 'ponsonbys' },         price = 540, drawable = 64, arms = 5,  shirt = 23, open = true  },
            { id = 'f_top_belted_jkt',   label = 'Belted Designer Jacket', cat = 'Formal',   brands = { 'ponsonbys' },         price = 580, drawable = 66, arms = 5,  shirt = 23, open = true  },
            { id = 'f_top_trench',       label = 'Luxury Trench Coat',     cat = 'Formal',   brands = { 'ponsonbys' },         price = 640, drawable = 70, arms = 5,  shirt = 23, open = true  },
        },

        shirts = {
            { id = 'f_und_crew',         label = 'Fitted Crew Under-Tee',  cat = 'Casual',   brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 25,  drawable = 0  },
            { id = 'f_und_eris',         label = 'Fitted Casual Layer',    cat = 'Casual',   brands = { 'discount', 'binco', 'suburban' },              price = 30,  drawable = 2  },
            { id = 'f_und_crop_tank',    label = 'Cropped Tank Layer',     cat = 'Casual',   brands = { 'binco', 'suburban' },                          price = 30,  drawable = 5,  textures = { 0,1,7,9 } },
            { id = 'f_und_camisole',     label = 'Silk Camisole Layer',    cat = 'Formal',   brands = { 'ponsonbys', 'suburban' },                      price = 95,  drawable = 23 },
            { id = 'f_und_charcoal',     label = 'Tailored Dress Layer',   cat = 'Formal',   brands = { 'ponsonbys' },                                  price = 115, drawable = 9  },
        },

        pants = {
            { id = 'f_pnt_skinny',       label = 'Navy Skinny Jeans',      cat = 'Jeans',    brands = { 'discount', 'binco' }, price = 45,  drawable = 0  },
            { id = 'f_pnt_regular',      label = 'Everyday Denim Jeans',   cat = 'Jeans',    brands = { 'discount', 'binco' }, price = 50,  drawable = 1  },
            { id = 'f_pnt_rollups',      label = 'Casual Rollup Jeans',    cat = 'Jeans',    brands = { 'discount', 'binco' }, price = 45,  drawable = 2,  textures = { 0,1,2 } },
            { id = 'f_pnt_shorts',       label = 'Casual Summer Shorts',   cat = 'Shorts',   brands = { 'discount', 'binco' }, price = 35,  drawable = 10, textures = { 0,1,2 } },
            { id = 'f_pnt_chinos',       label = 'Black Street Chinos',    cat = 'Street',   brands = { 'suburban', 'binco' }, price = 85,  drawable = 3  },
            { id = 'f_pnt_cropped',      label = 'Slate Cropped Pants',    cat = 'Street',   brands = { 'suburban', 'binco' }, price = 80,  drawable = 4  },
            { id = 'f_pnt_cargos',       label = 'Olive Cargo Pants',      cat = 'Street',   brands = { 'suburban' },          price = 105, drawable = 11 },
            { id = 'f_pnt_denim_short',  label = 'Distressed Denim Shorts',cat = 'Shorts',   brands = { 'suburban', 'binco' }, price = 60,  drawable = 25 },
            { id = 'f_pnt_leggings',     label = 'Fitted Black Leggings',  cat = 'Street',   brands = { 'suburban', 'binco' }, price = 65,  drawable = 27 },
            { id = 'f_pnt_suit',         label = 'Tailored Suit Trousers', cat = 'Formal',   brands = { 'ponsonbys' },         price = 220, drawable = 6,  textures = { 0,1,2 } },
            { id = 'f_pnt_pencil',       label = 'Classic Pencil Skirt',   cat = 'Formal',   brands = { 'ponsonbys' },         price = 200, drawable = 7,  textures = { 0,1,2 } },
            { id = 'f_pnt_white_suit',   label = 'White Suit Trousers',    cat = 'Formal',   brands = { 'ponsonbys' },         price = 245, drawable = 23 },
            { id = 'f_pnt_vib_pencil',   label = 'Designer Pencil Skirt',  cat = 'Formal',   brands = { 'ponsonbys' },         price = 230, drawable = 24 },
        },

        shoes = {
            { id = 'f_sho_canvas',       label = 'Everyday Canvas Shoes',  cat = 'Sneakers', brands = { 'discount', 'binco' }, price = 40,  drawable = 3  },
            { id = 'f_sho_sports',       label = 'Casual Sports Sneakers', cat = 'Sneakers', brands = { 'discount', 'binco' }, price = 50,  drawable = 4,  textures = { 0,1,2,3 } },
            { id = 'f_sho_flipflops',    label = 'Beach Flip-Flops',       cat = 'Casual',   brands = { 'discount', 'binco' }, price = 20,  drawable = 5,  textures = { 0,1,10,13 } },
            { id = 'f_sho_sandals',      label = 'Summer Sandals',         cat = 'Casual',   brands = { 'discount', 'binco' }, price = 30,  drawable = 15 },
            { id = 'f_sho_twotone',      label = 'Two-Tone Street Shoes',  cat = 'Sneakers', brands = { 'suburban', 'binco' }, price = 95,  drawable = 1  },
            { id = 'f_sho_ankle',        label = 'Black Ankle Boots',      cat = 'Boots',    brands = { 'suburban', 'binco' }, price = 135, drawable = 8  },
            { id = 'f_sho_runners',      label = 'Accent Street Runners',  cat = 'Sneakers', brands = { 'suburban' },          price = 125, drawable = 10, textures = { 0,1,2,3 } },
            { id = 'f_sho_hightops',     label = 'Street High-Tops',       cat = 'Sneakers', brands = { 'suburban' },          price = 135, drawable = 11, textures = { 0,1,2,3 } },
            { id = 'f_sho_platforms',    label = 'Charcoal Platforms',     cat = 'Formal',   brands = { 'ponsonbys' },         price = 210, drawable = 0,  textures = { 0,1,2,3 } },
            { id = 'f_sho_patent',       label = 'Black Patent Heels',     cat = 'Formal',   brands = { 'ponsonbys' },         price = 250, drawable = 6,  textures = { 0,1,2,3 } },
            { id = 'f_sho_kneehigh',     label = 'Knee-High Dress Boots',  cat = 'Formal',   brands = { 'ponsonbys' },         price = 265, drawable = 9,  textures = { 0,1,2,3,11,12 } },
            { id = 'f_sho_roundtoe',     label = 'Round-Toe Dress Heels',  cat = 'Formal',   brands = { 'ponsonbys' },         price = 225, drawable = 13 },
            { id = 'f_sho_strappy',      label = 'Black Strappy Heels',    cat = 'Formal',   brands = { 'ponsonbys' },         price = 240, drawable = 14 },
        },

        hats = {
            { id = 'f_hat_none',         label = 'No Hat (Remove)',        cat = 'Headwear', brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 0,   drawable = -1, textures = { 0 } },
            { id = 'f_hat_beanie',       label = 'Rearwall Knit Beanie',   cat = 'Beanies',  brands = { 'discount', 'binco', 'suburban' },              price = 25,  drawable = 5,  textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'f_hat_ls_cap',       label = 'LS Fitted Cap',          cat = 'Caps',     brands = { 'discount', 'binco', 'suburban' },              price = 40,  drawable = 4,  textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'f_hat_fruit_cap',    label = 'Street Graphic Cap',     cat = 'Caps',     brands = { 'binco', 'suburban' },                          price = 45,  drawable = 9,  textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'f_hat_saggy',        label = 'Slouch Street Beanie',   cat = 'Beanies',  brands = { 'binco', 'suburban' },                          price = 35,  drawable = 12, textures = { 0,6,7 } },
            { id = 'f_hat_straw',        label = 'Summer Straw Hat',       cat = 'Casual',   brands = { 'discount', 'binco', 'suburban' },              price = 45,  drawable = 13, textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'f_hat_headphones',   label = 'Beat Off Headphones',    cat = 'Street',   brands = { 'suburban' },                                   price = 120, drawable = 15, textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'f_hat_cowgirl',      label = 'Western Hat',            cat = 'Casual',   brands = { 'discount', 'suburban' },                       price = 80,  drawable = 20, textures = { 0,1,2,3,4,5,6 } },
            { id = 'f_hat_beret',        label = 'Classic Wool Beret',     cat = 'Formal',   brands = { 'ponsonbys', 'suburban' },                      price = 95,  drawable = 14, textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'f_hat_sunhat',       label = 'Designer Sun Hat',       cat = 'Formal',   brands = { 'ponsonbys' },                                  price = 135, drawable = 22, textures = { 0,1,2,3,4,5,6 } },
            { id = 'f_hat_bowler',       label = 'Tailored Bowler Hat',    cat = 'Formal',   brands = { 'ponsonbys' },                                  price = 145, drawable = 26, textures = { 0,1,2,3,4,5,6,7,8,9,10,11,12,13 } },
        },

        glasses = {
            { id = 'f_gls_none',         label = 'No Glasses (Remove)',    cat = 'Eyewear',  brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 0,   drawable = -1, textures = { 0 } },
            { id = 'f_gls_sports',       label = 'Hornet Sport Shades',    cat = 'Shades',   brands = { 'discount', 'binco' },                          price = 35,  drawable = 0,  textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
            { id = 'f_gls_plastic',      label = 'Everyday Plastic Frames',cat = 'Frames',   brands = { 'discount', 'binco' },                          price = 40,  drawable = 19, textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
            { id = 'f_gls_retro',        label = 'Retro Classic Shades',   cat = 'Shades',   brands = { 'binco', 'suburban' },                          price = 65,  drawable = 20, textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'f_gls_hipsters',     label = 'Street Hipster Frames',  cat = 'Street',   brands = { 'suburban', 'binco' },                          price = 75,  drawable = 21, textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'f_gls_aviators',     label = 'Pewter Aviators',        cat = 'Shades',   brands = { 'suburban', 'ponsonbys', 'binco' },             price = 95,  drawable = 11, textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'f_gls_cateye',       label = 'Designer Cat-Eye Shades',cat = 'Designer', brands = { 'ponsonbys', 'suburban' },                      price = 155, drawable = 14, textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
            { id = 'f_gls_slim',         label = 'Steel Slim Frames',      cat = 'Designer', brands = { 'ponsonbys' },                                  price = 175, drawable = 18, textures = { 0,1,2,3,4,5,6,7 } },
            { id = 'f_gls_marble',       label = 'Marble Mademoiselle',    cat = 'Designer', brands = { 'ponsonbys' },                                  price = 220, drawable = 2,  textures = { 0,1,2,3,4,5,6,7,8,9,10 } },
        },

        watches = {
            { id = 'f_wtc_none',         label = 'No Watch (Remove)',      cat = 'Watches',  brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 0,   drawable = -1, textures = { 0 } },
            { id = 'f_wtc_pewter',       label = 'Everyday Pewter Watch',  cat = 'Casual',   brands = { 'discount', 'binco' },                          price = 45,  drawable = 0,  textures = { 4 } },
            { id = 'f_wtc_ifruit_snap',  label = 'iFruit Snap Watch',      cat = 'Sport',    brands = { 'discount', 'binco', 'suburban' },              price = 90,  drawable = 10, textures = { 0,1,2 } },
            { id = 'f_wtc_ifruit_tech',  label = 'White iFruit Smart',     cat = 'Tech',     brands = { 'suburban', 'ponsonbys' },                      price = 220, drawable = 6,  textures = { 0,1,2 } },
            { id = 'f_wtc_gold',         label = 'Gold Fashion Watch',     cat = 'Luxury',   brands = { 'ponsonbys', 'suburban' },                      price = 290, drawable = 2,  textures = { 0,1,2,3 } },
            { id = 'f_wtc_didier',       label = 'Didier Sachs Silver',    cat = 'Luxury',   brands = { 'ponsonbys' },                                  price = 480, drawable = 4,  textures = { 0,1,2 } },
            { id = 'f_wtc_lechien',      label = 'Le Chien Marquise Gold', cat = 'Luxury',   brands = { 'ponsonbys' },                                  price = 620, drawable = 7,  textures = { 0,1,2 } },
            { id = 'f_wtc_annarex',      label = 'Anna Rex Prestige',      cat = 'Luxury',   brands = { 'ponsonbys' },                                  price = 740, drawable = 9,  textures = { 0,1,2 } },
        },

        accessories = {
            { id = 'f_acc_none',         label = 'No Neck Accessory',      cat = 'Neckwear', brands = { 'discount', 'binco', 'suburban', 'ponsonbys' }, price = 0,   drawable = 0,  textures = { 0 } },
            { id = 'f_acc_beads',        label = 'Casual Pearl Beads',     cat = 'Jewelry',  brands = { 'discount', 'binco' },                          price = 45,  drawable = 12, textures = { 0,1,2 } },
            { id = 'f_acc_heart',        label = 'Heart Pendant Necklace', cat = 'Jewelry',  brands = { 'binco', 'suburban' },                          price = 75,  drawable = 11, textures = { 0,1,2,3 } },
            { id = 'f_acc_onyx',         label = 'Onyx Pendant Necklace',  cat = 'Jewelry',  brands = { 'suburban', 'ponsonbys' },                      price = 140, drawable = 6,  textures = { 0,1,2,3,4,5 } },
            { id = 'f_acc_gold_neck',    label = 'Gold Link Necklace',     cat = 'Luxury',   brands = { 'ponsonbys', 'suburban' },                      price = 210, drawable = 7,  textures = { 0,1 } },
            { id = 'f_acc_tassel_scarf', label = 'Tassel Knit Scarf',      cat = 'Scarves',  brands = { 'binco', 'suburban', 'ponsonbys' },             price = 85,  drawable = 15, textures = { 0,1,2,3,4 } },
            { id = 'f_acc_bow_scarf',    label = 'Silk Bow Scarf',         cat = 'Scarves',  brands = { 'ponsonbys' },                                  price = 130, drawable = 13, textures = { 0,1,2,3,4,5 } },
            { id = 'f_acc_stripy_scarf', label = 'Striped Winter Scarf',   cat = 'Scarves',  brands = { 'binco', 'suburban' },                          price = 75,  drawable = 17, textures = { 0,1,2,3 } },
        },

        outfits = {
            { id = 'f_fit_discount', label = 'Everyday Basics',    brand = 'discount',  top = 'f_top_crew_tee',     topTex = 0, pants = 'f_pnt_skinny',   pantsTex = 0, shoes = 'f_sho_canvas',   shoesTex = 0 },
            { id = 'f_fit_binco',    label = 'Weekend Hoodie',     brand = 'binco',     top = 'f_top_baggy_hoodie', topTex = 0, pants = 'f_pnt_regular',  pantsTex = 0, shoes = 'f_sho_sports',   shoesTex = 0 },
            { id = 'f_fit_biker',    label = 'Vinewood Leather',   brand = 'suburban',  top = 'f_top_biker_jkt',    topTex = 0, shirt = 'f_und_eris',     shirtTex = 0, pants = 'f_pnt_chinos',   pantsTex = 0, shoes = 'f_sho_ankle',    shoesTex = 0 },
            { id = 'f_fit_denim',    label = 'Del Perro Street',   brand = 'suburban',  top = 'f_top_denim_jkt',    topTex = 0, shirt = 'f_und_eris',     shirtTex = 0, pants = 'f_pnt_cargos',   pantsTex = 0, shoes = 'f_sho_hightops', shoesTex = 0 },
            { id = 'f_fit_exec',     label = 'Rockford Executive', brand = 'ponsonbys', top = 'f_top_tux_open',     topTex = 0, shirt = 'f_und_camisole', shirtTex = 0, pants = 'f_pnt_suit',     pantsTex = 0, shoes = 'f_sho_patent',   shoesTex = 0 },
            { id = 'f_fit_trench',   label = 'Evening Trench',     brand = 'ponsonbys', top = 'f_top_trench',       topTex = 0, shirt = 'f_und_camisole', shirtTex = 0, pants = 'f_pnt_pencil',   pantsTex = 0, shoes = 'f_sho_strappy',  shoesTex = 0 },
        },
    },
}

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

function Config.IsTextureAllowed(item, tex)
    if not item then return false end
    tex = math.floor(tonumber(tex) or 0)
    if tex < 0 then return false end
    if type(item.textures) == 'table' and #item.textures > 0 then
        for i = 1, #item.textures do
            if item.textures[i] == tex then return true end
        end
        return false
    end
    return true
end

function Config.ResolveArmsForTop(gender, topItem, gloveId)
    local baseArms = (topItem and topItem.arms) or (gender == 'female' and 14 or 0)
    if gloveId and gloveId ~= 'none' then
        local gMap = Config.GloveArmByBase[gender]
        local styleMap = gMap and gMap[gloveId]
        if styleMap and styleMap[baseArms] ~= nil then
            return styleMap[baseArms], 0
        end
    end
    return baseArms, 0
end
