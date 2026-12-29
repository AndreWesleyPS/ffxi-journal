local M = {}

-- ============================================================
-- JEUNO QUESTS
--
-- Source:
-- XiQlog / BG-Wiki quest data
--
-- Category:
-- Jeuno
--
-- Status is intentionally NOT stored here.
-- Status is provided by the tracker at runtime.
-- ============================================================

M.zones = {

    -- ========================================================
    -- LOWER JEUNO
    -- ========================================================

    {
        name = 'Lower Jeuno',
        uid = 1252530378,

        quests = {

            {
                id = 'jeu_lj_path_of_the_bard',
                name = 'Path of the Bard',
                uid = 897341172,
                area = 'jeuno',
                zone = 'Lower Jeuno',
                loc = 'Lower Jeuno (I-8)',
                npc = 'Mertaire',
                req = '',
                prereq = '',
                reward = 'Bard job',
            },

            {
                id = 'jeu_lj_save_my_son',
                name = 'Save My Son',
                uid = 1349155341,
                area = 'jeuno',
                zone = 'Lower Jeuno',
                loc = 'Lower Jeuno (G-11)',
                npc = "Merchant's House door",
                req = 'Lv.30+, Fame req unknown',
                prereq = "Chocobo's Wounds",
                reward = 'Beast Whistle, 2,100 gil',
            },
        },
    },

    -- ========================================================
    -- UPPER JEUNO
    -- ========================================================

    {
        name = 'Upper Jeuno',
        uid = 1978742972,

        quests = {

            {
                id = 'jeu_uj_axe_the_competition',
                name = 'Axe the Competition',
                uid = 2077715083,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (G-7)',
                npc = 'Brutus',
                req = 'Axe skill 240+, Lv.71',
                prereq = '',
                reward = 'Decimation weapon skill',
            },

            {
                id = 'jeu_uj_chocobo_on_the_loose',
                name = 'Chocobo on the Loose!',
                uid = 2125710949,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (G-7)',
                npc = 'Brutus',
                req = '',
                prereq = '',
                reward = 'Chocobo Egg (raise for rental/riding)',
            },

            {
                id = 'jeu_uj_chocobos_wounds',
                name = "Chocobo's Wounds",
                uid = 247852047,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (G-7)',
                npc = 'Brutus',
                req = 'Lv.20+',
                prereq = '',
                reward = 'Chocobo license (Key Item)',
                items = 'Gausebit Wildgrass',
            },

            {
                id = 'jeu_uj_path_of_the_beastmaster',
                name = 'Path of the Beastmaster',
                uid = 827984195,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (G-7)',
                npc = 'Brutus',
                req = 'Lv.30+',
                prereq = "Chocobo's Wounds, Save My Son",
                reward = 'Beastmaster job',
            },

            {
                id = 'jeu_uj_wings_of_gold',
                name = 'Wings of Gold',
                uid = 2101691638,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (G-7)',
                npc = 'Brutus',
                req = 'Lv.40+ BST',
                prereq = 'Path of the Beastmaster',
                reward = 'Barbaroi Axe',
            },

            {
                id = 'jeu_uj_scattered_into_shadow',
                name = 'Scattered Into Shadow',
                uid = 1153640023,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (G-7)',
                npc = 'Brutus',
                req = 'Lv.50+ BST',
                prereq = 'Wings of Gold',
                reward = 'Beast Gaiters',
                items = 'Beast Collar',
            },

            {
                id = 'jeu_uj_borghertz_calling_hands',
                name = "Borghertz's Calling Hands",
                uid = 1393332263,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ SMN, Rise of Zilart required',
                prereq = 'Class Reunion',
                reward = "Evoker's Bracers",
            },

            {
                id = 'jeu_uj_borghertz_chasing_hands',
                name = "Borghertz's Chasing Hands",
                uid = 1847182389,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ RNG',
                prereq = 'Fire and Brimstone',
                reward = "Hunter's Bracers",
                repeatable = true,
            },

            {
                id = 'jeu_uj_borghertz_dragon_hands',
                name = "Borghertz's Dragon Hands",
                uid = 1213275600,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ DRG, Rise of Zilart required',
                prereq = 'Chasing Quotas',
                reward = 'Drachen Finger Gauntlets',
                repeatable = true,
            },

            {
                id = 'jeu_uj_borghertz_harmonious_hands',
                name = "Borghertz's Harmonious Hands",
                uid = 1240057633,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ BRD',
                prereq = 'The Requiem',
                reward = 'Choral Cuffs',
            },

            {
                id = 'jeu_uj_borghertz_healing_hands',
                name = "Borghertz's Healing Hands",
                uid = 1032859341,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ WHM',
                prereq = 'Prelude of Black and White',
                reward = "Healer's Mitts",
            },

            {
                id = 'jeu_uj_borghertz_loyal_hands',
                name = "Borghertz's Loyal Hands",
                uid = 1148636909,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ SAM, Rise of Zilart required',
                prereq = 'Yomi Okuri',
                reward = 'Myochin Kote',
            },

            {
                id = 'jeu_uj_borghertz_lurking_hands',
                name = "Borghertz's Lurking Hands",
                uid = 1379942449,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = "Lv.50+ NIN, Rise of Zilart required",
                prereq = "I'll Take the Big Box",
                reward = 'Ninja Tekko',
                repeatable = true,
            },

            {
                id = 'jeu_uj_borghertz_shadowy_hands',
                name = "Borghertz's Shadowy Hands",
                uid = 2125071201,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ DRK',
                prereq = 'Dark Puppet',
                reward = 'Chaos Gauntlets',
                repeatable = true,
            },

            {
                id = 'jeu_uj_borghertz_sneaky_hands',
                name = "Borghertz's Sneaky Hands",
                uid = 688734573,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ THF',
                prereq = 'As Thick as Thieves',
                reward = "Rogue's Armlets",
                repeatable = true,
            },

            {
                id = 'jeu_uj_borghertz_sorcerous_hands',
                name = "Borghertz's Sorcerous Hands",
                uid = 1529000455,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ BLM',
                prereq = 'Recollections',
                reward = "Wizard's Gloves",
                repeatable = true,
            },

            {
                id = 'jeu_uj_borghertz_stalwart_hands',
                name = "Borghertz's Stalwart Hands",
                uid = 1279138459,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ PLD, Rise of Zilart required',
                prereq = "A Boy's Dream",
                reward = 'Gallant Gauntlets',
                repeatable = true,
            },

            {
                id = 'jeu_uj_borghertz_striking_hands',
                name = "Borghertz's Striking Hands",
                uid = 483300895,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ MNK',
                prereq = 'The First Meeting',
                reward = 'Temple Gloves',
                repeatable = true,
            },

            {
                id = 'jeu_uj_borghertz_vermillion_hands',
                name = "Borghertz's Vermillion Hands",
                uid = 850444300,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ RDM',
                prereq = 'Enveloped in Darkness',
                reward = "Warlock's Gloves",
                repeatable = true,
            },

            {
                id = 'jeu_uj_borghertz_warring_hands',
                name = "Borghertz's Warring Hands",
                uid = 1113245324,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ WAR',
                prereq = "The Talekeeper's Truth",
                reward = "Fighter's Mufflers",
                repeatable = true,
            },

            {
                id = 'jeu_uj_borghertz_wild_hands',
                name = "Borghertz's Wild Hands",
                uid = 2035336264,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (H-8)',
                npc = 'Guslam',
                req = 'Lv.50+ BST',
                prereq = 'Scattered Into Shadow',
                reward = 'Beast Gloves',
                repeatable = true,
                no_chain_indent = true,
            },

            -- Data: BG-Wiki (Unlisted Qualities); quest log id 77 of
            -- Jeuno from LandSandBoat (scripts/globals/quests.lua).
            {
                id = 'jeu_uj_unlisted_qualities',
                name = 'Unlisted Qualities',
                uid = 1040453545,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (G-8)',
                npc = 'Luto Mewrilah',
                req = 'Fame 1',
                prereq = '',
                reward = 'Silver Ingot',
            },

            -- Data: BG-Wiki (Girl in the Looking Glass); quest log id 78
            -- of Jeuno from LandSandBoat. BG-Wiki lists no fame and no
            -- reward for it.
            {
                id = 'jeu_uj_girl_in_the_looking_glass',
                name = 'Girl in the Looking Glass',
                uid = 93324243,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (G-8)',
                npc = 'Luto Mewrilah',
                req = '',
                prereq = 'Unlisted Qualities',
                reward = '',
            },

            -- Data: BG-Wiki (Mirror, Mirror); quest log id 79 of Jeuno
            -- from LandSandBoat. The next quest, Past Reflections, is not
            -- in the data yet.
            {
                id = 'jeu_uj_mirror_mirror',
                name = 'Mirror, Mirror',
                uid = 1072296920,
                area = 'jeuno',
                zone = 'Upper Jeuno',
                loc = 'Upper Jeuno (G-8)',
                npc = 'Luto Mewrilah',
                req = '',
                prereq = 'Girl in the Looking Glass',
                reward = 'title: Destined Fellow',
            },
        },
    },

    -- ========================================================
    -- PORT JEUNO
    -- ========================================================

    {
        name = 'Port Jeuno',
        uid = 805655785,

        quests = {

            {
                id = 'jeu_pj_circle_of_time',
                name = 'The Circle of Time',
                uid = 1115561928,
                area = 'jeuno',
                zone = 'Port Jeuno',
                loc = 'Port Jeuno (E-6)',
                npc = 'Imasuke',
                req = 'Lv.50+ BRD, Rise of Zilart required',
                prereq = 'The Requiem',
                reward = 'Choral Justaucorps',
                repeatable = true,
            },

            {
                id = 'jeu_pj_antique_collector',
                name = 'The Antique Collector',
                uid = 90328846,
                area = 'jeuno',
                zone = 'Port Jeuno',
                loc = 'Port Jeuno (E-6)',
                npc = 'Imasuke',
                req = 'Fame 2',
                prereq = '',
                reward = "Map of Delkfutt's Tower",
                items = 'Kaiser Sword',
            },

            -- Not in the quest log of the game (so it has no tracker id):
            -- done_key_item makes logic.lua mark it completed while the
            -- character has that key item (M.KeyQuestSync).
            {
                id = 'jeu_pj_airship_pass_for_kazham',
                name = 'Airship pass for Kazham',
                uid = 1707698039,
                area = 'jeuno',
                zone = 'Port Jeuno',
                loc = 'Port Jeuno (I-7)',
                npc = 'Guddal',
                req = '',
                prereq = '',
                reward = 'Airship pass for Kazham',
                items = 'Ghelsba Chest Key, Giddeus Chest Key, Palborough Chest Key',
                done_key_item = 'Airship pass for Kazham',
            },
        },
    },

    -- ========================================================
    -- RU'Lude Gardens
    -- ========================================================

    {
        name = "Ru'Lude Gardens",
        uid = 1018213453,

        quests = {

            {
                id = 'jeu_rg_northward',
                name = 'Northward',
                uid = 34153521,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (H-9)",
                npc = 'Radeivepart',
                req = 'Fame 4',
                prereq = '',
                reward = 'Map of Castle Zvahl',
                items = 'Flame Degen',
            },

            {
                id = 'jeu_rg_defiant_challenge',
                name = 'In Defiant Challenge',
                uid = 1660811104,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (H-5)",
                npc = 'Maat',
                req = 'Lv.50+',
                prereq = '',
                reward = 'Raises level cap to 55',
                items = 'Bomb Coal, Exoray Mold, Piece of Ancient Papyrus',
            },

            {
                id = 'jeu_rg_highest_mountains',
                name = 'Atop the Highest Mountains',
                uid = 125940935,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (H-5)",
                npc = 'Maat',
                req = 'Lv.51+',
                prereq = 'In Defiant Challenge',
                reward = 'Raises level cap to 60',
            },

            {
                id = 'jeu_rg_whence_blows_wind',
                name = 'Whence Blows the Wind',
                uid = 591017465,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (H-5)",
                npc = 'Maat',
                req = 'Lv.56+',
                prereq = 'Atop the Highest Mountains',
                reward = 'Raises level cap to 65',
            },

            {
                id = 'jeu_rg_riding_on_clouds',
                name = 'Riding on the Clouds',
                uid = 1667073549,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (H-5)",
                npc = 'Maat',
                req = 'Lv.61+',
                prereq = 'Whence Blows the Wind',
                reward = 'Raises level cap to 70',
                items = "Kindred's Seal",
            },

            {
                id = 'jeu_rg_shattering_stars',
                name = 'Shattering Stars',
                uid = 952641644,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (H-5)",
                npc = 'Maat',
                req = 'Lv.66+',
                prereq = 'Riding on the Clouds',
                reward = 'Raises level cap to 75',
            },

            {
                id = 'jeu_rg_beyond_the_sun',
                name = 'Beyond the Sun',
                uid = 1152492558,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (H-5)",
                npc = 'Maat',
                req = 'Rise of Zilart required, defeat Maat on all 15 pre-ToAU jobs',
                prereq = 'Shattering Stars',
                reward = "Maat's Cap",
            },

            {
                id = 'jeu_rg_storms_of_fate',
                name = 'Storms of Fate',
                uid = 62318975,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (walk toward the Ducal Chamber)",
                npc = "Esha'ntarl",
                req = 'Promathia Mission 8-4 required',
                prereq = '',
                reward = 'Whisper of the Wyrmking (Key Item)',
            },

            {
                id = 'jeu_rg_shadows_of_the_departed',
                name = 'Shadows of the Departed',
                uid = 438403791,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (walk toward the Ducal Chamber)",
                npc = "Esha'ntarl",
                req = '',
                prereq = 'Storms of Fate',
                reward = 'Promyvion - Holla/Dem/Mea slivers',
            },

            {
                id = 'jeu_rg_apocalypse_nigh',
                name = 'Apocalypse Nigh',
                uid = 432936718,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (walk toward the Ducal Chamber)",
                npc = "Esha'ntarl",
                req = 'Zilart Mission 17 and Promathia Mission 8-4 required',
                prereq = 'Shadows of the Departed',
                reward = 'Ethereal/Hollow/Magnetic/Static Earring (choice)',
                repeatable = true,
            },

            {
                id = 'jeu_rg_ducal_hospitality',
                name = 'Ducal Hospitality',
                uid = 701807076,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (I-7)",
                npc = 'Taillegeas',
                req = 'Promathia Mission 3-2 required, Fame 4',
                prereq = '',
                reward = '4,000 gil (repeatable turn-in)',
                repeatable = true,
            },

            {
                id = 'jeu_rg_empty_memories',
                name = 'Empty Memories',
                uid = 234144906,
                area = 'jeuno',
                zone = "Ru'Lude Gardens",
                loc = "Ru'Lude Gardens (H-5)",
                npc = 'Harith',
                req = '',
                prereq = 'Six Recollection quests (Pain, Fear, Guilt, Suffering, Anxiety, Animosity)',
                reward = 'Anima or weapon/accessory (repeatable trade-in)',
                repeatable = true,
            },
        },
    },
}

