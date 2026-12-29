--[[
    Seekers of Adoulin - Mission Database
    =======================================

    Mission IDs and walkthrough IDs are kept separate.

    M.MISSIONS:
        Official numeric mission IDs extracted from DAT 0xD9BA.
        These are consumed by the mission tracker.

    M.STEPS:
        Walkthrough entries using the existing numeric mission IDs.
]]

local ACTOR = require('data.actors')

local M = {}

-- ============================================================
-- MISSION NAMES
-- ============================================================

M.MISSIONS = {
    [110] = 'Rumors from the West',
    [112] = 'The Geomagnetron',
    [116] = 'Onward to Adoulin',
    [120] = 'Heartwings and the Kindhearted',
    [122] = 'Pioneer Registration',
    [124] = 'Life on the Frontier',
    [126] = 'Meeting of the Minds',
    [128] = 'Arciela Appears Again',
    [132] = 'Budding Prospects',
    [134] = 'The Light Shining in Your Eyes',
    [136] = 'The Heirloom',
    [138] = 'An Aimless Journey',
    [140] = 'Ortharsyne',
    [142] = 'In the Presence of Royalty',
    [144] = 'The Twin World Trees',
    [146] = 'Honor and Audacity',
    [148] = 'The Watergarden Coliseum',
    [150] = 'Friction and Fissures',
    [152] = 'The Celennia Memorial Library',
    [156] = 'For Whom Do We Toil?',
    [162] = 'Aiming for Ygnas',
    [164] = 'Calamity in the Kitchen',
    [168] = 'Arciela\'s Promise',
    [170] = 'Predators and Prey',
    [172] = 'Behind the Sluices',
    [178] = 'The Leafkin Monarch',
    [180] = 'Yggdrasil',
    [184] = 'Return of the Exorcist',
    [186] = 'The Merciless One',
    [188] = 'A Curse from the Past',
    [190] = 'The Purgation',
    [192] = 'The Key',
    [194] = 'The Princess\'s Dilemma',
    [196] = 'Dark Clouds Ahead',
    [198] = 'The Smallest of Favors',
    [200] = 'Summoned by Spirits',
    [202] = 'Evil Entities',
    [204] = 'Adoulin Calling',
    [206] = 'The Disappearance of Nyline',
    [208] = 'Shared Consciousness',
    [210] = 'Clear Skies',
    [212] = 'The Man in Black',
    [214] = 'To the Victor...',
    [216] = 'An Extraordinary Gentleman',
    [220] = 'The Order\'s Treasures',
    [222] = 'August\'s Heirloom',
    [224] = 'Beauty and the Beast',
    [226] = 'Wildcat with a Gold Pelt',
    [228] = 'In Search of Arciela',
    [232] = 'Looking For Leads',
    [234] = 'Drifting Northwest',
    [236] = 'Kumhau, the Flashfrost Naakual',
    [242] = 'Soul Siphon',
    [244] = 'Stonewalled',
    [248] = 'Salvation',
    [250] = 'Glimmer of Portent',
    [252] = '...Into the Fire',
    [254] = 'Melvien de Malecroix',
    [256] = 'Courier Catastrophe',
    [258] = 'Done and Delivered',
    [260] = 'Ministerial Whispers',
    [262] = 'A Day in the Life of a Pioneer',
    [264] = 'Lighting the Way',
    [266] = 'Sajj\'aka',
    [268] = 'Studying Up',
    [270] = 'A Vow of Truth',
    [272] = 'Darrcuiln',
    [274] = 'The Gates',
    [278] = 'Morimar',
    [280] = 'A New Force Arises',
    [282] = 'The Sacred Sapling',
    [284] = 'Tree Grafting',
    [286] = 'A Shrouded Canopy',
    [288] = 'Leafallia',
    [290] = 'Rosulatia\'s Promise',
    [292] = 'The Lightsland',
    [294] = 'The Light of Dawn Comes...',
    [296] = 'Cries from the Deep',
    [298] = 'Seeds of Doubt',
    [300] = 'The Tomatoes of Wrath',
    [302] = 'A Grave Mistake',
    [306] = 'An Emergency Convocation',
    [308] = 'Balamor, the Deathborne Xol',
    [310] = 'Anagnorisis',
    [312] = 'Just the Thing',
    [314] = 'Sugarcoated Salvation',
    [316] = 'Arciela\'s Resolve',
    [318] = 'Balamor\'s Ruse',
    [320] = 'The Charlatan',
    [324] = 'Royal Blessings',
    [326] = 'Arboreal Rumors',
    [328] = 'Arciela\'s Missive',
    [330] = 'Heroes, Unite!',
    [332] = 'A Portent Most Ominous',
    [334] = 'Yggdrasil Beckons',
    [336] = 'Returning to the Trees',
    [338] = 'The Key to the Turris',
    [342] = 'Teodor\'s Summons',
    [344] = 'The Seventh Guardian',
    [346] = 'Watery Grave',
    [350] = 'Blood for Blood',
    [352] = 'Reckoning',
    [356] = 'Abomination',
    [360] = 'Undying Light',
    [368] = 'The Light Within',
    [999] = 'fin',
}

-- ============================================================
-- MISSION STEPS
-- ============================================================

