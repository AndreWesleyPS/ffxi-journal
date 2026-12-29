-- Every person, door, "???" and object of the guides: the only list of them in the Journal.
--
-- A row is { ID, text } and, for a person, where they stand:
--
--     { 'HALVER', "Halver (I-9).", at = { { 233, 1.50, 2.50, 0.00 } } },
--
--     ID     how the guides name it: ACTOR.HALVER.text
--     text   what a step shows
--     at     every place where the person stands, { zone id, x, y, height }. x and y are on the ground
--     npc    a person whose place is not known
--     name   only when it is not the text without its "(I-9)." at the end
--     plain  not shown in green in the steps
--
-- Someone who stands in several zones is ONE row with several places. The era of a place comes from its zone
-- (ACTOR.era), so it is never written here. stepmap.lua chooses the place that a step means.
--
-- To add a person: one row, anywhere in the list. Names, colors, compass and maps read it from here.
-- Several rows may show the same name ("Weighted Door (H-7)." and "Weighted Door (I-9)."): keep them apart,
-- they are different things. The places of a person go in only one of its rows.
--
-- This took the place of data/npcs.lua and data/npc_positions.lua (made by Kxteel): the same names and
-- places, that had to be written in up to three files, are now written once.
--
-- The places were built from LandSandBoat (https://github.com/LandSandBoat/server, GPLv3),
-- data/zones/<zone>/npcs.yaml, commits e13548e and 1587420. Some people walk around, so theirs are approximate.
-- "LSB: removed cutscene_only" marks copies that exist only for cutscenes and were left out on purpose.

local ACTOR = {}

local DEFINITIONS = {

    -- Common / Jeuno / nations

    { 'GATE_GUARD', 'Gate Guard.', npc = true },
    { 'WINDURST_GATE_GUARD', 'any Gate Guard in Windurst: Mokyokyo (Windurst Waters F-5), Janshura-Rashura (Port Windurst B-5), Rakoh Buuma (Windurst Woods K-10) or Zokima-Rokima (Windurst Walls H-7).' },
    { 'BASTOK_GATE_GUARD', 'any Gate Guard: Argus (Port Bastok L-7), Cleades (Bastok Markets D-11), Malduc (Metalworks J-8) or Rashid (Bastok Mines H-10).' },
    { 'SANDORIA_GATE_GUARD', "any Gate Guard in San d'Oria: Ambrotien (Southern San d'Oria K-10), Endracion (Southern San d'Oria F-9) or Grilau (Northern San d'Oria D-8)." },
    -- Halver: only Chateau d'Oraguille. The copy of Abyssea - La Theine (132)
    -- was removed: with it first in the list, a click on his name in a step
    -- pinned him in that zone when the player was in another one.
    { 'HALVER', "Halver (I-9).", at = { { 233, 2.42, 1.97, 0.00 } } },
    { 'KUPIPI', "Kupipi.", at = { { 45, -8.34, -668.51, 38.03 }, { 70, -60.49, -95.35, -4.50 }, { 242, 2.05, 32.40, 0.00 } } },
    -- Shantotto: LSB only has her interactable (status normal) in Windurst Walls.
    -- The other fixed spots (Chocobo Circuit, Port Windurst, Windurst Woods, Heaven's Tower) are cutscene_only.
    { 'SHANTOTTO', 'Shantotto (K-7).', at = { { 239, 122.64, 113.61, -3.00 } } },
    { 'ALDO', 'Aldo (J-8).', at = { { 77, 446.50, -513.00, 0.00 }, { 130, -0.73, -360.07, -40.00 }, { 179, -0.01, 66.28, -4.50 }, { 181, -56.43, -27.08, -19.10 }, { 245, 21.05, -61.53, 3.90 } } },
    { 'PAYA_SABYA', 'Paya-Sabya.', at = { { 244, 11.81, 70.99, 2.00 } } },
    { 'MUCKVIS', 'Muckvis.', npc = true },
    { 'MUCKVIX', 'Muckvix.', at = { { 13, -445.88, 20.96, 122.00 }, { 245, -26.82, -137.08, 4.60 } } },
    { 'SATTAL_MANSAL', 'Sattal-Mansal.', at = { { 245, 41.15, -53.97, 3.90 } } },
    { 'BAUDIN', 'Baudin.', at = { { 244, -76.42, 80.01, -1.20 } } },
    { 'NELCABRIT', "Nelcabrit (H-9).", at = { { 243, -35.64, -49.74, 9.00 } } },
    { 'SAN_DORIAN_EMBASSY_DOOR', "San d'Orian Embassy door." },
    { 'AUDIENCE_CHAMBER', 'Audience Chamber.' },
    { 'PALACE', 'Palace.' },
    { 'PHERIMOCIEL', 'Pherimociel.', at = { { 126, -31.63, 67.96, 2.00 }, { 184, -31.63, 67.96, 2.00 }, { 243, -31.63, 67.96, 2.00 }, { 245, -31.63, 67.96, 2.00 }, { 254, 785.75, 487.89, 28.41 } } },
    { 'HARITH', 'Harith (H-5).', at = { { 215, -141.85, -209.75, 18.77 }, { 243, -4.35, 134.01, 2.00 } } },
    { 'GHEBI_DAMOMOHE', 'Ghebi Damomohe (I-7).', at = { { 245, 15.54, -7.60, -0.11 } } },
    { 'NEPTUNES_SPIRE_TENSHODO_DOOR', "Neptune's Spire Inn door (J-8)." },
    { 'MARBLE_BRIDGE', 'Marble Bridge (F-7).' },

    -- San d'Oria

    { 'ARNAU', "Arnau (M-6).", at = { { 231, 149.89, 141.87, -0.60 } } },
    { 'CHASALVIGE', "Chasalvige (L-6).", at = { { 28, 131.05, 125.47, -11.00 }, { 231, 96.43, 134.05, -0.52 } } },
    { 'RUILLONT', "Ruillont (G-3).", at = { { 193, -69.85, 610.81, 1.39 } } },
    { 'GALAIHAURAT', 'Galaihaurat (E-6).', at = { { 102, -481.20, 220.55, -7.03 } } },
    { 'VICORPASS', 'Vicorpass (F-6).', npc = true },
    { 'VICORPASSE', 'Vicorpasse (F-6).', at = { { 102, -344.96, 265.02, 37.23 } } },
    { 'DEAUFRAIN', 'Deaufrain (F-6).', at = { { 102, -307.02, 341.55, 27.69 } } },
    { 'EQUESOBILLOT', 'Equesobillot (F-6).', at = { { 102, -286.49, 287.82, 9.31 } } },
    { 'ZANTAVIAT', 'Zantaviat.', at = { { 149, 211.85, -9.23, -0.46 } } },
    { 'QUEMARICOND', 'Quemaricond (H-7).', at = { { 149, -17.70, -18.25, -0.55 } } },
    { 'CHALVATOT', "Chalvatot (F-7).", at = { { 233, -106.00, 72.23, 0.40 } } },
    -- LSB: removed cutscene_only entries (zones 159).
    { 'RAHAL', "Rahal (H-9).", at = { { 217, -327.54, 665.45, -39.20 }, { 233, -30.95, -8.39, 0.00 } } },
    { 'PRINCES_ROYAL_ROOM', "Prince's Royal Room (G/H-7)." },
    { 'GREAT_HALL', "Great Hall." },
    { 'PAPAL_CHAMBERS', "Papal Chambers." },
    { 'GHELSBA_HUT_DOOR', 'Hut Door (G-9).' },
    { 'HEAVY_STONE_DOOR', "Heavy Stone Door (H-8)." },
    { 'RANPERRE_TOMBSTONE_H10', "Tombstone (H/I-10)." },
    { 'OUBLIETTE_QQ', '???.' },
    { 'FOUNTAIN_OF_KINGS', "Fountain of Kings (G-14)." },
    { 'UGGALEPIH_QQ', '???.' },
    { 'QUEEN_GARDEN', "Queen Leaute's Garden." },
    { 'QUEEN_LEAUTE_GARDEN', "Queen Leaute's Garden (F-8)." },
    { 'MOURICES', 'Mourices (F/G-10).', at = { { 241, -50.65, -27.64, 0.50 } } },
    { 'DAVOI_REPORT_QQ_J8', '??? (J-8), south bank of the pond.' },
    { 'DREAMROSE_G7', 'Dreamrose (G-7).' },
    { 'WEST_RONFAURE_PAPSQUE_QQ_E8', '??? (E-8).' },
    { 'UGGALEPIH_LIGHTBRINGER_QQ_G10', '??? (G-10).' },
    { 'UGGALEPIH_LIGHTBRINGER_QQ_H10_1', '??? (H-10), first Broken Key target.' },
    { 'UGGALEPIH_LIGHTBRINGER_QQ_I10', '??? (I-10).' },
    { 'UGGALEPIH_LIGHTBRINGER_QQ_H10_2', '??? (H-10), battle/cutscene target.' },
    { 'VALLEY_OF_SORROWS_QQ_I8', '??? (I-8).' },
    { 'XARCABARD_QQ_H7', '??? (H-7).' },
    { 'BATALLIA_BREAKING_BARRIERS_QQ_J11', '??? (J-11).' },

    -- Bastok

    { 'MAKARIM', 'Makarim (H-11).', at = { { 172, -60.92, -333.29, 8.47 } } },
    { 'NAJI', 'Naji (J-8).', at = { { 15, 247.93, 480.10, 20.75 }, { 147, -356.00, 56.00, 1.00 }, { 165, -444.85, -247.90, -167.00 }, { 237, 66.86, -4.56, -14.00 } } },
    { 'CID', 'Cid (H-8).', at = { { 102, 318.01, -55.38, 24.73 }, { 108, 119.07, 223.92, 24.80 }, { 117, 174.73, 237.68, 40.35 }, { 237, -12.60, 2.43, -10.99 } } },
    -- LSB: removed cutscene_only entries (zones 144, 147, 165, 289).
    { 'AYAME', 'Ayame (K-7).', at = { { 15, 105.79, -817.51, -72.76 }, { 237, 133.97, 33.29, -18.98 } } },
    { 'IRON_EATER', 'Iron Eater (J-8).', at = { { 126, 92.94, 1.81, -19.53 }, { 216, 634.10, 301.91, -15.22 }, { 237, 92.94, 1.81, -19.53 } } },
    { 'DAVYAD', 'Davyad (K-6).', at = { { 234, 83.02, 33.44, -0.09 } } },
    { 'LUCIUS', 'Lucius (J-9).', at = { { 237, 59.96, -42.32, -16.39 }, { 254, -10.23, -480.66, 0.37 } } },
    { 'KARST', 'Karst.', at = { { 237, 106.99, 0.20, -20.17 } } },
    { 'MEDICINE_EAGLE', 'Medicine Eagle (G/H-6).', at = { { 234, -38.90, 40.87, 0.00 } } },
    { 'DRAKE_FANG', 'Drake Fang (H-6).', at = { { 172, -77.05, 59.07, 0.01 } } },
    { 'TALL_MOUNTAIN', 'Tall Mountain (J-7).', at = { { 234, 71.78, -11.24, 7.00 } } },
    { 'ALOIS', 'Alois (J-8).', at = { { 237, 97.74, 14.64, -20.17 } } },
    -- LSB: removed cutscene_only entries (zones 87, 88).
    { 'GUMBAH', 'Gumbah (J-7).', at = { { 234, 53.53, -37.15, -0.05 } } },
    { 'HILDA', 'Hilda (E-6).', at = { { 236, -159.64, 16.28, -10.54 } } },
    { 'SAVAE_E_PALEADE', 'Savae E. Paleade (I-9).', npc = true },
    { 'PIUS', 'Pius (J-8).', at = { { 237, 99.92, -12.54, -20.17 } } },
    { 'GROHM', 'Grohm (G-9).', at = { { 237, -18.08, -27.58, -10.00 } } },
    { 'BARAKA', "Baraka.", at = { { 231, 38.62, -5.64, -2.00 } } },
    { 'PRESIDENTS_OFFICE', "President's Office (J-8)." },
    { 'ZERUHN_QQ', '???.' },
    { 'GUSGEN_QQ', '??? (J-7).' },
    { 'ALTEPA_QQ', '??? (G-8).' },
    { 'RO_MAEVE_QQ', "???." },
    { 'KUFTAL_QQ', '??? (H-8).' },
    { 'GUSTAV_QQ', '??? (G-6).' },
    { 'IFRITS_CAULDRON_QQ', "??? (H-7)." },
    { 'THRONE_ROOM', 'Throne Room.' },
    { 'WAUGHROON_SHRINE', 'battlefield entrance.' },
    { 'HORLAIS_PEAK', 'battlefield entrance.' },
    { 'QU_BIA_ARENA', "battlefield entrance." },
    { 'NORG', 'Gilgamesh (K-8).', at = { { 77, 460.00, -433.50, 0.00 }, { 252, 122.45, -12.05, -8.01 } } },
    { 'WEIGHTED_DOOR_H8', 'Weighted Door (H-8).' },
    { 'WEIGHTED_DOOR_I10', 'Weighted Door (I-10).' },
    { 'WEIGHTED_DOOR_K8', 'Weighted Door (K-8).' },
    { 'WEIGHTED_DOOR_G8', 'Weighted Door (G-8).' },
    { 'QUICKSAND_QQ_G11', '??? (G-11).' },
    { 'QUICKSAND_CAVES_MITHRA_QQ', '??? near the landing area.' },
    { 'GOGGEHN', "Goggehn.", at = { { 243, 2.97, -79.61, 9.00 } } },
    { 'ROMAEVE_QQ_D10', "??? (D-10)." },
    { 'ROMAEVE_QQ_E9', "??? (E-9)." },
    { 'ROMAEVE_QQ_E10', "??? (E-10)." },
    { 'ROMAEVE_QQ_E11', "??? (E-11)." },
    { 'ROMAEVE_QQ_G9', "??? (G-9)." },
    { 'ROMAEVE_QQ_I8', "??? (I-8)." },
    { 'ROMAEVE_QQ_J8', "??? (J-8)." },
    { 'ROMAEVE_QQ_K10', "??? (K-10)." },
    { 'ROMAEVE_QQ_K11', "??? (K-11)." },
    { 'ROMAEVE_QQ_L10', "??? (L-10)." },
    { 'ROMAEVE_QQ_L7', "??? (L-7)." },

    -- Windurst

    -- LSB: removed cutscene_only entries (zones 240).
    { 'HAKKURU_RINKURU', 'Hakkuru-Rinkuru.', at = { { 45, 9.84, -650.59, 32.24 }, { 240, -111.14, 102.06, -4.25 } } },
    -- LSB: removed cutscene_only entries (zones 170, 192, 238, 239, 240, 242).
    { 'APURURU', 'Apururu (H-9).', at = { { 45, -7.47, -654.84, 34.95 }, { 241, -12.09, 15.94, -2.75 } } },
    { 'PORE_OHRE', 'Pore-Ohre (J-11).', at = { { 116, 262.27, -459.61, -17.25 } } },
    { 'LEEPE_HOPPE', 'Leepe-Hoppe (J-8).', at = { { 215, -131.38, -174.00, 20.00 }, { 238, 11.43, -197.47, -9.75 } } },
    { 'LAA_MOZI', 'Laa Mozi (H-7).', at = { { 145, -21.62, 145.31, 0.29 } } },
    { 'UU_ZHOUMO', 'Uu Zhoumo (F-7).', at = { { 145, -179.92, 157.80, 16.98 } } },
    { 'GHOO_PAKYA', 'Ghoo Pakya (G-7).', at = { { 145, -138.98, 144.35, 0.01 } } },
    -- LSB: removed cutscene_only entries (zones 245).
    { 'TOSUKA_PORUKA', 'Tosuka-Porika (G-8).', at = { { 238, -28.66, 104.43, -5.25 }, { 254, -214.01, -162.00, -47.48 } } },
    { 'NANAA_MIHGO', "Nanaa Mihgo (J-3).", at = { { 241, 65.04, 239.56, -4.75 } } },
    { 'MORENO_TOENO', 'Moreno-Toeno (L-6).', at = { { 218, 411.19, 303.30, -0.52 }, { 238, 168.47, 156.89, -1.25 } } },
    { 'PATT_POTT', 'Patt-Pott (I-7).', at = { { 237, 23.97, 42.62, -16.91 } } },
    { 'ZUBABA', "Zubaba.", at = { { 242, 15.63, 18.24, -26.25 } } },
    { 'RYH_EPOCAN', "Rhy Epocan.", at = { { 45, 8.47, 562.79, 40.23 }, { 170, -60.50, 20.00, 0.00 }, { 242, 2.32, 14.00, -47.00 } } },
    { 'PAKH_JATALFIH', "Pakh-Jatalfih (I-9).", npc = true },
    { 'HOUSE_OF_HERO', 'House of the Hero (G-3).' },
    { 'KERUTOTO', 'Kerutoto.', at = { { 238, 13.05, -157.39, -4.71 } } },
    { 'ROMAA_MIHGO', 'Romaa Mihgo (H-11).', at = { { 94, -1.97, -26.34, -2.00 }, { 250, 29.00, -176.50, -12.02 }, { 253, 492.41, -110.42, -20.29 } } },
    { 'ROMAA_MIHGO_WOTG', 'Romaa Mihgo (G-11).' },
    { 'SEDAL_GODJAL', 'Sedal-Godjal (J-8).', at = { { 149, 187.44, -117.26, -3.44 } } },
    { 'RUKUSUS', "Rukususu (F-6).", at = { { 159, 337.98, 346.67, 0.00 }, { 204, -194.13, 191.08, 0.01 }, { 209, 22.52, 31.50, -18.18 }, { 238, 23.32, -198.32, -9.75 }, { 239, 22.52, 31.50, -18.18 }, { 242, -0.45, 45.09, -61.50 }, { 254, -232.77, -156.47, -47.84 } } },
    { 'KAA_TORU', 'Kaa Toru the Just.', at = { { 146, 21.08, -24.32, -3.47 }, { 151, -100.19, 145.42, -61.12 } } },
    { 'OHBIRU_DOHBIRU', 'Ohbiru-Dohbiru (J-9).', at = { { 45, 87.30, 118.73, 15.20 }, { 238, 22.70, -195.02, -5.38 } } },
    -- LSB: removed cutscene_only entries (zones 241, 242).
    { 'YORAN_ORAN', 'Yoran-Oran (E-5).', at = { { 215, -163.03, -183.60, 18.88 }, { 239, -109.99, 203.34, -13.00 } } },
    { 'KYUME_ROMEH', 'Kyume-Romeh (F-10).', at = { { 238, -54.47, 23.25, -4.50 } } },
    -- LSB: removed cutscene_only entries (zones 241).
    { 'HONOI_GOMOI', 'Honoi-Gomoi (E-7).', at = { { 218, 425.32, 310.89, -1.64 }, { 238, -194.13, -122.94, -10.40 } } },
    { 'YUJUJU', 'Yujuju (M-6).', at = { { 240, 201.52, 138.98, -4.79 } } },
    { 'CRACKED_WALL', 'Cracked Wall.' },
    { 'MAGICAL_GIZMO', 'Magical Gizmo.' },
    { 'FULL_MOON_FOUNTAIN', 'Full Moon Fountain.' },
    { 'MAHOGANY_DOOR', 'Mahogany Door.' },
    { 'TOME_OF_MAGIC', 'Tome of Magic.' },
    { 'GRANITE_DOOR', 'Granite Door (J-6).' },
    { 'GU_HAU_SPRING', "Gu'Hau Spring (H-6)." },
    { 'QU_HUA_SPRING', "Qu'Hua Spring (H-6)." },
    { 'WINDURSTIAN_BULWARK', 'Windurstian Bulwark (J-8).' },
    { 'SEALED_ENTRANCE', 'Sealed Entrance.' },
    { 'VESTAL_CHAMBER', "Vestal Chamber." },
    { 'CHAMBER_OF_ORACLES', 'Chamber of Oracles.' },

    -- Rise of the Zilart

    { 'GILGAMESH', 'Gilgamesh (L-8).' },
    { 'NORG_OAKEN_DOOR', 'Oaken Door (K-8).' },
    { 'NORG_OAKEN_DOOR_L8', 'Oaken Door (L-8).' },
    { 'NORG_GILGAMESH_OAKEN_DOOR', "Gilgamesh's Oaken Door (K-8)." },
    { 'JAKOH', "Jakoh Wahcondalo (J-9).", at = { { 250, 101.70, -115.84, -15.02 } } },
    { 'MARYOH_COMYUJAH', 'Maryoh Comyujah (G-7).', at = { { 247, -0.77, 75.18, 8.04 } } },
    { 'STELLAR_FULCRUM', "Stellar Fulcrum at the top of Delkfutt's Tower." },
    { 'QEVLOVE_GATE', "Qe'lov Gate in Upper Delkfutt's Tower." },
    { 'WEIGHTED_DOOR_I9', 'Weighted Door (I-9).' },
    { 'WEIGHTED_DOOR_H7', 'Weighted Door (H-7).' },
    { 'WEIGHTED_DOOR_K8', 'Weighted Door (K-8).' },
    { 'WEIGHTED_DOOR_G8', 'Weighted Door (G-8).' },
    { 'HEADSTONE_W_ALTEPA', "Cermet Headstone in Western Altepa Desert (H-8)." },
    { 'HEADSTONE_LA_THEINE', 'Cermet Headstone in La Theine Plateau (G-11).' },
    { 'HEADSTONE_YUHTUNGA', 'Cermet Headstone in Yuhtunga Jungle (L-6/7).' },
    { 'HEADSTONE_BEHEMOTH', "Cermet Headstone in Behemoth's Dominion (G-9)." },
    { 'HEADSTONE_CAPE_TERRIGAN', 'Cermet Headstone in Cape Terrigan (H-5).' },
    { 'HEADSTONE_ZITAH', "Cermet Headstone in the Sanctuary of Zi'Tah (I-7)." },
    { 'CLOISTER_OF_FROST', "Cloister of Frost in Fei'Yin." },
    { 'ROMAEVE', "Ro'Maeve." },
    { 'HALL_OF_GODS', 'Cermet Grate in the Hall of the Gods.' },
    { 'HALL_OF_GODS_LOCATION', 'Cermet Grate in the Hall of the Gods.' },
    { 'HALL_OF_GODS_CERMET_GATE', 'Cermet Gate in the Hall of the Gods.' },
    { 'SHRINE_RUAVITAU', "Shrine of Ru'Avitau." },
    { 'SHRINE_RUAVITAU_BLANK_TARGET_H11', "Blank target (H-11)." },
    { 'ARK_ANGEL_ARENA', "Ark Angel battle area." },
    { 'CELESTIAL_NEXUS', "Celestial Nexus (H-9)." },
    { 'YELLOW_DOOR', "Yellow Door." },
    { 'DELFKUTT_TOWER_QQ_H8', "??? (H-8)." },

    -- Chains of Promathia

    -- Monberaux: the one of Ru'Lude Gardens (243) is a cutscene-only actor in
    -- LandSandBoat, so it is not here. The one of zone 215 is not checked.
    { 'MONBERAUX', 'Monberaux (G-10).', at = { { 215, -1.34, 169.28, -3.64 }, { 244, -42.38, -1.91, -0.50 } } },
    { 'CHASALVIGE', "Chasalvige (L-6)." },
    { 'DESPACHIAIRE', 'Despachiaire (K-10).', at = { { 26, 111.21, -85.48, -40.02 } } },
    -- LSB: removed cutscene_only entries (zones 25, 26, 28).
    { 'JUSTINIUS', 'Justinius (J-6).', at = { { 26, 78.68, 70.51, -34.00 }, { 218, -325.17, -613.35, -2.51 } } },
    { 'TAVNAZIAN_WALNUT_DOOR', 'Walnut Door.' },
    { 'TAVNAZIAN_WALNUT_DOOR_K9', 'Walnut Door (K-9).' },
    { 'TAVNAZIAN_WALNUT_DOOR_K7', 'Walnut Door (K-7).' },
    { 'SEWER_ENTRANCE', 'Sewer Entrance (I-7).' },
    { 'SEEWER_ENTRANCE', 'Sewer Entrance (I-7).' },
    { 'DILAPIDATED_GATE', 'Dilapidated Gate.' },
    { 'WOODEN_LADDER', 'Wooden Ladder.' },
    { 'ORNATE_GATE', 'Ornate Gate.' },
    { 'SEALION_IRON_GATE', "Iron Gate." },
    { 'SUELEEN', "Sueleen (H-6).", at = { { 32, 615.97, 772.88, 132.81 } } },
    { 'MATHILDE', "Mathilde (H-9).", at = { { 248, 12.58, -7.58, -7.29 } } },
    { 'CHIPMY_POPMY', 'Chipmy-Popmy (C-8).', at = { { 240, -183.02, 73.91, -2.83 } } },
    { 'LARGE_APPARATUS', 'Large Apparatus.' },
    { 'MEMORY_FLUX', 'Memory Flux.' },
    { 'SHATTERED_TELEPOINT', 'Shattered Telepoint.' },
    { 'WOODEN_GATE', 'Wooden Gate (G-8).' },
    { 'CORAL_KEY_DOOR', 'Double-keyhole door (H-7).' },
    { 'UNSTABLE_DISPLACEMENT_G10', 'Unstable Displacement (G-10).' },
    { 'UNSTABLE_DISPLACEMENT_E10', 'Unstable Displacement (E-10).' },
    { 'UNSTABLE_DISPLACEMENT_B01_G8', 'Unstable Displacement (G-8).' },
    { 'SPATIAL_DISPLACEMENT', 'Spatial Displacement.' },
    { 'MINE_SHAFT_2716', 'Mine Shaft #2716.' },
    { 'ATTOHWA_QQ', '??? (K-8).' },
    { 'PURGONORGO_QQ', '??? Warmachine (H-11).' },
    { 'BONEYARD_GULLY', 'battlefield entrance.' },
    { 'BEARCLAW_PINNACLE', 'battlefield entrance.' },
    { 'PSOXJA_STONE_DOOR_H8', "Stone Door (H-8)." },
    { 'MEMENTO_CIRCLE', 'Memento Circle.' },
    { 'GUILLOUD', "Guilloud (H-10).", at = { { 2, -123.77, -469.06, -5.65 } } },
    { 'HINAREE', "Hinaree (B-6).", at = { { 230, -301.54, 97.70, -9.20 } } },
    { 'EBON_PANEL', "Ebon Panel." },
    { 'CRYSTALLINE_FIELD', "Crystalline Field (H-11)." },
    { 'RUBIOUS_CRYSTAL_D10', "Rubious Crystal (D-10)." },
    { 'RUBIOUS_CRYSTAL_H13', "Rubious Crystal (H-13)." },
    { 'RUBIOUS_CRYSTAL_L10', "Rubious Crystal (L-10)." },
    { 'GATE_OF_THE_GODS', "Gate of the Gods." },
    { 'PARTICLE_GATE', "Particle Gate." },
    { 'QUASILUMIN', "Quasilumin." },
    { 'CERMET_PORTAL', "Cermet Portal." },
    { 'LUMINOUS_CONVERGENCE', "Luminous Convergence." },
    { 'TRANSCENDENTAL_RADIANCE', 'Transcendental Radiance.' },
    { 'AIRSHIP_DEPARTURES', 'Departures Entrance (F-7).' },
    { 'SACRARIUM_QQ_F5', '??? (F-5).' },
    { 'SACRARIUM_QQ_G5', '??? (G-5).' },
    { 'SACRARIUM_QQ_H5', '??? (H-5).' },
    { 'SACRARIUM_QQ_F11', '??? (F-11).' },
    { 'SACRARIUM_QQ_G11', '??? (G-11).' },
    { 'SACRARIUM_QQ_H11', '??? (H-11).' },
    { 'LA_THEINE_COP_QQ_G6', '??? (G-6).' },
    { 'BATALLIA_COP_QQ_K8', '??? (K-8).' },
    { 'STORAGE_COMPARTMENT_E7', 'Storage Compartment (E-7).' },
    { 'CARPENTERS_LANDING_QQ_I9', "??? (I-9)." },
    { 'BIBIKI_BAY_QQ_F6', '??? (F-6).' },

    -- Treasures of Aht Urhgan

    -- LSB: removed cutscene_only entries (zones 77).
    { 'NAJA', 'Naja Salaheem (I-10).', at = { { 50, 22.70, -45.59, -7.80 } } },
    { 'IMPERIAL_GATE', 'Imperial Gate Door.' },
    { 'RYTAAL', 'Rytaal (K-10).', at = { { 50, 112.00, -45.04, -0.34 } } },
    { 'CACAROON', 'Cacaroon (G-11).', at = { { 50, -72.03, -82.34, 0.00 } } },
    { 'RODIN_COMIDIN', 'Rodin-Comidin (I-7).', at = { { 50, 17.20, 51.16, -6.00 } } },
    { 'WALAHRA_TEMPLE', 'Walahra Temple.' },
    { 'SHARARAT', 'Shararat Teahouse.' },
    { 'SALAHEEMS_SENTINELS', "Salaheem's Sentinels." },
    { 'PYOPYOROON', 'Pyopyoroon (H-7).', at = { { 53, 22.11, 24.68, 0.00 } } },
    { 'JAZARATT_HEADSTONE', "Jazaratt's Headstone." },
    { 'CUTTER', 'Cutter.' },
    { 'AYDEEWA_TARGET', 'blank target.' },
    { 'NYZUL_BLANK', 'blank target.' },
    { 'RUNIC_SEAL', 'Runic Seal.' },
    { 'DECORATIVE_BRONZE_GATE', 'Decorative Bronze Gate.' },
    { 'ORNAMENTAL_DOOR', 'Ornamental Door.' },
    { 'ENTRY_GATE', 'Entry Gate.' },
    { 'ROCK_SLAB', 'Rock Slab.' },
    { 'AYDEEWA_SURVEY_POINT_K7', 'Survey Point (K-7).' },
    { 'AYDEEWA_SURVEY_POINT_J9', 'Survey Point near (I-9)/(J-9).' },
    { 'AYDEEWA_SURVEY_POINT_F8', 'Survey Point (F-8).' },
    { 'AYDEEWA_FINAL_SURVEY_POINT_G10', 'Final Survey Point (G-10).' },
    { 'ABDA_LURABDA', 'Abda-Lurabda (I-7).', at = { { 50, 37.31, 51.35, -7.80 } } },

    -- A Crystalline Prophecy

    { 'LOWER_JEUNO_TALES_BEGINNING', "Tales' Beginning (G-9)." },
    { 'QUFIM_ACP_QQ', '??? (G-6).' },
    { 'BATALLIA_ACP_QQ', '??? (F-5).' },
    { 'ROLANBERRY_ACP_QQ', '??? (D-11).' },
    { 'SAUROMUGUE_ACP_QQ', '??? (I-9).' },
    { 'SQUINTROX_DRYEYES', 'Squintrox Dryeyes (G-8).', at = { { 246, -100.07, 11.87, 0.00 } } },
    { 'FEIYIN_BURNING_CIRCLE', 'Burning Circle.' },
    { 'FEIYIN_AFTERGLOW_RED', 'red Seed Afterglow.' },
    { 'FEIYIN_AFTERGLOW_ORANGE', 'orange Seed Afterglow.' },
    { 'FEIYIN_AFTERGLOW_YELLOW', 'yellow Seed Afterglow.' },
    { 'FEIYIN_AFTERGLOW_GREEN', 'green Seed Afterglow.' },
    { 'FEIYIN_AFTERGLOW_CERULEAN', 'cerulean Seed Afterglow.' },
    { 'FEIYIN_AFTERGLOW_BLUE', 'blue Seed Afterglow.' },
    { 'FEIYIN_AFTERGLOW_GOLDEN', 'golden Seed Afterglow.' },
    { 'FEIYIN_AFTERGLOW_SILVER', 'silver Seed Afterglow.' },
    { 'FEIYIN_AFTERGLOW_WHITE', 'white Seed Afterglow.' },
    { 'QUBIA_BURNING_CIRCLE', 'Burning Circle.' },
    { 'HALL_OF_GODS_ENTRANCE', 'Hall of the Gods entrance.' },
    { 'LOWER_DELFKUTT_SEED_FRAGMENT', "Seed Fragment (H-10)." },
    { 'LOWER_DELFKUTT_AFTERGLOW_1', "Seed Afterglow (J-10)." },
    { 'LOWER_DELFKUTT_AFTERGLOW_2', "Seed Afterglow (H-7)." },
    { 'LOWER_DELFKUTT_AFTERGLOW_3', "Seed Afterglow (I-9)." },
    { 'MIDDLE_DELFKUTT_SEED_FRAGMENT', "Seed Fragment (G-6)." },
    { 'MIDDLE_DELFKUTT_AFTERGLOW_1', "Seed Afterglow (H-10)." },
    { 'MIDDLE_DELFKUTT_AFTERGLOW_2', "Seed Afterglow (G-7)." },
    { 'MIDDLE_DELFKUTT_AFTERGLOW_3', "Seed Afterglow (F-8)." },
    { 'MIDDLE_DELFKUTT_AFTERGLOW_4', "Seed Afterglow (H-9)." },
    { 'MIDDLE_DELFKUTT_AFTERGLOW_5', "Seed Afterglow (I-8)." },
    { 'MIDDLE_DELFKUTT_AFTERGLOW_6', "Seed Afterglow (G-8)." },
    { 'UPPER_DELFKUTT_SEED_FRAGMENT', "Seed Fragment (F-7)." },
    { 'UPPER_DELFKUTT_AFTERGLOW_1', "Seed Afterglow (F-10)." },
    { 'UPPER_DELFKUTT_AFTERGLOW_2', "Seed Afterglow (H-7)." },
    { 'UPPER_DELFKUTT_AFTERGLOW_3', "Seed Afterglow (H-7)." },
    { 'STELLAR_FULCRUM_SEED_FRAGMENT', 'Seed Fragment.' },
    { 'STELLAR_FULCRUM_QEIOV_GATE', "Qe'Iov Gate." },
    { 'TENSHODO_TREASURE_CHEST', 'Tenshodo Treasure Coffer (J-8).' },

    -- A Shantotto Ascension

    { 'HOME_MOG_HOUSE_MOOGLE', 'Moogle.' },
    { 'INCONSPICUOUS_DOOR', 'Inconspicuous Door (H-8).' },
    -- LSB: removed cutscene_only entries (zones 240).
    { 'KUROIDO_MOIDO', 'Kuroido-Moido (E-7).', at = { { 45, 7.64, -650.99, 32.88 }, { 240, -112.71, 102.06, -4.25 } } },
    { 'QUFIM_TRODDEN_SNOW', 'Trodden Snow (H-7).' },
    { 'LOWER_JEUNO_TENSHODO_COFFER', 'Tenshodo Treasure Coffer (J-8).' },
    { 'ALDO_TENSHODO', 'Aldo (J-8).' },
    { 'ANDRAUSE', 'Andrause (I-8).', at = { { 252, 22.73, 18.51, -5.13 } } },
    { 'GUSTAV_OUTCROPPING', 'Outcropping (F-10).' },
    { 'IFRITS_CAULDRON_PROTOCRYSTAL', "Cloister of Flames protocrystal." },
    { 'FEIYIN_PROTOCRYSTAL', "Cloister of Frost protocrystal." },
    { 'CAPE_TERIGGAN_PROTOCRYSTAL', 'Cloister of Gales protocrystal.' },
    { 'BOYAHDA_PROTOCRYSTAL', 'Cloister of Storms protocrystal.' },
    { 'DEN_OF_RANCOR_PROTOCRYSTAL', 'Cloister of Tides protocrystal.' },
    { 'QUICKSAND_PROTOCRYSTAL', 'Cloister of Tremors protocrystal.' },
    { 'RO_MAEVE_ENSORCELLED_DOOR', "Ensorcelled Door (B-10)." },
    { 'LODE_GOLEM', "Lode Golem." },
    { 'FIRED_URN', "Fired Urn." },
    { 'STEELY_WEAPON', "Steely Weapon." },
    { 'HOLEY_HORROR', "Holey Horror." },
    { 'SKELETON_SCUFFLER', "Skeleton Scuffler." },
    { 'BLEST_BONES', "Blest Bones." },
    { 'MOON_SPIRAL', 'Moon Spiral.' },
    { 'SAP_DARK', 'Dark Sap crystal.' },
    { 'SAP_EARTH', 'Earth Sap crystal.' },
    { 'SAP_WATER', 'Water Sap crystal.' },
    { 'SAP_FIRE', 'Fire Sap crystal.' },
    { 'SAP_ICE', 'Ice Sap crystal.' },
    { 'SAP_LIGHT', 'Light Sap crystal.' },
    { 'SAP_LIGHTNING', 'Lightning Sap crystal.' },
    { 'SAP_WIND', 'Wind Sap crystal.' },
    { 'SACRIFICIAL_CHAMBER_MAHOGANY_DOOR', 'Mahogany Door.' },
    { 'HEX_MALICE', 'Tablet of Hexes - Malice.' },
    { 'HEX_DECEIT', 'Tablet of Hexes - Deceit.' },
    { 'HEX_ENVY', 'Tablet of Hexes - Envy.' },
    { 'HEX_GREED', 'Tablet of Hexes - Greed.' },
    { 'HEX_PRIDE', 'Tablet of Hexes - Pride.' },
    { 'HEX_BALE', 'Tablet of Hexes - Bale.' },
    { 'HEX_STRIFE', 'Tablet of Hexes - Strife.' },
    { 'HEX_REGRET', 'Tablet of Hexes - Regret.' },
    { 'HEX_DOLOR', 'Tablet of Hexes - Dolor.' },
    { 'HEX_AGONY', 'Tablet of Hexes - Agony.' },
    { 'HEX_RANCOR', 'Tablet of Hexes - Rancor.' },
    { 'HEX_RAGE', 'Tablet of Hexes - Rage.' },
    { 'HEX_DESPAIR', 'Tablet of Hexes - Despair.' },
    { 'HEX_PENURY', 'Tablet of Hexes - Penury.' },
    { 'HEX_DEATH', 'Tablet of Hexes - Death.' },
    { 'HEX_BLIGHT', 'Tablet of Hexes - Blight.' },

    -- A Moogle Kupo d'Etat

    { 'SHADY_SCONCE', 'Shady Sconce (C-8).' },
    { 'SEA_SERPENT_ORNAMENTAL_DOOR', 'Ornamental Door (J-11).' },
    { 'WATERFALL_BASIN', 'Waterfall Basin (H-6).' },
    { 'GOBLIN_GEOLOGIST', 'Goblin Geologist.' },
    { 'CHAMBER_OF_ORACLES_SHIMMERING_CIRCLE', 'Shimmering Circle.' },
    { 'SHADOWY_PILLAR', 'Shadowy Pillar (J-8).' },
    { 'LONELY_EVERGREEN', 'Lonely Evergreen (G-7).' },
    { 'GOBLIN_GRENADIER', 'Goblin Grenadier (H-8).' },
    { 'XARCABARD_OPTION_1', 'Option One (G/H-8).' },
    { 'XARCABARD_OPTION_2', 'Option Two (G-9).' },
    { 'XARCABARD_OPTION_3', 'Option Three (G-8).' },
    { 'FLAMES_OF_FATE', 'Flames of Fate (G-8).' },
    { 'OMINOUS_PILLAR', 'Ominous Pillar.' },
    { 'CRAGGY_PILLAR_1', 'Craggy Pillar #1.' },
    { 'CRAGGY_PILLAR_2', 'Craggy Pillar #2.' },
    { 'CRAGGY_PILLAR_3', 'Craggy Pillar #3.' },
    { 'CRAGGY_PILLAR_4', 'Craggy Pillar #4.' },
    { 'THRONE_ROOM_DOOR', 'Throne Room door.' },

    -- Rhapsodies of Vana'diel

    { 'CRAG_HOLLA', 'Crag of Holla (J-8).' },
    { 'CRAG_DEM', 'Crag of Dem (I-7).' },
    { 'CRAG_MEA', 'Crag of Mea (I-6).' },
    { 'QUFIM_UNDULATING_CONFLUENCE', 'Undulating Confluence (G-8).' },
    { 'IMPERIAL_WHITEGATE', 'Imperial Whitegate (L-9).' },
    { 'MISAREAUX_UNDULATING_CONFLUENCE', 'Undulating Confluence (G-5).' },
    { 'MISAREAUX_QQ', '??? (G-5).' },
    { 'CAVERNOUS_MAW_BATALLIA', 'Cavernous Maw (H-5).' },
    { 'CAVERNOUS_MAW_ROLANBERRY', 'Cavernous Maw (H-6).' },
    { 'CAVERNOUS_MAW_SAUROMUGUE', 'Cavernous Maw (K-9).' },
    { 'SHANTOTTO_MANOR', "Shantotto's Manor (K-7)." },
    { 'REISENJIMA_CRYSTAL', 'Sanctorium crystal.' },
    { 'ETHEREAL_INGRESS_1', 'Ethereal Ingress #1.' },
    { 'ETHEREAL_INGRESS_5', 'Ethereal Ingress #5.' },
    { 'ETHEREAL_INGRESS_6', 'Ethereal Ingress #6.' },
    { 'CEIZAK_ETCHED_ROCK', 'Etched Rock (K-9).' },
    { 'AUGURAL_CONVEYOR', 'Augural Conveyor (B-6).' },
    { 'AUGURAL_CONVEYOR_QQ', 'glowing ??? near the Augural Conveyor (B-6).' },
    { 'SLUICE_GATE', 'Sluice Gate (C-6).' },
    { 'INCONSPICUOUS_BARREL', 'Inconspicuous Barrel (C-6).' },
    { 'VERIDICAL_CONFLUX', 'Veridical Conflux.' },
    { 'ORNATE_DOOR_WALK', 'Ornate Door.' },
    { 'ESCHAN_PORTAL_15', 'Eschan Portal #15 (H-12).' },
    { 'ESCHA_QQ_15', '??? at Portal #15 (H-12).' },
    { 'ESCHA_QQ_6', '??? near Portal #6 (G-6).' },
    { 'ESCHA_QQ_7', '??? near Portal #7 (F-5).' },
    { 'ESCHA_QQ_12', '??? near Portal #12 (J-7).' },
    { 'ESCHA_QQ_H10', 'blue ??? (H-10).' },
    { 'SEA_SERPENT_GROTTO_QQ_J12', 'sparkling ??? (J-12).' },
    { 'YUHTUNGA_QQ_F11', 'sparkling ??? (F-11).' },
    { 'GRAUBERG_QQ_H6', '??? near Witchfire Glen (F-5/H-6 area).' },
    { 'WALK_OF_ECHOES_GLOWING_QQ', 'glowing white ???.' },
    { 'REISENJIMA_QQ_H5', '??? adjacent to the large ruins (H-5).' },
    { 'LA_THEINE_QQ_G6', 'Stone Circle ??? (G-6).' },
    { 'GRANITE_DOOR_ROV', 'Granite Door (J-6).' },
    { 'ORNATE_DOOR', 'Ornamental Door.' },
    { 'LA_THEINE_STONE_CIRCLE', 'Stone Circle (G-6).' },

    -- The Voracious Resurgence

    { 'BRYGID', 'Brygid (K-9).', at = { { 218, -845.03, -610.72, -9.96 }, { 235, -90.20, -108.51, -4.30 } } },
    { 'DRANGORD', 'Drangord (D-7).', at = { { 87, -310.08, -165.37, -15.85 }, { 234, -162.54, -5.81, -3.49 } } },
    { 'DISTURBED_DIRT', 'Disturbed Dirt (K-9).' },
    { 'QUADAV_INQUEST', 'Quadav Inquest (I-9).' },
    { 'PERVERSION_REFUGE', "Perversion's Refuge (H-9)." },
    { 'KORROLOKA_STALAGMITE', 'Stalagmite (D-9).' },
    { 'FEIYIN_STALAGMITE', "Stalagmite." },
    { 'SASSA_KOTASSA', 'Sassa-Kotassa.', at = { { 242, 2.33, 19.02, 0.50 } } },
    { 'SHEELALA', 'Sheelala.', at = { { 242, 4.45, -8.67, 0.75 } } },
    { 'HABIDA_JUBIDA', 'Habida-Jubida.', at = { { 242, -16.30, -15.85, 0.50 } } },
    { 'WORN_CHEST', 'Worn Chest (F-6).' },
    { 'SAVAGE_SCARS_WAJAOM', 'Savage Scars (H-13).' },
    { 'SAVAGE_SCARS_CAEDARVA', 'Savage Scars (I-6).' },
    { 'APKALLU_GUIDE', 'Apkallu Guide (F-7).' },
    { 'LEYPOINT', 'Leypoint (G-8).' },
    { 'REIKUU', 'Reikuu (K-8).', at = { { 13, -445.27, 15.04, 122.00 }, { 291, 273.26, 101.53, -86.97 } } },
    { 'INCANTRIX', 'Incantrix.' },
    { 'SUSPICIOUS_OVERGROWTH', 'Suspicious Overgrowth (H-6).' },
    { 'BABBLING_BROOK', 'Babbling Brook (F-5).' },
    { 'ASPIRANTS_GROUNDS', "Aspirant's Grounds (K-7)." },
    { 'JOURNEYS_END', "Journey's End (K-10)." },
    { 'GLOWING_HEARTH', 'Glowing Hearth.' },
    { 'OSCARNOT', 'Oscarnot.', npc = true },
    { 'RUNJE_DESAALI', 'Runje Desaali (J-10).', at = { { 257, 61.51, -111.03, -40.15 } } },
    { 'MARJOIRELLE', 'Marjoirelle (H-12).', at = { { 256, 21.73, -160.19, -0.15 } } },
    { 'ANDREINE', 'Andreine.', at = { { 284, -91.94, -91.54, -2.15 } } },
    { 'TEST_OF_TALENTS', 'Test of Talents.' },
    { 'BIBLIOMANIACS_LAIR', "Bibliomaniac's Lair (I-10)." },
    { 'TARNOTIK', 'Tarnotik (K-10).', at = { { 11, 160.90, -55.66, 12.00 }, { 13, -458.89, -3.95, 120.00 } } },
    { 'MANDRAGORA_WARDEN', 'Mandragora Warden (F-4).' },
    { 'HEDROV', 'Hedrov (H-7).', at = { { 196, -124.77, 338.46, 1.77 } } },
    { 'HEROES_GAMBIT', "Heroes' Gambit (J-9)." },
    { 'VALHALLAN_RIFT', 'Valhallan Rift (G-7).' },
    { 'TWINKLING_PRESENCE_1', 'Twinkling Presence.' },
    { 'MOOGLE_MEETING', 'Moogle Meeting (H-10).' },

    -- Seekers of Adoulin

    { 'DARCIA', 'Darcia (H-7).', at = { { 245, -38.62, -14.51, -1.00 } } },
    { 'BRENTON', "Brenton (E-8).", at = { { 256, -86.04, 18.12, 3.35 } } },
    { 'LEVIL', "Levil (E-8).", at = { { 256, -87.20, 12.65, 3.35 } } },
    { 'POHL_TRISHBAHK', "Ploh Trishbahk (K-9).", at = { { 257, 100.58, -63.83, -40.15 } } },
    { 'GUILDMASTER', 'Guildmaster.' },
    { 'CASTLE_GATE', 'main gate (K-9).' },
    { 'PALACE_ADOULIN', 'Palace.' },
    { 'ARCIELA', 'Arciela.', at = { { 256, 0.00, 4.00, 0.00 }, { 257, -14.50, -29.00, 0.00 }, { 284, -14.50, -29.00, 0.00 } } },
    { 'AUGUST', 'August.', npc = true },
    { 'YGNAS', 'Ygnas.', npc = true },
    { 'LIBRARY', 'Celennia Memorial Library.' },
    { 'OSHOSHA', 'Oshasha.', npc = true },
    { 'LEAFALLIA', 'Leafallia.', npc = true },
    { 'ODYSSEAN_PASSAGE', 'Odyssean Passage.' },
    { 'YORCIA_WAYPOINT', 'Waypoint.' },
    { 'ENTRANCE_COLISEUM_M6', 'Entrance: Coliseum (M-6).' },
    { 'YEGGHA_DOLASHI', 'Yeggah Dolashi (M-6).', npc = true },
    { 'RALA_STORAGE_CONTAINER_H6', 'Storage Container (H-6).' },
    { 'RALA_AUGURAL_CONVEYOR_QQ', 'glowing ??? near the Augural Conveyor (B-6).' },
    { 'YORCIA_ERGON_QQ_I8', 'Ergon Locus ??? (I-8, southern location).' },
    { 'FONTIS_XANIRA_H8', 'Fontis Xanira (H-8/H-9 border).' },
    { 'SUNRISE_BEACON_J4', 'Sunrise Beacon (J-4).' },
    { 'TORCHBLOOM_J7', 'Ergon Locus (Torchbloom) (J-7/K-7).' },
    { 'BOARDING_HOUSE_H9', 'Door: Boarding House (H-9).' },
    { 'DARKENED_CREVICE_G8', 'Darkened Crevice (G-8).' },
    { 'LARGE_ANIMAL_TRACK_J8', 'Large Animal Track near the J-8/K-8 border.' },
    { 'AGED_STUMP_H8', 'Aged Stump (H-8).' },
    { 'KAMIHR_PEAK', 'summit area.' },
    { 'MORIMAR', 'Morimar.' },
    { 'BALAMOR', 'Balamor encounter.' },
    { 'TEODOR', 'Teodor.', at = { { 261, 378.51, 166.42, 0.60 } } },
    { 'MELVIEN', 'Melvien de Malecroix.', npc = true },
    { 'YGGDRASIL', 'Yggdrasil.' },
    { 'TURRIS', "Ra'Kaznar Turris." },
    { 'OUTER_RAKAZNAR', "Outer Ra'Kaznar." },
    { 'OUTER_RAKAZNAR_QQ_C7', "??? (C-7)." },
    { 'RAKAZNAR_INNER', "Ra'Kaznar Inner Court." },
    { 'ETCHED_ROCK', 'Etched Rock.' },
    { 'RIGOBERTINE', 'Rigobertine (J-7).', at = { { 257, 68.02, 10.70, -40.15 } } },
    { 'ERMINOLD', 'Erminold (J-10).', at = { { 257, 50.95, -90.94, -40.00 } } },
    { 'ELMRIC', 'Elmric (K-7).', at = { { 261, 355.70, 184.26, 0.54 } } },
    { 'KIPLIGG', 'Kipligg (G-7).', at = { { 256, -32.65, 22.65, -0.25 } } },
    { 'SAINENE', 'Sainene (N-7).', at = { { 258, 308.44, -68.80, -5.77 } } },
    { 'STOUT_WEIR', 'Stout Weir (D-8).' },
    { 'WATERWAYS_OVERLOOK_I6', 'Waterways Overlook (I-6).' },

    -- Wings of the Goddess

    { 'RAUSTIGNE', "Raustigne (I-7).", at = { { 80, 3.98, 44.46, -2.00 } } },
    { 'RHOLONT', "Rholont (E-7).", at = { { 80, -168.54, 55.48, -2.00 } } },
    { 'LOUXIARD', "Louxiard (G-7).", at = { { 80, -93.50, 49.36, -4.00 } } },
    { 'MAINCHELITE', "Mainchelite (I-9).", at = { { 80, -15.35, -30.37, 1.40 } } },
    { 'AMAURA', "Amaura (G-6).", at = { { 132, -468.39, 771.29, -2.93 }, { 230, -84.37, 91.15, -6.95 } } },
    { 'DAIGRAFFEAUX', "Daigraffeaux (I-11).", at = { { 80, -7.66, -89.21, 2.00 } } },
    { 'LION_SPRINGS_DOOR', "Lion Springs Tavern door (K-6)." },
    { 'ADELBRECHT', 'Adelbrecht (E-9).', at = { { 87, -325.77, -76.98, -12.60 } } },
    { 'ENGELHART', 'Engelhart (K-10).', at = { { 87, -80.08, -125.33, -4.42 } } },
    { 'PAGDAKO', 'Pagdako (H-9).', at = { { 87, -202.08, -93.93, -6.00 } } },
    { 'GENTLE_TIGER', 'Gentle Tiger (H-6).', at = { { 87, -203.93, 2.24, -10.00 } } },
    { 'BLATHERIX', 'Blatherix (F-8).', at = { { 87, -309.82, -42.79, -12.00 } } },
    { 'MIAH_RIYUH', 'Miah Riyuh (H-9).', at = { { 94, 5.32, 37.46, -1.00 } } },
    { 'DHEA_PRANDOLEH', 'Dhea Prandoleh (H-10).', at = { { 94, 3.17, 15.54, -1.00 } } },
    { 'VELDA_GALDA', 'Velda-Galda (K-9).', at = { { 94, 138.63, 61.66, -2.11 } } },
    { 'RODERICH', 'Roderich (E-11).', at = { { 88, -400.04, -90.44, 39.99 } } },
    { 'GEBHARDT', 'Gebhardt (I-6).', at = { { 88, 206.30, 669.12, -20.83 } } },
    { 'TURLOUGH', 'Turlough (G-7).', at = { { 244, -58.70, 103.55, 0.00 } } },
    { 'MAW_SAUROMUGUE', 'Cavernous Maw (J-10).' },
    { 'MAW_BATALLIA', 'Cavernous Maw (H-5).' },
    { 'MAW_ROLANBERRY', 'Cavernous Maw (H-6).' },
    { 'JUGNER_ELEGANT_FOOTPRINTS_I6', 'Elegant Footprints (I-6).' },
    { 'JUGNER_HUMUS_RICH_EARTH_E6', 'Humus-rich Earth (E-6).' },
    { 'BULWARK_GATE', 'Bulwark Gate (F-6).' },
    { 'UNDERPASS_HATCH', 'Underpass Hatch (J-9/K-9).' },
    { 'BEAUCEDINE_REGAL_PAWPRINTS_H10', 'Regal Pawprints (H-10).' },
    { 'BEAUCEDINE_REGAL_PAWPRINTS_H9', 'Regal Pawprints (H-9).' },
    { 'BEAUCEDINE_REGAL_PAWPRINTS_G9', 'Regal Pawprints (G-9).' },
    { 'BEAUCEDINE_REGAL_PAWPRINTS_H7', 'Regal Pawprints (H-7).' },
    { 'REGAL_PAWPRINTS', 'Regal Pawprints.' },
    { 'RALLY_RED', 'Rally Point: Red (F-8).' },
    { 'RALLY_GREEN', 'Rally Point: Green (G-9).' },
    { 'RALLY_BLUE', 'Rally Point: Blue (H-8).' },
    { 'SPELL_WORKED_SNOW', 'Spell-worked Snow.' },
    { 'EXCAVATED_SNOW', 'Excavated Snow.' },
    { 'PECULIAR_GLINT', 'Peculiar Glint (G-7).' },
    { 'WALK_ORNATE_DOOR', 'Ornate Door.' },
    { 'WALK_BLANK_TARGET', 'Blank Target.' },
    { 'VERIDICAL_CONFLUX_WOTG', 'Veridical Conflux (F-5).' },
    { 'WEATHERED_GRAVESTONE', 'Weathered Gravestone (I-10).' },
    { 'BLACK_TARGET_EAST_RONFAURE', 'Blank Target (H-7).' },
    { 'JUGNER_DAWNDROP', 'Blank Target (I-6).' },
    { 'LA_VAULE_DAWNDROP', 'Blank Target (K-9).' },
    { 'SAN_DORIA_DAWNDROP', "Blank Target (K-6)." },
    { 'BEAUCEDINE_DAWNDROP', 'Blank Target (H-9).' },
    { 'XARCABARD_DAWNDROP', 'Blank Target (F-8).' },
    { 'THRONE_ROOM_DAWNDROP', 'Blank Target.' },
    { 'WALK_DAWNDROP', 'Blank Target south of the conflux.' },
    { 'JUGNER_FOOTPRINT', '??? tree stump (I-6).' },
    { 'VUNKERL_QQ', '??? near the bridge (H-6).' },
    { 'VUNKERL_LEAFY_PATCH', 'Leafy Patch (F-5).' },
    { 'GRAUBERG_QQ', '??? (I-6).' },
    { 'COLLOSSAL_FOOTPRINT', 'Colossal Footprint (I-7).' },
    { 'ROCKY_PERCH', 'Rocky Perch (G-10).' },
    { 'COMPRESSED_SNOW', 'Compressed Snow (H-10).' },
    { 'FORBIDDING_PORTAL', 'Forbidding Portal (I-7).' },
    { 'ANIMAL_SPOOR', 'Animal Spoor (J-9).' },
    { 'WHEEL_RUT', 'Wheel Rut (I-9).' },
    { 'FRESH_SNOWMELT', 'Fresh Snowmelt (H-5).' },
    { 'ABANDONED_MINESHAFT', 'Abandoned Mineshaft.' },
    { 'SEALED_TARGET', 'Sealed Entrance.' },
    { 'METALLIC_HODGEPODGE', 'Metallic Hodgepodge (F-9).' },
    { 'SCRAPE_MARK', 'Scrape Mark (G-9).' },
    { 'DUNGEONS_DANCERS_EXPLOSIVE_WALL_HI9', 'explosive wall (H/I-9).' },
    { 'DUNGEONS_DANCERS_EXPLOSIVE_WALL_H8', 'explosive wall (H-8).' },
    { 'DUNGEONS_DANCERS_REAVER_MARK', 'glowing ??? left by Goblin Reaver.' },
    { 'DUNGEONS_DANCERS_EXPLOSIVE_WALL_I9', 'southeast explosive wall (I-9).' },
    { 'DUNGEONS_DANCERS_DEAD_END_J7', 'dead-end target (J-7).' },
    { 'DUNGEONS_DANCERS_GREEN_SWITCH_I7', 'green switch (H-7/I-7 area).' },
    { 'DUNGEONS_DANCERS_EXPLOSIVE_WALL_G89', 'explosive wall (G-8/9).' },
    { 'DUNGEONS_DANCERS_EXPLOSIVE_WALL_I9_MAP2', 'explosive wall (I-9).' },
    { 'DUNGEONS_DANCERS_EXIT_QQ', 'blue warp ??? exit.' },

    -- Abyssea

    { 'JOACHIM', 'Joachim (H-8).', at = { { 246, -52.84, -9.98, 0.00 } } },
    { 'RAGEMONT_LA_THEINE_D4', 'Ragemont (D-4).', npc = true },
    { 'NORRAH_KONSCHTAT_I12', 'Norrah (I-12).', npc = true },
    { 'KOCCHI_AROCCHI_TAHRONGI_H12', 'Kocchi-Arocchi (H-12).', npc = true },
    { 'MONIQUAURIE_JUGNER_J8', 'Moniquaurie (J-8).', npc = true },
    { 'KUCHI_EYJHANN_VALKURM_I9', 'Kuchi Eyjhann (I-9).', npc = true },
    { 'REINHARD_BUBURIMU_F7', 'Reinhard (F-7).', npc = true },
    { 'ORGIS_SOUTH_GUSTABERG_J10', 'Orgis (J-10).', npc = true },
    { 'RURUKAKA_NORTH_GUSTABERG_G6', 'Rurukaka (G-6).', npc = true },
    { 'ALBERIC_XARCABARD_H8', 'Alberic (H-8).', npc = true },
    { 'CAVERNOUS_MAW_LA_THEINE_E4', 'Cavernous Maw (E-4).' },
    { 'CAVERNOUS_MAW_KONSCHTAT_I12', 'Cavernous Maw (I-12).' },
    { 'CAVERNOUS_MAW_TAHRONGI_H12', 'Cavernous Maw (H-12).' },
    { 'CAVERNOUS_MAW_JUGNER_J8', 'Cavernous Maw (J-8).' },
    { 'CAVERNOUS_MAW_VALKURM_I9', 'Cavernous Maw (I-9).' },
    { 'CAVERNOUS_MAW_BUBURIMU_F7', 'Cavernous Maw (F-7).' },
    { 'CAVERNOUS_MAW_SOUTH_GUSTABERG_J10', 'Cavernous Maw (J-10).' },
    { 'CAVERNOUS_MAW_XARCABARD_H8', 'Cavernous Maw (H-8).' },
    { 'CAVERNOUS_MAW_NORTH_GUSTABERG_G6', 'Cavernous Maw (G-6).' },
    { 'LA_THEINE_STONE_CIRCLE_QQ_G6', '??? in the Stone Circle (G-6).' },
    { 'GILGAMESH_LA_THEINE_G6', 'Gilgamesh (G-6).' },
    { 'GILGAMESH_HALL_OF_GODS', 'Gilgamesh.' },
    { 'ESHANTARL_HALL_OF_GODS', "Esha'ntarl.", at = { { 9, 163.12, 339.08, -41.19 }, { 25, -155.28, -320.16, -31.98 }, { 31, 0.00, -93.54, -33.90 }, { 33, -439.06, 399.51, -19.10 }, { 184, 0.00, 10.00, 3.00 }, { 243, 0.00, 85.17, -5.00 } } },
    { 'ZUHAH_LEPAHNYU_PORT_JEUNO_J8', 'Zuah Lepahnyu (J-8).', at = { { 246, -0.74, 9.72, 0.00 } } },
    { 'TRANSCENDENTAL_RADIANCE_QUFIM_F7', 'Transcendental Radiance (F-7).' },
    { 'PRISHE_EMPYREAL_PARADOX', 'Prishe.', at = { { 6, -461.19, -247.87, 0.57 }, { 8, -5.17, 122.42, 3.39 }, { 9, -384.73, -399.28, -18.20 }, { 17, -108.00, 60.00, -24.00 }, { 19, -108.00, 60.00, -24.00 }, { 21, -108.00, 60.00, -24.00 }, { 23, 0.00, -358.60, -119.25 }, { 25, -529.22, 351.96, -29.53 }, { 25, -171.78, -322.72, -31.59 }, { 26, 0.00, 40.00, -23.50 }, { 28, 16.50, 4.30, 2.00 }, { 239, -101.85, 197.62, -12.00 }, { 243, -108.00, 60.00, -24.00 }, { 243, 0.82, 82.31, -5.00 }, { 244, -102.31, 89.02, -0.21 }, { 245, -102.31, 89.02, -0.21 }, { 255, 536.35, -591.34, -500.00 } } },

    -- Wings of the Goddess / Crystal War
    --
    -- WotG entries are kept separate where the same name appears
    -- in another context. The _WOTG suffix avoids ambiguous IDs.

    { 'THORBEN_WOTG', 'Thorben (J-10).', at = { { 84, 175.35, -419.24, 8.04 } } },
    { 'ERIK_WOTG', 'Erik (H-7).', at = { { 175, 258.64, 99.90, -33.25 } } },
    { 'ROMUALDO_WOTG', 'Romualdo (I-7).', at = { { 15, -121.50, 485.34, 48.07 }, { 84, 54.30, 141.06, -13.84 }, { 237, 135.03, -37.42, -18.48 } } },
    { 'NAIKO_PANEIKO_WOTG', 'Naiko-Paneiko (L-8).', at = { { 171, 294.03, -28.64, -33.44 }, { 238, -246.92, -308.06, -5.31 } } },
    { 'RAKULA_MOTAKULA_WOTG', 'Rakula-Motakula (G-9).', at = { { 91, -316.79, -118.72, -12.45 } } },
    { 'RODEUPANSAT_WOTG', 'Rodeupansat (J-7).', at = { { 171, 129.24, 25.93, -34.35 } } },
    { 'RANPI_MONPI_WOTG', 'Ranpi-Monpi (E-9).', at = { { 94, -115.45, 43.39, -2.00 }, { 238, -123.32, 63.21, -3.04 }, { 254, 794.71, 478.28, 31.83 } } },
    { 'ROHN_EHLBALNA_WOTG', 'Rohn Ehlbalna (G-9).', at = { { 94, -43.47, 46.50, -3.50 } } },
    { 'KOCCO_EHLLEK_WOTG', 'Kocco Ehllek (H-8).', at = { { 94, -41.47, -163.02, -1.12 } } },
    { 'QUU_BOKYE_WOTG', 'Quu Bokye.', at = { { 145, -161.49, 181.50, 17.14 } } },
    { 'ERLENE_WOTG', 'Erlene (J-8).', at = { { 175, 376.94, 17.91, -40.00 } } },
    { 'ULBRECHT_WOTG', 'Ulbrecht (J-8).', npc = true },
    { 'HEPTACHIOND_WOTG', 'Heptachiond (H-8).', at = { { 175, 256.20, 20.07, -32.00 } } },
    { 'ROTIH_MOALGHETT_WOTG', 'Rotih Moalghett (I-8).', at = { { 96, -64.81, 3.61, -75.58 } } },
    { 'SCARRED_SHARK_WOTG', 'Scarred Shark (G-5).', at = { { 87, -233.99, 67.64, -2.00 } } },
    { 'LEADAVOX_WOTG', 'Leadavox (J-6).', at = { { 83, 207.08, 315.46, -32.00 } } },
    { 'RED_AXE_WOTG', 'Red Axe (I-8).', at = { { 175, 304.63, 13.96, -27.50 } } },
    -- Wyatt: only Southern San d'Oria (S) (quest Seeing Spots). The one of Upper
    -- Jeuno is a cutscene-only actor in LandSandBoat, not an NPC to talk to.
    { 'WYATT_WOTG', 'Wyatt (L-6).', at = { { 80, 124.02, 84.17, 0.00 } } },
    { 'THIERRIDE_WOTG', 'Thierride (F-8).', at = { { 80, -124.54, 14.60, -2.00 }, { 232, -67.45, -28.79, -5.50 } } },
    { 'PATTNA_OTTNA_WOTG', 'Pattna-Ottna.', npc = true },
    { 'BERTENONT_WOTG', 'Bertenont (E-4).', at = { { 231, -165.45, 226.44, 0.00 } } },
    { 'KIPOPO_WOTG', 'Kipopo.', at = { { 94, 149.48, 243.84, -7.88 }, { 230, -191.05, 12.29, -1.15 }, { 230, 149.48, 243.84, -7.88 } } },
    { 'RACHEMACE_WOTG', 'Rachemace.', at = { { 96, -11.98, 219.39, 0.16 } } },
    { 'RIKKE_WOTG', 'Rikke (G-7).', at = { { 155, -90.12, 86.31, 0.60 } } },
    { 'RAKKE_WOTG', 'Rakke (G-10).', at = { { 155, -113.72, -149.88, 0.60 } } },
    { 'ROKKE_WOTG', 'Rokke (H-10).', at = { { 155, -30.04, -153.93, 0.60 } } },

    -- Existing WotG actors reused by Crystal War guides.

    { 'RAUSTIGNE_WOTG', "Raustigne (I-7)." },
    { 'RHOLONT_WOTG', "Rholont (E-7)." },
    { 'LOUXIARD_WOTG', "Louxiard (G-7)." },
    { 'MAINCHELITE_WOTG', "Mainchelite (I-9)." },
    { 'AMAURA_WOTG', "Amaura (G-6)." },
    { 'DAIGRAFFEAUX_WOTG', "Daigraffeaux (I-11)." },
    { 'ADELBRECHT_WOTG', 'Adelbrecht (E-9).' },
    { 'ENGELHART_WOTG', 'Engelhart (K-10).' },
    { 'PAGDAKO_WOTG', 'Pagdako (H-9).' },
    { 'GENTLE_TIGER_WOTG', 'Gentle Tiger (H-6).' },
    { 'BLATHERIX_WOTG', 'Blatherix (F-8).' },
    { 'MIAH_RIYUH_WOTG', 'Miah Riyuh (H-9).' },
    { 'DHEA_PRANDOLEH_WOTG', 'Dhea Prandoleh (H-10).' },
    { 'RODERICH_WOTG', 'Roderich (E-11).' },
    { 'GEBHARDT_WOTG', 'Gebhardt (I-6).' },
    { 'MONBERAUX_WOTG', 'Monberaux (G-10).' },

    -- Batallia Downs (S)

    { 'BATALLIA_S_CRYPT_DOOR', 'Crypt Door beside Thorben.' },
    { 'BATALLIA_S_SARCOPHAGUS_I9', 'Sarcophagus (I-9).' },
    { 'BATALLIA_S_GRAVESTONE_H8', 'Gravestone (H-8).' },
    { 'BATALLIA_S_BLANK_TARGET_ERIK', 'Blank Target beside Erik.' },

    -- Crawlers' Nest / Vunkerl

    { 'CRAWLERS_NEST_S_WINDOW_QQ', '??? on the back side of the boarded-up tower window.' },
    { 'VUNKERL_S_KIONITE_QQ', '??? (F-9).' },
    { 'VUNKERL_S_BEASTMAN_ENSIGN', 'Beastman Ensign (J-7).' },

    -- Windurst

    { 'WEST_SARUTABARUTA_S_STARFALL_HILLOCK_QQ', '??? at Starfall Hillock (I-6).' },
    { 'WINDURST_S_ACOLYTE_HOSTEL_DOOR', 'Door: Acolyte Hostel (K-5).' },
    { 'FORT_KARUGO_NARUGO_S_QQ_I9', '??? (I-9).' },
    { 'FORT_KARUGO_NARUGO_S_FIVESPIRES', 'Fivespires map.' },
    { 'CASTLE_OZTROJA_S_QQ_G8', '??? (G-8).' },
    { 'WINDURST_S_RHINOSTERY_DOOR', 'Southern Rhinostery door (J-9).' },
    { 'WINDURST_S_OPTISTERY_DOOR', 'Optistery door.' },
    { 'WINDURST_S_LIBRARY_BOOK', 'Library Book.' },

    -- Bastok

    { 'NORTH_GUSTABERG_S_BARRICADE_E7', 'Barricade (E-7).' },
    { 'NORTH_GUSTABERG_S_MONUMENT_J7', 'Monument on Zegham Hill (J-7).' },
    { 'NORTH_GUSTABERG_S_STONEHOUSED_ADIT_E9', 'Stonehoused Adit (E-9).' },
    { 'PASHHOW_MARSHLANDS_S_CORRODED_DOOR_F5', 'Corroded Door (F-5).' },
    { 'VUNKERL_INLET_S_QQ_F6', '??? at Vunkerl Inlet (S) (F-6).' },
    { 'BEAUCEDINE_GLACIER_S_HOARFANG_F10', 'Hoarfang (F-10).' },
    { 'CASTLE_ZVAHL_KEEP_S_DISPLACED_BLOCK', 'Displaced Block.' },

    -- San d'Oria

    { 'JUGNER_FOREST_S_FOOTPRINT_I6', '??? tree stump (I-6).' },
    { 'JUGNER_FOREST_S_TOPPLED_CRESSET_H10', '??? (H-10).' },
    { 'VUNKERL_INLET_S_QQ_H6', '??? near the bridge (H-6).' },
    { 'VUNKERL_INLET_S_LEAFY_PATCH_F5', 'Leafy Patch (F-5).' },
    { 'EAST_RONFAURE_S_LOGGING_H8', 'Logging point (H-8).' },
    { 'EAST_RONFAURE_S_LOGGING_I8', 'Logging point (I-8).' },
    { 'EAST_RONFAURE_S_LOGGING_J7', 'Logging point (J-7).' },
    { 'JUGNER_FOREST_S_FELLED_TREES_G7', 'Felled Trees (G-7).' },
    { 'VUNKERL_INLET_S_TOPPLED_CRESSET_I8', 'Toppled Cresset (I-8).' },
    { 'VUNKERL_INLET_S_TOPPLED_CRESSET_F9', 'Toppled Cresset (F-9/F-8).' },
    { 'VUNKERL_INLET_S_UNDERBRUSH_F13', 'Underbrush (F-13).' },
    { 'PASHHOW_MARSHLANDS_S_SHIMMERING_PONDWEED_G6', 'Shimmering Pondweed (G-6).' },
    { 'SOUTHERN_SAN_DORIA_S_HOUSE_DOOR_M8', "Door: House (M-8)." },
    { 'PORT_SAN_DORIA_RUSTY_ANCHOR_PUB_G7', 'Rusty Anchor Pub (G-7).' },
    { 'TANNERS_GUILD_S', "Tanners' Guild." },
    { 'NORTHERN_SAN_DORIA_CATHEDRAL_M7', 'Cathedral (M-7).' },
    { 'BOSHEAN_WOTG_FEY_BLOSSOMS_F5', 'Fey Blossoms (F-5).' },

    -- Xarcabard / Castle ZvaHl

    { 'XARCABARD_S_ANIMAL_SPOOR_J9', 'Animal Spoor (J-9).' },
    { 'XARCABARD_S_WHEEL_RUT_I9', 'Wheel Rut (I-9).' },
    { 'XARCABARD_S_FORBIDDING_PORTAL_I7', 'Forbidding Portal (I-7).' },
    { 'BATALLIA_DOWNS_S_FRESH_SNOWMELT_H5', 'Fresh Snowmelt (H-5).' },
    { 'XARCABARD_S_BACKFILLED_PIT_F8', 'Backfilled Pit (F-8).' },
    { 'XARCABARD_S_COMPACT_FOOTPRINT_H8', 'Compact Footprint (H-8).' },
    { 'XARCABARD_S_SUNKEN_FOOTPRINT_H6_H7', 'Sunken Footprint (H-6/H-7).' },
    { 'BEAUCEDINE_GLACIER_S_COLOSSAL_FOOTPRINT_I7', 'Colossal Footprint (I-7).' },
    { 'BEAUCEDINE_GLACIER_S_ROCKY_PERCH_G10', 'Rocky Perch (G-10).' },
    { 'BEAUCEDINE_GLACIER_S_COMPRESSED_SNOW_H10', 'Compressed Snow (H-10).' },
    { 'BEAUCEDINE_GLACIER_S_CHARRED_FIREWOOD', 'Charred Firewood.' },
    { 'CASTLE_ZVAHL_BAILEYS_S_QQ_G9', '??? in the southwest room (G-9).' },
    { 'CASTLE_ZVAHL_KEEP_S_QQ_G9', '??? in the southwest room (G-9).' },
    { 'CASTLE_ZVAHL_THRONE_ROOM_DOOR_S', 'Throne Room door.' },

    -- Memory / Her Memories

    { 'HER_MEMORIES_WEATHERED_GRAVESTONE_WOTG', 'Weathered Gravestone (I-10).' },
    { 'HER_MEMORIES_TINY_FRAGMENT_WOTG', 'Tiny Memory Fragment.' },
    { 'HER_MEMORIES_LARGE_FRAGMENT_WOTG', 'Large Memory Fragment.' },

    -- Battlefield / instance objects

    { 'GHOYUS_REVERIE_WOODEN_CRATES_H9', 'Wooden Crates (H-9).' },
    { 'BULWARK_GATE_WOTG', 'Bulwark Gate (F-6).' },
    { 'UNDERPASS_HATCH_WOTG', 'Underpass Hatch (J-9/K-9).' },
    { 'BEASTMAN_ENSIGN_WOTG', 'Beastman Ensign (J-7).' },
    { 'THRONE_ROOM_DOOR_WOTG', 'Throne Room door.' },

    -- ============================================================
    -- PEOPLE OF THE QUESTS, by the zone where they stand
    -- The steps of the quests name them in plain text, so no guide uses these IDs yet.
    -- ============================================================

    -- Aht Urhgan Whitegate (50)
    { 'ABQUHBAH', 'Abquhbah.', at = { { 50, 35.52, -58.24, -6.60 } } },
    { 'AHAADAH', 'Ahaadah.', at = { { 50, -70.24, 105.25, -6.00 } } },
    { 'AHKK_JHARCHAM', 'Ahkk Jharcham.', at = { { 50, 0.14, -76.33, 0.00 } } },
    { 'ALCANDER', 'Alcander.', at = { { 50, -68.33, 98.60, -6.50 } } },
    { 'BALAJAHA', 'Balajaha.', at = { { 50, 67.04, -129.08, -6.50 } } },
    { 'BALAKAF', 'Balakaf.', at = { { 50, 25.50, 126.48, -6.00 } } },
    { 'BHOY_YHUPPLO', 'Bhoy Yhupplo.', at = { { 50, 127.47, -30.42, 1.16 } } },
    { 'DABHUH', 'Dabhuh.', at = { { 50, 97.94, -91.53, 0.00 } } },
    { 'DHIMA_POLEVHIA', 'Dhima Polevhia.', at = { { 50, 67.80, 26.32, -6.00 } } },
    { 'DKHAAYA', 'Dkhaaya.', at = { { 50, -73.21, -5.84, 0.00 } } },
    { 'EKHU_PESSHYADHA', 'Ekhu Pesshyadha.', at = { { 50, -13.04, 103.42, 2.00 } } },
    { 'EUNHEEM', 'Eunheem.', at = { { 50, -56.45, -3.24, 0.00 } } },
    { 'FAMAD', 'Famad.', at = { { 50, 134.10, -43.76, 1.16 } } },
    -- LSB: removed cutscene_only entries (zones 51).
    { 'FARI_WARI', 'Fari-Wari.', at = { { 50, 80.45, -137.71, -6.00 }, { 61, 80.45, -137.71, -6.00 } } },
    { 'FOCHACHA', 'Fochacha.', at = { { 50, 2.90, -10.78, 0.00 } } },
    { 'GHATSAD', 'Ghatsad.', at = { { 50, 34.33, 57.51, -7.80 } } },
    { 'GOWAM', 'Gowam.', at = { { 50, 150.01, -2.30, -2.20 }, { 51, -219.95, 82.09, -11.54 }, { 54, 448.73, 126.38, -7.25 }, { 57, 24.19, 193.66, -0.46 }, { 198, 24.19, 193.66, -0.46 } } },
    { 'HADAHDA', 'Hadahda.', at = { { 50, -112.03, -66.11, -6.00 } } },
    { 'HAGAKOFF', 'Hagakoff.', at = { { 50, 82.65, -73.98, 0.00 } } },
    { 'HAJAOM', 'Hajaom.', at = { { 50, 62.03, -67.75, 0.00 } } },
    { 'IRUKI_WARAKI', 'Iruki-Waraki.', at = { { 50, 101.33, -29.04, -6.00 }, { 235, -119.96, -8.48, 0.00 } } },
    { 'ISDEBAAQ', 'Isdebaaq.', at = { { 50, 127.56, -43.85, 1.16 } } },
    { 'KUBHE_IJYUHLA', 'Kubhe Ijyuhla.', at = { { 50, 23.26, 21.53, 0.00 } } },
    { 'LAGEEGEE', 'Lageegee.', at = { { 50, 120.81, -30.43, 1.16 } } },
    { 'LATHUYA', 'Lathuya.', at = { { 50, -95.08, 31.64, -6.00 } } },
    { 'MAFWAHB', 'Mafwahb.', at = { { 50, 151.24, -3.15, -2.20 }, { 51, 151.24, -3.15, -2.20 } } },
    { 'MATHLOUQ', 'Mathlouq.', at = { { 50, -92.89, 129.28, -6.00 } } },
    { 'MAUDAAL', 'Maudaal.', at = { { 50, -147.20, -3.12, 1.80 } } },
    { 'MHASBAF', 'Mhasbaf.', at = { { 50, 54.70, 11.39, -6.00 } } },
    { 'MILAZAHN', 'Milazahn.', at = { { 50, -56.49, 2.16, 0.00 } } },
    { 'MISHHAR', 'Mishhar.', at = { { 50, -12.20, 29.37, -6.00 } } },
    { 'MUNAHDA', 'Munahda.', at = { { 50, -61.52, 65.42, 0.00 } } },
    { 'NADEE_PERIYAHA', 'Nadee Periyaha.', at = { { 50, -10.80, -1.20, 0.00 } } },
    { 'NADEEY', 'Nadeey.', at = { { 50, 80.03, 55.07, -0.33 } } },
    { 'NAFIWAA', 'Nafiwaa.', at = { { 50, -74.35, 126.58, -6.00 } } },
    { 'NASHMEIRA', 'Nashmeira.', at = { { 50, -0.03, 54.68, -2.41 } } },
    { 'QULTADA', 'Qultada.', at = { { 50, 145.07, 13.26, -2.00 }, { 50, 154.65, 19.71, -17.02 }, { 51, -198.02, 91.66, -10.00 }, { 54, -2.49, 26.00, -34.00 }, { 54, 473.99, 110.96, -7.00 }, { 57, 8.15, 171.15, -0.44 }, { 57, 18.85, 176.99, -0.45 } } },
    -- LSB: removed cutscene_only entries (zones 50).
    { 'QUTIBA', 'Qutiba.', at = { { 50, 92.34, -129.98, -6.50 } } },
    -- LSB: removed cutscene_only entries (zones 50, 51).
    { 'RATIHB', 'Ratihb.', at = { { 50, 75.22, -137.20, -6.00 } } },
    { 'RUBAHAH', 'Rubahah.', at = { { 50, -96.75, -14.70, 0.00 } } },
    { 'SALIYAHF', 'Saliyahf.', at = { { 50, -59.92, 64.86, 0.00 } } },
    { 'SORROWFUL_SAGE', 'Sorrowful Sage.', at = { { 50, 133.50, -30.40, 1.16 } } },
    { 'TATEEYA', 'Tateeya.', at = { { 50, 37.24, 43.05, -7.20 } } },
    { 'TEHF_KIMASNAHYA', 'Tehf Kimasnahya.', at = { { 50, -89.90, 6.20, 0.00 } } },
    { 'TINGA_MATONGA', 'Tinga-Matonga.', at = { { 50, -67.63, 98.45, -6.50 } } },
    { 'TOHKA_TELPOSKHA', 'Tohka Telposkha.', at = { { 50, 22.11, 22.76, 0.00 } } },
    { 'ULAMAAL', 'Ulamaal.', at = { { 50, 93.51, -128.53, -6.50 } } },
    { 'WAOUD', 'Waoud.', at = { { 50, 65.62, -78.22, -6.00 } } },
    { 'WAZYIH', 'Wazyih.', at = { { 50, -94.01, -93.45, -6.00 } } },
    { 'YADHIWA', 'Yadhiwa.', at = { { 50, 68.64, -129.09, -6.50 }, { 53, 11.00, -33.59, 0.00 }, { 54, 308.72, 166.34, -3.27 } } },
    { 'YAHSRA', 'Yahsra.', at = { { 50, 120.97, -44.00, 1.16 } } },
    { 'YAZQUHL', 'Yazquhl.', at = { { 50, 85.53, -124.56, -6.00 }, { 51, -220.41, 84.27, -11.61 }, { 54, 1.18, 25.69, -34.00 }, { 57, 19.98, 193.77, -0.53 }, { 198, 245.51, -141.87, 19.92 } } },
    { 'ZABAHF', 'Zabahf.', at = { { 50, -90.07, 10.14, 0.00 } } },

    -- Al Zahbi (48)
    { 'GADALAR', 'Gadalar.', at = { { 48, -105.98, 39.69, -6.00 } } },
    { 'GAWEESH', 'Gaweesh.', at = { { 48, -64.54, 37.93, -7.00 } } },
    { 'KAHAH_HOBICHAI', 'Kahah Hobichai.', at = { { 48, 53.72, 55.48, 0.00 } } },
    { 'MEGOMAK', 'Megomak.', at = { { 48, -105.54, 75.46, 2.00 } } },
    { 'MIHLI_ALIAPOH', 'Mihli Aliapoh.', at = { { 48, -22.61, 78.91, -6.00 } } },
    { 'NAJELITH', 'Najelith.', at = { { 48, -64.53, 39.37, -7.00 } } },
    { 'RUGHADJEEN', 'Rughadjeen.', at = { { 48, -74.15, 70.66, -6.00 } } },
    { 'SULDIRAN', 'Suldiran.', at = { { 48, 41.66, -42.53, -6.00 }, { 62, -60.05, 250.14, 8.89 } } },
    { 'TALHAAL', 'Talhaal.', at = { { 48, -35.90, 107.16, -6.00 } } },
    { 'ZAZARG', 'Zazarg.', at = { { 48, -41.67, 104.45, -7.00 }, { 87, -202.95, 78.56, -5.02 }, { 253, -241.73, 237.77, -176.00 } } },

    -- Altar Room (152)
    { 'HOOKNOX', 'Hooknox.', at = { { 152, -265.25, -102.55, 12.69 } } },

    -- Bastok Markets (235)
    { 'ANGELICA', 'Angelica.', at = { { 235, -64.62, -8.85, -9.25 }, { 238, -64.62, -8.85, -9.25 } } },
    { 'AQUILLINA', 'Aquillina.', at = { { 235, -98.88, -79.00, -4.81 } } },
    { 'ARAWN', 'Arawn.', at = { { 235, -121.49, -123.92, -4.00 } } },
    { 'ARDEA', 'Ardea.', at = { { 235, -197.96, -69.03, -6.00 }, { 253, -215.67, -496.01, -40.43 } } },
    { 'CARMELIDE', 'Carmelide.', at = { { 235, -151.69, -69.64, -4.82 } } },
    { 'CLEADES', 'Cleades.', at = { { 235, -361.91, -169.13, -10.02 } } },
    { 'DEGENHARD', 'Degenhard.', at = { { 235, -173.97, -136.31, 2.00 } } },
    { 'ENU', 'Enu.', at = { { 218, -782.45, -608.20, 5.00 }, { 235, -253.67, -92.33, -12.00 } } },
    { 'FOSS', 'Foss.', at = { { 235, -282.65, -36.73, -12.00 } } },
    { 'FOUDEEL', 'Foudeel.', at = { { 235, -254.00, -72.37, -12.02 } } },
    { 'GWILL', 'Gwill.', at = { { 235, -317.83, -177.38, -15.95 } } },
    { 'HARMODIOS', 'Harmodios.', at = { { 235, -79.93, -135.11, -4.82 } } },
    { 'HORATIUS', 'Horatius.', at = { { 235, -158.39, -117.06, -4.84 } } },
    { 'IGSLI', 'Igsli.', at = { { 235, -338.60, -176.42, -10.00 } } },
    { 'ISAKOTH', 'Isakoth.', at = { { 235, -343.40, -171.54, -10.00 } } },
    { 'MALENE', 'Malene.', at = { { 218, -842.88, -605.11, -8.22 }, { 235, -173.80, 63.64, -4.84 } } },
    -- LSB: removed cutscene_only entries (zones 237).
    { 'MICHEA', 'Michea.', at = { { 235, -297.60, -157.07, -15.95 } } },
    -- LSB: only Bastok Markets (235) is interactive; Bastok Mines (234) and Lower Jeuno (245) are cutscene_only.
    { 'NBU_LATTEH', 'Nbu Latteh.', at = { { 235, -114.78, -113.30, -4.00 } } },
    { 'OFFA', 'Offa.', at = { { 15, 121.81, -845.10, -73.69 }, { 87, -290.53, -144.12, -15.85 }, { 235, -281.63, -140.61, -15.97 } } },
    { 'PAVEL', 'Pavel.', at = { { 235, -349.80, -181.30, -10.00 } } },
    { 'RAGHD', 'Raghd.', at = { { 235, -149.20, -74.94, -4.82 } } },
    { 'REET', 'Reet.', at = { { 235, -237.97, -41.43, -12.00 } } },
    { 'REINBERTA', 'Reinberta.', at = { { 235, -190.60, -59.43, -6.81 } } },
    -- LSB: removed cutscene_only entries (zones 237).
    { 'SALIMAH', 'Salimah.', at = { { 235, -31.69, -73.28, -6.82 } } },
    { 'SHAMARHAAN', 'Shamarhaan.', at = { { 235, -285.38, -84.74, -12.02 }, { 235, -120.44, -11.19, 0.00 } } },
    { 'TEERTH', 'Teerth.', at = { { 235, -205.19, -56.51, -6.81 } } },
    { 'UMBERTO', 'Umberto.', at = { { 235, -56.90, -134.27, -4.00 }, { 238, -56.90, -134.27, -4.00 } } },
    { 'VALKENG', 'Valkeng.', at = { { 235, -285.43, -85.61, -12.02 } } },
    { 'VISALA', 'Visala.', at = { { 235, -202.00, -56.82, -6.81 } } },
    { 'WAHBOUD', 'Wahboud.', at = { { 235, -252.81, -73.07, -12.02 } } },
    { 'ZACC', 'Zacc.', at = { { 218, -783.89, -608.42, 5.00 }, { 235, -255.71, -91.38, -12.00 } } },
    { 'ZON_FOBUN', 'Zon-Fobun.', at = { { 235, -240.97, 63.98, -2.00 } } },

    -- Bastok Mines (234)
    { 'ARVA', 'Arva.', at = { { 234, -40.21, -8.11, 0.00 } } },
    { 'BABENN', 'Babenn.', at = { { 234, 73.46, 34.72, -0.05 } } },
    { 'BLACK_MUD', 'Black Mud.', at = { { 234, 59.71, -1.09, 7.00 } } },
    { 'DEADLY_SPIDER', 'Deadly Spider.', at = { { 234, -57.60, -55.94, -8.00 }, { 254, -516.62, -775.05, 25.95 } } },
    -- LSB: removed cutscene_only entries (zones 237).
    { 'DEIDOGG', 'Deidogg.', at = { { 234, -13.89, 25.68, 7.00 } } },
    { 'DETZO', 'Detzo.', at = { { 234, 5.37, 9.89, 7.00 } } },
    { 'ECHO_HAWK', 'Echo Hawk.', at = { { 15, 118.94, -820.76, -71.17 }, { 234, -0.96, -15.57, 7.00 } } },
    { 'ELKI', 'Elki.', at = { { 234, -17.09, 52.74, -0.05 } } },
    { 'EULAPHE', 'Eulaphe.', at = { { 234, 38.98, -108.63, 0.75 } } },
    { 'GERBAUM', 'Gerbaum.', at = { { 234, -119.90, -74.65, -3.49 } } },
    { 'GORAOW', 'Goraow.', at = { { 216, 40.97, 635.57, -24.04 }, { 234, 38.40, 14.10, 0.00 } } },
    { 'GRISELDA', 'Griselda.', at = { { 234, -25.75, 52.36, -0.04 } } },
    { 'MAYMUNAH', 'Maymunah.', at = { { 234, 108.74, -3.13, 6.02 } } },
    { 'ODOBA', 'Odoba.', at = { { 234, 108.47, 1.09, 6.02 } } },
    { 'PARRAGGOH', 'Parraggoh.', at = { { 234, -14.47, 55.07, 7.00 } } },
    -- LSB: removed cutscene_only entries (zones 237).
    { 'PAVVKE', 'Pavvke.', at = { { 234, 16.59, -14.84, 6.99 } } },
    { 'PHARA', 'Phara.', at = { { 234, 75.12, -81.44, 0.00 } } },
    { 'QUELLE', 'Quelle.', at = { { 234, 34.00, -108.62, 0.75 } } },
    { 'RASHID', 'Rashid.', at = { { 234, -8.44, -123.58, -1.00 } } },
    { 'RAVORARA', 'Ravorara.', at = { { 234, -151.06, -7.24, -6.00 }, { 236, -151.06, -7.24, -6.00 } } },
    { 'ROH_LATTEH', 'Roh Latteh.', at = { { 234, -11.82, -9.25, 7.00 } } },
    { 'SELLISTE', 'Selliste.', at = { { 234, 83.81, -6.87, 7.00 } } },
    { 'TAMI', 'Tami.', at = { { 234, 62.62, -68.22, 0.00 } } },
    -- LSB: removed cutscene_only entries (zones 234).
    { 'TITUS', 'Titus.', at = { { 218, -335.14, -614.15, -1.52 }, { 234, 127.36, -8.80, 2.02 } } },
    { 'VAGHRON', 'Vaghron.', at = { { 234, -39.16, -92.15, 0.00 } } },
    { 'VIRNAGE', 'Virnage.', at = { { 234, 1.55, 50.05, -0.04 } } },
    { 'WAHID', 'Wahid.', at = { { 87, -141.76, -86.37, -4.00 }, { 234, 26.30, -66.40, 0.00 } } },

    -- Beadeaux (147)
    { 'GEFHU_YAGUDOEYE', "Ge'Fhu Yagudoeye.", at = { { 147, -91.35, -127.83, -3.25 } } },

    -- Beaucedine Glacier (111)
    { 'ILDY_GOLDY', 'Ildy-Goldy.', at = { { 111, 103.01, 134.26, -20.25 }, { 123, 403.55, 249.28, 21.47 }, { 201, 43.73, -43.38, 7.50 }, { 202, 43.73, -43.38, 7.50 }, { 209, 43.73, -43.38, 7.50 }, { 236, 43.73, -43.38, 7.50 }, { 238, 17.49, -198.55, -9.75 }, { 239, 43.73, -43.38, 7.50 }, { 250, 28.77, -171.42, -11.50 }, { 252, 93.72, -17.49, -7.09 } } },
    { 'TORINO_SAMARINO', 'Torino-Samarino.', at = { { 111, 106.09, 142.19, -20.25 } } },

    -- Bibiki Bay (4)
    { 'SANCTIA', 'Sanctia.', at = { { 4, -622.20, -622.38, -0.55 }, { 24, 427.26, -23.10, -1.80 }, { 30, 163.30, -875.89, 96.30 }, { 237, -18.04, -19.38, -10.00 } } },
    { 'SHIKAREE_X', 'Shikaree X.', at = { { 4, 127.55, 871.80, -44.86 }, { 6, -181.09, -30.45, -118.42 }, { 8, -4.90, 128.41, 3.52 }, { 26, -4.90, 128.41, 3.52 }, { 27, -4.90, 128.41, 3.52 }, { 231, 123.78, 116.85, 6.50 } } },

    -- Bostaunieux Oubliette (167)
    { 'NOVALMAUGE', 'Novalmauge.', at = { { 167, 30.43, 19.84, -24.02 } } },

    -- Buburimu Peninsula (118)
    { 'FIVE_OF_SPADES', 'Five of Spades.', at = { { 118, -478.10, 47.39, -32.12 } } },

    -- Carpenters' Landing (2)
    { 'ANGUENET', 'Anguenet.', at = { { 2, 214.67, -527.56, -2.01 } } },

    -- Chateau d'Oraguille (233)
    -- LSB: removed cutscene_only entries (zones 233).
    { 'CURILLA', 'Curilla.', at = { { 132, -467.30, 770.16, -3.31 }, { 233, 29.15, -0.91, 0.00 } } },

    -- Crawlers' Nest (197)
    { 'OLAVIA', 'Olavia.', at = { { 197, 379.64, -0.53, -32.05 }, { 253, 278.58, -299.11, 15.15 } } },

    -- Dangruf Wadi (191)
    { 'KEN', 'Ken.', at = { { 191, -11.57, -1.20, -0.19 }, { 218, -310.66, -162.75, -1.29 }, { 235, -340.86, -149.01, -10.00 } } },
    { 'MARIN', 'Marin.', at = { { 191, -19.70, -6.33, -0.17 }, { 235, -340.06, -148.18, -10.00 } } },

    -- East Ronfaure (101)
    { 'ANDELAIN', 'Andelain.', at = { { 101, 664.23, -539.41, -11.85 } } },

    -- East Sarutabaruta (116)
    { 'ORLAINE', 'Orlaine.', at = { { 116, -116.30, -520.38, -4.00 }, { 241, 136.11, -131.87, -5.25 } } },

    -- Eastern Adoulin (257)
    { 'OSCAIRN', 'Oscairn.', at = { { 257, -80.21, 30.72, -0.15 } } },

    -- Eastern Altepa Desert (114)
    { 'LOKPIX', 'Lokpix.', at = { { 114, -55.50, 224.15, 3.95 } } },

    -- Fei'Yin (204)
    -- LSB: removed cutscene_only entries (zones 70, 230, 231, 232, 233).
    { 'PIEUJE', 'Pieuje.', at = { { 204, -177.97, -214.78, -27.12 } } },

    -- Feretory (285)
    { 'TEYRNON', 'Teyrnon.', at = { { 285, -354.00, -470.00, -3.11 } } },

    -- Garlaige Citadel (200)
    { 'MASHIRA', 'Mashira.', at = { { 200, 142.97, 139.10, -6.00 } } },
    { 'WANZO_UNZOZO', 'Wanzo-Unzozo.', at = { { 200, -379.42, 383.31, -9.75 }, { 253, 119.39, 540.69, -123.97 } } },

    -- Ghelsba Outpost (140)
    { 'TRION', 'Trion.', at = { { 140, -160.29, 91.79, -10.00 }, { 230, -87.85, -31.98, 2.00 }, { 230, -81.64, -25.80, 2.00 }, { 231, -3.05, -21.40, 0.00 }, { 232, -110.52, -134.83, -8.50 }, { 233, -38.00, 88.31, -3.75 }, { 233, -16.34, -0.83, 0.00 }, { 253, -193.04, -496.76, -39.43 } } },

    -- Gusgen Mines (196)
    { 'DEGGA', 'Degga.', at = { { 196, 40.22, -257.83, -68.11 } } },

    -- Heavens Tower (242)
    { 'CHUMIMI', 'Chumimi.', at = { { 218, -293.33, 56.34, -5.06 }, { 242, 0.00, 20.00, 30.75 } } },

    -- Ilrusi Atoll (55)
    { 'RAUBAHN', 'Raubahn.', at = { { 55, 156.25, -583.25, -7.00 } } },

    -- Inner Horutoto Ruins (192)
    { 'BOPA_GRESO', 'Bopa Greso.', at = { { 45, 202.52, -313.64, -8.63 }, { 192, -27.64, 17.51, -0.09 }, { 241, 59.77, 216.77, -5.25 } } },
    { 'CHA_LEBAGTA', 'Cha Lebagta.', at = { { 45, 204.12, -315.13, -8.67 }, { 192, -25.40, 21.62, -0.10 }, { 241, 58.38, 216.67, -5.25 } } },

    -- Jugner Forest (104)
    { 'ALEXIUS', 'Alexius.', at = { { 104, 99.91, 385.98, 5.40 } } },
    { 'SEMIH_LAFIHNA', 'Semih Lafihna.', at = { { 104, -18.62, 318.10, 0.93 }, { 112, -256.81, -168.17, -17.80 }, { 146, -139.06, -211.57, 55.73 }, { 170, -59.00, -3.69, 12.51 }, { 194, -455.53, 620.00, 0.00 }, { 239, -17.37, 248.69, -12.04 }, { 240, -153.76, 185.57, -7.10 }, { 241, 102.01, 105.43, -4.25 }, { 242, -9.16, 28.33, 0.00 }, { 249, -55.11, 31.93, -16.00 } } },

    -- Kazham (250)
    { 'DODMOS', 'Dodmos.', at = { { 250, 102.65, -97.66, -14.00 } } },
    { 'ETTEH_SULAEJ', 'Etteh Sulaej.', at = { { 250, 93.98, -110.82, -14.50 } } },
    { 'GATIH_MIJURABI', 'Gatih Mijurabi.', at = { { 250, 58.25, -49.08, -12.09 } } },
    { 'GHEMI_SINTERILO', 'Ghemi Sinterilo.', at = { { 250, -21.33, -2.32, -4.00 } } },
    { 'HARI_PAKHROIB', 'Hari Pakhroib.', at = { { 250, 55.97, -176.72, -12.00 } } },
    { 'HILDEGARD', 'Hildegard.', at = { { 250, -64.97, -82.61, -10.00 } } },
    { 'LULUPP', 'Lulupp.', at = { { 250, -26.57, -3.54, -2.50 } } },
    -- LSB: removed cutscene_only entries (zones 250).
    { 'MAGRIFFON', 'Magriffon.', at = { { 250, 60.60, -33.91, -12.00 }, { 253, -196.09, -516.58, -40.01 } } },
    { 'MHEBI_JUHBILY', 'Mhebi Juhbily.', at = { { 250, 40.06, -161.23, -11.00 } } },
    { 'NEY_HIPARUJAH', 'Ney Hiparujah.', at = { { 250, 55.22, -168.35, -12.10 } }, plain = true },
    { 'RAUTEINOT', 'Rauteinot.', at = { { 250, -39.90, -89.69, -10.00 } } },
    -- LSB: removed cutscene_only entries (zones 238).
    { 'RONTA_ONTA', 'Ronta-Onta.', at = { { 218, -220.09, 116.25, -7.48 }, { 250, 100.37, -97.68, -14.00 } } },
    { 'SOUN_ABRALAH', 'Soun Abralah.', at = { { 250, 32.76, -99.52, -8.50 } } },
    { 'VAH_KESHURA', 'Vah Keshura.', at = { { 250, 28.00, -105.77, -8.50 } } },

    -- La Theine Plateau (102)
    { 'FAURBELLANT', 'Faurbellant.', at = { { 102, 481.31, -89.91, 24.00 } } },
    { 'NARVECAINT', 'Narvecaint.', at = { { 102, -261.94, 127.61, 23.14 } } },
    { 'SNEAKING_TIGER', 'Sneaking Tiger.', at = { { 102, -76.50, -422.17, 55.64 }, { 248, 61.89, 9.62, -15.32 } } },

    -- Leafallia (281)
    { 'SOUPOX', 'Soupox.', at = { { 281, 4.36, 4.15, -0.41 } } },

    -- Lower Jeuno (245)
    { 'BKI_TBUJHJA', 'Bki Tbujhja.', at = { { 245, -23.39, -57.75, -0.10 } } },
    { 'DOMENIC', 'Domenic.', at = { { 245, 32.78, -15.28, -0.10 } } },
    { 'FAURSEL', 'Faursel.', at = { { 245, 37.98, -45.21, 4.12 } } },
    { 'HARNEK', 'Harnek.', at = { { 245, 45.56, -19.55, -0.10 } } },
    { 'KUAH_DAKONSA', 'Kuah Dakonsa.', at = { { 245, -42.73, -65.88, 0.00 } } },
    { 'MENDI', 'Mendi.', at = { { 245, -55.73, -67.89, 6.00 } }, plain = true },
    -- LSB: removed cutscene_only entries (zones 103).
    { 'MERTAIRE', 'Mertaire.', at = { { 245, -17.20, -60.07, -0.10 } } },
    { 'MILADI_NILDI', 'Miladi-Nildi.', at = { { 245, 39.90, 77.19, -5.00 } } },
    { 'RUSLAN', 'Ruslan.', at = { { 245, -19.29, -56.65, -0.10 } } },
    { 'YIN_POCANAKHU', 'Yin Pocanakhu.', at = { { 245, 35.26, -46.08, 4.12 } } },

    -- Lufaise Meadows (24)
    { 'CHEMIOUE', 'Chemioue.', at = { { 24, -221.34, 309.83, -14.71 }, { 26, -3.82, 26.58, -22.84 }, { 26, 82.04, 67.64, -33.96 }, { 28, 19.40, 15.53, 2.00 }, { 32, 82.04, 67.64, -33.96 }, { 218, -283.67, 21.61, -6.69 } } },
    { 'TRAVONCE', 'Travonce.', at = { { 24, -397.88, -220.87, -0.31 }, { 26, -89.07, -0.03, -13.37 } } },

    -- Mamool Ja Training Grounds (66)
    { 'BRUJEEL', 'Brujeel.', at = { { 66, 183.87, -583.25, 0.68 } } },

    -- Maze of Shakhrami (198)
    { 'AHKO_MHALIJIKHARI', 'Ahko Mhalijikhari.', at = { { 198, -344.62, -166.23, -11.23 } } },

    -- Metalworks (237)
    { 'BALDRIC', 'Baldric.', at = { { 237, -50.86, -31.14, 2.78 }, { 253, 319.46, 504.62, -100.27 } } },
    { 'DARHA', 'Darha.', at = { { 237, -77.92, 21.20, 2.00 } } },
    { 'ELAYNE', 'Elayne.', at = { { 237, -36.41, -1.47, 8.00 } } },
    { 'FERGHUS', 'Ferghus.', at = { { 216, -106.64, 100.41, -30.19 }, { 237, -23.09, -27.16, -10.00 } } },
    { 'HELMUT', 'Helmut.', at = { { 237, -70.33, -5.14, 2.00 } } },
    { 'HIGH_BEAR', 'High Bear.', at = { { 217, 162.98, -169.88, -38.09 }, { 237, 25.23, 4.55, -14.00 } } },
    { 'HILDOLF', 'Hildolf.', at = { { 237, -84.00, -18.00, 2.00 } } },
    { 'HUNGRY_WOLF', 'Hungry Wolf.', at = { { 216, -88.54, 260.70, -32.15 }, { 237, -25.86, -30.17, -10.00 } } },
    { 'INVINCIBLE_SHIELD', 'Invincible Shield.', at = { { 87, -238.58, 94.99, 0.00 }, { 237, -51.08, 2.13, -10.00 } } },
    { 'IZABELE', 'Izabele.', at = { { 216, 630.77, 280.39, -15.74 }, { 237, -45.96, -4.73, -10.00 } } },
    { 'KAELA', 'Kaela.', at = { { 237, 40.17, 16.07, -14.00 } } },
    { 'LEONHARDT', 'Leonhardt.', at = { { 237, -13.90, -27.04, -10.00 } } },
    { 'MALDUC', 'Malduc.', at = { { 237, 66.20, 4.43, -14.00 } } },
    { 'MANILAM', 'Manilam.', at = { { 237, -57.30, 22.33, -10.00 } } },
    { 'MIGHTY_FIST', 'Mighty Fist.', at = { { 237, -45.21, -32.20, 2.78 } } },
    { 'NOGGA', 'Nogga.', at = { { 237, -28.28, 25.55, -10.00 } } },
    { 'QUASIM', 'Quasim.', at = { { 216, 35.68, 635.80, -24.02 }, { 237, -30.09, 1.46, 0.00 } } },
    { 'RAIBAHT', 'Raibaht.', at = { { 15, 85.11, -776.78, -72.01 }, { 237, -26.26, -3.60, -10.00 } } },
    { 'SALIM', 'Salim.', at = { { 237, -59.29, 21.78, -10.00 } } },
    { 'STRIKING_SNAKE', 'Striking Snake.', at = { { 237, -15.70, 19.66, -9.24 } } },
    { 'UNLUCKY_RAT', 'Unlucky Rat.', at = { { 237, -59.72, 30.18, 2.00 } } },

    -- Mhaura (249)
    -- LSB: removed cutscene_only entries (zones 249).
    { 'BLANDINE', 'Blandine.', at = { { 249, 23.12, 39.58, -7.76 } } },
    { 'CELESTINA', 'Celestina.', at = { { 249, -37.62, 75.68, -16.05 }, { 249, 20.37, 43.66, -7.80 } } },
    { 'FYI_CHALMWOH', 'Fyi Chalmwoh.', at = { { 249, -39.27, 70.13, -16.00 } } },
    { 'KATSUNAGA', 'Katsunaga.', at = { { 249, -33.66, 15.13, -4.00 } } },
    { 'KESHAB_MENJAB', 'Keshab-Menjab.', at = { { 249, -15.73, 54.05, -8.03 } } },
    { 'KOH_LENBALALAKO', 'Koh Lenbalalako.', at = { { 249, -90.29, 113.51, -1.20 }, { 249, -64.41, 29.21, -16.00 } } },
    { 'KOTAN_PURUTAN', 'Kotan-Purutan.', at = { { 249, 40.32, 44.24, -8.00 } } },
    { 'LACIA', 'Lacia.', at = { { 249, 31.71, 54.98, -15.55 } } },
    { 'NEREUS', 'Nereus.', at = { { 249, 34.55, 83.33, -16.07 } } },
    { 'NUMI_ADALIGO', 'Numi Adaligo.', at = { { 249, -80.33, 34.79, -24.05 } } },
    { 'ORLANDO', 'Orlando.', at = { { 249, -37.27, 58.05, -8.00 } } },
    { 'PHOOCHUCHU', 'Phoochuchu.', at = { { 249, -6.31, 70.05, -4.00 } } },
    { 'PIKINI_MIKINI', 'Pikini-Mikini.', at = { { 249, -47.16, 35.30, -4.10 } } },
    { 'RIPAPA', 'Ripapa.', at = { { 249, 29.65, 55.37, -15.66 } } },
    { 'RYCHARDE', 'Rycharde.', at = { { 249, 17.45, 88.81, -16.00 } } },
    { 'TONASAV', 'Tonasav.', at = { { 249, -18.10, 28.43, -8.01 } } },
    { 'VERA', 'Vera.', at = { { 249, -53.02, 17.22, -3.91 } } },
    { 'YABBY_TANMIKEY', 'Yabby Tanmikey.', at = { { 249, -36.46, 76.84, -16.00 } } },
    { 'ZEXU', 'Zexu.', at = { { 249, 31.51, 23.50, -9.00 } } },

    -- Mog Garden (280)
    { 'GREEN_THUMB_MOOGLE', 'Green Thumb Moogle.', at = { { 280, 0.01, 0.00, 0.01 } } },

    -- Monastic Cavern (150)
    { 'LOO_KOHOR', 'Loo Kohor.', at = { { 150, -48.74, -104.95, -16.74 } } },

    -- Nashmau (53)
    { 'DNEGAN', 'Dnegan.', at = { { 53, 29.50, 56.00, -6.00 } } },
    { 'FHE_MAKSOJHA', 'Fhe Maksojha.', at = { { 53, 19.08, 71.29, -6.00 } } },
    { 'JIJIROON', 'Jijiroon.', at = { { 53, 15.91, -32.68, 0.00 } } },
    { 'KAKKAROON', 'Kakkaroon.', at = { { 53, 13.24, -25.31, 0.00 } } },
    { 'KYOKYOROON', 'Kyokyoroon.', at = { { 53, 18.02, 10.47, -6.00 } } },
    { 'LELEROON', 'Leleroon.', at = { { 53, -14.69, 25.11, 0.00 } } },
    { 'QUQUROON', 'Ququroon.', at = { { 53, -2.40, 66.82, 0.00 } } },
    { 'SAJHRA', 'Sajhra.', at = { { 53, 14.83, -61.01, 0.00 } } },
    { 'TATAROON', 'Tataroon.', at = { { 53, -25.19, -39.02, 0.00 } } },
    { 'TOTOROON', 'Totoroon.', at = { { 53, -13.48, -24.81, 0.00 } } },
    { 'TSETSEROON', 'Tsetseroon.', at = { { 53, -13.01, 68.97, -6.00 } } },
    { 'WADAYRA', 'Wadayra.', at = { { 53, 19.14, 69.98, -6.00 } } },

    -- Norg (252)
    { 'AEKA', 'Aeka.', at = { { 252, 6.27, -4.72, -0.31 } } },
    { 'EDAL_TAHDAL', 'Edal-Tahdal.', at = { { 252, -12.25, -20.28, 1.10 } } },
    { 'HEIJI', 'Heiji.', at = { { 252, 0.10, 23.07, -4.87 } } },
    { 'HEIZO', 'Heizo.', at = { { 252, -2.61, 22.78, -4.76 } } },
    { 'JAUCRIBAIX', 'Jaucribaix.', at = { { 252, 90.35, -5.91, -7.09 } } },
    { 'KEAL', 'Keal.', at = { { 252, -10.73, -7.60, 0.46 } } },
    { 'KIERAN', 'Kieran.', at = { { 252, 0.97, 17.33, 0.00 } } },
    { 'LAISREAN', 'Laisrean.', at = { { 252, -3.55, 21.65, 0.00 } } },
    { 'MAGEPHAUD', 'Magephaud.', at = { { 252, 13.04, 4.90, -0.08 } } },
    { 'MAMAULABION', 'Mamaulabion.', at = { { 252, -57.87, 68.70, -9.41 } } },
    { 'MUZAFFAR', 'Muzaffar.', at = { { 252, 16.68, -14.60, -2.04 } } },
    { 'RANEMAUD', 'Ranemaud.', at = { { 252, 16.44, 25.70, 0.10 } } },
    -- LSB: removed cutscene_only entries (zones 247).
    { 'RYOMA', 'Ryoma.', at = { { 252, -26.28, -8.32, 0.53 } } },
    { 'SHIVIVI', 'Shivivi.', at = { { 252, 70.12, -7.34, -6.28 } } },
    { 'SOHYON', 'Sohyon.', at = { { 252, 47.29, 13.87, -6.28 } } },
    { 'STRAY_CLOUD', 'Stray Cloud.', at = { { 252, -20.62, -29.16, 1.10 }, { 252, -19.24, -22.98, 1.10 } } },
    { 'VAULTIMAND', 'Vaultimand.', at = { { 252, -10.84, 18.73, 0.00 } }, plain = true },
    { 'VERCTISSA', 'Verctissa.', at = { { 252, -11.67, -21.41, 1.10 } } },
    { 'WASHU', 'Washu.', at = { { 252, 51.04, 15.55, -6.28 } } },

    -- North Gustaberg (106)
    { 'HUNTING_BEAR', 'Hunting Bear.', at = { { 106, -232.41, 426.50, 41.47 } } },

    -- Northern San d'Oria (231)
    { 'ABEAULE', 'Abeaule.', at = { { 231, -138.42, 55.19, -2.20 } } },
    { 'ABIOLEGET', 'Abioleget.', at = { { 231, 128.77, 118.54, 0.00 } } },
    -- LSB: removed cutscene_only entries (zones 230).
    { 'AILBECHE', 'Ailbeche.', at = { { 231, 5.35, 26.90, 0.50 } } },
    { 'AUREGE', 'Aurege.', at = { { 231, -156.25, 253.69, 12.00 } } },
    { 'BELGIDIVEAU', 'Belgidiveau.', at = { { 217, -327.38, 646.80, -40.02 }, { 231, -98.23, 69.30, -0.20 } } },
    { 'CALOVOUR', 'Calovour.', at = { { 231, 131.91, 129.45, 0.00 } } },
    { 'CASTILCHAT', 'Castilchat.', at = { { 231, -188.66, 109.28, 0.00 } } },
    { 'CHARLAIMAGNAT', 'Charlaimagnat.', at = { { 231, 126.20, 109.32, 6.50 } } },
    { 'CHEUPIRUDAUX', 'Cheupirudaux.', at = { { 217, -554.84, 215.73, -45.81 }, { 231, -138.16, 250.95, 12.00 } } },
    -- LSB: removed cutscene_only entries (zones 149).
    { 'DAUPERIAT', 'Dauperiat.', at = { { 231, -19.95, -26.68, -0.20 } } },
    { 'EPERDUR', 'Eperdur.', at = { { 231, 128.34, 95.74, -6.50 } } },
    -- LSB: removed cutscene_only entries (zones 80).
    { 'EXCENMILLE', 'Excenmille.', at = { { 218, -328.72, -611.79, -2.43 }, { 231, -229.34, 22.98, 8.00 } } },
    { 'GIAUNNE', 'Giaunne.', at = { { 231, -13.01, 39.00, 0.00 } } },
    { 'GRILAU', 'Grilau.', at = { { 231, -241.99, 57.89, 8.00 } } },
    { 'GUILERME', 'Guilerme.', at = { { 132, -478.14, 742.54, 0.87 }, { 231, -4.50, 99.00, 0.00 }, { 233, -4.50, 99.00, 0.00 } } },
    { 'GULMAMA', 'Gulmama.', at = { { 231, -187.53, 110.11, 0.00 } } },
    { 'HELAKU', 'Helaku.', at = { { 231, 51.62, -15.54, -2.00 } } },
    { 'HERUZE_MORUZE', 'Heruze-Moruze.', at = { { 231, -56.32, 36.48, -2.60 } } },
    { 'KASARORO', 'Kasaroro.', at = { { 231, -72.33, 34.40, -2.60 } } },
    { 'KUU_MOHZOLHI', 'Kuu Mohzolhi.', at = { { 231, -123.14, 80.46, -0.20 } } },
    { 'MALOQUEDIL', 'Maloquedil.', at = { { 231, 35.12, 60.35, -0.20 } } },
    { 'MATILDIE', 'Matildie.', at = { { 231, 8.11, 64.48, 0.00 } } },
    { 'MEVREAUCHE', 'Mevreauche.', at = { { 231, -193.58, 148.66, 11.00 } } },
    { 'MIAGEAU', 'Miageau.', at = { { 132, 597.73, -517.04, 40.00 }, { 231, 114.07, 109.22, 0.00 } } },
    { 'MIAUX', 'Miaux.', at = { { 231, -169.13, 158.68, 4.00 } } },
    { 'MORUNAUDE', 'Morunaude.', at = { { 231, -102.50, 41.44, -2.26 } } },
    { 'MULAUJEANT', 'Mulaujeant.', at = { { 231, -176.44, 182.49, 0.00 }, { 238, -97.98, 42.21, -2.00 } } },
    { 'NARCHERAL', 'Narcheral.', at = { { 231, 128.84, 128.34, -11.00 } } },
    { 'NONTERENE', 'Nonterene.', at = { { 132, 598.73, -492.83, 40.48 }, { 231, -6.35, -11.27, 0.00 } } },
    -- LSB: removed cutscene_only entries (zones 28).
    { 'OLBERGIEUT', 'Olbergieut.', at = { { 231, 93.03, 118.50, 0.00 } } },
    { 'PAGISALIS', 'Pagisalis.', at = { { 231, 138.64, 131.74, 6.50 } } },
    { 'RAMUA', 'Ramua.', at = { { 231, -183.75, 255.77, 12.00 } } },
    { 'RONDIPUR', 'Rondipur.', at = { { 231, -154.41, 153.74, 12.00 }, { 253, -175.94, -501.57, -39.72 } } },
    { 'SECODIAND', 'Secodiand.', at = { { 132, -489.64, 759.17, -2.95 }, { 231, -161.10, 137.14, 0.00 } } },
    { 'VAMORCOTE', 'Vamorcote.', at = { { 231, -137.07, 161.85, 12.00 } } },

    -- Oldton Movalpolos (11)
    { 'BRAKOBRIK', 'Brakobrik.', at = { { 11, 164.60, -91.25, 11.99 } } },
    { 'GUZHO_THUNDERBLADE', "Gu'Zho Thunderblade.", at = { { 11, -316.43, -260.87, 8.12 } } },
    { 'KOBLAKIQ', 'Koblakiq.', at = { { 11, -64.85, -117.52, 22.83 } } },
    { 'RAKOROK', 'Rakorok.', at = { { 11, 157.33, -40.84, 14.00 } } },
    { 'ZEELOZOK', 'Zeelozok.', at = { { 11, -58.09, -182.09, 0.79 }, { 147, -58.09, -182.09, 0.79 } } },

    -- Ordelle's Caves (193)
    { 'ROJAIREAUT', 'Rojaireaut.', at = { { 193, -91.78, 587.94, 0.46 } } },

    -- Periqia (56)
    { 'RYAAF', 'Ryaaf.', at = { { 56, -71.00, 588.00, -19.25 } } },

    -- Port Bastok (236)
    { 'AGAPITO', 'Agapito.', at = { { 236, -72.09, 9.31, -2.10 } } },
    { 'ALIB_MUFALIB', 'Alib-Mufalib.', at = { { 236, 116.08, -31.82, 8.37 } } },
    { 'ARGUS', 'Argus.', at = { { 236, 132.16, -2.19, 8.50 } } },
    { 'BARTOLOMEO', 'Bartolomeo.', at = { { 236, -84.97, -18.68, 1.90 } } },
    { 'BENITA', 'Benita.', at = { { 236, 49.69, 36.19, -4.77 } } },
    { 'CLARION_STAR', 'Clarion Star.', at = { { 236, 81.48, -24.17, 7.50 } } },
    { 'CORANN', 'Corann.', at = { { 236, 90.94, 32.56, -8.77 } } },
    { 'DULSIE', 'Dulsie.', at = { { 236, 70.25, -54.55, 7.50 }, { 254, -519.63, -794.93, 31.86 } } },
    { 'EHRHARD', 'Ehrhard.', at = { { 236, -70.66, 44.89, 4.90 }, { 253, -249.19, 232.50, -176.43 } } },
    { 'ENSETSU', 'Ensetsu.', at = { { 236, 31.97, 68.78, -6.77 } } },
    { 'FERROL', 'Ferrol.', at = { { 236, 33.71, -39.42, 7.50 } } },
    { 'FLACO', 'Flaco.', at = { { 236, -143.83, 3.22, -6.00 } }, plain = true },
    { 'GRIN', 'Grin.', at = { { 236, -56.53, -29.43, 2.39 } } },
    { 'GUDAV', 'Gudav.', at = { { 236, -3.29, 50.59, 1.41 } } },
    { 'JURORO', 'Juroro.', at = { { 236, 32.98, -40.84, 7.50 } } },
    { 'KAEDE', 'Kaede.', at = { { 236, 48.35, 69.18, -6.87 } } },
    { 'KAGETORA', 'Kagetora.', at = { { 98, -365.45, 368.88, 0.13 }, { 236, -94.58, 30.46, -2.30 } } },
    { 'KURANDO', 'Kurando.', at = { { 216, 36.22, 645.00, -24.51 }, { 236, -23.89, 0.87, 4.90 } } },
    { 'LATIFAH', 'Latifah.', at = { { 236, 51.24, -55.41, 7.50 }, { 253, 321.59, 496.57, -99.96 } } },
    { 'OGGBI', 'Oggbi.', at = { { 236, -160.60, 3.14, -7.48 } } },
    { 'PATIENT_WHEEL', 'Patient Wheel.', at = { { 236, -107.99, 52.56, 4.90 } } },
    { 'PAUJEAN', 'Paujean.', at = { { 236, -93.74, 34.37, 4.65 } } },
    { 'POWHATAN', 'Powhatan.', at = { { 236, -152.13, 19.01, -7.48 } } },
    { 'QIJI', 'Qiji.', at = { { 236, 4.26, -18.92, 4.90 } } },
    { 'RAIFA', 'Raifa.', at = { { 217, 161.43, -170.38, -38.07 }, { 236, -166.42, 7.15, -7.48 } } },
    { 'ROMILDA', 'Romilda.', at = { { 236, 5.42, -18.70, 4.90 } } },
    { 'RONAN', 'Ronan.', at = { { 236, 84.71, 20.30, -8.77 } } },
    { 'RUENDA', 'Ruenda.', at = { { 236, -150.00, -1.50, -6.00 } } },
    { 'STEEL_BONES', 'Steel Bones.', at = { { 15, 110.28, -819.77, -72.75 }, { 236, -185.77, -57.63, 2.00 } } },
    { 'TALIB', 'Talib.', at = { { 15, -647.31, 182.77, 6.74 }, { 236, -101.13, 28.80, 4.65 } } },
    { 'TETE', 'Tete.', at = { { 236, 15.25, 43.01, -2.10 } } },
    { 'TILIAN', 'Tilian.', at = { { 236, -118.46, -68.09, 6.00 } } },
    { 'TRILOK', 'Trilok.', at = { { 236, -163.79, 5.59, -7.48 } } },
    { 'VALAH_MOLKOT', 'Valah Molkot.', at = { { 236, 59.85, -221.67, 8.50 } } },
    { 'YAZAN', 'Yazan.', at = { { 236, -20.06, 24.47, -3.30 } } },

    -- Port Jeuno (246)
    -- Added from LandSandBoat (data/zones/port_jeuno/npcs.yaml, commit 40efe52:
    -- at [-17.346, 7.999, 42.245]; the !pos of scripts/zones/Port_Jeuno/npcs/
    -- Guddal.lua says -14 8 44, about 3.5 yalms away): Guddal.
    { 'GUDDAL', 'Guddal.', at = { { 246, -17.35, 42.25, 8.00 } } },
    { 'IMASUKE', 'Imasuke.', at = { { 246, -165.79, 96.41, 11.00 } } },
    { 'RED_GHOST', 'Red Ghost.', at = { { 246, -96.48, -3.33, 0.00 } } },
    { 'SANOSUKE', 'Sanosuke.', at = { { 246, -62.75, 0.83, 8.00 } } },
    { 'SHAMI', 'Shami.', at = { { 246, -53.91, 10.86, 0.00 } } },
    { 'SHEMO', 'Shemo.', at = { { 246, -55.08, 11.30, 0.00 } } },

    -- Port San d'Oria (232)
    { 'ALTIRET', 'Altiret.', at = { { 232, 21.26, -65.78, -4.00 } } },
    -- LSB: removed cutscene_only entries (zones 80).
    { 'ANTRENEAU', 'Antreneau.', at = { { 232, -71.47, -41.08, -5.50 } } },
    { 'APSTAULE', 'Apstaule.', at = { { 232, -6.98, -157.52, -13.30 } } },
    { 'ARMINIBIT', 'Arminibit.', at = { { 232, -0.84, -122.79, -8.00 } } },
    { 'CERAULIAN', 'Ceraulian.', at = { { 232, -0.87, -120.91, -8.00 } } },
    { 'EDDY', 'Eddy.', at = { { 232, -5.21, 39.83, -8.00 } } },
    { 'FONTOUMANT', 'Fontoumant.', at = { { 132, -44.65, 174.80, 31.82 }, { 232, -10.63, -122.20, -8.00 } } },
    { 'GALLIJAUX', 'Gallijaux.', at = { { 132, 602.25, -500.26, 40.97 }, { 232, -14.70, -43.76, -2.00 } } },
    -- LSB: removed cutscene_only entries (zones 231).
    { 'GULEMONT', 'Gulemont.', at = { { 217, -333.62, 662.06, -40.05 }, { 232, -67.85, -39.08, -5.50 } } },
    { 'JOULET', 'Joulet.', at = { { 132, -35.88, 176.33, 33.63 }, { 232, -17.22, -43.80, -2.00 } } },
    { 'MIENE', 'Miene.', at = { { 232, 0.75, -81.44, -4.00 } } },
    -- LSB: removed cutscene_only entries (zones 80).
    { 'NOGELLE', 'Nogelle.', at = { { 218, 415.97, 311.88, -0.23 }, { 232, -70.52, -32.82, -5.50 } } },
    { 'PERDIOUVILET', 'Perdiouvilet.', at = { { 232, -59.77, -29.67, -4.50 } } },
    { 'PORTAURE', 'Portaure.', at = { { 232, -22.00, -106.88, -4.00 } } },
    { 'REGINE', 'Regine.', at = { { 132, -489.26, 757.58, -2.66 }, { 232, 68.30, -73.72, -8.10 } } },
    { 'TEILSA', 'Teilsa.', at = { { 232, -83.59, -100.79, -4.00 } } },
    { 'UFANNE', 'Ufanne.', at = { { 132, -38.04, 177.11, 33.30 }, { 232, -15.96, -47.75, -2.00 } } },
    { 'VOUNEBARIONT', 'Vounebariont.', at = { { 232, -1.61, -148.93, -13.00 } } },

    -- Port Windurst (240)
    { 'CHOYI_TOTLIHPA', 'Choyi Totlihpa.', at = { { 240, -58.93, 132.82, -4.73 } } },
    { 'DEHN_HARZHAPAN', 'Dehn Harzhapan.', at = { { 240, -7.97, 152.63, -6.00 } } },
    { 'FENNELLA', 'Fennella.', at = { { 240, -177.81, 65.64, -2.83 } } },
    { 'GOLTATA', 'Goltata.', at = { { 240, -122.76, 104.98, -3.25 } } },
    { 'JACK_OF_CLUBS', 'Jack of Clubs.', at = { { 240, -118.63, 130.81, -3.00 } } },
    { 'JANSHURA_RASHURA', 'Janshura-Rashura.', at = { { 240, -230.63, 184.05, -8.40 } } },
    -- LSB: removed cutscene_only entries (zones 238, 239, 241).
    { 'KOHLO_LAKOLO', 'Kohlo-Lakolo.', at = { { 240, -29.00, 189.55, -8.00 } } },
    { 'KUNCHICHI', 'Kunchichi.', at = { { 240, -115.93, 109.53, -3.25 } } },
    { 'MAABU_SONBU', 'Maabu-Sonbu.', at = { { 240, -105.92, 107.94, -3.25 }, { 254, -209.64, -169.79, -49.63 } } },
    { 'MELEK', 'Melek.', at = { { 240, -78.18, 156.14, -5.50 } } },
    { 'OHRURU', 'Ohruru.', at = { { 45, 9.84, -653.05, 32.77 }, { 240, -106.97, 92.75, -4.25 } } },
    { 'PAYTAH', 'Paytah.', at = { { 240, 77.55, 117.77, -5.00 } } },
    { 'PYGMALION', 'Pygmalion.', at = { { 240, 228.71, 93.31, -6.00 } } },
    { 'SIGISMUND', 'Sigismund.', at = { { 240, -110.54, 80.56, -9.00 } } },
    { 'THREE_OF_CLUBS', 'Three of Clubs.', at = { { 240, -7.24, 106.98, -4.00 } } },
    { 'TOHOPKA', 'Tohopka.', at = { { 240, -105.72, 83.81, -9.00 } } },
    { 'TOKAKA', 'Tokaka.', at = { { 240, -189.68, 66.33, -2.00 } } },
    { 'YAMAN_HACHUMAN', 'Yaman-Hachuman.', at = { { 240, -101.21, 110.89, -3.25 } } },

    -- Pso'Xja (9)
    { 'TENZEN', 'Tenzen.', at = { { 9, 182.75, 333.10, -48.29 }, { 22, -375.10, 139.88, 0.00 }, { 23, -242.69, 15.69, 60.00 }, { 23, 239.00, -240.00, 0.07 }, { 25, -523.92, 358.84, -31.10 }, { 28, 18.38, -1.57, 2.00 }, { 77, -246.50, -393.50, 0.00 }, { 102, -177.21, 249.93, 8.74 }, { 184, 1.70, -91.53, -33.90 }, { 243, -177.21, 249.93, 8.74 }, { 244, -102.30, 88.99, -0.21 } } },

    -- Qufim Island (126)
    { 'DIETMUND', 'Dietmund.', at = { { 126, -267.44, 20.43, -2.83 }, { 244, -49.43, 93.14, 8.20 }, { 245, -80.21, -168.29, -6.00 } } },

    -- Qulun Dome (148)
    { 'RAPTORLEGS_GEDWAD', 'Raptorlegs Gedwad.', at = { { 148, 9.91, 62.27, 23.59 } } },

    -- Rabao (247)
    { 'AGADO_PUGADO', 'Agado-Pugado.', at = { { 247, -15.69, -11.90, 7.80 } } },
    { 'ALFESAR', 'Alfesar.', at = { { 247, 21.81, 40.89, 8.93 } } },
    { 'DANCING_WOLF', 'Dancing Wolf.', at = { { 247, 7.62, 81.21, 8.00 } } },
    { 'DATTA', 'Datta.', at = { { 247, -24.77, 70.72, 8.32 } } },
    { 'EDIGEY', 'Edigey.', at = { { 247, -36.72, -37.88, 0.00 } } },
    { 'IRMILANT', 'Irmilant.', at = { { 247, 3.79, 56.21, 9.49 } } },
    { 'JOURDENAUX', 'Jourdenaux.', at = { { 247, -27.10, 36.00, 8.44 } } },
    { 'LEODARION', 'Leodarion.', at = { { 247, -49.51, 41.32, 8.00 } } },
    { 'RAHI_FOHLATTI', 'Rahi Fohlatti.', at = { { 247, -14.62, -10.36, 7.87 } } },
    { 'RUDOLFO', 'Rudolfo.', at = { { 247, 119.59, 50.95, 8.00 } } },
    { 'WAYLEA', 'Waylea.', at = { { 247, 12.38, -32.39, 5.66 } }, plain = true },
    { 'ZORIBOH', 'Zoriboh.', at = { { 247, -44.45, 81.45, 8.00 }, { 253, -203.42, -518.65, -40.00 } } },

    -- Ranguemont Pass (166)
    { 'PERCHOND', 'Perchond.', at = { { 166, -182.84, -164.95, 5.00 }, { 166, -181.37, -164.93, 5.00 } } },

    -- Ru'Lude Gardens (243)
    { 'AKTA', 'Akta.', at = { { 243, 7.02, -67.18, 0.00 } } },
    -- LSB: removed cutscene_only entries (zones 105).
    { 'MAAT', 'Maat.', at = { { 80, -270.87, 117.15, -3.60 }, { 88, 299.97, 499.59, -62.30 }, { 243, 10.88, 119.47, 3.10 }, { 253, 310.08, 498.83, -100.39 } } },
    { 'RADEIVEPART', 'Radeivepart.', at = { { 243, 4.44, -38.67, 9.00 } } },
    { 'TAILLEGEAS', 'Taillegeas.', at = { { 243, 31.00, 57.97, 2.00 } } },

    -- Sea Serpent Grotto (176)
    { 'GUBOKKA', 'Gubokka.', at = { { 176, 138.62, 205.21, -8.56 }, { 252, -20.10, -63.16, -0.27 }, { 252, -16.47, -22.70, 1.10 }, { 252, 172.45, 225.48, -10.85 } } },

    -- Selbina (248)
    { 'ABELARD', 'Abelard.', at = { { 248, -52.12, -13.07, -11.34 } } },
    { 'DEVEAN', 'Devean.', at = { { 248, 39.86, 40.01, -14.56 } } },
    { 'DIEDERIK', 'Diederik.', at = { { 248, -36.82, -28.80, -0.96 } } },
    { 'ELFRIEDE', 'Elfriede.', at = { { 248, 61.87, 13.52, -15.27 } } },
    { 'ISACIO', 'Isacio.', at = { { 248, -58.08, -46.44, -0.89 } } },
    { 'MELYON', 'Melyon.', at = { { 248, 25.61, 4.25, -6.56 } } },
    { 'NAILLINA', 'Naillina.', at = { { 248, -66.83, -0.79, -11.29 } } },
    { 'OSWALD', 'Oswald.', at = { { 248, 47.12, 7.99, -15.27 } } },
    { 'PACOMART', 'Pacomart.', at = { { 248, -14.40, -30.56, -0.92 } } },
    { 'RAMONA', 'Ramona.', at = { { 248, 12.51, 2.94, -7.29 } } },
    { 'ROMEO', 'Romeo.', at = { { 248, -9.96, -6.21, -11.76 } } },
    { 'THUNDER_HAWK', 'Thunder Hawk.', at = { { 248, -60.43, 4.84, -10.56 } } },
    { 'VALGEIR', 'Valgeir.', at = { { 248, 57.50, 20.23, -15.27 } } },
    { 'VUNTAR', 'Vuntar.', at = { { 248, 6.64, -12.75, -2.70 } } },
    { 'ZALDON', 'Zaldon.', at = { { 248, -11.81, -6.74, -7.29 } } },

    -- South Gustaberg (107)
    { 'AZETTE', 'Azette.', at = { { 107, 579.72, -311.59, 1.00 }, { 234, 43.88, -108.63, 0.75 } } },

    -- Southern San d'Oria (230)
    { 'AILEVIA', 'Ailevia.', at = { { 230, -10.26, -0.36, 2.10 } } },
    { 'AMBROTIEN', 'Ambrotien.', at = { { 230, 93.42, -57.35, 1.00 } } },
    { 'AMUTIYAAL', 'Amutiyaal.', at = { { 230, 116.51, 84.68, 0.00 } } },
    { 'ANDECIA', 'Andecia.', at = { { 230, 169.62, 44.97, -0.95 } } },
    -- LSB: removed cutscene_only entries (zones 280).
    { 'ATELLOUNE', 'Atelloune.', at = { { 230, 123.38, 84.67, 0.00 } } },
    -- Balasiel: only the real NPC (status normal in LandSandBoat); the other
    -- one, at (35.01, -18.82), is a cutscene-only actor.
    { 'BALASIEL', 'Balasiel.', at = { { 230, -138.33, 65.76, -10.80 } } },
    { 'BAUNISE', 'Baunise.', at = { { 230, -55.75, -29.25, -8.60 } } },
    { 'CAHAURME', 'Cahaurme.', at = { { 230, 55.75, -29.35, -8.60 } } },
    { 'CLETAE', 'Cletae.', at = { { 230, -189.14, 14.45, -8.80 } } },
    { 'DAGGAO', 'Daggao.', at = { { 230, 89.74, 121.77, 1.00 } } },
    { 'DERAQUIEN', 'Deraquien.', at = { { 217, -326.75, 674.20, -40.02 }, { 230, -98.70, 32.06, -2.00 } } },
    { 'ENDRACION', 'Endracion.', at = { { 230, -112.82, -37.19, 1.00 } } },
    -- Exoroche: only Southern San d'Oria (K-7), where the quest Father and
    -- Son uses him; his copies in other zones are cutscene or other-area NPCs.
    { 'EXOROCHE', 'Exoroche.', at = { { 230, 70.59, 59.26, 0.00 } } },
    { 'FEMITTE', 'Femitte.', at = { { 230, -17.15, 12.20, 2.10 } } },
    { 'GLENNE', 'Glenne.', at = { { 132, 601.91, -507.08, 40.49 }, { 230, -124.94, 14.73, -2.00 } } },
    { 'HAE_JAKHYA', 'Hae Jakhya.', at = { { 230, -73.23, -24.16, -7.40 } } },
    { 'HANAA_PUNAA', 'Hanaa Punaa.', at = { { 230, -179.73, 27.57, -8.80 } } },
    -- Added from LandSandBoat (data/zones/southern_san_doria/npcs.yaml, commit 40efe52:
    -- at [-2.675, -0.100, -105.287]; zone 230): Hantileon.
    { 'HANTILEON', 'Hantileon.', at = { { 230, -2.68, -105.29, -0.10 } } },
    { 'HELBORT', 'Helbort.', at = { { 230, 66.98, 65.58, 0.00 } } },
    { 'LEGATA', 'Legata.', at = { { 230, 81.60, 114.91, 1.00 } } },
    { 'MAUGIE', 'Maugie.', at = { { 230, 105.15, -16.73, 2.00 } } },
    { 'NAMONUTICE', 'Namonutice.', at = { { 230, 86.97, 108.11, 0.00 } }, plain = true },
    { 'NENNE', 'Nenne.', at = { { 230, -114.58, 105.18, -6.95 } } },
    { 'NOREJAIE', 'Norejaie.', at = { { 230, 83.92, 110.54, 1.00 } } },
    { 'PAOUALA', 'Paouala.', at = { { 230, 157.12, 18.89, -6.75 } } },
    { 'PARVIPON', 'Parvipon.', at = { { 230, -171.61, 12.19, -1.00 } } },
    { 'PHILLONE', 'Phillone.', at = { { 230, -208.83, 67.19, -2.95 } } },
    { 'RAIMBROY', 'Raimbroy.', at = { { 230, -140.93, 34.68, -3.00 } } },
    { 'ROLANDIENNE', 'Rolandienne.', at = { { 230, -85.28, -50.71, 1.00 } } },
    { 'ROSEL', 'Rosel.', at = { { 230, 69.89, 41.07, 0.00 } } },
    { 'ROUVA', 'Rouva.', at = { { 230, -16.19, 11.80, 2.10 } } },
    { 'SHARZALION', 'Sharzalion.', at = { { 230, 95.38, 113.60, 0.00 } } },
    { 'SOBANE', 'Sobane.', at = { { 230, -189.03, 99.15, -2.95 } } },
    { 'TAUMILA', 'Taumila.', at = { { 230, -139.81, -9.67, -6.00 } } },
    { 'URBIOLAINE', 'Urbiolaine.', at = { { 230, -88.00, -50.75, 1.00 } } },
    { 'VALERIANO', 'Valeriano.', at = { { 230, -22.05, -11.99, 2.00 }, { 236, 96.04, -61.65, 8.50 }, { 241, 14.85, -50.27, 2.00 } } },
    { 'VARCHET', 'Varchet.', at = { { 230, 116.48, 91.55, 0.00 } } },
    { 'VEMALPEAU', 'Vemalpeau.', at = { { 230, 156.62, 65.64, -0.95 } } },

    -- Spire of Holla (17)
    { 'YVENOILE', "Yve'noile.", at = { { 17, 0.00, 47.20, -2.00 }, { 19, 0.00, 47.20, -2.00 }, { 21, 0.00, 47.20, -2.00 }, { 22, 0.00, -3.00, 3.75 }, { 28, 0.00, 0.00, -13.00 }, { 33, 0.00, 20.53, 7.50 }, { 77, 486.50, -593.50, 0.00 }, { 168, -0.09, -30.19, -11.00 }, { 181, -19.24, -26.32, -35.10 }, { 184, 8.13, 11.48, 6.50 } } },

    -- Tavnazian Safehold (26)
    { 'ANTEUREPHIAUX', 'Anteurephiaux.', at = { { 26, 82.63, -3.30, -25.00 } } },
    { 'ELYSIA', 'Elysia.', at = { { 26, -50.48, -41.70, -22.20 } } },
    -- LSB: removed cutscene_only entries (zones 25, 26, 27).
    { 'ENAREMAND', 'Enaremand.', at = { { 26, 95.96, 51.61, -41.00 } } },
    { 'EPINOLLE', 'Epinolle.', at = { { 26, -102.22, 58.77, -27.25 } } },
    { 'EQUETTE', 'Equette.', at = { { 26, 2.48, -17.29, -22.34 } } },
    { 'FERCHINNE', 'Ferchinne.', at = { { 26, -69.11, -5.70, -11.28 } } },
    -- LSB: removed cutscene_only entries (zones 26).
    { 'FRESCHEQUE', 'Frescheque.', at = { { 26, 17.95, 11.79, -36.00 } } },
    { 'JONETTE', 'Jonette.', at = { { 26, -69.96, 9.19, -11.25 }, { 216, -73.77, 264.23, -30.20 } } },
    { 'LEPORAITCEAU', 'Leporaitceau.', at = { { 26, 76.04, 13.17, -25.02 }, { 216, 651.82, 319.20, -15.62 } } },
    { 'NIVORAJEAN', 'Nivorajean.', at = { { 26, 15.89, 13.32, -22.00 } } },
    -- LSB: removed cutscene_only entries (zones 26, 28).
    { 'ONDIEULIX', 'Ondieulix.', at = { { 26, 6.78, 65.40, -24.95 }, { 216, 633.21, 280.14, -15.86 } } },
    { 'OWAIN', 'Owain.', at = { { 26, -17.93, 124.65, -26.06 } } },
    { 'PARELBRIAUX', 'Parelbriaux.', at = { { 26, 6.52, 24.26, -22.68 }, { 26, 115.33, 43.24, -41.23 }, { 28, 21.43, 15.10, 2.00 }, { 32, 115.33, 43.24, -41.23 } } },
    { 'QUELVEUIAT', 'Quelveuiat.', at = { { 26, 2.78, -25.90, -22.75 } } },
    { 'RAMINEY', 'Raminey.', at = { { 26, 82.40, 49.71, -35.97 } } },
    -- LSB: removed cutscene_only entries (zones 26, 28).
    { 'TRESSIA', 'Tressia.', at = { { 26, 87.53, 70.48, -33.99 } } },
    { 'WAZOZO', 'Wazozo.', at = { { 26, 82.28, 65.05, -33.98 } } },
    { 'YURIM', 'Yurim.', at = { { 26, 83.70, 3.25, -25.00 }, { 216, 626.66, 294.25, -15.51 } } },

    -- The Eldieme Necropolis (195)
    { 'CANNAU', 'Cannau.', at = { { 195, 419.84, -114.87, -56.00 }, { 253, -208.30, 437.35, -183.38 } } },

    -- The Sanctuary of Zi'Tah (121)
    { 'CARMELO', 'Carmelo.', at = { { 121, 23.06, 94.64, 0.48 }, { 236, -146.48, 10.89, -7.48 } } },

    -- Uleguerand Range (5)
    { 'BUFFALOSTALKER_DODZBRAZ', 'Buffalostalker Dodzbraz.', at = { { 5, -380.17, -180.80, -23.89 } } },

    -- Upper Jeuno (244)
    { 'AREEBAH', 'Areebah.', at = { { 244, -39.38, 137.95, -1.22 } } },
    { 'BHEEM', 'Bheem.', at = { { 244, -90.01, 169.89, 0.00 } } },
    { 'BRUTUS', 'Brutus.', at = { { 215, -8.00, 152.00, -4.00 }, { 244, -57.02, 97.52, 8.20 } } },
    { 'ELIJAH', 'Elijah.', at = { { 244, -80.54, 160.00, 0.00 } } },
    { 'GUSLAM', 'Guslam.', at = { { 244, -4.23, 49.75, 1.30 } } },
    -- Added from LandSandBoat: the NPCs of Unlisted Qualities. Real positions
    -- of data/zones/<zone>/npcs.yaml (commit 40efe52, status normal), not the
    -- rounded !pos of scripts/quests/jeuno/Unlisted_Qualities.lua.
    -- Luto Mewrilah: real position from LandSandBoat (commit 40efe52,
    -- data/zones/upper_jeuno/npcs.yaml, status normal), not the rounded !pos.
    { 'LUTO_MEWRILAH', 'Luto Mewrilah.', at = { { 244, -55.38, 44.87, -0.30 } } },
    { 'OSKER', 'Osker.', at = { { 244, -61.42, 94.16, 8.20 } } },
    { 'SHALOTT', 'Shalott.', at = { { 244, -50.54, 87.17, 8.20 } } },

    -- West Ronfaure (100)
    { 'AAVELEON', 'Aaveleon.', at = { { 100, -433.25, 342.29, -45.94 }, { 132, -78.71, -359.56, 24.64 } } },
    { 'ESCA', 'Esca.', at = { { 100, -624.23, 278.37, -51.50 }, { 232, 29.71, -73.34, -4.12 }, { 245, 22.85, -4.06, -0.10 } } },
    { 'PHAIRET', 'Phairet.', at = { { 100, -58.45, -503.02, -1.99 } } },
    { 'VILATROIRE', 'Vilatroire.', at = { { 100, -260.36, 423.42, -71.00 } } },

    -- West Sarutabaruta (115)
    { 'IPUPU', 'Ipupu.', at = { { 115, 251.75, 35.54, -5.50 } } },

    -- Western Adoulin (256)
    { 'MASAD', 'Masad.', at = { { 256, -28.18, -91.99, -0.65 } } },
    { 'NUNAARL_BTHTROGG', 'Nunaarl Bthtrogg.', at = { { 256, 13.61, -110.48, -0.15 } } },

    -- Windurst Walls (239)
    { 'AMBROSIUS', 'Ambrosius.', at = { { 239, 65.17, -63.23, -2.50 } } },
    { 'CHOMOMO', 'Chomomo.', at = { { 239, -1.26, 290.22, -10.00 } } },
    { 'HIWON_BIWON', 'Hiwon-Biwon.', at = { { 239, 115.62, 99.04, -2.38 } } },
    { 'JACK_OF_DIAMONDS', 'Jack of Diamonds.', at = { { 239, -201.97, -129.40, -0.50 } } },
    { 'KALUPA_TAWALUPA', 'Kalupa-Tawalupa.', at = { { 239, -90.11, 109.18, -9.44 } } },
    -- LSB: removed cutscene_only entries (zones 242).
    { 'KORU_MORU', 'Koru-Moru.', at = { { 239, -121.69, 122.43, -5.50 } } },
    { 'MOAN_MAON', 'Moan-Maon.', at = { { 239, 88.24, 148.91, -5.32 } } },
    { 'NAIH_ARIHMEPP', 'Naih Arihmepp.', at = { { 239, -68.99, 185.58, -12.28 } } },
    { 'OJHA_RHAWASH', 'Ojha Rhawash.', at = { { 239, -209.90, -134.92, 0.00 } } },
    { 'RAAMIMI', 'Raamimi.', at = { { 239, -81.50, 103.25, -9.60 } } },
    { 'RUTANGO_BOTANGO', 'Rutango-Botango.', at = { { 239, -92.52, 107.26, -9.25 } } },
    { 'SEVEN_OF_DIAMONDS', 'Seven of Diamonds.', at = { { 239, 6.61, 278.55, -2.50 } } },
    { 'YORIRI', 'Yoriri.', at = { { 239, 65.27, -58.31, -7.50 } } },
    { 'ZAYHI_BAUHI', 'Zayhi-Bauhi.', at = { { 239, -92.14, 110.14, -11.22 } } },
    { 'ZOKIMA_ROKIMA', 'Zokima-Rokima.', at = { { 239, 0.00, 127.00, -16.75 } } },

    -- Windurst Waters (238)
    { 'AMAGUSA_CHIGURUSA', 'Amagusa-Chigurusa.', at = { { 238, -28.75, 61.95, -3.50 } } },
    { 'ARAMU_PARAMU', 'Aramu-Paramu.', at = { { 238, -66.92, 26.04, -3.80 } } },
    { 'BAEHU_FAEHU', 'Baehu-Faehu.', at = { { 238, -30.85, 215.75, -5.34 } } },
    { 'BAREN_MOREN', 'Baren-Moren.', at = { { 238, -66.60, -145.74, -2.88 } } },
    { 'BONDADA', 'Bondada.', at = { { 238, -64.09, -146.59, -2.63 } } },
    { 'CHAMAMA', 'Chamama.', at = { { 238, -70.24, -4.44, -3.80 }, { 253, 503.25, -98.85, -20.35 } } },
    { 'CHOMO_JINJAHL', 'Chomo Jinjahl.', at = { { 238, -105.09, 73.79, -2.22 } } },
    { 'CHURANO_SHURANO', 'Churano-Shurano.', at = { { 238, -61.62, 99.65, -11.25 } } },
    { 'CLAIS', 'Clais.', at = { { 238, -33.83, 9.44, -2.00 } } },
    { 'COCHAL_MONCHAL', 'Cochal-Monchal.', at = { { 238, -50.90, 110.77, -6.25 } } },
    { 'FUEPEPE', 'Fuepepe.', at = { { 45, -3.67, 567.58, 39.21 }, { 238, 163.56, 161.11, -1.25 } } },
    { 'FUNPO_SHIPO', 'Funpo-Shipo.', at = { { 238, -44.09, 41.73, -3.50 } } },
    { 'FURAKKU_NORAKKU', 'Furakku-Norakku.', at = { { 45, -1.68, 567.30, 39.20 }, { 238, -18.02, 101.98, -5.25 } } },
    { 'GANTINEUX', 'Gantineux.', at = { { 238, -85.11, 3.32, -9.25 } } },
    { 'HARIGA_ORIGA', 'Hariga-Origa.', at = { { 238, -62.51, 105.23, -5.50 } } },
    { 'JACK_OF_HEARTS', 'Jack of Hearts.', at = { { 238, -35.96, 59.52, -3.50 } } },
    { 'JATAN_PARATAN', 'Jatan-Paratan.', at = { { 238, -60.00, 19.77, -4.11 } } },
    { 'KENAPA_KEPPA', 'Kenapa-Keppa.', at = { { 45, 183.28, 173.22, 23.50 }, { 238, 24.33, -200.36, -5.38 } } },
    { 'KHOTO_ROKKORAH', 'Khoto Rokkorah.', at = { { 238, 11.00, 21.00, -1.00 } } },
    { 'LAGO_CHARAGO', 'Lago-Charago.', at = { { 238, -57.27, 92.50, -10.75 } } },
    { 'LUMOMO', 'Lumomo.', at = { { 238, -55.77, 18.91, -4.50 } } },
    { 'MACHITATA', 'Machitata.', at = { { 238, 164.23, -25.40, 1.00 } } },
    { 'MASHUU_AJUU', 'Mashuu-Ajuu.', at = { { 238, 131.14, 167.55, -5.75 } } },
    { 'MAYSOON', 'Maysoon.', at = { { 238, -106.88, 69.56, -2.00 } } },
    { 'MOARI_KAAORI', 'Moari-Kaaori.', at = { { 238, -253.00, -226.94, -5.31 } } },
    { 'MOKYOKYO', 'Mokyokyo.', at = { { 238, -56.00, 230.37, -5.40 } } },
    { 'NPOPO', 'Npopo.', at = { { 238, -35.46, 239.12, -5.00 } } },
    { 'ORN', 'Orn.', at = { { 238, -71.72, 31.74, -9.25 } } },
    { 'PAKU_NAKKU', 'Paku-Nakku.', at = { { 238, 128.98, 165.03, -5.75 } } },
    { 'PECHIRU_MASHIRU', 'Pechiru-Mashiru.', at = { { 238, 163.59, 157.59, -1.25 } } },
    { 'PICHICHI', 'Pichichi.', at = { { 238, -193.47, -112.08, -10.15 }, { 239, -25.79, 193.14, -6.00 }, { 240, -25.79, 193.14, -6.00 } } },
    { 'ROPUNONO', 'Ropunono.', at = { { 238, -51.62, 117.48, -11.25 } } },
    { 'TAAJIJI', 'Taajiji.', at = { { 238, -67.32, 27.74, -3.80 } } },
    { 'YULI_YAAM', 'Yuli Yaam.', at = { { 238, -62.24, 21.68, -3.50 } } },
    { 'YUNG_YAAM', 'Yung Yaam.', at = { { 238, -65.62, 27.02, -3.80 } } },
    { 'ZABIREGO_HAJIGO', 'Zabirego-Hajigo.', at = { { 238, -58.60, 26.72, -3.83 } }, plain = true },

    -- Windurst Woods (241)
    { 'AMIMI', 'Amimi.', at = { { 241, 136.11, -121.85, -5.25 } } },
    { 'CAYU_PENSHARHUMI', 'Cayu Pensharhumi.', at = { { 241, 39.44, -40.81, 0.09 } } },
    { 'ETSA_RHUYULI', 'Etsa Rhuyuli.', at = { { 241, 63.39, -144.67, -7.50 } } },
    { 'FHELM_JOBEIZAT', 'Fhelm Jobeizat.', at = { { 241, 89.05, -46.20, -4.11 } } },
    { 'GIOH_AJIHRI', 'Gioh Ajihri.', at = { { 241, 107.66, 173.87, -4.75 } } },
    { 'HAE_JAKKYA', 'Hae Jakkya.', at = { { 241, 57.39, -140.76, -2.50 } } },
    { 'IBWAM', 'Ibwam.', at = { { 241, -25.66, -60.65, 2.75 } } },
    { 'ILLU_BOHJAA', 'Illu Bohjaa.', at = { { 241, 21.35, 125.22, -5.25 } } },
    { 'JACK_OF_SPADES', 'Jack of Spades.', at = { { 241, -9.60, -61.08, 2.75 } } },
    { 'KOPURO_POPURO', 'Kopuro-Popuro.', at = { { 45, -353.00, -242.00, -41.00 }, { 241, -0.04, -22.59, -3.75 } } },
    { 'KORORO', 'Kororo.', at = { { 241, -11.88, 5.51, -2.75 }, { 254, 207.15, -654.50, 22.84 } } },
    { 'KUOH_RHEL', 'Kuoh Rhel.', at = { { 241, 131.44, -102.72, -5.00 }, { 254, 72.95, 284.82, -47.74 } } },
    { 'KUZAH_HPIROHPON', 'Kuzah Hpirohpon.', at = { { 241, -80.07, -127.69, -2.25 } } },
    { 'MATATA', 'Matata.', at = { { 241, 131.83, -108.15, -5.00 } } },
    { 'MERIRI', 'Meriri.', at = { { 241, -76.47, -128.34, -2.55 } } },
    -- LSB: removed cutscene_only entries (zones 249).
    { 'PERIH_VASHAI', 'Perih Vashai.', at = { { 241, 117.50, 90.45, -3.70 } } },
    { 'RAKOH_BUUMA', 'Rakoh Buuma.', at = { { 241, 110.46, -24.05, -5.40 } } },
    { 'RETTO_MARUTTO', 'Retto-Marutto.', at = { { 241, -6.14, -132.64, -5.55 } } },
    { 'ROBERTA', 'Roberta.', at = { { 241, 22.00, -157.12, -4.25 } } },
    { 'SARIALE', 'Sariale.', at = { { 241, 136.11, -126.83, -5.25 } } },
    { 'SHIH_TAYUUN', 'Shih Tayuun.', at = { { 241, -3.06, -131.37, -5.25 } } },
    { 'SONI_MUNI', 'Soni-Muni.', at = { { 215, -154.00, -183.00, 20.00 }, { 241, -18.37, -59.80, 1.75 } } },
    { 'TAPOH_LIHZEH', 'Tapoh Lihzeh.', at = { { 218, -217.41, 119.49, -7.31 }, { 241, 51.01, 54.40, -3.75 } } },
    { 'TELDRO_KESDRODO', 'Teldro-Kesdrodo.', at = { { 241, 96.90, -25.38, -5.23 } } },
    { 'UMUMU', 'Umumu.', at = { { 241, 32.58, 141.37, -5.25 } } },
    { 'VARUN', 'Varun.', at = { { 241, 7.80, -10.06, -2.50 } } },
    { 'WETATA', 'Wetata.', at = { { 241, -23.82, -44.57, 2.53 } } },
    { 'YONOLALA', 'Yonolala.', at = { { 241, 97.52, -24.07, -5.27 } } },

    -- Zeruhn Mines (172)
    { 'ZELMAN', 'Zelman.', at = { { 172, 17.09, -52.99, 7.70 } } },

    -- Bastok Markets [S] (87)
    { 'HIERONYMUS', 'Hieronymus.', at = { { 87, -325.70, -51.15, -12.60 } } },
    { 'RADFORD', 'Radford.', at = { { 87, -205.30, 26.87, -8.00 } } },
    { 'RAGINMUND', 'Raginmund.', at = { { 87, -59.18, -139.00, -4.00 } } },

    -- Fort Karugo-Narugo [S] (96)
    { 'PECCA_POCCA', 'Pecca-Pocca.', at = { { 96, -162.98, -155.10, -68.00 } } },

    -- Garlaige Citadel [S] (164)
    { 'DIORDINNE', 'Diordinne.', at = { { 164, -107.78, 193.66, 0.00 } } },
    { 'FONDACTIONT', 'Fondactiont.', at = { { 164, -95.21, 195.62, 0.00 } } },

    -- Southern San d'Oria [S] (80)
    { 'RASDINICE', 'Rasdinice.', at = { { 80, -8.03, -34.92, 1.20 } } },

    -- Windurst Waters [S] (94)
    { 'EMHI_TCHAORYO', 'Emhi Tchaoryo.', at = { { 94, 10.58, 32.68, -1.48 } } },
    -- LSB: removed cutscene_only entries (zones 230).
    { 'HAMPU_KAMPU', 'Hampu-Kampu.', at = { { 94, -115.60, -158.70, -1.00 } } },

    -- Abyssea - Altepa (218)
    -- LSB: removed cutscene_only entries (zones 87, 88, 89, 126, 165, 237).
    { 'VOLKER', 'Volker.', at = { { 218, -318.14, -167.05, -0.59 } } },

    -- Abyssea - Grauberg (254)
    -- LSB: removed cutscene_only entries (zones 77, 87, 88, 102, 130, 137, 147, 165, 168, 172, 179, 181, 193, 196, 204, 206, 237).
    { 'ZEID', 'Zeid.', at = { { 254, -511.30, -775.87, 25.35 } } },

    -- People without a known position
    { 'AHGDEEN', 'Ahgdeen.', npc = true },
    { 'ANTJE', 'Antje.', npc = true },
    { 'BILOPDOP', 'Bilopdop.', npc = true },
    { 'BLACKTATTOO_VEDOOL_JA', 'Blacktattoo Vedool Ja.', npc = true },
    { 'BOSTILLETTE', 'Bostillette.', npc = true },
    { 'CAPTAIN_ANTJE', 'Captain Antje.', npc = true },
    { 'CHANOIX', 'Chanoix.', npc = true },
    { 'CLAVAUERT_B_CHANOIX', 'Clavauert B Chanoix.', npc = true },
    { 'CYRANUCE', 'Cyranuce.', npc = true },
    { 'DELOKNOK', 'Deloknok.', npc = true },
    { 'FALZUM', 'Falzum.', npc = true },
    { 'GALIWAO', 'Galiwao.', npc = true },
    { 'GENERAL_AFKAAM', 'General Afkaam.', npc = true },
    { 'HAWK_NOSE', 'Hawk Nose.', npc = true },
    { 'ISWEEN', 'Isween.', npc = true },
    { 'KAA_TORU_NPC', 'Kaa Toru.', npc = true },
    { 'KADJAYA', 'Kadjaya.', npc = true },
    { 'KARAZAHM', 'Karazahm.', npc = true },
    { 'KLARA', 'Klara.', npc = true },
    { 'LILIROON', 'Liliroon.', npc = true },
    { 'MELVIEN_NPC', 'Melvien.', npc = true },
    { 'PESOSO', 'Pesoso.', npc = true },
    { 'PRESIDENT_KARST', 'President Karst.', npc = true },
    { 'PRINCE_TRION', 'Prince Trion.', npc = true },
    { 'PROF_SCHULTZ', 'Prof. Schultz.', npc = true },
    { 'PROFESSOR_CHANOIX', 'Professor Chanoix.', npc = true },
    { 'RARCASMEULT', 'Rarcasmeult.', npc = true },
    { 'SALWA_MOLWA', 'Salwa-Molwa.', npc = true },
    { 'SHADOWHAND_KAJEEL_JA', 'Shadowhand Kajeel Ja.', npc = true },
    { 'UMARID', 'Umarid.', npc = true },
    { 'VALAINERAL', 'Valaineral.', npc = true },
    { 'VCS_TRAINER', 'VCS Trainer.', npc = true },
    { 'WAWAROON', 'Wawaroon.', npc = true },
    { 'WHITETATTOO_RAHOOL_JA', 'Whitetattoo Rahool Ja.', npc = true },
    { 'WOLFRAM', 'Wolfram.', npc = true },
    { 'ZURTERMOR', 'Zurtermor.', npc = true },
}

-- The same zones in the Crystal War, "[S]" in their names. The ones of Abyssea are in the second list.
local PAST, ABYSSEA = {}, {}

for _, id in ipairs({
    80, 81, 82, 83, 84, 85, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99,
    136, 137, 138, 155, 156, 164, 171, 175, 182,
}) do
    PAST[id] = true
end

for _, id in ipairs({ 15, 45, 132, 215, 216, 217, 218, 253, 254, 255 }) do
    ABYSSEA[id] = true
end

local actor_mt = {
    __tostring = function(self)
        return self.text
    end,
}

local names, places = {}, {}

for _, row in ipairs(DEFINITIONS) do
    local id, text = row[1], row[2]

    ACTOR[id] = setmetatable({ actor_id = id, text = text, at = row.at }, actor_mt)

    if row.at ~= nil or row.npc then
        local name = row.name or text:gsub('%s*%(.*$', ''):gsub('%.$', '')

        if not row.plain then names[#names + 1] = name end

        places[name] = row.at
    end
end

-- Functions of the list. They are not in ACTOR itself, so pairs(ACTOR) gives only the actors.
local list = {}

-- The names shown in green in the steps (richtext.lua). Matching ignores case and apostrophes.
function list.names()
    return names
end

-- Every person with a known place: { [name] = { { zone id, x, y, height }, ... } }.
function list.places()
    return places
end

-- 'present', 'past' (Wings of the Goddess) or 'abyssea'. Takes a zone id, or its name as the quests write it.
function list.era(zone)
    if type(zone) == 'string' then
        zone = zone:lower()
        return zone:find('^%s*abyssea') and 'abyssea' or zone:find('[%(%[]s[%)%]]') and 'past' or 'present'
    end
    return PAST[zone] and 'past' or ABYSSEA[zone] and 'abyssea' or 'present'
end

return setmetatable(ACTOR, { __index = list })
