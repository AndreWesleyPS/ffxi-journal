-- Where the missions whose steps name no place are, for "Show on map" (stepmap.lua). By name:
--   { zone, x, y, height, name }   the point; only the zone when that is all there is to know
--   any = { point, ... }           several equal ones: the one of the zone you are in, or the first
--   steps = { [step] = point }     a step with a place of its own
--   texts = { [step text] = point }  for two guides of the same name
--   square = 'I-8'                 a map square of the zone, when there is no point
--   via = point                    how to get there, for zones the game has no map of
-- A map square written in a step, such as "(H-9)", is looked for in this zone.
--
-- Points from LandSandBoat (https://github.com/LandSandBoat/server, GPLv3): scripts/missions and data/zones.
-- The last battles of Rhapsodies of Vana'diel: BG-Wiki.

local LEVIL = { 256, -87.20, 12.66, 3.35, 'Levil' }
local KIPLIGG = { 256, -32.65, 22.65, -0.25, 'Kipligg' }
local CASTLE_GATES = { 257, 100.58, -63.83, -40.15, 'Ploh Trishbahk' }
local SENTINELS = { 50, 35.00, -56.00, -6.50, "Salaheem's Sentinels" }
local TEAHOUSE = { 50, 79.50, -130.00, -6.00, 'Shararat Teahouse' }
local WHITEGATE = { 50, 152.00, 0.00, -2.00, 'Imperial Whitegate' }
local CONFLUX = { 89, -142.28, 585.24, -6.75, 'Veridical Conflux' }
local PORTAL = { 102, 334.00, -60.00, 19.00, 'Dimensional Portal' }
local SANCTORIUM = { 293, via = PORTAL }
local RALLY_RED = { 137, -106.07, -52.84, -25.50, 'Rally Point: Red' }

return {
    -- San d'Oria: the Prince's Royal Room is in Chateau d'Oraguille.
    ['The Shadow Lord'] = { steps = { [8] = { 233 } } },

    -- Bastok 1-2: the geyser is at (I-8) inside Dangruf Wadi, and so is the check of the tester.
    ['A Geological Survey'] = { steps = { [5] = { 191, square = 'I-8' }, [6] = { 191, square = 'I-8' } } },

    -- Bastok: steps whose map square or zone is only in an earlier step.
    ['The Emissary'] = { steps = { [20] = { 139 }, [21] = { 139 } } },
    ["The Emissary (San d'Oria)"] = {
        texts = {
            ['Travel to the battlefield entrance and enter the battlefield.'] = { 139 },
            ['Defeat the Dread Dragon.'] = { 139 },
        },
    },
    ['To the Forsaken Mines'] = { steps = { [5] = { 196 }, [6] = { 196 } } },
    ['Jeuno'] = { steps = { [5] = { 184 } } },
    ['Magicite'] = { steps = { [11] = { 243 } } },
    ['Return of the Talekeeper'] = { steps = { [7] = { 125 } } },
    ["The Pirates' Cove"] = { steps = { [6] = { 205 }, [7] = { 205 } } },
    ['The Final Image'] = {
        steps = {
            [4] = { 122 }, [5] = { 122 }, [6] = { 122 }, [7] = { 122 }, [8] = { 122 }, [9] = { 122 },
            [10] = { 122 }, [11] = { 122 }, [12] = { 122 }, [13] = { 122 }, [14] = { 122 }, [15] = { 122 },
            [16] = { 122 }, [17] = { 122 }, [18] = { 122 },
        },
    },
    ['The Chains That Bind Us'] = {
        steps = { [4] = { 208 }, [5] = { 208 }, [6] = { 208 }, [7] = { 208 }, [8] = { 208 }, [10] = { 208 }, [11] = { 208 }, [12] = { 208 } },
    },
    ['Enter the Talekeeper'] = { steps = { [4] = { 174 }, [5] = { 174 }, [6] = { 174 }, [7] = { 174 } } },
    ['The Salt of the Earth'] = { steps = { [7] = { 212 } } },

    -- Windurst: Pakh-Jatalfih is in Ru'Lude Gardens, and the Cermet Door in Lower Delkfutt's Tower.
    ['A New Journey'] = { steps = { [3] = { 243 }, [4] = { 184, square = 'L-7' }, [5] = { 243 } } },
    -- San d'Oria: Savae E. Paleade is in the Metalworks.
    ['Journey Abroad'] = { steps = { [7] = { 237, square = 'I-9' }, [23] = { 237, square = 'I-9' } } },
    ['Journey to Bastok'] = { steps = { [4] = { 237, square = 'I-9' } } },

    -- A Crystalline Prophecy
    ['Gatherer of Light (II)'] = { 126 },
    ['Those Who Lurk in Shadows (III)'] = { 206 },
    ['Ode of Life Bestowing'] = { 179 },
    ['Banishing the Echo'] = {
        184,
        steps = {
            [6] = { 157 },
            [7] = { 157 },
            [8] = { 157 },
            [9] = { 157 },
            [10] = { 157 },
            [11] = { 157 },
            [12] = { 157 },
            [13] = { 158 },
            [14] = { 158 },
            [15] = { 158 },
            [16] = { 158 },
            [17] = { 179 },
        },
    },

    -- A Shantotto Ascension
    ['Enemy of the Empire (II)'] = { 212, -134.66, -185.20, -11.37, 'Outcropping' },
    ['Battaru Royale'] = { 170, -303.26, -260.07, 9.50, 'Moon Spiral' },

    -- Treasures of Aht Urhgan
    ['Sweets for the Soul'] = TEAHOUSE,
    ['Finders Keepers'] = SENTINELS,
    ['Social Graces'] = SENTINELS,
    ['Foiled Ambition'] = SENTINELS,
    ['Seal of the Serpent'] = WHITEGATE,
    ['Bastion of Knowledge'] = { 50, 79.50, 41.50, 0.00, 'Walahra Temple' },
    ["Sentinel's Honor"] = { 50, 22.70, -45.59, -8.80, 'Naja Salaheem' },
    ['Path of Blood'] = SENTINELS,
    ['Stirrings of War'] = TEAHOUSE,
    ['Imperial Coronation'] = WHITEGATE,
    ['The Empress Crowned'] = SENTINELS,

    -- Wings of the Goddess
    ['Betrayal at Beaucedine'] = { 136 },
    ['Prelude to a Storm'] = {
        137,
        54.01,
        -203.10,
        -23.40,
        'Rally Point: Green',
        steps = { [2] = { 137, 75.99, -248.09, -24.25, 'Spell-worked Snow' } },
    },
    ["Storm's Crescendo"] = { 137 },
    ['The Hunter Ensnared'] = RALLY_RED,
    ['By the Fading Light'] = RALLY_RED,
    ['Pillar of Hope'] = CONFLUX,
    ['Glimmer of Life'] = CONFLUX,
    ['Whispers of Dawn'] = CONFLUX,
    ['A Dreamy Interlude'] = CONFLUX,
    ['Lest We Forget'] = CONFLUX,
    ['Fork in the Road'] = {
        82,
        steps = {
            [3] = { 82, 46.33, 309.03, 0.19, 'Blank Target' },
            [4] = { 85, 294.98, -217.00, 3.50, 'Blank Target' },
            [5] = { 80, 89.34, 99.79, 1.00, 'Blank Target' },
            [6] = { 136, -69.92, -192.76, -39.93, 'Blank Target' },
            [7] = { 137, -108.32, -52.98, -25.61, 'Blank Target' },
            [8] = { 156, 19.00, -4.49, 0.00, 'Blank Target' },
            [9] = { 182, -702.33, -481.66, 0.40, 'Blank Target' },
        },
    },

    -- Seekers of Adoulin
    ['The Leafkin Monarch'] = CASTLE_GATES,
    ['Dark Clouds Ahead'] = LEVIL,
    ['Shared Consciousness'] = { 257, -41.69, -38.29, -0.15, 'Door: Boarding House' },
    ['An Extraordinary Gentleman'] = LEVIL,
    ['Beauty and the Beast'] = { 261, 196.96, 78.95, 0.00, 'Signs of a Struggle' },
    ['Drifting Northwest'] = { 267 },
    ['Soul Siphon'] = { 267, 215.37, -446.37, 39.03, 'Hollowed Pathway' },
    ['Stonewalled'] = { 267, -349.30, -379.79, 40.34, 'Crawling Cave' },
    ['Salvation'] = { 267, -349.30, -379.79, 40.34, 'Crawling Cave' },
    ['Melvien de Malecroix'] = KIPLIGG,
    ['Courier Catastrophe'] = { 256, 85.58, 180.64, 30.50, 'Port Storage' },
    ['Done and Delivered'] = KIPLIGG,
    ['Ministerial Whispers'] = LEVIL,
    ['Darrcuiln'] = { 273, 185.75, 240.72, 27.31, 'Darkened Crevice' },
    ['The Sacred Sapling'] = CASTLE_GATES,
    ['Tree Grafting'] = CASTLE_GATES,
    ['A Shrouded Canopy'] = { 281 },
    ['Seeds of Doubt'] = { 258, -318.00, -318.00, -1.00, 'Chalvava' },
    ['The Tomatoes of Wrath'] = { 258, -318.00, -318.00, -1.00, 'Chalvava' },
    ['An Emergency Convocation'] = CASTLE_GATES,
    ['Balamor, the Deathborne Xol'] = CASTLE_GATES,
    ['Anagnorisis'] = CASTLE_GATES,
    ['Royal Blessings'] = LEVIL,
    ["Arciela's Missive"] = { 256, 115.17, 177.89, 32.00, 'Sunrise Beacon' },
    ['Heroes, Unite!'] = { 267, -13.48, 488.86, -1.05, 'Alpine Trail' },
    ['Yggdrasil Beckons'] = { 281, -27.23, 33.51, -2.00, 'Aged Stump' },
    ['Returning to the Trees'] = { 281 },

    -- Rhapsodies of Vana'diel
    ['Eddies of Despair'] = { 126, -204.53, 75.32, -20.03, 'Undulating Confluence' },
    ['A Land After Time'] = {
        any = {
            { 102, 334.00, -60.00, 19.00, 'Shattered Telepoint' },
            { 108, 135.00, 220.00, 19.00, 'Shattered Telepoint' },
            { 117, 179.00, 255.00, 35.00, 'Shattered Telepoint' },
        },
    },
    ['The Lost Avatar'] = { 123, -409.55, -380.63, 17.36, 'sparkling ???' },
    ["Aphmau's Light"] = WHITEGATE,
    ['Reunited'] = WHITEGATE,
    ['Keep On Giving'] = { 25, -44.74, 568.50, -23.75, '???' },
    ['Pretender to the Throne'] = { 289 },
    ['Call of the Void'] = {
        any = {
            PORTAL,
            { 108, 135.00, 220.00, 19.00, 'Dimensional Portal' },
            { 117, 179.00, 255.00, 35.00, 'Dimensional Portal' },
        },
    },
    ['The River Runs Red'] = { 261 },
    ['August Artifacts'] = { 258 },
    ['Death Cares Not'] = { 290, via = { 182 } },
    ['No Time like the Future'] = { 290, via = { 182 } },
    ['Sin'] = { 290, via = { 182 } },
    ['The Lifestream of Reisenjima'] = { 291 },
    ['Good Things Come in Threes'] = { 261 },
    ['Tackling the Problem'] = SANCTORIUM,
    ['Way to Divinity'] = SANCTORIUM,
    ['The Winds of Time'] = { 36, via = PORTAL },
    ['Absolute Trust'] = SANCTORIUM,

    -- The Voracious Resurgence
    ['Magh Bihu on the Prowl'] = { 153 },
}
