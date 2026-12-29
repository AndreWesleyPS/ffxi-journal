-- The regions of Vana'diel: where each one is on the picture of the world (from 0 to 512, placed by eye over
-- the coast lines and the borders of the picture) and its zones, in the order of the game.
-- `plan`: the file with the plan of a whole city, the first of one for each zone.

local WORLD_FILE, PAST_FILE, EAST_FILE, WEST_FILE = 5312, 53443, 53416, 53569

local TABS = {
    {
        name = "Vana'diel",
        file = WORLD_FILE,
        regions = {
            {
                name = "San d'Oria",
                x = 177,
                y = 158,
                zones = { 230, 231, 232, 233 },
                plan = { 5480, 5503, 5504, 5505 },
            },
            { name = 'Bastok', x = 221, y = 308, zones = { 234, 235, 236, 237 }, plan = { 5485, 5506, 5507, 5508 } },
            {
                name = 'Windurst',
                x = 349,
                y = 326,
                zones = { 238, 239, 240, 241, 242 },
                plan = { 5491, 5509, 5510, 5511 },
            },
            { name = 'Jeuno', x = 290, y = 198, zones = { 243, 244, 245, 246 }, plan = { 5496, 5512, 5513, 5514 } },
            { name = 'Ronfaure', x = 143, y = 176, zones = { 100, 101, 139, 140, 141, 142, 167, 190 } },
            { name = 'Zulkheim', x = 160, y = 224, zones = { 102, 103, 108, 193, 196, 248 } },
            { name = 'Norvallen', x = 243, y = 160, zones = { 1, 2, 104, 105, 149, 150, 195 } },
            { name = 'Gustaberg', x = 175, y = 322, zones = { 106, 107, 143, 144, 172, 173, 191 } },
            { name = 'Derfland', x = 240, y = 230, zones = { 109, 110, 147, 148, 197 } },
            { name = 'Sarutabaruta', x = 338, y = 298, zones = { 115, 116, 145, 146, 169, 170, 192, 194 } },
            { name = 'Kolshushu', x = 385, y = 262, zones = { 3, 4, 117, 118, 198, 213, 249 } },
            { name = 'Aragoneu', x = 350, y = 218, zones = { 7, 8, 119, 120, 151, 152, 200 } },
            { name = 'Fauregandi', x = 262, y = 122, zones = { 9, 10, 111, 166, 203, 204, 206 } },
            { name = 'Valdeaunia', x = 180, y = 98, zones = { 5, 6, 112, 161, 162, 165 } },
            { name = 'Qufim', x = 312, y = 164, zones = { 126, 127, 157, 158, 179, 184 } },
            { name = "Li'Telor", x = 425, y = 208, zones = { 121, 122, 153, 154, 202, 251 } },
            { name = 'Kuzotz', x = 84, y = 350, zones = { 114, 125, 168, 208, 209, 247 } },
            { name = 'Vollbow', x = 100, y = 256, zones = { 113, 128, 174, 201, 212 } },
            { name = 'Elshimo Lowlands', x = 412, y = 392, zones = { 123, 176, 250, 252 } },
            { name = 'Elshimo Uplands', x = 456, y = 366, zones = { 124, 159, 160, 163, 205, 207, 211 } },
            { name = "Tu'Lia", x = 335, y = 131, zones = { 130, 177, 178, 180, 181 } },
            { name = 'Movalpolos', x = 200, y = 268, zones = { 11, 12, 13 } },
            { name = 'Tavnazia', x = 100, y = 187, zones = { 26, 24, 25, 27, 28, 29, 30, 31, 32 } },
        },
    },
    {
        name = 'Aht Urhgan',
        file = EAST_FILE,
        regions = {
            { name = 'West Aht Urhgan', x = 428, y = 299, zones = { 50, 48, 52, 71 } },
            { name = 'Mamool Ja Savagelands', x = 274, y = 389, zones = { 51, 65, 66, 67, 68 } },
            { name = 'Halvung Territory', x = 289, y = 285, zones = { 61, 62, 63, 64 } },
            { name = 'Arrapago Islands', x = 240, y = 145, zones = { 53, 54, 55, 56, 57, 60, 69, 78, 79 } },
            { name = 'Ruins of Alzadaal', x = 360, y = 205, zones = { 72, 73, 74, 75, 76, 77 } },
        },
    },
    {
        name = 'Crystal War',
        file = PAST_FILE,
        regions = {
            { name = 'Ronfaure Front', x = 150, y = 168, zones = { 80, 81, 86, 85 } },
            { name = 'Norvallen Front', x = 243, y = 160, zones = { 82, 84, 175 } },
            { name = 'Gustaberg Front', x = 195, y = 316, zones = { 87, 88, 89, 93 } },
            { name = 'Derfland Front', x = 240, y = 230, zones = { 83, 90, 91, 92, 171 } },
            { name = 'Sarutabaruta Front', x = 340, y = 304, zones = { 94, 95, 96, 129 } },
            { name = 'Aragoneu Front', x = 350, y = 218, zones = { 97, 98, 99, 164 } },
            { name = 'Fauregandi Front', x = 262, y = 122, zones = { 136 } },
            { name = 'Valdeaunia Front', x = 180, y = 98, zones = { 137, 138, 155, 156 } },
        },
    },
    {
        name = 'Adoulin',
        file = WEST_FILE,
        regions = {
            { name = 'Sacred City of Adoulin', x = 385, y = 158, zones = { 256, 257, 258, 259, 284 } },
            {
                name = 'East Ulbuka Territory',
                x = 290,
                y = 115,
                zones = { 260, 261, 262, 263, 264, 265, 266, 267, 268, 269, 270, 271, 272, 273, 280, 281 },
            },
            { name = "Ra'Kaznar", x = 185, y = 175, zones = { 274, 275, 276, 133, 189 } },
        },
    },
    {
        name = 'Outros mundos',
        regions = {
            { name = 'Abyssea', zones = { 15, 45, 132, 215, 216, 217, 218, 253, 254, 255 } },
            { name = 'Promyvion', zones = { 14, 16, 17, 18, 19, 20, 21, 22, 23 } },
            { name = 'Lumoria', zones = { 33, 34, 35, 36 } },
            { name = 'Limbus', zones = { 37, 38 } },
            { name = 'Dynamis', zones = { 185, 186, 187, 188, 134, 135, 39, 40, 41, 42 } },
            { name = 'Escha', zones = { 288, 289, 291 } },
        },
    },
}

return TABS