M.STEPS = {

    -- ========================================================
    -- CHAPTER 1
    -- ========================================================

    [110] = {
        name = 'Rumors from the West',
        uid = 662811847,
        number = "1-1",
        mission_type = "Cutscene",
        steps = {
            "Travel to Lower Jeuno and speak with " .. ACTOR.DARCIA.text .. ".",
            "Choose to begin the Seekers of Adoulin storyline.",
        },
    },

    [112] = {
        name = 'The Geomagnetron',
        uid = 1237388494,
        number = "1-2",
        mission_type = "Quest",
        steps = {
            "Speak with " .. ACTOR.DARCIA.text .. " to receive the Geomagnetron and the list of possible attunement sites.",
            "Travel to one of the listed Geomagnetic Founts.",
            "Attune the Geomagnetron to the required energy source.",
            "Return to " .. ACTOR.DARCIA.text .. ".",
        },
    },

    [116] = {
        name = 'Onward to Adoulin',
        uid = 630195155,
        number = "1-3",
        mission_type = "Cutscene",
        steps = {
            "Travel west through Ceizak Battlegrounds.",
            "Reach Western Adoulin at (K-7).",
        },
    },

    [120] = {
        name = 'Heartwings and the Kindhearted',
        uid = 28465989,
        number = "1-4",
        mission_type = "Cutscene",
        steps = {
            "Travel northeast through Ceizak Battlegrounds.",
            "Reach Western Adoulin at (K-7).",
        },
    },

    [122] = {
        name = 'Pioneer Registration',
        uid = 1027949814,
        number = "1-5",
        mission_type = "Cutscene",
        reward = "1,000 Bayld",
        steps = {
            "Travel to the Pioneers' Coalition in Western Adoulin at (E-8).",
            "Speak with " .. ACTOR.BRENTON.text .. ".",
            "Receive the Pioneer's Badge, Map of Adoulin, and 1,000 Bayld.",
        },
    },

    [124] = {
        name = 'Life on the Frontier',
        uid = 2029463947,
        number = "1-6",
        mission_type = "Quest",
        reward = "Wildskeeper Reive access",
        steps = {
            "Use at least 15 Imprimaturs on completed Coalition Assignments.",
            "Return to " .. ACTOR.BRENTON.text .. " in the Pioneers' Coalition.",
            "Receive the Dinner invitation and access to Wildskeeper Reives.",
        },
    },

    [126] = {
        name = 'Meeting of the Minds',
        uid = 688734573,
        number = "1-7",
        mission_type = "Cutscene",
        steps = {
            "Travel to the Gates of Castle Adoulin in Eastern Adoulin.",
            "Speak with " .. ACTOR.POHL_TRISHBAHK.text .. " at (K-9) between 15:00 and 22:00.",
        },
    },

    [128] = {
        name = 'Arciela Appears Again',
        uid = 784722959,
        number = "1-8",
        mission_type = "Cutscene",
        steps = {
            "Meet the required imprimatur and fame progression for the mission.",
            "Return to the Pioneers' Coalition and speak with " .. ACTOR.LEVIL.text .. ".",
        },
    },

    [132] = {
        name = 'Budding Prospects',
        uid = 483300895,
        number = "2-1",
        mission_type = "Cutscene",
        reward = "Game day: wait for the next mission",
        steps = {
            "Speak with " .. ACTOR.POHL_TRISHBAHK.text .. " at the Gates of Castle Adoulin.",
            "Speak with " .. ACTOR.ARCIELA.text .. ".",
            "Wait until the next Vana'diel day before continuing to The Light Shining in Your Eyes.",
        },
    },

    [134] = {
        name = 'The Light Shining in Your Eyes',
        uid = 655911483,
        number = "2-1-1",
        mission_type = "Cutscene",
        steps = {
            "Speak with " .. ACTOR.ARCIELA.text .. ".",
            "Complete the resulting event.",
        },
    },

    -- ========================================================
    -- CHAPTER 2
    -- ========================================================

    [136] = {
        name = 'The Heirloom',
        uid = 50198368,
        number = "2-1-2",
        mission_type = "Cutscene",
        steps = {
            "Speak with " .. ACTOR.ARCIELA.text .. " and follow her request.",
            "Continue to the required event involving the royal heirloom.",
        },
    },

    [138] = {
        name = 'An Aimless Journey',
        uid = 424723528,
        number = "2-2",
        mission_type = "Quest",
        steps = {
            "Travel to Cirdas Caverns.",
            "Proceed to the Ergon Locus around (E-9).",
            "Complete the cutscene involving Arciela.",
        },
    },

    [140] = {
        name = 'Ortharsyne',
        uid = 662610121,
        number = "2-2-1",
        mission_type = "Cutscene",
        steps = {
            "Travel to Yorcia Weald.",
            "Enter Yorcia Weald.",
        },
    },

    [142] = {
        name = 'In the Presence of Royalty',
        uid = 515098213,
        number = "2-2-2",
        mission_type = "Quest",
        reward = "Game day: wait for the next mission",
        steps = {
            "Travel to Yorcia Weald.",
            "Examine " .. ACTOR.YORCIA_ERGON_QQ_I8.text .. " to obtain Yorcia's Tear.",
            "Do not use the northern Ergon Locus ???; it is not the correct target.",
            "Travel to the required pure water font.",
            "Complete the royal sequence and obtain Rosulatia's Pome.",
        },
    },

    [144] = {
        name = 'The Twin World Trees',
        uid = 896997969,
        number = "2-3",
        mission_type = "Cutscene",
        steps = {
            "Wait until the next Vana'diel day after the previous mission.",
            "Speak with Oscairn at (G-7) in Eastern Adoulin, northeast of the Peacekeepers' Coalition.",
        },
    },

    [146] = {
        name = 'Honor and Audacity',
        uid = 571024433,
        number = "2-4",
        mission_type = "Cutscene",
        steps = {
            "Travel to Eastern Adoulin.",
            "Enter Rala Waterways from the Eastern Adoulin entrance at (F-7).",
        },
    },

    [148] = {
        name = 'The Watergarden Coliseum',
        uid = 887369260,
        number = "2-4-1",
        mission_type = "Cutscene",
        reward = "Game day: wait for the next mission",
        steps = {
            "Travel to Rala Waterways.",
            "Speak with " .. ACTOR.YEGGHA_DOLASHI.text .. ".",
            "Continue to the Watergarden Coliseum.",
        },
    },

    [150] = {
        name = 'Friction and Fissures',
        uid = 570801139,
        number = "2-5",
        mission_type = "Cutscene",
        steps = {
            "Continue the Arciela sequence through Rala Waterways.",
            "Proceed through the required events.",
        },
    },

    [152] = {
        name = 'The Celennia Memorial Library',
        uid = 701807076,
        number = "2-5-1",
        mission_type = "Quest",
        steps = {
            "Enter the " .. ACTOR.LIBRARY.text .. ".",
            "Complete the event inside the library.",
        },
    },

    [156] = {
        name = 'For Whom Do We Toil?',
        uid = 773440565,
        number = "2-5-2",
        mission_type = "Quest",
        steps = {
            "Enter Rala Waterways.",
            "Examine " .. ACTOR.SLUICE_GATE.text .. ".",
            "Continue through the required investigation.",
        },
    },

    [162] = {
        name = 'Aiming for Ygnas',
        uid = 1148636909,
        number = "2-6",
        mission_type = "Cutscene",
        steps = {
            "Travel to the Gates of Castle Adoulin in Eastern Adoulin at (K-9).",
            "Speak with " .. ACTOR.POHL_TRISHBAHK.text .. ".",
        },
    },

    [164] = {
        name = 'Calamity in the Kitchen',
        uid = 599189887,
        number = "2-6-1",
        mission_type = "Cutscene",
        steps = {
            "Continue from Aiming for Ygnas into Rala Waterways.",
            "Complete the kitchen-related event.",
            "Return to " .. ACTOR.ARCIELA.text .. ".",
        },
    },

    [168] = {
        name = "Arciela's Promise",
        uid = 166315809,
        number = "2-6-2",
        mission_type = "Cutscene",
        steps = {
            "Follow Arciela into the required wilderness sequence.",
            "Return to " .. ACTOR.ARCIELA.text .. ".",
        },
    },

    [170] = {
        name = 'Predators and Prey',
        uid = 1018213453,
        number = "2-7",
        mission_type = "Cutscene",
        steps = {
            "Enter Rala Waterways from Western Adoulin at (F-5).",
            "Reach " .. ACTOR.SLUICE_GATE.text .. " at (C-6).",
        },
    },

    [172] = {
        name = 'Behind the Sluices',
        uid = 1164070670,
        number = "2-7-1",
        mission_type = "BCNM",
        steps = {
            "Travel to Rala Waterways.",
            "Examine " .. ACTOR.RALA_STORAGE_CONTAINER_H6.text .. " at (H-6) to obtain the Waterway facility crank.",
            "Return to " .. ACTOR.SLUICE_GATE.text .. " at (C-6).",
            "Use the crank at the Sluice Gate to open the route.",
            "Proceed to the Antiquated Sluice Gate and enter the battlefield.",
            "Defeat the enemies in Behind the Sluices.",
        },
    },

    [178] = {
        name = 'The Leafkin Monarch',
        uid = 277644037,
        number = "2-7-2",
        mission_type = "Cutscene",
        reward = "Game day: wait for the next mission",
        steps = {
            "Return to the Gates of Castle Adoulin at (K-9).",
        },
    },

    [180] = {
        name = 'Yggdrasil',
        uid = 1072296920,
        number = "2-7-3",
        mission_type = "Cutscene",
        steps = {
            "Wait until the next Vana'diel day if necessary.",
            "Speak with " .. ACTOR.LEVIL.text .. " in the Pioneers' Coalition at (E-8).",
        },
    },

    -- ========================================================
    -- CHAPTER 3
    -- ========================================================

    [184] = {
        name = 'Return of the Exorcist',
        uid = 576374412,
        number = "3-1",
        mission_type = "Cutscene",
        steps = {
            "Travel to the Western Adoulin Airship Docks.",
            "Complete the event introducing Ingrid.",
        },
    },

    [186] = {
        name = 'The Merciless One',
        uid = 97085303,
        number = "3-1-1",
        mission_type = "Cutscene",
        reward = "Access to Ingrid Trust",
        steps = {
            "Travel to Eastern Adoulin at (K-9).",
            "Speak with " .. ACTOR.POHL_TRISHBAHK.text .. ".",
        },
    },

    [188] = {
        name = 'A Curse from the Past',
        uid = 1213275600,
        number = "3-1-2",
        mission_type = "Quest",
        steps = {
            "Speak with " .. ACTOR.POHL_TRISHBAHK.text .. " at the Castle Adoulin gates.",
            "Speak with " .. ACTOR.RIGOBERTINE.text .. " at (J-7).",
            "Examine " .. ACTOR.FONTIS_XANIRA_H8.text .. " to obtain the Vial of untainted holy water.",
            "Examine " .. ACTOR.SUNRISE_BEACON_J4.text .. " to obtain the Piece of a stone wall.",
            "Speak with " .. ACTOR.ERMINOLD.text .. " to obtain the Weather vane wings.",
        },
    },

    [190] = {
        name = 'The Purgation',
        uid = 897341172,
        number = "3-1-3",
        mission_type = "Cutscene",
        reward = "Game day: wait for the next mission",
        steps = {
            "Continue with the four required items from A Curse from the Past.",
            "Complete the purification sequence.",
            "Return to " .. ACTOR.ARCIELA.text .. ".",
        },
    },

    [192] = {
        name = 'The Key',
        uid = 1652432840,
        number = "3-1-4",
        mission_type = "Cutscene",
        steps = {
            "Continue the investigation into the key.",
            "Return to " .. ACTOR.ARCIELA.text .. " when directed.",
        },
    },

    [194] = {
        name = "The Princess's Dilemma",
        uid = 551814500,
        number = "3-2",
        mission_type = "Cutscene",
        steps = {
            "Speak with " .. ACTOR.ARCIELA.text .. ".",
            "Proceed to the " .. ACTOR.PALACE_ADOULIN.text .. ".",
            "Complete the royal event.",
        },
    },

    [196] = {
        name = 'Dark Clouds Ahead',
        uid = 1051329377,
        number = "3-2-1",
        mission_type = "Cutscene",
        reward = "Game day: wait for the next mission",
        steps = {
            "Continue the royal investigation.",
            "Proceed to the required encounter.",
        },
    },

    [198] = {
        name = 'The Smallest of Favors',
        uid = 430537421,
        number = "3-2-2",
        mission_type = "Cutscene",
        steps = {
            "Complete the requested favor in Adoulin.",
            "Return to " .. ACTOR.ARCIELA.text .. ".",
        },
    },

    [200] = {
        name = 'Summoned by Spirits',
        uid = 1460709633,
        number = "3-3",
        mission_type = "Cutscene",
        steps = {
            "Enter the " .. ACTOR.LIBRARY.text .. ".",
            "Complete the cutscene there.",
        },
    },

    [202] = {
        name = 'Evil Entities',
        uid = 1529000455,
        number = "3-3-1",
        mission_type = "Cutscene",
        steps = {
            "Travel to Ceizak Battlegrounds.",
            "Speak with " .. ACTOR.ELMRIC.text .. " at Frontier Station.",
        },
    },

    [204] = {
        name = 'Adoulin Calling',
        uid = 1424240172,
        number = "3-3-2",
        mission_type = "Cutscene",
        steps = {
            "Examine " .. ACTOR.BOARDING_HOUSE_H9.text .. " at (H-9) in Eastern Adoulin.",
        },
    },

    [206] = {
        name = 'The Disappearance of Nyline',
        uid = 1725075152,
        number = "3-3-3",
        mission_type = "Cutscene",
        steps = {
            "Travel to Foret de Hennetiel.",
            "Approach the Ergon Locus (Torchbloom) at (J-7)/(K-7), near the Frontier Station Waypoint.",
            "Examine " .. ACTOR.TORCHBLOOM_J7.text .. ".",
        },
    },

    [208] = {
        name = 'Shared Consciousness',
        uid = 1916813361,
        number = "3-3-4",
        mission_type = "Cutscene",
        reward = "1k Bayld, 1k Exp/LP; Game day: wait for the next mission",
        steps = {
            "Return to " .. ACTOR.BOARDING_HOUSE_H9.text .. " at (H-9).",
        },
    },

    [210] = {
        name = 'Clear Skies',
        uid = 11728243,
        number = "3-3-5",
        mission_type = "Cutscene",
        reward = "100 Bayld",
        steps = {
            "Wait until the next Vana'diel day after the previous mission if necessary.",
            "Speak with " .. ACTOR.LEVIL.text .. " in the Pioneers' Coalition.",
        },
    },

    -- ========================================================
    -- CHAPTER 4
    -- ========================================================

    [212] = {
        name = 'The Man in Black',
        uid = 1774259406,
        number = "3-4",
        mission_type = "Cutscene",
        steps = {
            "Travel to the Mummers' Coalition in Western Adoulin.",
            "Speak with Masad.",
            "Win 3 rounds of Boom or Bust.",
            "If you lose, speak with Masad twice to try again.",
        },
    },

    [214] = {
        name = 'To the Victor...',
        uid = 1321593871,
        number = "3-4-1",
        mission_type = "Cutscene",
        steps = {
            "Continue the Teodor sequence from the Mummers' Coalition.",
            "Complete the resulting event.",
        },
    },

    [216] = {
        name = 'An Extraordinary Gentleman',
        uid = 79898199,
        number = "3-4-2",
        mission_type = "Cutscene",
        steps = {
            "Continue the investigation into the Gentleman.",
            "Complete the required event.",
        },
    },

    [220] = {
        name = "The Order's Treasures",
        uid = 1020171807,
        number = "3-4-3",
        mission_type = "Cutscene",
        steps = {
            "Enter the " .. ACTOR.LIBRARY.text .. ".",
            "Complete the cutscene inside the library.",
        },
    },

    [222] = {
        name = "August's Heirloom",
        uid = 1775548900,
        number = "3-4-4",
        mission_type = "Cutscene",
        steps = {
            "Speak with " .. ACTOR.POHL_TRISHBAHK.text .. " at the Castle Adoulin gates in Eastern Adoulin at (K-9).",
        },
    },

    [224] = {
        name = 'Beauty and the Beast',
        uid = 1540844171,
        number = "3-5",
        mission_type = "Cutscene",
        steps = {
            "Continue the storyline following Ingrid's appearance.",
            "Complete the required event.",
        },
    },

    [226] = {
        name = 'Wildcat with a Gold Pelt',
        uid = 438403791,
        number = "3-5-1",
        mission_type = "Cutscene",
        steps = {
            "Return to the Gates of Castle Adoulin in Eastern Adoulin.",
        },
    },

    [228] = {
        name = 'In Search of Arciela',
        uid = 611765997,
        number = "3-5-2",
        mission_type = "Cutscene",
        steps = {
            "Speak with " .. ACTOR.LEVIL.text .. " in the Pioneers' Coalition.",
        },
    },

    [232] = {
        name = 'Looking For Leads',
        uid = 1321106916,
        number = "3-5-3",
        mission_type = "Cutscene",
        steps = {
            "Continue the search for Arciela.",
            "Follow the leads through Adoulin.",
        },
    },

    [234] = {
        name = 'Drifting Northwest',
        uid = 856461351,
        number = "3-6",
        mission_type = "Cutscene",
        steps = {
            "Travel northwest through Ulbuka.",
            "Follow the trail to the required location.",
        },
    },

    [236] = {
        name = 'Kumhau, the Flashfrost Naakual',
        uid = 1844757642,
        number = "3-6-1",
        mission_type = "Cutscene",
        steps = {
            "Travel to Kamihr Drifts.",
            "Reach the Wildskeeper Reive area.",
            "Defeat Kumhau.",
        },
    },

    [242] = {
        name = 'Soul Siphon',
        uid = 2035336264,
        number = "3-6-2",
        mission_type = "Cutscene",
        steps = {
            "Continue the investigation following Kumhau.",
            "Proceed to the required encounter.",
        },
    },

    [244] = {
        name = 'Stonewalled',
        uid = 599189887,
        number = "3-6-3",
        mission_type = "BCNM",
        reward = "15,000 Bayld each for repeat fights",
        steps = {
            "Enter the Stonewalled battlefield.",
            "Defeat the required enemies.",
        },
    },

    [248] = {
        name = 'Salvation',
        uid = 1506678542,
        number = "3-6-4",
        mission_type = "Cutscene",
        reward = "Game day: wait for the next mission",
        steps = {
            "Continue the events after Stonewalled.",
            "Complete the cutscene.",
            "Wait until the next Vana'diel day before Glimmer of Portent.",
        },
    },

    [250] = {
        name = 'Glimmer of Portent',
        uid = 2029593703,
        number = "3-6-5",
        mission_type = "Cutscene",
        steps = {
            "Wait until the next Vana'diel day.",
            "Speak with " .. ACTOR.LEVIL.text .. " at the Pioneers' Coalition.",
        },
    },

    [252] = {
        name = '...Into the Fire',
        uid = 90328846,
        number = "4-1",
        mission_type = "Cutscene",
        steps = {
            "Travel to the Mummers' Coalition.",
            "Speak with the relevant coalition representative to continue the Teodor sequence.",
        },
    },

    [254] = {
        name = 'Melvien de Malecroix',
        uid = 1847182389,
        number = "4-1-1",
        mission_type = "Cutscene",
        steps = {
            "Speak with " .. ACTOR.MELVIEN.text .. ".",
            "Continue the investigation into Melvien.",
        },
    },

    [256] = {
        name = 'Courier Catastrophe',
        uid = 1762476397,
        number = "4-1-2",
        mission_type = "Quest",
        steps = {
            "Complete the required Courier Coalition task.",
            "Deliver the requested item.",
            "Return and report the result.",
        },
    },

    [258] = {
        name = 'Done and Delivered',
        uid = 1569730253,
        number = "4-1-3",
        mission_type = "Cutscene",
        steps = {
            "Complete the delivery requested by the mission.",
            "Return to the issuing NPC.",
        },
    },

    [260] = {
        name = 'Ministerial Whispers',
        uid = 2071063439,
        number = "4-1-4",
        mission_type = "Cutscene",
        reward = "Game day wait / zone for next mission",
        steps = {
            "Proceed to the " .. ACTOR.PALACE_ADOULIN.text .. ".",
            "Complete the royal event.",
            "Wait until the next Vana'diel day before continuing if necessary.",
        },
    },

    [262] = {
        name = 'A Day in the Life of a Pioneer',
        uid = 50198368,
        number = "4-1-5",
        mission_type = "Cutscene",
        steps = {
            "Complete the required Pioneer Coalition assignments.",
            "Return to the Pioneers' Coalition and speak with " .. ACTOR.BRENTON.text .. ".",
        },
    },

    [264] = {
        name = 'Lighting the Way',
        uid = 1441872060,
        number = "4-2",
        mission_type = "Cutscene",
        steps = {
            "Enter the " .. ACTOR.LIBRARY.text .. ".",
            "Research the required history.",
            "Continue to the designated Ulbukan area.",
        },
    },

    [266] = {
        name = "Sajj'aka",
        uid = 1866347161,
        number = "4-2-1",
        mission_type = "Cutscene",
        steps = {
            "Travel to Kamihr Drifts.",
            "Meet Sajj'aka near " .. ACTOR.KAMIHR_PEAK.text .. ".",
            "Return to the " .. ACTOR.LIBRARY.text .. ".",
            "Research August Adoulin's history.",
        },
    },

    [268] = {
        name = 'Studying Up',
        uid = 1609167832,
        number = "4-2-2",
        mission_type = "Cutscene",
        steps = {
            "Enter the " .. ACTOR.LIBRARY.text .. ".",
            "Read the required history concerning August and his retinue.",
        },
    },

    [270] = {
        name = 'A Vow of Truth',
        uid = 203859865,
        number = "4-2-3",
        mission_type = "Cutscene",
        steps = {
            "Continue the investigation following the library research.",
            "Complete the event with " .. ACTOR.ARCIELA.text .. ".",
        },
    },

    [272] = {
        name = 'Darrcuiln',
        uid = 33930227,
        number = "4-2-4",
        mission_type = "Cutscene",
        steps = {
            "Travel to the required Ulbukan area.",
            "Meet Darrcuiln.",
        },
    },

    [274] = {
        name = 'The Gates',
        uid = 386967809,
        number = "4-3",
        mission_type = "BCNM",
        steps = {
            "Travel to Woh Gates.",
            "Examine " .. ACTOR.DARKENED_CREVICE_G8.text .. ".",
            "Enter the battlefield.",
            "Defeat the waves of Umbrils.",
        },
    },

    -- ========================================================
    -- CHAPTER 5
    -- ========================================================

    [278] = {
        name = 'Morimar',
        uid = 1549833578,
        number = "4-3-1",
        mission_type = "Cutscene",
        steps = {
            "Travel to Kamihr Drifts.",
            "Continue Morimar's storyline.",
        },
    },

    [280] = {
        name = 'A New Force Arises',
        uid = 1387315212,
        number = "4-3-2",
        mission_type = "Quest",
        steps = {
            "Travel to Outer Ra'Kaznar through Kamihr Drifts.",
            "Continue the investigation with " .. ACTOR.MORIMAR.text .. ".",
        },
    },

    [282] = {
        name = 'The Sacred Sapling',
        uid = 662610121,
        number = "4-3-3",
        mission_type = "Cutscene",
        steps = {
            "Travel to the designated forest area.",
            "Investigate the Sacred Sapling.",
            "Continue the World Tree sequence.",
        },
    },

    [284] = {
        name = 'Tree Grafting',
        uid = 1349155341,
        number = "4-3-4",
        mission_type = "Cutscene",
        steps = {
            "Continue the World Tree sequence.",
            "Collect the required grafting materials.",
            "Complete the grafting sequence.",
        },
    },

    [286] = {
        name = 'A Shrouded Canopy',
        uid = 1689363470,
        number = "4-3-5",
        mission_type = "Cutscene",
        reward = "Leafallia access",
        steps = {
            "Travel through the forest canopy.",
            "Investigate the disturbance.",
        },
    },

    [288] = {
        name = 'Leafallia',
        uid = 359154444,
        number = "4-3-6",
        mission_type = "Cutscene",
        steps = {
            "Travel to " .. ACTOR.LEAFALLIA.text .. ".",
            "Enter Leafallia.",
        },
    },

    [290] = {
        name = "Rosulatia's Promise",
        uid = 2029463947,
        number = "4-3-7",
        mission_type = "Cutscene",
        steps = {
            "Continue through " .. ACTOR.LEAFALLIA.text .. ".",
            "Complete Rosulatia's event.",
        },
    },

    [292] = {
        name = 'The Lightsland',
        uid = 1115561928,
        number = "4-3-8",
        mission_type = "Cutscene",
        reward = "500 Experience Points; one of: Adoulin's Refuge, Ygnas's Resolve, Arciela's Grace; Game day: wait for the next mission",
        steps = {
            "Continue through the Leafallia sequence.",
        },
    },

    [294] = {
        name = 'The Light of Dawn Comes...',
        uid = 633956215,
        number = "4-3-9",
        mission_type = "Cutscene",
        steps = {
            "Continue the Leafallia sequence.",
            "Proceed to the World Tree.",
        },
    },

    [296] = {
        name = 'Cries from the Deep',
        uid = 1439480307,
        number = "4-4",
        mission_type = "Cutscene",
        steps = {
            "Travel to " .. ACTOR.OUTER_RAKAZNAR.text .. ".",
            "Investigate the disturbance from the depths.",
        },
    },

    [298] = {
        name = 'Seeds of Doubt',
        uid = 360127057,
        number = "4-4-1",
        mission_type = "Cutscene",
        steps = {
            "Continue the investigation into the mysterious seeds.",
        },
    },

    [300] = {
        name = 'The Tomatoes of Wrath',
        uid = 130288252,
        number = "4-4-2",
        mission_type = "Cutscene",
        steps = {
            "Obtain the requested tomatoes.",
            "Deliver them to the requested NPC.",
        },
    },

    [302] = {
        name = 'A Grave Mistake',
        uid = 1169255644,
        number = "4-4-3",
        mission_type = "Quest",
        steps = {
            "Examine " .. ACTOR.SAINENE.text .. ".",
            "Examine " .. ACTOR.WATERWAYS_OVERLOOK_I6.text .. ".",
            "Examine " .. ACTOR.STOUT_WEIR.text .. ".",
            "Return to the Castle Adoulin gates and report to " .. ACTOR.POHL_TRISHBAHK.text .. ".",
        },
    },

    [306] = {
        name = 'An Emergency Convocation',
        uid = 515098213,
        number = "4-4-4",
        mission_type = "Cutscene",
        reward = "Game day: wait for the next mission",
        steps = {
            "Proceed to the " .. ACTOR.PALACE_ADOULIN.text .. ".",
            "Attend the emergency convocation.",
        },
    },

    [308] = {
        name = 'Balamor, the Deathborne Xol',
        uid = 1279138459,
        number = "4-5",
        mission_type = "Cutscene",
        steps = {
            "Proceed to the Balamor encounter.",
            "Enter the battlefield.",
            "Defeat Balamor.",
        },
    },

    [310] = {
        name = 'Anagnorisis',
        uid = 380792835,
        number = "4-5-1",
        mission_type = "Cutscene",
        steps = {
            "Continue after the Balamor encounter.",
            "Complete the revelation event.",
        },
    },

    [312] = {
        name = 'Just the Thing',
        uid = 1167066067,
        number = "4-5-2",
        mission_type = "Cutscene",
        steps = {
            "Obtain the requested item.",
            "Deliver it to " .. ACTOR.ARCIELA.text .. ".",
        },
    },

    [314] = {
        name = 'Sugarcoated Salvation',
        uid = 2065871367,
        number = "4-5-3",
        mission_type = "Cutscene",
        steps = {
            "Complete the requested preparation.",
            "Deliver the requested item to " .. ACTOR.ARCIELA.text .. ".",
        },
    },

    [316] = {
        name = "Arciela's Resolve",
        uid = 703186721,
        number = "4-5-4",
        mission_type = "Cutscene",
        steps = {
            "Speak with " .. ACTOR.ARCIELA.text .. ".",
            "Follow the required sequence.",
        },
    },

    [318] = {
        name = "Balamor's Ruse",
        uid = 2026383468,
        number = "4-6",
        mission_type = "Quest & BCNM",
        reward = "20,000 Bayld each for repeat fights",
        steps = {
            "Defeat enemies in Rala Waterways until you obtain a Consummate simulacrum.",
            "Travel to the Augural Conveyor at (B-6).",
            "Use the Consummate simulacrum at the Augural Conveyor to enter the battlefield.",
            "Defeat Balamor and the three Dullahan.",
        },
    },

    [320] = {
        name = 'The Charlatan',
        uid = 1364855107,
        number = "4-6-1",
        mission_type = "Cutscene",
        reward = "500 Experience Points; one of: Adoulin's Refuge +1, Ygnas's Resolve +1, Arciela's Grace +1; Game day: wait for the next mission",
        steps = {
            "Continue the investigation into the charlatan.",
            "Follow " .. ACTOR.TEODOR.text .. "'s instructions.",
        },
    },

    [324] = {
        name = 'Royal Blessings',
        uid = 613492617,
        number = "4-6-2",
        mission_type = "Cutscene",
        steps = {
            "Attend the royal ceremony at the " .. ACTOR.PALACE_ADOULIN.text .. ".",
        },
    },

    [326] = {
        name = 'Arboreal Rumors',
        uid = 54146553,
        number = "5-1",
        mission_type = "Cutscene",
        steps = {
            "Travel to " .. ACTOR.LEAFALLIA.text .. ".",
            "Investigate the latest arboreal rumors.",
        },
    },

    [328] = {
        name = "Arciela's Missive",
        uid = 1351385861,
        number = "5-1-1",
        mission_type = "Cutscene",
        steps = {
            "Read the Hastily scribbled note in Temporary Key Items.",
            "Examine " .. ACTOR.SUNRISE_BEACON_J4.text .. ".",
        },
    },

    [330] = {
        name = 'Heroes, Unite!',
        uid = 1971082996,
        number = "5-1-2",
        mission_type = "Cutscene",
        steps = {
            "Gather the required allies.",
            "Proceed to the royal meeting at the " .. ACTOR.PALACE_ADOULIN.text .. ".",
        },
    },

    [332] = {
        name = 'A Portent Most Ominous',
        uid = 1252530378,
        number = "5-1-3",
        mission_type = "Cutscene",
        steps = {
            "Travel to " .. ACTOR.LEAFALLIA.text .. ".",
            "Examine " .. ACTOR.AGED_STUMP_H8.text .. " at (H-8).",
            "Receive the required pome key items.",
        },
    },

    [334] = {
        name = 'Yggdrasil Beckons',
        uid = 2114195369,
        number = "5-2",
        mission_type = "BCNM",
        reward = "20,000 Bayld each for repeat fights",
        steps = {
            "Return to " .. ACTOR.YGGDRASIL.text .. ".",
        },
    },

    [336] = {
        name = 'Returning to the Trees',
        uid = 676404688,
        number = "5-2-1",
        mission_type = "Cutscene",
        steps = {
            "Return to " .. ACTOR.YGGDRASIL.text .. ".",
        },
    },

    [338] = {
        name = 'The Key to the Turris',
        uid = 268784873,
        number = "5-2-2",
        mission_type = "Quest/Cutscene",
        steps = {
            "Reach the bottom of " .. ACTOR.TURRIS.text .. ".",
            "Examine the Ominous Postern.",
            "If the route requires the Silvery Plate, travel to Outer Ra'Kaznar and examine " .. ACTOR.OUTER_RAKAZNAR_QQ_C7.text .. ".",
        },
    },

    -- ========================================================
    -- FINAL CHAPTER
    -- ========================================================

    [342] = {
        name = "Teodor's Summons",
        uid = 2101691638,
        number = "5-3",
        mission_type = "Cutscene",
        steps = {
            "Follow " .. ACTOR.TEODOR.text .. "'s summons.",
        },
    },

    [344] = {
        name = 'The Seventh Guardian',
        uid = 1051329377,
        number = "5-3-1",
        mission_type = "Cutscene",
        steps = {
            "Travel to " .. ACTOR.OUTER_RAKAZNAR.text .. ".",
            "Continue to the Seventh Guardian.",
        },
    },

    [346] = {
        name = 'Watery Grave',
        uid = 1729653307,
        number = "5-3-2",
        mission_type = "BCNM",
        reward = "20,000 Bayld each for repeat fights; ability to obtain Key Item: Prototype sigil pearl",
        steps = {
            "Enter " .. ACTOR.RAKAZNAR_INNER.text .. ".",
            "Proceed to the Watery Grave battlefield.",
            "Defeat Teodor.",
        },
    },

    [350] = {
        name = 'Blood for Blood',
        uid = 662811847,
        number = "5-3-3",
        mission_type = "Cutscene",
        steps = {
            "Continue through " .. ACTOR.RAKAZNAR_INNER.text .. ".",
            "Reach the bottom of " .. ACTOR.TURRIS.text .. ".",
            "Examine the Ominous Postern.",
            "Complete the required battle.",
        },
    },

    [352] = {
        name = 'Reckoning',
        uid = 531524858,
        number = "5-4",
        mission_type = "BCNM",
        reward = "20,000 Bayld each for repeat fights",
        steps = {
            "Enter the Reckoning battlefield in " .. ACTOR.RAKAZNAR_INNER.text .. ".",
            "Defeat the required enemy.",
        },
    },

    [356] = {
        name = 'Abomination',
        uid = 430537421,
        number = "5-4-1",
        mission_type = "BCNM",
        reward = "25,000 Bayld each for repeat fights",
        steps = {
            "Enter the Abomination battlefield in " .. ACTOR.RAKAZNAR_INNER.text .. ".",
            "Defeat Hades.",
        },
    },

    [360] = {
        name = 'Undying Light',
        uid = 39503500,
        number = "5-5",
        mission_type = "Cutscene",
        reward = "Game day: wait for the next mission",
        steps = {
            "Enter Western Adoulin from Ceizak Battlegrounds.",
            "Proceed to the Castle Gates in Eastern Adoulin.",
            "Speak with " .. ACTOR.POHL_TRISHBAHK.text .. " and complete the final sequence.",
        },
    },

    [368] = {
        name = 'The Light Within',
        uid = 1197779794,
        number = "5-5-1",
        mission_type = "Cutscene - Finale",
        reward = "Councilor's Cuffs; Councilor's Garb; one of: Adoulin Ring, Gorney Ring, Haverton Ring, Janniston Ring, Karieyh Ring, Orvail Ring, Renaye Ring, Shneddick Ring, Thurandaut Ring, Vocane Ring, Weatherspoon Ring, Woltaris Ring",
        steps = {
            "Wait until the next Vana'diel day after Undying Light.",
            "Zone into Ceizak Battlegrounds for the final event.",
            "Return to the Castle Gates in Eastern Adoulin.",
            "Speak with " .. ACTOR.POHL_TRISHBAHK.text .. " for the final reward sequence.",
            "Choose your ring reward.",
            "Speak with " .. ACTOR.POHL_TRISHBAHK.text .. " again afterward to obtain Trust: Arciela.",
        },
    },
}

return M