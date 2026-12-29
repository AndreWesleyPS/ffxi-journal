-- Artifact Armor (AF) of each job: the quests and what they give.
--
-- Source: the list the user gave (FFXI_Artifact_Armor_AF1_completo.csv, 132
-- rows, 22 jobs): the quest or way to get each piece, the piece and its
-- equipment level. It was checked against the Artifact Armor page of
-- horizonffxi.wiki, against the quests of the Journal (data/quests) and
-- against LandSandBoat (scripts/quests, enum/item.lua): the quests and the
-- coffers are the same in all the rows. Only the names of six pieces differ
-- (the list is followed): Healer's Briault (the wiki and LandSandBoat say
-- Bliaut), Rogue's Culotte, Sniping Bow, Anju / Zushio, Dancer's Toe Shoes
-- and Dowser's Wand / Filiae Bell.
--
-- tier: AF1, AF2, AF3 (the three quests of the chain), Hands (Borghertz),
-- Coffer, Crafted (made with materials traded to an NPC), Special (the
-- "special" ones of the Scholar, as the list names them), First quest and
-- Quest (Geomancer and Rune Fencer).
-- Each row has quest = "name", coffer = "place", craft = "who or where" or
-- special = "name". level is empty when the list does not give it.

return {
    {
        job = 'Warrior',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Razor Axe', level = 40, quest = 'The Doorman' },
            { tier = 'AF2', slot = 'Feet', piece = 'Fighter\'s Calligae', level = 52, quest = 'The Talekeeper\'s Truth' },
            { tier = 'AF3', slot = 'Body', piece = 'Fighter\'s Lorica', level = 60, quest = 'The Talekeeper\'s Gift' },
            { tier = 'Hands', slot = 'Hands', piece = 'Fighter\'s Mufflers', level = 54, quest = 'Borghertz\'s Warring Hands' },
            { tier = 'Coffer', slot = 'Head', piece = 'Fighter\'s Mask', level = 56, coffer = 'Crawlers\' Nest' },
            { tier = 'Coffer', slot = 'Legs', piece = 'Fighter\'s Cuisses', level = 58, coffer = 'Castle Zvahl Baileys' },
        },
    },
    {
        job = 'Monk',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Beat Cesti', level = 42, quest = 'Ghosts of the Past' },
            { tier = 'AF2', slot = 'Feet', piece = 'Temple Gaiters', level = 52, quest = 'The First Meeting' },
            { tier = 'AF3', slot = 'Legs', piece = 'Temple Hose', level = 60, quest = 'True Strength' },
            { tier = 'Hands', slot = 'Hands', piece = 'Temple Gloves', level = 54, quest = 'Borghertz\'s Striking Hands' },
            { tier = 'Coffer', slot = 'Head', piece = 'Temple Crown', level = 56, coffer = 'Garlaige Citadel' },
            { tier = 'Coffer', slot = 'Body', piece = 'Temple Cyclas', level = 58, coffer = 'Beadeaux' },
        },
    },
    {
        job = 'White Mage',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Blessed Hammer', level = 41, quest = 'Messenger from Beyond' },
            { tier = 'AF2', slot = 'Feet', piece = 'Healer\'s Duckbills', level = 52, quest = 'Prelude of Black and White' },
            { tier = 'AF3', slot = 'Body', piece = 'Healer\'s Briault', level = 58, quest = 'Pieuje\'s Decision' },
            { tier = 'Hands', slot = 'Hands', piece = 'Healer\'s Mitts', level = 60, quest = 'Borghertz\'s Healing Hands' },
            { tier = 'Coffer', slot = 'Head', piece = 'Healer\'s Cap', level = 54, coffer = 'Garlaige Citadel' },
            { tier = 'Coffer', slot = 'Legs', piece = 'Healer\'s Pantaloons', level = 56, coffer = 'Crawlers\' Nest' },
        },
    },
    {
        job = 'Black Mage',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Casting Wand', level = 41, quest = 'The Three Magi' },
            { tier = 'AF2', slot = 'Feet', piece = 'Wizard\'s Sabots', level = 52, quest = 'Recollections' },
            { tier = 'AF3', slot = 'Head', piece = 'Wizard\'s Petasos', level = 60, quest = 'The Root of the Problem' },
            { tier = 'Hands', slot = 'Hands', piece = 'Wizard\'s Gloves', level = 54, quest = 'Borghertz\'s Sorcerous Hands' },
            { tier = 'Coffer', slot = 'Legs', piece = 'Wizard\'s Tonban', level = 56, coffer = 'The Eldieme Necropolis' },
            { tier = 'Coffer', slot = 'Body', piece = 'Wizard\'s Coat', level = 58, coffer = 'Davoi' },
        },
    },
    {
        job = 'Red Mage',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Fencing Degen', level = 41, quest = 'The Crimson Trial' },
            { tier = 'AF2', slot = 'Feet', piece = 'Warlock\'s Boots', level = 52, quest = 'Enveloped in Darkness' },
            { tier = 'AF3', slot = 'Head', piece = 'Warlock\'s Chapeau', level = 60, quest = 'Peace for the Spirit' },
            { tier = 'Hands', slot = 'Hands', piece = 'Warlock\'s Gloves', level = 54, quest = 'Borghertz\'s Vermillion Hands' },
            { tier = 'Coffer', slot = 'Legs', piece = 'Warlock\'s Tights', level = 56, coffer = 'Garlaige Citadel' },
            { tier = 'Coffer', slot = 'Body', piece = 'Warlock\'s Tabard', level = 58, coffer = 'Castle Oztroja' },
        },
    },
    {
        job = 'Thief',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Marauder\'s Knife', level = 40, quest = 'The Tenshodo Showdown' },
            { tier = 'AF2', slot = 'Head', piece = 'Rogue\'s Bonnet', level = 54, quest = 'As Thick as Thieves' },
            { tier = 'AF3', slot = 'Feet', piece = 'Rogue\'s Poulaines', level = 60, quest = 'Hitting the Marquisate' },
            { tier = 'Hands', slot = 'Hands', piece = 'Rogue\'s Armlets', level = 52, quest = 'Borghertz\'s Sneaky Hands' },
            { tier = 'Coffer', slot = 'Legs', piece = 'Rogue\'s Culotte', level = 56, coffer = 'Castle Oztroja' },
            { tier = 'Coffer', slot = 'Body', piece = 'Rogue\'s Vest', level = 58, coffer = 'Castle Zvahl Baileys' },
        },
    },
    {
        job = 'Paladin',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Honor Sword', level = 42, quest = 'Sharpening the Sword' },
            { tier = 'AF2', slot = 'Feet', piece = 'Gallant Leggings', level = 52, quest = 'A Boy\'s Dream' },
            { tier = 'AF3', slot = 'Body', piece = 'Gallant Surcoat', level = 60, quest = 'Under Oath' },
            { tier = 'Hands', slot = 'Hands', piece = 'Gallant Gauntlets', level = 54, quest = 'Borghertz\'s Stalwart Hands' },
            { tier = 'Coffer', slot = 'Head', piece = 'Gallant Coronet', level = 56, coffer = 'Garlaige Citadel' },
            { tier = 'Coffer', slot = 'Legs', piece = 'Gallant Breeches', level = 58, coffer = 'Beadeaux' },
        },
    },
    {
        job = 'Dark Knight',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Raven Scythe', level = 43, quest = 'Dark Legacy' },
            { tier = 'AF2', slot = 'Feet', piece = 'Chaos Sollerets', level = 52, quest = 'Dark Puppet' },
            { tier = 'AF3', slot = 'Head', piece = 'Chaos Burgeonet', level = 60, quest = 'Blade of Evil' },
            { tier = 'Hands', slot = 'Hands', piece = 'Chaos Gauntlets', level = 54, quest = 'Borghertz\'s Shadowy Hands' },
            { tier = 'Coffer', slot = 'Legs', piece = 'Chaos Flanchard', level = 56, coffer = 'Davoi' },
            { tier = 'Coffer', slot = 'Body', piece = 'Chaos Cuirass', level = 58, coffer = 'Castle Oztroja' },
        },
    },
    {
        job = 'Beastmaster',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Barbaroi Axe', level = 40, quest = 'Wings of Gold' },
            { tier = 'AF2', slot = 'Feet', piece = 'Beast Gaiters', level = 52, quest = 'Scattered into Shadow' },
            { tier = 'AF3', slot = 'Legs', piece = 'Beast Trousers', level = 60, quest = 'A New Dawn' },
            { tier = 'Hands', slot = 'Hands', piece = 'Beast Gloves', level = 54, quest = 'Borghertz\'s Wild Hands' },
            { tier = 'Coffer', slot = 'Head', piece = 'Beast Helm', level = 56, coffer = 'Garlaige Citadel' },
            { tier = 'Coffer', slot = 'Body', piece = 'Beast Jackcoat', level = 58, coffer = 'Beadeaux' },
        },
    },
    {
        job = 'Bard',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Paper Knife', level = 40, quest = 'Painful Memory' },
            { tier = 'AF2', slot = 'Feet', piece = 'Choral Slippers', level = 52, quest = 'The Requiem' },
            { tier = 'AF3', slot = 'Body', piece = 'Choral Justaucorps', level = 58, quest = 'The Circle of Time' },
            { tier = 'Hands', slot = 'Hands', piece = 'Choral Cuffs', level = 60, quest = 'Borghertz\'s Harmonious Hands' },
            { tier = 'Coffer', slot = 'Head', piece = 'Choral Roundlet', level = 54, coffer = 'Crawlers\' Nest' },
            { tier = 'Coffer', slot = 'Legs', piece = 'Choral Cannions', level = 56, coffer = 'Castle Oztroja' },
        },
    },
    {
        job = 'Ranger',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Sniping Bow', level = 41, quest = 'Sin Hunting' },
            { tier = 'AF2', slot = 'Head', piece = 'Hunter\'s Beret', level = 54, quest = 'Fire and Brimstone' },
            { tier = 'AF3', slot = 'Feet', piece = 'Hunter\'s Socks', level = 60, quest = 'Unbridled Passion' },
            { tier = 'Hands', slot = 'Hands', piece = 'Hunter\'s Bracers', level = 52, quest = 'Borghertz\'s Chasing Hands' },
            { tier = 'Coffer', slot = 'Legs', piece = 'Hunter\'s Braccae', level = 56, coffer = 'Crawlers\' Nest' },
            { tier = 'Coffer', slot = 'Body', piece = 'Hunter\'s Jerkin', level = 58, coffer = 'Davoi' },
        },
    },
    {
        job = 'Samurai',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Magoroku', level = 42, quest = 'The Sacred Katana' },
            { tier = 'AF2', slot = 'Feet', piece = 'Myochin Sune-Ate', level = 52, quest = 'Yomi Okuri' },
            { tier = 'AF3', slot = 'Head', piece = 'Myochin Kabuto', level = 60, quest = 'A Thief in Norg!?' },
            { tier = 'Hands', slot = 'Hands', piece = 'Myochin Kote', level = 56, quest = 'Borghertz\'s Loyal Hands' },
            { tier = 'Coffer', slot = 'Legs', piece = 'Myochin Haidate', level = 54, coffer = 'Quicksand Caves' },
            { tier = 'Coffer', slot = 'Body', piece = 'Myochin Domaru', level = 58, coffer = 'Temple of Uggalepih' },
        },
    },
    {
        job = 'Ninja',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Anju / Zushio', level = 40, quest = '20 in Pirate Years' },
            { tier = 'AF2', slot = 'Legs', piece = 'Ninja Hakama', level = 52, quest = 'I\'ll Take the Big Box' },
            { tier = 'AF3', slot = 'Body', piece = 'Ninja Chainmail', level = 58, quest = 'True Will' },
            { tier = 'Hands', slot = 'Hands', piece = 'Ninja Tekko', level = 60, quest = 'Borghertz\'s Lurking Hands' },
            { tier = 'Coffer', slot = 'Feet', piece = 'Ninja Kyahan', level = 54, coffer = 'Sea Serpent Grotto' },
            { tier = 'Coffer', slot = 'Head', piece = 'Ninja Hatsuburi', level = 56, coffer = 'The Boyahda Tree' },
        },
    },
    {
        job = 'Dragoon',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Peregrine', level = 42, quest = 'A Craftsman\'s Work' },
            { tier = 'AF2', slot = 'Legs', piece = 'Drachen Brais', level = 52, quest = 'Chasing Quotas' },
            { tier = 'AF3', slot = 'Head', piece = 'Drachen Armet', level = 60, quest = 'Knight Stalker' },
            { tier = 'Hands', slot = 'Hands', piece = 'Drachen Finger Gauntlets', level = 56, quest = 'Borghertz\'s Dragon Hands' },
            { tier = 'Coffer', slot = 'Feet', piece = 'Drachen Greaves', level = 54, coffer = 'Quicksand Caves' },
            { tier = 'Coffer', slot = 'Body', piece = 'Drachen Mail', level = 58, coffer = 'Ifrit\'s Cauldron' },
        },
    },
    {
        job = 'Summoner',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Kukulcan\'s Staff', level = 41, quest = 'The Puppet Master' },
            { tier = 'AF2', slot = 'Legs', piece = 'Evoker\'s Spats', level = 52, quest = 'Class Reunion' },
            { tier = 'AF3', slot = 'Head', piece = 'Evoker\'s Horn', level = 60, quest = 'Carbuncle Debacle' },
            { tier = 'Hands', slot = 'Hands', piece = 'Evoker\'s Bracers', level = 54, quest = 'Borghertz\'s Calling Hands' },
            { tier = 'Coffer', slot = 'Feet', piece = 'Evoker\'s Pigaches', level = 56, coffer = 'Toraimarai Canal' },
            { tier = 'Coffer', slot = 'Body', piece = 'Evoker\'s Doublet', level = 58, coffer = 'Temple of Uggalepih' },
        },
    },
    {
        job = 'Blue Mage',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Immortal\'s Scimitar', level = 40, quest = 'Beginnings' },
            { tier = 'AF2', slot = 'Feet', piece = 'Magus Charuqs', level = 52, quest = 'Omens' },
            { tier = 'AF3', slot = 'Head', piece = 'Magus Keffiyeh', level = 60, quest = 'Transformations' },
            { tier = 'Crafted', slot = 'Legs', piece = 'Magus Shalwar', level = 54, craft = 'Lathuya - Aht Urhgan Whitegate (F-8)' },
            { tier = 'Crafted', slot = 'Hands', piece = 'Magus Bazubands', level = 56, craft = 'Lathuya - Aht Urhgan Whitegate (F-8)' },
            { tier = 'Crafted', slot = 'Body', piece = 'Magus Jubbah', level = 58, craft = 'Lathuya - Aht Urhgan Whitegate (F-8)' },
        },
    },
    {
        job = 'Corsair',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Trump Gun', level = 40, quest = 'Equipped for All Occasions' },
            { tier = 'AF2', slot = 'Legs', piece = 'Corsair\'s Culottes', level = 52, quest = 'Navigating the Unfriendly Seas' },
            { tier = 'AF3', slot = 'Head', piece = 'Corsair\'s Tricorne', level = 60, quest = 'Against All Odds' },
            { tier = 'Crafted', slot = 'Hands', piece = 'Corsair\'s Gants', level = 54, craft = 'Equipment commission (COR)' },
            { tier = 'Crafted', slot = 'Feet', piece = 'Corsair\'s Bottes', level = 56, craft = 'Equipment commission (COR)' },
            { tier = 'Crafted', slot = 'Body', piece = 'Corsair\'s Frac', level = 58, craft = 'Equipment commission (COR)' },
        },
    },
    {
        job = 'Puppetmaster',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'Turbo Animator', level = 40, quest = 'The Wayward Automaton' },
            { tier = 'AF2', slot = 'Legs', piece = 'Puppetry Churidars', level = 52, quest = 'Operation Teatime' },
            { tier = 'AF3', slot = 'Head', piece = 'Puppetry Taj', level = 60, quest = 'Puppetmaster Blues' },
            { tier = 'Crafted', slot = 'Feet', piece = 'Puppetry Babouches', level = 54, craft = 'Dhima Polevhia - Aht Urhgan Whitegate (J-8)' },
            { tier = 'Crafted', slot = 'Hands', piece = 'Puppetry Dastanas', level = 56, craft = 'Dhima Polevhia - Aht Urhgan Whitegate (J-8)' },
            { tier = 'Crafted', slot = 'Body', piece = 'Puppetry Tobe', level = 58, craft = 'Dhima Polevhia - Aht Urhgan Whitegate (J-8)' },
        },
    },
    {
        job = 'Dancer',
        rows = {
            { tier = 'AF1', slot = 'Weapon', piece = 'War Hoop', level = 40, quest = 'The Unfinished Waltz' },
            { tier = 'AF2', slot = 'Legs', piece = 'Dancer\'s Tights', level = 58, quest = 'The Road to Divadom' },
            { tier = 'AF3', slot = 'Body', piece = 'Dancer\'s Casaque', level = 60, quest = 'Comeback Queen' },
            { tier = 'Crafted', slot = 'Hands', piece = 'Dancer\'s Bangles', level = 52, craft = 'Commissioned through Olgald and crafters' },
            { tier = 'Crafted', slot = 'Head', piece = 'Dancer\'s Tiara', level = 54, craft = 'Commissioned through Olgald and crafters' },
            { tier = 'Crafted', slot = 'Feet', piece = 'Dancer\'s Toe Shoes', level = 56, craft = 'Commissioned through Olgald and crafters' },
        },
    },
    {
        job = 'Scholar',
        rows = {
            { tier = 'AF1', slot = 'Spell', piece = 'Klimaform', level = 46, quest = 'On Sabbatical' },
            { tier = 'AF2', slot = 'Hands', piece = 'Scholar\'s Bracers', level = 52, quest = 'Downward Helix' },
            { tier = 'AF3', slot = 'Head', piece = 'Scholar\'s Mortarboard', level = 60, quest = 'Seeing Blood-red' },
            { tier = 'Special', slot = 'Feet', piece = 'Scholar\'s Loafers', level = 54, special = 'Scholar\'s Loafers Quest' },
            { tier = 'Special', slot = 'Legs', piece = 'Scholar\'s Pants', level = 56, special = 'Scholar\'s Pants Quest' },
            { tier = 'Special', slot = 'Body', piece = 'Scholar\'s Gown', level = 58, special = 'Scholar\'s Gown Quest' },
        },
    },
    {
        job = 'Geomancer',
        rows = {
            { tier = 'First quest', slot = 'Weapon', piece = 'Dowser\'s Wand / Filiae Bell', quest = 'For Whom the Bell Tolls' },
            { tier = 'Quest', slot = 'Hands', piece = 'Geomancy Mitaines', level = 99, quest = 'The Bloodline of Zacariah' },
            { tier = 'Quest', slot = 'Legs', piece = 'Geomancy Pants', level = 99, quest = 'The Communion' },
            { tier = 'Crafted', slot = 'Head', piece = 'Geomancy Galero', level = 99, craft = 'Equipment commission (GEO)' },
            { tier = 'Crafted', slot = 'Body', piece = 'Geomancy Tunic', level = 99, craft = 'Equipment commission (GEO)' },
            { tier = 'Crafted', slot = 'Feet', piece = 'Geomancy Sandals', level = 99, craft = 'Equipment commission (GEO)' },
        },
    },
    {
        job = 'Rune Fencer',
        rows = {
            { tier = 'First quest', slot = 'Weapon', piece = 'Beorc Sword', quest = 'Forging New Bonds' },
            { tier = 'Quest', slot = 'Legs', piece = 'Runeist Trousers', level = 99, quest = 'Legacies Lost and Found' },
            { tier = 'Quest', slot = 'Body', piece = 'Runeist Coat', level = 99, quest = 'Destiny\'s Device' },
            { tier = 'Crafted', slot = 'Head', piece = 'Runeist Bandeau', level = 99, craft = 'Equipment commission (RUN)' },
            { tier = 'Crafted', slot = 'Hands', piece = 'Runeist Mitons', level = 99, craft = 'Equipment commission (RUN)' },
            { tier = 'Crafted', slot = 'Feet', piece = 'Runeist Bottes', level = 99, craft = 'Equipment commission (RUN)' },
        },
    },
}