-- ============================================================
-- QUEST TRACKER DATA
--
-- Mapeamento baseado no FFXI_QUEST_ID do XiQlog.
--
-- area = área do quest log enviado pelo servidor.
-- bit  = bit do quest dentro dessa área.
-- ============================================================

local tracker_data = {

    -- --------------------------------------------------------
    -- LOWER JEUNO
    -- --------------------------------------------------------

    jeu_lj_path_of_the_bard = {
        area = 'jeuno',
        bit = 20,
    },

    jeu_lj_save_my_son = {
        area = 'jeuno',
        bit = 5,
    },

    -- --------------------------------------------------------
    -- UPPER JEUNO
    -- --------------------------------------------------------

    jeu_uj_axe_the_competition = {
        area = 'jeuno',
        bit = 59,
    },

    jeu_uj_chocobo_on_the_loose = {
        area = 'jeuno',
        bit = 92,
    },

    jeu_uj_chocobos_wounds = {
        area = 'jeuno',
        bit = 4,
    },

    jeu_uj_path_of_the_beastmaster = {
        area = 'jeuno',
        bit = 19,
    },

    jeu_uj_wings_of_gold = {
        area = 'jeuno',
        bit = 60,
    },

    jeu_uj_scattered_into_shadow = {
        area = 'jeuno',
        bit = 61,
    },

    jeu_uj_borghertz_calling_hands = {
        area = 'jeuno',
        bit = 58,
    },

    jeu_uj_borghertz_chasing_hands = {
        area = 'jeuno',
        bit = 54,
    },

    jeu_uj_borghertz_dragon_hands = {
        area = 'jeuno',
        bit = 57,
    },

    jeu_uj_borghertz_harmonious_hands = {
        area = 'jeuno',
        bit = 53,
    },

    jeu_uj_borghertz_healing_hands = {
        area = 'jeuno',
        bit = 46,
    },

    jeu_uj_borghertz_loyal_hands = {
        area = 'jeuno',
        bit = 55,
    },

    jeu_uj_borghertz_lurking_hands = {
        area = 'jeuno',
        bit = 56,
    },

    jeu_uj_borghertz_shadowy_hands = {
        area = 'jeuno',
        bit = 51,
    },

    jeu_uj_borghertz_sneaky_hands = {
        area = 'jeuno',
        bit = 49,
    },

    jeu_uj_borghertz_sorcerous_hands = {
        area = 'jeuno',
        bit = 47,
    },

    jeu_uj_borghertz_stalwart_hands = {
        area = 'jeuno',
        bit = 50,
    },

    jeu_uj_borghertz_striking_hands = {
        area = 'jeuno',
        bit = 45,
    },

    jeu_uj_borghertz_vermillion_hands = {
        area = 'jeuno',
        bit = 48,
    },

    jeu_uj_borghertz_warring_hands = {
        area = 'jeuno',
        bit = 44,
    },

    jeu_uj_borghertz_wild_hands = {
        area = 'jeuno',
        bit = 52,
    },

    -- --------------------------------------------------------
    -- PORT JEUNO
    -- --------------------------------------------------------

    jeu_pj_circle_of_time = {
        area = 'jeuno',
        bit = 65,
    },

    jeu_pj_antique_collector = {
        area = 'jeuno',
        bit = 25,
    },

    -- --------------------------------------------------------
    -- RU'LUDE GARDENS
    -- --------------------------------------------------------

    jeu_rg_northward = {
        area = 'jeuno',
        bit = 24,
    },

    jeu_rg_defiant_challenge = {
        area = 'jeuno',
        bit = 128,
    },

    jeu_rg_highest_mountains = {
        area = 'jeuno',
        bit = 129,
    },

    jeu_rg_whence_blows_wind = {
        area = 'jeuno',
        bit = 130,
    },

    jeu_rg_riding_on_clouds = {
        area = 'jeuno',
        bit = 131,
    },

    jeu_rg_shattering_stars = {
        area = 'jeuno',
        bit = 132,
    },

    jeu_rg_beyond_the_sun = {
        area = 'jeuno',
        bit = 76,
    },

    jeu_rg_storms_of_fate = {
        area = 'jeuno',
        bit = 86,
    },

    jeu_rg_shadows_of_the_departed = {
        area = 'jeuno',
        bit = 88,
    },

    jeu_rg_apocalypse_nigh = {
        area = 'jeuno',
        bit = 89,
    },

    jeu_rg_ducal_hospitality = {
        area = 'jeuno',
        bit = 68,
    },

    jeu_rg_empty_memories = {
        area = 'jeuno',
        bit = 70,
    },

    -- Upper Jeuno (LandSandBoat: xi.quest.id.jeuno.UNLISTED_QUALITIES = 77).
    jeu_uj_unlisted_qualities = {
        area = 'jeuno',
        bit = 77,
    },

    -- LandSandBoat: GIRL_IN_THE_LOOKING_GLASS = 78, MIRROR_MIRROR = 79.
    jeu_uj_girl_in_the_looking_glass = {
        area = 'jeuno',
        bit = 78,
    },

    jeu_uj_mirror_mirror = {
        area = 'jeuno',
        bit = 79,
    },
}

-- ============================================================
-- APPLY TRACKER DATA
-- ============================================================

local function apply_tracker_data(
    zones
)
    for _, zone_data in ipairs(
        zones
    ) do

        for _, quest in ipairs(
            zone_data.quests
        ) do

            local info =
                tracker_data[
                    quest.id
                ]

            if info ~= nil then

                quest.tracker_area =
                    info.area

                quest.tracker_id =
                    info.bit

                quest.trackable = true

            else

                quest.tracker_area =
                    quest.tracker_area
                    or quest.area

                -- tracker_id se deja en nil: el quest no es rastreable

                quest.trackable = false
            end
        end
    end
end

apply_tracker_data(
    M.zones
)

return M