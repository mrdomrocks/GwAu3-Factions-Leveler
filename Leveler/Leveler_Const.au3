#include-once

; Step indices, maps, quests, dialogs, models, and runtime state for the Factions leveler.

#Region Steps
; GUI / dispatcher order follows Py4GW create_bot_routine through the Eye of the North pool.
; After the pool: Gunnar's Hold, Kilroy Stonekin, farm until level 20, then An Unwelcome Guest.
; After Olias, remaining secondary professions are unlocked at the Great Temple.
; Cho and Zen missions use the ZaishenRunner mission routes.
Global Const $LEVELER_STEP_OVERLOOK = 0
Global Const $LEVELER_STEP_PARTY = 1
Global Const $LEVELER_STEP_SECONDARY = 2
Global Const $LEVELER_STEP_XUNLAI = 3
Global Const $LEVELER_STEP_WEAPON = 4
Global Const $LEVELER_STEP_ARMOR = 5
Global Const $LEVELER_STEP_DESTROY = 6
Global Const $LEVELER_STEP_BAGS = 7
Global Const $LEVELER_STEP_TO_CHO = 8
Global Const $LEVELER_STEP_SKILLS = 9
Global Const $LEVELER_STEP_CHO_MISSION = 10
Global Const $LEVELER_STEP_ATTR_1 = 11 ; Lost Treasure
Global Const $LEVELER_STEP_TENGU = 12
Global Const $LEVELER_STEP_THREAT = 13
Global Const $LEVELER_STEP_ROAD = 14
Global Const $LEVELER_STEP_SEITUNG = 15
Global Const $LEVELER_STEP_DESTROY_MON = 16
Global Const $LEVELER_STEP_TO_ZEN = 17
Global Const $LEVELER_STEP_SKILLS2 = 18
Global Const $LEVELER_STEP_ZEN_MISSION = 19
Global Const $LEVELER_STEP_TO_MARKET = 20
Global Const $LEVELER_STEP_TO_KC = 21
Global Const $LEVELER_STEP_MAX_ARMOR = 22
Global Const $LEVELER_STEP_DESTROY_SEITUNG = 23
Global Const $LEVELER_STEP_CURE = 24
Global Const $LEVELER_STEP_BURDEN = 25
Global Const $LEVELER_STEP_UNLOCK_MOX = 26
Global Const $LEVELER_STEP_TO_BOREAL = 27
Global Const $LEVELER_STEP_TO_EOTN = 28
Global Const $LEVELER_STEP_EOTN_POOL = 29
Global Const $LEVELER_STEP_TO_GUNNAR = 30
Global Const $LEVELER_STEP_KILROY = 31
Global Const $LEVELER_STEP_FARM_20 = 32
Global Const $LEVELER_STEP_ATTR_2 = 33 ; An Unwelcome Guest, after level 20
Global Const $LEVELER_STEP_TO_LA = 34
Global Const $LEVELER_STEP_TO_KAMADAN = 35
Global Const $LEVELER_STEP_TO_DOCKS = 36
Global Const $LEVELER_STEP_UNLOCK_OLIAS = 37
Global Const $LEVELER_STEP_UNLOCK_PROFS = 38
Global Const $LEVELER_STEP_DONE = 39
Global Const $LEVELER_STEP_COUNT = 40
Global Const $LEVELER_ROUTE_ID = "py4gw-zaishen-secondary-unlock"

Global $g_as_StepNames[$LEVELER_STEP_COUNT] = [ _
		"Exit Monastery Overlook", _
		"Quest: Forming A Party", _
		"Unlock Secondary Profession", _
		"Unlock Xunlai Storage", _
		"Craft Weapon", _
		"Craft Monastery Armor", _
		"Destroy Starter Armor", _
		"Extend Inventory", _
		"To Minister Cho's Estate", _
		"Unlock Skills Trainer", _
		"Minister Cho's Estate Mission", _
		"Quest: Lost Treasure", _
		"Quest: Warning the Tengu", _
		"Quest: The Threat Grows", _
		"Quest: The Road Less Traveled", _
		"Craft Seitung Armor", _
		"Destroy Monastery Armor", _
		"To Zen Daijun", _
		"Complete Skills Training", _
		"Zen Daijun Mission", _
		"To Marketplace", _
		"To Kaineng Center", _
		"Craft Max Armor", _
		"Destroy Seitung Armor", _
		"Quest: The Search For A Cure", _
		"Quest: A Master's Burden", _
		"Unlock Mox", _
		"To Boreal Station", _
		"To Eye of the North", _
		"Unlock Eye of the North Pool", _
		"To Gunnar's Hold", _
		"Unlock Kilroy Stonekin", _
		"Farm Until Level 20", _
		"Quest: An Unwelcome Guest", _
		"To Lion's Arch", _
		"To Kamadan", _
		"To Consulate Docks", _
		"Unlock Olias", _
		"Unlock Remaining Secondary Professions", _
		"Done" _
		]
Global $g_ab_StepDone[$LEVELER_STEP_COUNT]
#EndRegion Steps

#Region Maps
; Outposts and explorables this run travels (GwAu3 map labels).
Global Const $MAP_MONASTERY_OVERLOOK = 212 ; Monastery Overlook
Global Const $MAP_SHING_JEA = 242 ; Shing Jea Monastery
Global Const $MAP_SUNQUA_VALE = 238 ; Sunqua Vale
Global Const $MAP_LINNOK = 252 ; Linnok Courtyard
Global Const $MAP_CHO_OUTPOST = 214 ; Minister Cho's Estate (mission outpost)
Global Const $MAP_RAN_MUSU = 251 ; Ran Musu Gardens
Global Const $MAP_CHO_EXPLORABLE = 245 ; Minister Cho's Estate (explorable)
Global Const $MAP_CHO_MISSION = 257 ; Minister Cho's Estate (mission area)
Global Const $MAP_KINYA = 236 ; Kinya Province
Global Const $MAP_TSUMEI = 249 ; Tsumei Village
Global Const $MAP_PANJIANG = 235 ; Panjiang Peninsula
Global Const $MAP_SAOSHANG = 313 ; Saoshang Trail
Global Const $MAP_SEITUNG = 250 ; Seitung Harbor
Global Const $MAP_JAYA = 196 ; Jaya Bluffs
Global Const $MAP_HAIJU = 237 ; Haiju Lagoon
; Haiju Lagoon portal on the Jaya Bluffs path mesh. 23616, 1587 is past the portal.
Global Const $JAYA_HAIJU_X = 23361
Global Const $JAYA_HAIJU_Y = 1590
; Brother Hanjui at the Haiju Lagoon gate. The portal behind him is 16058, -22830.
Global Const $HANJUI_GATE_X = 16489
Global Const $HANJUI_GATE_Y = -22213
Global Const $HAIJU_ZEN_PORTAL_X = 16058
Global Const $HAIJU_ZEN_PORTAL_Y = -22830
Global Const $MAP_ZEN_OP = 213 ; Zen Daijun (mission outpost)
Global Const $MAP_ZEN_EXP = 246 ; Zen Daijun (explorable / Unwelcome Guest)
Global Const $MAP_ZEN_MISSION = 258 ; Zen Daijun (mission area)
Global Const $MAP_KAINENG_DOCKS = 302 ; Kaineng Docks
Global Const $MAP_MARKETPLACE = 303 ; The Marketplace
Global Const $MAP_BUKDEK = 240 ; Bukdek Byway
Global Const $MAP_WAJJUN = 239 ; Wajjun Bazaar
Global Const $MAP_KAINENG = 194 ; Kaineng Center
Global Const $MAP_TUNNELS = 692 ; Tunnels Below Cantha
Global Const $MAP_BOREAL = 675 ; Boreal Station
Global Const $MAP_ICE_CLIFF = 499 ; Ice Cliff Chasms
Global Const $MAP_EOTN = 642 ; Eye of the North
Global Const $MAP_EOTN_EVENT = 821 ; Eye of the North during the current event
Global Const $MAP_HOM = 646 ; Hall of Monuments
Global Const $MAP_AB = 849 ; Auspicious Beginnings
Global Const $MAP_NORRHART = 548 ; Norrhart Domains
Global Const $MAP_GUNNAR = 644 ; Gunnar's Hold
Global Const $MAP_KILROY = 703 ; Kilroy's Punchout Training
Global Const $MAP_FRONIS = 704 ; Fronis Irontoe's Lair
Global Const $MAP_LIONS_ARCH = 55 ; Lion's Arch
Global Const $MAP_LIONS_ARCH_WINTERSDAY = 809 ; Lion's Arch during Wintersday
Global Const $MAP_BEJUNKAN = 290 ; Bejunkan Pier
Global Const $MAP_LIONS_GATE = 415 ; Lion's Gate
Global Const $MAP_KC_SUNSPEARS = 400 ; Kaineng Center (Sunspears in Cantha)
Global Const $MAP_KAMADAN = 449 ; Kamadan, Jewel of Istan
Global Const $MAP_KAMADAN_WINTERSDAY = 819 ; Kamadan during Wintersday
Global Const $MAP_SUN_DOCKS = 543 ; Sun Docks
Global Const $MAP_CONSULATE = 429 ; Consulate
Global Const $MAP_DOCKS = 493 ; Consulate Docks
Global Const $MAP_BLOODSTONE_FEN = 471 ; Bloodstone Fen
Global Const $MAP_GTOB = 248 ; Great Temple of Balthazar
Global Const $MAP_UNDERCITY = 241 ; The Undercity
Global Const $MAP_VIZUNAH = 291 ; Vizunah Square (Local Quarter)
Global Const $MAP_VIZUNAH_MISSION = 215 ; Vizunah Square mission
Global Const $MAP_DRAGONS_THROAT = 274 ; Dragon's Throat
Global Const $MAP_SHADOWS_PASSAGE = 232 ; Shadow's Passage
Global Const $MAP_NAHPUI = 216 ; Nahpui Quarter (mission outpost)
Global Const $MAP_NAHPUI_MISSION = 265 ; Nahpui Quarter mission
Global Const $MAP_SENJI = 51 ; Senji's Corner
; The Purveyor. Dialog 0x8D grants the infinite salvage and identification kits.
Global Const $PURVEYOR_X = -6937.35
Global Const $PURVEYOR_Y = -4997.84
Global Const $DIALOG_PURVEYOR_KITS = 0x8D
Global Const $MAP_LONGEYE = 650 ; Longeye's Ledge
Global Const $MAP_BJORA = 482 ; Bjora Marches
Global Const $MAP_JAGA = 546 ; Jaga Moraine
Global Const $MAP_EMBARK = 857 ; Embark Beach

#EndRegion Maps

#Region Quests
; Story and unlock quest IDs (GwAu3 quest labels).
Global Const $QUEST_FORMING_A_PARTY = 440 ; Forming a Party
Global Const $QUEST_SECONDARY = 317 ; Choose Your Secondary Profession
Global Const $QUEST_FORMAL_INTRO = 318 ; A Formal Introduction
Global Const $QUEST_LOST_TREASURE = 346 ; Lost Treasure
Global Const $QUEST_WARNING_TENGU = 339 ; Warning the Tengu
Global Const $QUEST_THREAT_GROWS = 340 ; The Threat Grows
Global Const $QUEST_JOURNEY_MASTER = 341 ; Journey to the Master
Global Const $QUEST_ROAD_LESS = 342 ; The Road Less Traveled
Global Const $QUEST_LOOKING_TROUBLE = 343 ; Looking For Trouble
Global Const $QUEST_TO_RESCUE = 344 ; To the Rescue
Global Const $QUEST_TO_ZEN = 345 ; To Zen Daijun
Global Const $QUEST_MASTERS_BURDEN = 349 ; A Master's Burden
Global Const $QUEST_SEARCH_CURE = 336 ; The Search for a Cure
Global Const $QUEST_BROTHER_TOSAI = 337 ; Seek out Brother Tosai
Global Const $QUEST_EARTH_MOVE = 821 ; I Feel the Earth Move Under Cantha's Feet
Global Const $QUEST_AGAINST_DESTROYERS = 913 ; Against the Destroyers
Global Const $QUEST_MISSING_VANGUARD = 793 ; The Missing Vanguard
Global Const $QUEST_NORTHERN_ALLIES = 905 ; Northern Allies
Global Const $QUEST_KNOWLEDGEABLE_ASURA = 915 ; The Knowledgeable Asura
Global Const $QUEST_UNWELCOME = 348 ; An Unwelcome Guest
Global Const $QUEST_NORNBEAR = 808 ; Tracking the Nornbear
Global Const $QUEST_PUNCH_CLOWN = 858 ; Punch the Clown
Global Const $QUEST_PUNCH_EXTRAVAGANZA = 856 ; Kilroy Stonekin's Punch-Out Extravaganza!
Global Const $QUEST_CHAOS_KRYTA = 479 ; Chaos in Kryta
Global Const $QUEST_SUNSPEARS_CANTHA = 724 ; Sunspears in Cantha
Global Const $QUEST_OLIAS = 782 ; All for One and One for Justice

#EndRegion Quests

#Region Dialogs
; Ui_Dialog values for accept / update / reward.
Global Const $DIALOG_EXIT_OVERLOOK = 0x85
Global Const $DIALOG_GENERIC_TALK = 0x84
Global Const $DIALOG_FORMING_ACCEPT = 0x81B801
Global Const $DIALOG_FORMING_COMPLETE = 0x81B807
Global Const $DIALOG_SECONDARY_MESMER = 0x813D08
Global Const $DIALOG_SECONDARY_OTHER = 0x813D0E
Global Const $DIALOG_SECONDARY_COMPLETE = 0x813D07
Global Const $DIALOG_FORMAL_ACCEPT = 0x813E01
Global Const $DIALOG_FORMAL_STEP = 0x813E04
Global Const $DIALOG_FORMAL_TOGO_TALK = 0x15
Global Const $DIALOG_FORMAL_TOGO_DONE = 0x18
Global Const $DIALOG_FORMAL_ZUI = 0x800008
Global Const $DIALOG_FORMAL_ZUI_2 = 0x800009
Global Const $DIALOG_FORMAL_ZUI_2_TALK = 0x19
Global Const $DIALOG_FORMAL_SKIP = 0x80000B
Global Const $DIALOG_FORMAL_COMPLETE = 0x813E07
Global Const $DIALOG_FORMAL_KAYAO_ACCEPT = 0x17
Global Const $TOGO_SUNQUA_X = 20007.00
Global Const $TOGO_SUNQUA_Y = -7747.00
Global Const $ZUI_SUNQUA_X = 6637.00
Global Const $ZUI_SUNQUA_Y = 16147.00
Global Const $KAYAO_CHO_X = 7884.00
Global Const $KAYAO_CHO_Y = -10029.00
Global Const $DIALOG_XUNLAI_1 = 0x800001
Global Const $DIALOG_XUNLAI_2 = 0x800002
Global Const $DIALOG_LOST_TREASURE_ACCEPT = 0x815A01
Global Const $DIALOG_LOST_TREASURE_STEP = 0x815A04
Global Const $DIALOG_LOST_TREASURE_COMPLETE = 0x815A07
Global Const $DIALOG_TENGU_ACCEPT = 0x815301
Global Const $DIALOG_TENGU_STEP = 0x815304
Global Const $DIALOG_TENGU_COMPLETE = 0x815307
#EndRegion Dialogs

#Region Waypoints
; Lost Treasure path in Ran Musu and Cho explorable.
Global Const $LOST_TOWN_APPROACH_X = 16184.75
Global Const $LOST_TOWN_APPROACH_Y = 19001.78
Global Const $LOST_TOWN_PATH1_X = 13713.27
Global Const $LOST_TOWN_PATH1_Y = 18504.61
Global Const $LOST_TOWN_PATH2_X = 14576.15
Global Const $LOST_TOWN_PATH2_Y = 17817.62
Global Const $LOST_TOWN_PATH3_X = 15824.60
Global Const $LOST_TOWN_PATH3_Y = 18817.90
Global Const $LOST_TOWN_PORTAL_X = 17005
Global Const $LOST_TOWN_PORTAL_Y = 19787
Global Const $LOST_CHO_START_X = -17979.38
Global Const $LOST_CHO_START_Y = -493.08
Global Const $LOST_CHO_END_X = 20660.90
Global Const $LOST_CHO_END_Y = -9207.07
Global Const $LOST_CHO_END_RANGE = 2500
; Raitahn Nem stops for good when enemies ahead of him die early, so fights stay beside him.
Global Const $LOST_ESCORT_ENEMY_RANGE = 1150
Global Const $LOST_ESCORT_PLAYER_RANGE = 850
; Seitung Harbor armor crafter. The crafter stands at the east end of a dead end.
Global Const $SEITUNG_CRAFTER_X = 20508.00
Global Const $SEITUNG_CRAFTER_Y = 9497.00
Global Const $SEITUNG_CRAFTER_APPROACH_X = 19823.66
Global Const $SEITUNG_CRAFTER_APPROACH_Y = 9547.78
Global Const $SEITUNG_CRAFTER_FRONT_X = 20250.00
Global Const $SEITUNG_CRAFTER_FRONT_Y = 9500.00
; Seitung Harbor arrival and the merchant. Walking to the Xunlai chest leaves Mei Ling at spawn.
Global Const $SEITUNG_SPAWN_X = 16375.00
Global Const $SEITUNG_SPAWN_Y = 13366.00
Global Const $SEITUNG_MERCHANT_X = 17290.00
Global Const $SEITUNG_MERCHANT_Y = 12426.00
Global Const $SEITUNG_SPAWN_RANGE = 1800
; Warning the Tengu.
Global Const $TENGU_ANG_X = 15846
Global Const $TENGU_ANG_Y = 19013
Global Const $TENGU_PORTAL_X = 14730
Global Const $TENGU_PORTAL_Y = 15176
Global Const $TENGU_SOAR_X = -1023
Global Const $TENGU_SOAR_Y = 4844
Global Const $TENGU_AFFLICTED_X = -5011
Global Const $TENGU_AFFLICTED_Y = 732
; Ran Musu Gardens from Ang the Tengu to the south gate into Kinya Province.
; A straight walk from Ang leaves the garden paths.
Global Const $g_af_RanMusuSouthRoute[20][2] = [ _
		[15847, 19002], [15647, 18829], [15497, 18627], [15347, 18367], [15197, 18107], [14997, 17934], _
		[14747, 17789], [14697, 17587], [14722, 17429], [14797, 17183], [14947, 16923], [14947, 16808], _
		[14897, 16664], [14747, 16404], [14597, 16144], [14597, 15855], [14697, 15682], [14747, 15538], _
		[14697, 15278], [14747, 15191] _
		]
; Kinya Province from the Ran Musu gate, west along the road, then south to Soar Honorclaw and the Afflicted.
; A straight walk from the gate hits the mountain. Each hop stays on the road.
Global Const $g_af_KinyaTenguRoute[138][2] = [ _
		[14597, 14758], [14297, 14758], [14047, 14845], [13847, 15018], [13597, 15105], [13297, 15163], _
		[12997, 15278], [12797, 15336], [12779, 15358], [12747, 15365], [12447, 15422], [12147, 15422], _
		[11847, 15422], [11547, 15422], [11247, 15422], [10947, 15422], [10647, 15422], [10397, 15451], _
		[10097, 15451], [9797, 15451], [9497, 15451], [9197, 15451], [8897, 15451], [8597, 15451], _
		[8372, 15610], [8297, 15653], [8206, 15642], [8097, 15624], [7947, 15567], [7747, 15422], _
		[7517, 15209], [7247, 15076], [6947, 15076], [6647, 15076], [6347, 15076], [6047, 15076], _
		[5747, 15076], [5447, 15076], [5147, 15076], [4847, 15076], [4547, 15076], [4247, 15076], _
		[3947, 15076], [3647, 15076], [3397, 14989], [3277, 14885], [2997, 14758], [2747, 14672], _
		[2597, 14412], [2447, 14210], [2297, 13950], [2147, 13690], [1947, 13517], [1797, 13257], _
		[1647, 12997], [1347, 12997], [1047, 12997], [747, 12997], [447, 12997], [147, 12997], _
		[-153, 12997], [-453, 12940], [-603, 12738], [-803, 12507], [-1103, 12391], [-1253, 12276], _
		[-1503, 12160], [-1653, 11900], [-1803, 11641], [-1953, 11381], [-2003, 11352], [-2203, 11294], _
		[-2453, 11265], [-2703, 11179], [-2953, 11092], [-3053, 10861], [-3003, 10601], [-2983, 10359], _
		[-3053, 10053], [-3153, 9822], [-3203, 9735], [-3203, 9447], [-3353, 9187], [-3453, 8956], _
		[-3603, 8696], [-3753, 8436], [-3853, 8148], [-3953, 7975], [-3953, 7744], [-3928, 7643], _
		[-3853, 7570], [-3603, 7513], [-3278, 7469], [-3003, 7368], [-2853, 7108], [-2703, 6849], _
		[-2503, 6618], [-2453, 6531], [-2203, 6502], [-2053, 6358], [-1853, 6185], [-1703, 5983], _
		[-1603, 5954], [-1537, 5960], [-1528, 5910], [-1353, 5867], [-1278, 5824], [-1153, 5584], _
		[-1048, 5569], [-1128, 5477], [-1203, 5290], [-1153, 5030], [-1053, 4857], [-1003, 4597], _
		[-953, 4279], [-1003, 4020], [-1153, 3760], [-1278, 3572], [-1269, 3515], [-1303, 3500], _
		[-1353, 3413], [-1453, 3125], [-1653, 2952], [-1803, 2692], [-2003, 2461], [-2253, 2259], _
		[-2503, 2114], [-2653, 1855], [-2903, 1768], [-3203, 1768], [-3453, 1739], [-3753, 1739], _
		[-4003, 1653], [-4203, 1450], [-4453, 1220], [-4653, 1046], [-4853, 873], [-5003, 729] _
		]
; Sunqua Vale from the Shing Jea Monastery exit to the Tsumei Village portal.
; A straight walk to the portal leaves the vale paths.
Global Const $g_af_SunquaTsumeiRoute[109][2] = [ _
		[20324, -8138], [20074, -8225], [19924, -8485], [19724, -8658], [19474, -8745], [19174, -8773], _
		[18999, -8990], [18962, -9032], [18924, -9033], [18674, -9149], [18374, -9091], [18274, -9091], _
		[17974, -8975], [17674, -8975], [17374, -8975], [17074, -8975], [16824, -8889], [16624, -8658], _
		[16608, -8640], [16574, -8629], [16544, -8629], [16499, -8644], [16324, -8716], [16149, -8903], _
		[15994, -9045], [15874, -9120], [15836, -9112], [15799, -9163], [15624, -9409], [15474, -9611], _
		[15324, -9870], [15074, -9957], [14774, -9957], [14474, -9957], [14174, -9957], [13874, -9957], _
		[13574, -9957], [13324, -10044], [13074, -10130], [12824, -10217], [12674, -10477], [12424, -10563], _
		[12124, -10563], [11824, -10563], [11524, -10563], [11449, -10635], [11124, -10910], [11024, -11141], _
		[10874, -11343], [10799, -11415], [10524, -11487], [10274, -11516], [9974, -11574], [9724, -11602], _
		[9624, -11660], [9324, -11631], [9124, -11487], [8924, -11314], [8624, -11314], [8324, -11314], _
		[8024, -11314], [7724, -11314], [7424, -11314], [7174, -11227], [6924, -11221], [6649, -11328], _
		[6424, -11429], [6249, -11501], [6049, -11675], [5874, -11747], [5699, -11934], [5424, -12122], _
		[5124, -12122], [4824, -12122], [4524, -12122], [4224, -12122], [3924, -12122], [3624, -12122], _
		[3324, -12122], [3024, -12122], [2724, -12122], [2424, -12122], [2124, -12122], [1824, -12122], _
		[1524, -12122], [1224, -12122], [924, -12122], [624, -12122], [324, -12122], [24, -12180], _
		[-226, -12174], [-426, -12174], [-626, -12238], [-876, -12295], [-1051, -12367], [-1226, -12555], _
		[-1426, -12728], [-1726, -12728], [-1976, -12873], [-2226, -13075], [-2426, -13248], [-2726, -13248], _
		[-3026, -13248], [-3326, -13248], [-3626, -13248], [-3926, -13248], [-4226, -13248], [-4526, -13248], _
		[-4826, -13248] _
		]
; Tsumei Village from the Sunqua Vale entrance to the Panjiang Peninsula gate.
; A straight walk to the gate leaves the village path.
Global Const $g_af_TsumeiPanjiangRoute[18][2] = [ _
		[-8726, -15904], [-8926, -16019], [-9176, -16106], [-9276, -16164], [-9293, -16196], [-9326, -16192], _
		[-9526, -16366], [-9776, -16452], [-10076, -16452], [-10376, -16452], [-10626, -16539], [-10801, -16698], _
		[-10926, -16712], [-11076, -16827], [-11276, -17030], [-11476, -17145], [-11576, -17318], [-11626, -17405] _
		]
; Sunqua Vale from the monastery gate, past the escort road, to Guardsman Zui.
; A shortest path across the vale leaves the road.
Global Const $g_af_SunquaZuiRoute[101][2] = [ _
		[20324, -8138], [20074, -8225], [19924, -8485], [19674, -8745], [19374, -8745], [19074, -8918], _
		[18774, -9149], [18474, -9120], [18274, -9091], [18174, -8975], [17874, -8975], [17574, -8975], _
		[17274, -8975], [16974, -8975], [16724, -8716], [16524, -8485], [16374, -8225], [16224, -7965], _
		[16074, -7705], [15874, -7359], [15724, -7099], [15574, -6839], [15374, -6551], [15224, -6291], _
		[15074, -6031], [14924, -5771], [14774, -5511], [14574, -5165], [14424, -4905], [14274, -4645], _
		[14074, -4299], [13924, -4039], [13774, -3779], [13574, -3433], [13424, -3173], [13274, -2856], _
		[13124, -2596], [12974, -2336], [12824, -2076], [12674, -1816], [12474, -1470], [12324, -1210], _
		[12174, -950], [11974, -604], [11774, -315], [11624, -55], [11474, 262], [11324, 522], _
		[11174, 782], [11024, 1042], [10824, 1388], [10674, 1648], [10624, 1908], [10724, 2254], _
		[10824, 2543], [10849, 2875], [10774, 3149], [10624, 3409], [10424, 3755], [10274, 4015], _
		[10124, 4275], [9974, 4592], [9824, 4852], [9974, 5112], [10124, 5372], [10249, 5732], _
		[10124, 6007], [9974, 6267], [9874, 6613], [9724, 6873], [9574, 7133], [9724, 7623], _
		[9624, 7912], [9524, 8258], [9324, 8663], [9074, 8865], [8874, 9096], [8574, 9269], _
		[8374, 9557], [8224, 9673], [8149, 9716], [8124, 9817], [8074, 10135], [7974, 10481], _
		[7824, 10741], [7774, 11116], [7774, 11463], [7774, 11809], [7724, 12127], [7524, 12473], _
		[7424, 12762], [7274, 13079], [7124, 13339], [6974, 13599], [6899, 13960], [6774, 14292], _
		[6724, 14667], [6574, 14927], [6524, 15360], [6574, 15677], [6624, 15879] _
		]

; Panjiang Peninsula from the Tsumei Village gate to Sister Tai.
; The shortest path leaves the peninsula road.
Global Const $g_af_PanjiangTaiRoute[118][2] = [ _
		[-22257, 16590], [-22107, 16330], [-22007, 15983], [-22007, 15637], [-21907, 15291], [-21757, 15031], _
		[-21482, 14843], [-21232, 14583], [-20907, 14425], [-20757, 14165], [-20557, 13876], [-20307, 13789], _
		[-20057, 13645], [-19707, 13385], [-19507, 13039], [-19357, 12779], [-19157, 12490], [-18857, 12317], _
		[-18557, 12317], [-18257, 12317], [-17907, 12173], [-17607, 12000], [-17257, 11913], [-16957, 11913], _
		[-16657, 11913], [-16357, 11913], [-16057, 11913], [-15757, 11913], [-15457, 11913], [-15157, 11913], _
		[-14857, 11798], [-14657, 11567], [-14408, 11365], [-14207, 11134], [-13907, 11018], [-13607, 10787], _
		[-13332, 10600], [-13057, 10412], [-12757, 10239], [-12457, 10239], [-12107, 10187], [-11807, 10123], _
		[-11457, 10066], [-11107, 9921], [-10857, 9719], [-10507, 9575], [-10257, 9373], [-9957, 9200], _
		[-9657, 9142], [-9357, 8969], [-9132, 8694], [-8957, 8449], [-8757, 8160], [-8407, 8074], _
		[-8107, 8016], [-7757, 7929], [-7457, 7814], [-7157, 7641], [-6807, 7554], [-6507, 7381], _
		[-6207, 7208], [-5857, 7063], [-5407, 6861], [-5107, 6688], [-4807, 6688], [-4507, 6688], _
		[-4207, 6688], [-3907, 6688], [-3607, 6688], [-3407, 6630], [-3257, 6544], [-2957, 6428], _
		[-2657, 6255], [-2357, 6255], [-2057, 6255], [-1757, 6255], [-1457, 6197], [-1132, 6096], _
		[-807, 5966], [-507, 5793], [-157, 5707], [143, 5533], [443, 5505], [743, 5505], _
		[1043, 5505], [1343, 5505], [1643, 5505], [1943, 5505], [2243, 5505], [2543, 5505], _
		[2843, 5505], [3143, 5505], [3443, 5505], [3743, 5505], [4093, 5418], [4443, 5389], _
		[4743, 5187], [4793, 5129], [4993, 5274], [5268, 5490], [5543, 5678], [5843, 5880], _
		[6173, 6065], [6393, 6284], [6643, 6544], [6918, 6789], [7093, 7034], [7343, 7237], _
		[7593, 7352], [7943, 7468], [8293, 7554], [8543, 7756], [8793, 7901], [9093, 7901], _
		[9393, 7901], [9693, 7901], [9993, 7901], [10093, 8074] _
		]

; Saoshang Trail from the Linnok gate, past the quest step, to Seitung Harbor.
; The shortest path leaves the trail.
Global Const $g_af_SaoshangRoute[75][2] = [ _
		[496, 10336], [746, 10596], [1096, 10682], [1296, 10856], [1621, 10755], [1746, 10625], _
		[1896, 10538], [2246, 10249], [2596, 10163], [2896, 9990], [3046, 9903], [3196, 10047], _
		[3396, 10336], [3596, 10567], [3846, 10827], [4046, 11115], [4246, 11346], [4396, 11606], _
		[4546, 11866], [4746, 12155], [4896, 12414], [5046, 12674], [5321, 12920], [5571, 13179], _
		[5821, 13439], [6196, 13454], [6496, 13546], [6796, 13685], [6946, 13771], [6996, 13829], _
		[7096, 13829], [7396, 13829], [7646, 13598], [7896, 13338], [8046, 13021], [8146, 12674], _
		[8296, 12414], [8496, 12068], [8571, 11880], [8546, 11693], [8396, 11433], [8246, 11115], _
		[8146, 10769], [8296, 10509], [8271, 10322], [8446, 10278], [8746, 10423], [9046, 10596], _
		[9346, 10798], [9596, 11029], [9796, 11260], [10021, 11534], [10296, 11722], [10596, 11895], _
		[10946, 12039], [11296, 12126], [11596, 12126], [11896, 12126], [12196, 12126], [12546, 12155], _
		[12846, 12212], [13146, 12328], [13446, 12386], [13746, 12501], [13896, 12588], [14096, 12617], _
		[14396, 12761], [14696, 12761], [14996, 12761], [15396, 12934], [15646, 13078], [15946, 13194], _
		[16246, 13252], [16546, 13194], [16596, 13165] _
		]

; Seitung Harbor from the arrival point to the Jaya Bluffs gate.
; The shortest path leaves the harbor road.
Global Const $g_af_SeitungJayaRoute[26][2] = [ _
		[18246, 11173], [18096, 11433], [18046, 11693], [18246, 12010], [18526, 12282], [18746, 12501], _
		[18971, 12746], [18946, 13078], [18946, 13367], [18896, 13685], [18696, 14031], [18546, 14291], _
		[18496, 14666], [18416, 14943], [18546, 15272], [18671, 15604], [18746, 15965], [18596, 16225], _
		[18446, 16485], [18146, 16485], [17846, 16485], [17671, 16730], [17396, 16976], [17146, 17178], _
		[16871, 17423], [16746, 17524] _
		]

; Bukdek Byway through the recorded crossings to Kaineng Center.
; A shortest path between those points leaves the byway.
Global Const $g_af_BukdekRoute[228][2] = [ _
		[14024, 5154], [13674, 5125], [13374, 5125], [13074, 5067], [12724, 5038], [12474, 4894], _
		[12324, 4807], [12224, 4663], [12024, 4345], [11874, 4086], [11724, 3826], [11574, 3508], _
		[11424, 3248], [11424, 2902], [11499, 2541], [11499, 2195], [11499, 1848], [11499, 1502], _
		[11449, 1155], [11499, 809], [11499, 463], [11499, 116], [11424, -216], [11299, -490], _
		[11274, -822], [11224, -1197], [11074, -1457], [10974, -1630], [10824, -1717], [10524, -1890], _
		[10224, -1890], [9924, -1890], [9624, -1890], [9324, -1890], [9024, -1890], [8724, -1890], _
		[8424, -1919], [8074, -1977], [7774, -2034], [7424, -2121], [7324, -2294], [7124, -2294], _
		[6774, -2381], [6474, -2381], [6174, -2381], [5874, -2381], [5574, -2381], [5274, -2381], _
		[4974, -2381], [4674, -2381], [4374, -2381], [4074, -2381], [3674, -2381], [3374, -2381], _
		[3074, -2381], [2774, -2381], [2474, -2381], [2174, -2381], [1874, -2381], [1574, -2381], _
		[1274, -2381], [974, -2381], [674, -2381], [374, -2381], [74, -2381], [-226, -2381], _
		[-526, -2381], [-720, -2334], [-726, -2208], [-876, -1890], [-1026, -1630], [-1126, -1284], _
		[-1126, -937], [-1101, -577], [-1101, -230], [-1101, 203], [-1176, 535], [-1276, 823], _
		[-1426, 1083], [-1576, 1343], [-1726, 1661], [-1926, 2007], [-2076, 2267], [-2176, 2556], _
		[-2126, 2873], [-2126, 3162], [-2001, 3494], [-1951, 3840], [-1926, 4201], [-1976, 4519], _
		[-1976, 4865], [-1976, 5211], [-1976, 5558], [-1976, 5731], [-2026, 5933], [-2176, 6193], _
		[-2476, 6193], [-2776, 6222], [-3076, 6251], [-3376, 6251], [-3676, 6222], [-3976, 6193], _
		[-4276, 6193], [-4376, 6077], [-4406, 5887], [-4526, 5587], [-4526, 5240], [-4626, 4952], _
		[-4676, 4634], [-4826, 4374], [-4876, 3999], [-4826, 3681], [-4776, 3306], [-4876, 2960], _
		[-4926, 2642], [-4926, 2296], [-4956, 1967], [-5026, 1603], [-5051, 1329], [-5076, 997], _
		[-5176, 708], [-5126, 390], [-5126, 217], [-5176, 15], [-5126, -245], [-5226, -591], _
		[-5376, -909], [-5476, -1197], [-5576, -1544], [-5626, -1861], [-5626, -2034], [-5726, -2150], _
		[-5876, -2410], [-6126, -2669], [-6426, -2843], [-6726, -2843], [-7026, -2843], [-7326, -2843], _
		[-7626, -2843], [-8076, -2756], [-8276, -2467], [-8476, -2121], [-8626, -1861], [-8776, -1601], _
		[-8976, -1370], [-9326, -1284], [-9376, -1197], [-9576, -1163], [-9826, -1342], [-10126, -1515], _
		[-10276, -1775], [-10151, -1356], [-10126, -995], [-10126, -649], [-10126, -302], [-10126, 44], _
		[-10126, 390], [-10126, 737], [-10176, 1054], [-10276, 1343], [-10626, 1603], [-10926, 1776], _
		[-11176, 1920], [-11376, 2094], [-11576, 2440], [-11626, 2700], [-11776, 2960], [-11826, 3162], _
		[-11826, 3335], [-11826, 3681], [-11876, 3941], [-11726, 4259], [-11726, 4605], [-11726, 4952], _
		[-11676, 5327], [-11676, 5673], [-11701, 6005], [-11701, 6352], [-11676, 6712], [-11626, 6972], _
		[-11476, 7290], [-11476, 7463], [-11426, 7665], [-11476, 7983], [-11476, 8329], [-11476, 8502], _
		[-11376, 8675], [-11176, 8964], [-11026, 9224], [-10876, 9484], [-10726, 9801], [-10676, 10061], _
		[-10626, 10321], [-10476, 10696], [-10406, 11060], [-10276, 11389], [-10026, 11707], [-9826, 11995], _
		[-9676, 12255], [-9576, 12601], [-9576, 12948], [-9576, 13294], [-9526, 13727], [-9576, 14045], _
		[-9526, 14305], [-9626, 14651], [-9476, 14911], [-9326, 15171], [-9426, 15459], [-9526, 15806], _
		[-9576, 16066], [-9276, 16296], [-9126, 16556], [-8976, 16816], [-8826, 17076], [-8676, 17336], _
		[-8376, 17509], [-8126, 17740], [-7876, 18000], [-7626, 18231], [-7426, 18577], [-7176, 18837], _
		[-6876, 19010], [-6926, 19270], [-6976, 19587], [-6876, 19876], [-6726, 20194], [-6676, 20396] _
		]

; Wajjun Bazaar along the Master's Burden walk to Jia.
; A shortest path between those points leaves the bazaar road.
Global Const $g_af_WajjunBurdenRoute[158][2] = [ _
		[11635, 15357], [11335, 15241], [11060, 15169], [10785, 14808], [10535, 14549], [10335, 14318], _
		[10185, 14058], [10085, 13769], [10235, 13509], [10535, 13336], [10835, 13163], [11035, 12932], _
		[11185, 12672], [11385, 12384], [11535, 12124], [11685, 11864], [11435, 11604], [11135, 11373], _
		[10885, 11171], [10585, 10998], [10285, 10940], [9985, 10940], [9735, 11200], [9585, 11460], _
		[9435, 11720], [9135, 11893], [8785, 11979], [8485, 11979], [8235, 12066], [8085, 11979], _
		[8110, 11619], [8135, 11200], [8160, 10839], [8160, 10493], [8135, 10161], [8185, 9901], _
		[8185, 9555], [8185, 9208], [8185, 8862], [8185, 8515], [8185, 8169], [8235, 7794], _
		[8035, 7620], [7735, 7620], [7435, 7620], [7135, 7620], [6785, 7649], [6485, 7649], _
		[6185, 7649], [5835, 7620], [5535, 7620], [5235, 7447], [5055, 7170], [4785, 6985], _
		[4535, 6754], [4235, 6581], [3985, 6668], [3685, 6668], [3385, 6668], [3035, 6697], _
		[2735, 6697], [2435, 6697], [2135, 6754], [1985, 6783], [1835, 6928], [1535, 7101], _
		[1235, 7101], [935, 7101], [635, 7101], [335, 7101], [35, 7101], [-265, 7101], _
		[-565, 7101], [-865, 7101], [-1165, 7101], [-1465, 7101], [-1615, 7014], [-1315, 6841], _
		[-1015, 6841], [-715, 6841], [-415, 6841], [-115, 6841], [185, 6783], [535, 6754], _
		[835, 6754], [1135, 6754], [1435, 6754], [1735, 6697], [1960, 6422], [2285, 6264], _
		[2585, 6264], [2885, 6264], [3185, 6264], [3485, 6264], [3785, 6264], [4135, 6235], _
		[4335, 6004], [4485, 5744], [4635, 5484], [4785, 5224], [4835, 4849], [4685, 4532], _
		[4535, 4272], [4585, 4012], [4735, 3752], [4885, 3492], [4885, 3146], [4835, 2886], _
		[4735, 2540], [4635, 2251], [4485, 1991], [4435, 1674], [4460, 1313], [4385, 952], _
		[4335, 692], [4485, 432], [4685, 86], [4835, -174], [4985, -434], [5185, -780], _
		[5335, -1040], [5485, -1300], [5685, -1646], [5805, -1923], [5835, -2252], [5685, -2512], _
		[5535, -2772], [5385, -3032], [5235, -3349], [5135, -3638], [4985, -3898], [4935, -4158], _
		[4785, -4475], [4635, -4735], [4685, -4995], [5035, -5024], [5285, -5168], [5635, -5254], _
		[5935, -5254], [6285, -5283], [6585, -5283], [6885, -5283], [7185, -5283], [7435, -5370], _
		[7735, -5399], [8035, -5428], [8335, -5428], [8685, -5457], [8985, -5514], [9335, -5543], _
		[9685, -5630], [9985, -5630], [10185, -5659], [10335, -5745], [10485, -5861], [10485, -6034], _
		[10585, -6323], [10785, -6669] _
		]

; Ice Cliff Chasms from the entry, past Jora, to Eye of the North.
; The shortest path leaves the cliff road.
Global Const $g_af_IceCliffRoute[162][2] = [ _
		[4780, -27898], [4530, -27753], [4205, -27652], [3930, -27436], [3780, -27320], [3730, -27234], _
		[3580, -26974], [3505, -26613], [3380, -26339], [3230, -26021], [3080, -25761], [3005, -25574], _
		[3030, -25386], [3080, -25069], [3080, -24780], [3130, -24347], [3280, -24029], [3380, -23885], _
		[3480, -23683], [3460, -23290], [3330, -22961], [3280, -22701], [3380, -22355], [3530, -22095], _
		[3480, -21835], [3280, -21489], [3130, -21229], [2980, -20969], [2780, -20738], [2530, -20479], _
		[2180, -20450], [1980, -20392], [1855, -20291], [1630, -20017], [1330, -20017], [980, -19930], _
		[630, -19843], [330, -19613], [80, -19410], [-270, -19266], [-570, -19122], [-870, -18920], _
		[-1170, -18804], [-1470, -18804], [-1770, -18804], [-2120, -18718], [-2420, -18660], [-2770, -18602], _
		[-2870, -18573], [-2920, -18371], [-3020, -18025], [-2870, -17736], [-2820, -17447], [-2720, -17159], _
		[-3020, -16928], [-3170, -16668], [-3370, -16379], [-3570, -16033], [-3720, -15773], [-3820, -15600], _
		[-3770, -15513], [-3470, -15282], [-3220, -15051], [-2920, -14878], [-2670, -14647], [-2395, -14402], _
		[-2245, -14402], [-2120, -14561], [-1770, -14590], [-1470, -14590], [-1170, -14590], [-870, -14590], _
		[-570, -14590], [-270, -14590], [30, -14590], [330, -14590], [630, -14590], [930, -14590], _
		[1180, -14734], [1480, -14849], [1780, -14849], [2030, -14994], [2380, -15023], [2680, -15023], _
		[3030, -15167], [3180, -15427], [3330, -15687], [3630, -15860], [3880, -15773], [4180, -15600], _
		[4530, -15456], [4755, -15181], [4930, -14936], [5130, -14647], [5360, -14434], [5480, -14157], _
		[5630, -13897], [5755, -13623], [5830, -13262], [6080, -13002], [6330, -12858], [6480, -12598], _
		[6780, -12482], [7130, -12396], [7380, -12309], [7655, -12237], [7680, -11963], [7680, -11616], _
		[7530, -11299], [7380, -11039], [7230, -10779], [6930, -10664], [6630, -10635], [6430, -10433], _
		[6280, -10173], [6130, -9913], [5830, -9913], [5630, -9624], [5430, -9278], [5180, -9018], _
		[4930, -8758], [4655, -8513], [4380, -8296], [4230, -8008], [4030, -7719], [3880, -7459], _
		[3680, -7113], [3530, -6853], [3480, -6593], [3280, -6247], [3230, -5987], [3330, -5641], _
		[3360, -5277], [3230, -4948], [3180, -4688], [3030, -4428], [2880, -4168], [2680, -3822], _
		[2530, -3562], [2480, -3302], [2280, -2956], [2130, -2696], [1980, -2436], [1780, -2090], _
		[1630, -1830], [1780, -1570], [1980, -1224], [2130, -964], [2280, -704], [2480, -358], _
		[2280, -185], [2030, -40], [1780, 162], [1510, 352], [1205, 580], [880, 855], _
		[580, 1057], [305, 1273], [30, 1461], [-270, 1634], [-520, 1894], [-620, 2067] _
		]

; Tunnels Below Cantha along the recorded walk to the Boreal Station portal.
; The shortest path leaves the tunnel road.
Global Const $g_af_TunnelsRoute[265][2] = [ _
		[2367, -2613], [2367, -2209], [2367, -1862], [2467, -1574], [2467, -1227], [2617, -968], _
		[2767, -708], [2967, -477], [3192, -203], [3367, 43], [3617, 274], [3867, 505], _
		[4217, 649], [4517, 822], [4867, 944], [5167, 1024], [5467, 1024], [5767, 1024], _
		[6067, 1024], [6367, 1082], [6667, 1024], [6967, 1024], [7267, 1024], [7567, 1082], _
		[7817, 1342], [8067, 1602], [8167, 1890], [8317, 2150], [8467, 2410], [8617, 2670], _
		[8767, 2930], [8967, 3276], [9117, 3536], [9417, 3767], [9717, 3882], [10067, 3969], _
		[10317, 4229], [10567, 4373], [10867, 4373], [11267, 4200], [11567, 4142], [11717, 4084], _
		[11847, 3900], [12167, 3853], [12467, 3853], [12817, 3709], [13117, 3594], [13417, 3594], _
		[13717, 3594], [14017, 3594], [14317, 3536], [14592, 3348], [15017, 3189], [15367, 3161], _
		[15667, 3161], [15967, 3161], [16267, 3161], [16617, 3074], [16517, 3074], [16267, 3276], _
		[15967, 3449], [15667, 3449], [15417, 3536], [15117, 3709], [14667, 3853], [14467, 4027], _
		[14217, 4229], [13967, 4546], [13767, 4835], [13617, 5095], [13417, 5441], [13267, 5701], _
		[13117, 5961], [12917, 6307], [12767, 6567], [12617, 6827], [12467, 7087], [12317, 7404], _
		[12167, 7664], [12267, 8010], [12267, 8357], [12217, 8443], [12167, 8703], [12167, 9050], _
		[11942, 9324], [11617, 9483], [11317, 9483], [11017, 9483], [10667, 9569], [10317, 9425], _
		[10017, 9425], [9717, 9252], [9467, 9050], [9167, 9050], [9017, 8790], [8717, 8790], _
		[8417, 8790], [8167, 8703], [7867, 8530], [7567, 8472], [7367, 8472], [7217, 8386], _
		[6917, 8386], [6567, 8357], [6217, 8386], [5917, 8386], [5617, 8443], [5317, 8443], _
		[4917, 8616], [4717, 8905], [4567, 9165], [4417, 9425], [4317, 9483], [4267, 9685], _
		[4117, 10002], [3967, 10262], [4067, 10551], [4217, 10868], [4317, 11215], [4417, 11561], _
		[4492, 11749], [4467, 11936], [4617, 12254], [4767, 12514], [4917, 12889], [4917, 13235], _
		[5067, 13495], [5067, 13553], [5067, 13726], [5067, 13899], [5192, 13914], [5192, 13740], _
		[5267, 13726], [5567, 13842], [5917, 13928], [6217, 13928], [6517, 13928], [6817, 13928], _
		[7117, 13928], [7417, 14130], [7717, 14159], [8067, 14188], [8417, 14332], [8667, 14592], _
		[8967, 14708], [9267, 14708], [9567, 14708], [9667, 14736], [9717, 14794], [9742, 14953], _
		[9867, 15285], [9917, 15718], [9917, 16064], [10017, 16526], [10117, 16699], [9967, 16324], _
		[9917, 16007], [9917, 15660], [9917, 15314], [9767, 15054], [9742, 14866], [9717, 14794], _
		[9667, 14736], [9317, 14679], [9017, 14679], [8717, 14679], [8367, 14563], [8067, 14563], _
		[7717, 14621], [7367, 14592], [7017, 14621], [6717, 14621], [6417, 14621], [6117, 14621], _
		[5817, 14621], [5467, 14708], [5167, 14708], [4917, 14852], [4767, 15112], [4567, 15400], _
		[4417, 15718], [4267, 15978], [4117, 16238], [3892, 16425], [3717, 16757], [3517, 16965], _
		[3267, 17190], [2867, 17363], [2517, 17392], [2217, 17392], [1867, 17479], [1667, 17710], _
		[1417, 17970], [1217, 18258], [967, 18345], [667, 18345], [367, 18345], [67, 18345], _
		[-233, 18345], [-533, 18345], [-833, 18403], [-1133, 18403], [-1433, 18403], [-1833, 18403], _
		[-2333, 18403], [-2633, 18345], [-2783, 18316], [-2933, 18172], [-3083, 17912], [-3233, 17652], _
		[-3383, 17392], [-3533, 17132], [-3833, 16959], [-4133, 16959], [-4483, 16930], [-4783, 16930], _
		[-5083, 16930], [-5383, 16930], [-5683, 16930], [-5983, 16930], [-6283, 16930], [-6583, 16930], _
		[-6883, 16930], [-7183, 16930], [-7483, 16930], [-7783, 16873], [-8103, 16826], [-8383, 16757], _
		[-8683, 16757], [-8983, 16757], [-9283, 16757], [-9583, 16757], [-9883, 16757], [-10183, 16757], _
		[-10383, 16873], [-10733, 16959], [-10883, 17219], [-11233, 17306], [-11533, 17363], [-11733, 17363], _
		[-11883, 17450], [-12133, 17652], [-12608, 17897], [-12721, 18085], [-12783, 18085], [-13083, 18114], _
		[-13383, 18114], [-13633, 18229], [-13933, 18403], [-14233, 18403], [-14583, 18431], [-14983, 18489], _
		[-15283, 18489], [-15583, 18489], [-15883, 18489], [-16183, 18489], [-16483, 18489], [-16783, 18489], _
		[-17083, 18489], [-17383, 18489], [-17683, 18489], [-17983, 18605], [-18283, 18836], [-18533, 19038], _
		[-18783, 19124] _
		]

; Monastery Overlook from the arrival point to the monastery exit.
; The shortest path leaves the overlook path.
Global Const $g_af_OverlookRoute[24][2] = [ _
		[-2154, 1070], [-2504, 1156], [-2804, 1156], [-3104, 1156], [-3354, 1243], [-3504, 1503], _
		[-3754, 1647], [-4054, 1762], [-4254, 1964], [-4554, 2109], [-4804, 2253], [-5054, 2455], _
		[-5204, 2715], [-5404, 2946], [-5604, 3235], [-5804, 3581], [-5954, 3841], [-6054, 4216], _
		[-6204, 4505], [-6354, 4765], [-6554, 5111], [-6704, 5371], [-6854, 5631], [-7054, 5804] _
		]

; Shing Jea Monastery from the arrival point to the Sunqua Vale gate.
; The shortest path leaves the monastery road.
Global Const $g_af_ShingSunquaRoute[26][2] = [ _
		[-8754, 8402], [-8904, 8662], [-9104, 9008], [-9304, 9297], [-9454, 9557], [-9654, 9903], _
		[-9904, 9990], [-10204, 10163], [-10554, 10307], [-10854, 10307], [-11154, 10307], [-11454, 10278], _
		[-11804, 10221], [-12154, 10134], [-12254, 10105], [-12304, 10192], [-12404, 10336], [-12654, 10480], _
		[-12954, 10480], [-13254, 10480], [-13554, 10480], [-13829, 10668], [-14104, 10913], [-14304, 11202], _
		[-14579, 11447], [-14954, 11462] _
		]

; Ran Musu Gardens along the Lost Treasure path to the north gate.
; A shortest path between those points leaves the garden paths.
Global Const $g_af_RanMusuNorthRoute[23][2] = [ _
		[16197, 18973], [15997, 18742], [15722, 18554], [15447, 18309], [15197, 18107], [14897, 18049], _
		[14547, 17963], [14247, 17963], [14047, 18194], [13747, 18482], [13997, 18280], [14147, 18020], _
		[14497, 17876], [14697, 17934], [15047, 18020], [15322, 18208], [15597, 18453], [15747, 18713], _
		[16047, 18829], [16297, 18973], [16447, 19233], [16597, 19493], [16997, 19781] _
		]

; Zen Daijun explorable along the first Unwelcome Guest walk.
; The quest mesh-walks the Py4GW points. This road is used when that mesh path leaves the corridor.
Global Const $ZEN_GUEST_ROAD_SLACK = 600
Global Const $g_af_ZenGuestRoute[182][2] = [ _
		[-17924, 5645], [-17674, 5443], [-17374, 5443], [-17074, 5443], [-16824, 5299], [-16474, 5443], _
		[-16324, 5703], [-16024, 5819], [-15824, 6050], [-15524, 6223], [-15224, 6223], [-14924, 6223], _
		[-14624, 6223], [-14324, 6223], [-14024, 6223], [-13974, 6309], [-14124, 5992], [-14074, 5732], _
		[-13924, 5472], [-13924, 5126], [-13824, 4837], [-13874, 4520], [-13924, 4144], [-14074, 3827], _
		[-14224, 3567], [-14374, 3307], [-14524, 3047], [-14624, 2701], [-14774, 2441], [-14824, 2181], _
		[-14624, 1835], [-14374, 1748], [-14074, 1748], [-13724, 1719], [-13474, 1806], [-13174, 1806], _
		[-12874, 1806], [-12624, 1893], [-12424, 2239], [-12274, 2268], [-12199, 1994], [-12224, 1893], _
		[-12124, 1662], [-12224, 1373], [-12374, 1113], [-12424, 853], [-12224, 507], [-12074, 247], _
		[-12224, 507], [-12374, 767], [-12424, 1027], [-12224, 1373], [-12124, 1662], [-12219, 1882], _
		[-12199, 1994], [-12074, 2326], [-11824, 2585], [-11549, 2773], [-11174, 2845], [-10874, 2845], _
		[-10624, 3105], [-10424, 3394], [-10274, 3654], [-10074, 4000], [-10024, 4260], [-10174, 4520], _
		[-10374, 4866], [-10524, 5184], [-10724, 5530], [-10749, 5804], [-10874, 6136], [-10774, 6281], _
		[-10599, 6324], [-10324, 6569], [-10174, 6829], [-10024, 7089], [-9874, 7349], [-9674, 7695], _
		[-9524, 7955], [-9224, 7955], [-8924, 7955], [-8624, 7955], [-8324, 7955], [-8004, 8001], _
		[-7724, 8128], [-7374, 8215], [-7024, 8336], [-6824, 8590], [-6674, 8850], [-6524, 9167], _
		[-6324, 9456], [-6174, 9716], [-5874, 9716], [-5574, 9716], [-5299, 9961], [-5024, 10206], _
		[-4774, 10409], [-4474, 10640], [-4124, 10697], [-3774, 10784], [-3424, 10842], [-3074, 10928], _
		[-2974, 10928], [-2824, 11073], [-2624, 11361], [-2374, 11448], [-2074, 11621], [-1724, 11765], _
		[-1424, 11939], [-1124, 11939], [-724, 12054], [-374, 12025], [-74, 12025], [226, 12025], _
		[26, 12025], [-274, 12025], [-624, 12054], [-855, 12004], [-924, 11939], [-1224, 11939], _
		[-1524, 11910], [-1824, 11708], [-2024, 11708], [-2124, 11881], [-2299, 12126], [-2574, 12198], _
		[-2874, 12198], [-3174, 12198], [-3474, 12198], [-3774, 12198], [-4074, 12198], [-4324, 12285], _
		[-4624, 12285], [-4924, 12285], [-5224, 12285], [-5524, 12285], [-5824, 12285], [-6124, 12285], _
		[-6474, 12314], [-6824, 12227], [-7174, 12198], [-7474, 12198], [-7774, 12198], [-8074, 12198], _
		[-8174, 11967], [-7974, 11621], [-7974, 11332], [-8024, 11015], [-8174, 10755], [-8324, 10495], _
		[-8474, 10235], [-8549, 9961], [-8544, 9583], [-8574, 9254], [-8774, 9023], [-8974, 8734], _
		[-9124, 8474], [-9324, 8128], [-9474, 7868], [-9424, 7608], [-9224, 7262], [-9074, 7002], _
		[-8799, 6757], [-8524, 6540], [-8249, 6324], [-7974, 6136], [-7674, 5963], [-7424, 5703], _
		[-7124, 5501], [-6824, 5184], [-6524, 5010], [-6174, 4924], [-5924, 4664], [-5774, 4548], _
		[-5774, 4375], [-5724, 4087], [-5574, 3827], [-5424, 3567], [-5424, 3278], [-5474, 2961], _
		[-5174, 2961], [-5074, 2961] _
		]
#EndRegion Waypoints

#Region Unlocks
; Threat Grows through GToB profession trainers.
Global Const $DIALOG_THREAT_ACCEPT = 0x815401
Global Const $DIALOG_THREAT_COMPLETE = 0x815407
Global Const $DIALOG_JOURNEY_ACCEPT = 0x815501
Global Const $DIALOG_JOURNEY_COMPLETE = 0x815507
Global Const $DIALOG_ROAD_ACCEPT = 0x815601
Global Const $DIALOG_ROAD_TSUKARO_TALK = 0x815604 ; Same value as $DIALOG_ROAD_STEP2
Global Const $DIALOG_ROAD_TSUKARO_GO = 0x800008
Global Const $DIALOG_ROAD_TSUKARO_LETS_GO = 0x800009
Global Const $DIALOG_ROAD_TSUKARO_YES = 0x80000B
Global Const $DIALOG_ROAD_STEP2 = 0x815604 ; Alias of $DIALOG_ROAD_TSUKARO_TALK
Global Const $DIALOG_ROAD_COMPLETE = 0x815607
Global Const $DIALOG_LOOKING_ACCEPT = 0x815701
Global Const $DIALOG_LOOKING_COMPLETE = 0x815707
Global Const $DIALOG_RESCUE_ACCEPT = 0x815801
Global Const $DIALOG_RESCUE_COMPLETE = 0x815807
Global Const $DIALOG_TO_ZEN_ACCEPT = 0x815901
Global Const $DIALOG_TO_ZEN_STEP = 0x815904
Global Const $DIALOG_TO_ZEN_COMPLETE = 0x815907
; Brother Hanjui. During To Zen Daijun: "Let's Go!" then Yes. After the quest, Py4GW sends Yes.
Global Const $DIALOG_HANJUI_LETS_GO = 0x800009
Global Const $DIALOG_HANJUI_YES = 0x80000B
Global Const $TSUKARO_LINNOK_X = 538.00
Global Const $TSUKARO_LINNOK_Y = 10125.00
Global Const $DIALOG_BURDEN_ACCEPT = 0x815D01
Global Const $DIALOG_BURDEN_STEP2 = 0x815D04
Global Const $DIALOG_BURDEN_COMPLETE = 0x815D07
; First Mate Xiang: book passage, then confirm. 0x84 alone leaves the party in Seitung Harbor.
Global Const $DIALOG_XIANG_PASSAGE = 0x84
Global Const $DIALOG_XIANG_CONFIRM = 0x85
Global Const $XIANG_SEITUNG_X = 16927
Global Const $XIANG_SEITUNG_Y = 9004
Global Const $GREICO_DOCKS_X = 9955
Global Const $GREICO_DOCKS_Y = 20033
Global Const $DOCKS_MARKET_X = 12003
Global Const $DOCKS_MARKET_Y = 18529
Global Const $DIALOG_CURE_ACCEPT = 0x815001
Global Const $DIALOG_CURE_STEP = 0x815004
Global Const $DIALOG_CURE_COMPLETE = 0x815007
; Imperial Agent Hanjo (Kaineng) gives The Search for a Cure.
Global Const $HANJO_KAINENG_X = 3772.00
Global Const $HANJO_KAINENG_Y = -961.00
; Bujo (Kaineng) gives Seek out Brother Tosai after Cure is done.
Global Const $BUJO_KAINENG_X = 1784.00
Global Const $BUJO_KAINENG_Y = 991.00
Global Const $DIALOG_TOSAI_ACCEPT = 0x815101
Global Const $DIALOG_UNLOCK_MOX = 0x85
Global Const $DIALOG_EARTH_ACCEPT = 0x833501
Global Const $DIALOG_DESTROYERS_STEP1 = 0x839104
Global Const $DIALOG_POOL_CINEMATIC = 0x800001
; Look deep into the pool. Hall of Monuments recorder: dialog 0x64C, icon 0xD.
Global Const $DIALOG_POOL_LOOK_DEEP = 0x64C
; Keep looking after Look deep. Recorded unlock chain sends 0x64E next.
Global Const $DIALOG_POOL_EYES_OPEN = 0x64E
Global Const $DIALOG_GWEN_TAPESTRY = 0x89
Global Const $DIALOG_VANGUARD_STEP = 0x831904
Global Const $DIALOG_OGDEN_ALLIES = 0x838904
Global Const $DIALOG_VEKK_ASURA = 0x839304
Global Const $DIALOG_UNWELCOME_ACCEPT = 0x815C01
Global Const $DIALOG_UNWELCOME_COMPLETE = 0x815C07
Global Const $DIALOG_ZEN_SKIP = 0x80000B
Global Const $DIALOG_NORNBEAR_ACCEPT = 0x832801
Global Const $DIALOG_PUNCH_ACCEPT = 0x835A01
Global Const $DIALOG_PUNCH_COMPLETE = 0x835A07
Global Const $DIALOG_FRONIS_INTRO = 0x835803
Global Const $DIALOG_FRONIS_ACCEPT = 0x835801
Global Const $DIALOG_FRONIS_ENTER = 0x85
Global Const $DIALOG_FRONIS_REWARD = 0x835807
Global Const $KILROY_NPC_X = 17341.00
Global Const $KILROY_NPC_Y = -4796.00
Global Const $MODEL_KILROY = 858 ; Kilroy Stonekin
Global Const $FRONIS_START_X = -16919.56
Global Const $FRONIS_START_Y = -13485.12
Global Const $FRONIS_CHEST_X = 13275.00
Global Const $FRONIS_CHEST_Y = -16039.00
Global Const $DIALOG_CHAOS_ACCEPT = 0x81DF01
Global Const $DIALOG_CHAOS_STEP1 = 0x81DF04
Global Const $DIALOG_CHAOS_STEP3 = 0x85
Global Const $DIALOG_CHAOS_COMPLETE = 0x81DF07
Global Const $DIALOG_SUNSPEARS_ACCEPT = 0x82D401
Global Const $DIALOG_SUNSPEARS_STEP1 = 0x82D404
Global Const $DIALOG_SUNSPEARS_MULTI = 0x87
Global Const $DIALOG_SUNSPEARS_COMPLETE = 0x82D407
Global Const $DIALOG_UNLOCK_DOCKS = 0x85
Global Const $DIALOG_OLIAS_ACCEPT = 0x830E01
Global Const $DIALOG_OLIAS_STEP2 = 0x830E04
Global Const $DIALOG_OLIAS_FIGO = 0x84
Global Const $DIALOG_OLIAS_COMPLETE = 0x830E07
Global Const $DIALOG_PROF_WARRIOR = 0x184
Global Const $DIALOG_PROF_RANGER = 0x284
Global Const $DIALOG_PROF_MONK = 0x384
Global Const $DIALOG_PROF_NECRO = 0x484
Global Const $DIALOG_PROF_MESMER = 0x584
Global Const $DIALOG_PROF_ELE = 0x684
Global Const $DIALOG_PROF_ASSASSIN = 0x784
Global Const $DIALOG_PROF_RIT = 0x884
Global Const $DIALOG_PROF_PARA = 0x984
Global Const $DIALOG_PROF_DERV = 0xA84

#EndRegion Unlocks

#Region NPC Models
Global Const $MODEL_TOGO_1 = 3078
Global Const $MODEL_TOGO_2 = 3081
Global Const $MODEL_TOGO_3 = 3120
Global Const $MODEL_TOGO_4 = 3215
Global Const $MODEL_TOGO_CHO = 3132 ; Master Togo inside Minister Cho's Estate
Global Const $MODEL_XUNLAI = 283
; Raitahn Nem. Same model in Ran Musu Gardens and Cho explorable.
Global Const $MODEL_LOST_TREASURE_GUARD = 3093
Global Const $MODEL_RAITAHN_NEM = 3093
Global Const $MODEL_SISTER_TAI = 3367
Global Const $TOGO_WAJJUN_X = -1893.00
Global Const $TOGO_WAJJUN_Y = 6922.00
Global Const $JIA_WAJJUN_X = 10774.00
Global Const $JIA_WAJJUN_Y = -6636.00
Global Const $MODEL_CURE_LOOT = 6496
Global Const $MODEL_DESTROYERS_NPC = 6034 ; Same model as Jora at Ice Cliff
Global Const $MODEL_JORA = 6034 ; Alias of $MODEL_DESTROYERS_NPC
Global Const $MODEL_JORA_ALT = 6374
Global Const $JORA_ICE_CLIFF_X = 2825.00
Global Const $JORA_ICE_CLIFF_Y = -481.00
; First Against the Destroyers meeting, just north of the Boreal Station portal.
Global Const $JORA_DESTROYERS_X = 3579.07
Global Const $JORA_DESTROYERS_Y = -22007.27
Global Const $MODEL_GWEN = 6021
Global Const $MODEL_EOTN_POOL = 5959
Global Const $GWEN_HOM_X = -6583.00
Global Const $GWEN_HOM_Y = 6672.00
Global Const $EOTN_POOL_X = -6662.00
Global Const $EOTN_POOL_Y = 6234.60
Global Const $EOTN_POOL_TILE_X = -6662.00
Global Const $EOTN_POOL_TILE_Y = 6584.00
Global Const $OGDEN_HOM_X = -6133.41
Global Const $OGDEN_HOM_Y = 5717.30
Global Const $VEKK_HOM_X = -5626.80
Global Const $VEKK_HOM_Y = 6259.57
Global Const $MODEL_OGDEN = 5983
Global Const $MODEL_VEKK = 5964
Global Const $MODEL_ZUNRAA = 4009
Global Const $MODEL_CHAOS_STEP1 = 3267
Global Const $MODEL_CHAOS_STEP2 = 2020
Global Const $MODEL_CHAOS_STEP3 = 2011
Global Const $MODEL_SUNSPEARS_NPC = 4914
Global Const $MODEL_SUNSPEARS_COMPLETE = 4829
; HelpTools Profession Changer approach. MoveTo uses a random offset of 30.
Global Const $GTOB_CHANGER_X = -3071
Global Const $GTOB_CHANGER_Y = -7258
Global Const $GTOB_CHANGER_RANDOM = 30
Global Const $MODEL_BRASS_KNUCKLES = 24897
; Michiko [Skills] in Kaineng Center — end of the street path from spawn.
Global Const $MODEL_MICHIKO = 3295
Global Const $MICHIKO_KAINENG_X = 413.00
Global Const $MICHIKO_KAINENG_Y = 1312.00

; Merchant bags (Bag = 35, Belt_Pouch = 34; reward pouch = 33)
Global Const $MODEL_BAG = 35
Global Const $MODEL_BELT_POUCH = 34
Global Const $MODEL_BELT_POUCH_REWARD = 33
; Small Equipment Pack. Merchant price is 2500.
Global Const $MODEL_SMALL_EQUIPMENT_PACK = 31221
Global Const $SMALL_EQUIPMENT_PACK_GOLD = 2500
Global Const $MODEL_LIGHT_EQUIPMENT_PACK = 31222
Global Const $MODEL_LARGE_EQUIPMENT_PACK = 31223
Global Const $MODEL_HEAVY_EQUIPMENT_PACK = 31224

#EndRegion NPC Models

#Region Skills And Items
; Zhao Di (Shing Jea Monastery) Mesmer skills. Cry of Frustration is NOT here.
Global Const $SKILL_ENERGY_BURN = 42
Global Const $SKILL_LEECH_SIGNET = 61
Global Const $SKILL_SIGNET_OF_DISRUPTION = 860
; Michiko in Kaineng: Cry of Frustration and Power Drain.
Global Const $SKILL_CRY_OF_FRUSTRATION = 57
Global Const $SKILL_POWER_DRAIN = 25
Global Const $SKILL_SPIRIT_RIFT = 910
Global Const $SKILL_BACKFIRE = 54

; Weapon / armor gold.
Global Const $MODEL_CLAIRVOYANT_STAFF = 11647
; Paid from the Choose Your Secondary Profession (#317) complete reward, not storage.
Global Const $XUNLAI_GOLD_COST = 50
Global Const $XUNLAI_X = -3825.09
Global Const $XUNLAI_Y = 10386.81
; Kaineng Center Xunlai chest, used by the max armor step.
Global Const $XUNLAI_KAINENG_X = -4250.65
Global Const $XUNLAI_KAINENG_Y = 442.40
; Common-mat trader lots plus Hiroyuki's 100g staff fee. Withdraw this much (or all storage).
Global Const $WEAPON_WITHDRAW_GOLD = 5000
Global Const $WEAPON_GOLD_COST = 100
Global Const $MONASTERY_ARMOR_GOLD = 20
Global Const $SEITUNG_ARMOR_GOLD = 200
Global Const $MAX_ARMOR_GOLD = 1000

#EndRegion Skills And Items

#Region Movement
; Arrive / aggro ranges used by pathing and combat.
Global Const $LEVELER_ARRIVE_RANGE = 200
Global Const $LEVELER_AGGRO = 1320
Global Const $LEVELER_FIGHT_RANGE_OUT = 3500
Global Const $LEVELER_AREA_RANGE = 322
Global Const $LEVELER_SPIRIT_RANGE = 2500
; Outpost walk: if the character is trying to move and stays still this long, change district.
Global Const $LEVELER_OUTPOST_STUCK_MS = 20000
Global Const $LEVELER_OUTPOST_STUCK_MOVE = 80
Global Const $LEVELER_OUTPOST_UNSTICK_MAX = 3

#EndRegion Movement

#Region Minister Cho's Estate
; Route recorded by ZaishenRunner (MinisterChosEstate.au3), a point about every 500.
; Column 2 is the locked door (1-6) between the previous point and this one, else 0.
; Master Togo opens each door after his speech, so it is checked before walking through.
Global Const $MODEL_CHO_YIJO = 3133
Global Const $MODEL_MINISTER_CHO = 3292
Global Const $MODEL_DISEASED_MINISTER = 3835
Global Const $CHO_OBJ_MINISTER = 408 ; "Defeat the afflicted minister", up after talking to Minister Cho
Global Const $CHO_OBJ_DONE = 2 ; ZaishenRunner's completed bit on a mission objective state
Global Const $CHO_MINISTER_X = -17031
Global Const $CHO_MINISTER_Y = 2448
Global Const $CHO_TOGO_FOES = 1000 ; foes this near Togo while we are further off: go back to him
Global Const $CHO_AHEAD = 2000 ; this far ahead of Togo: wait for him
Global Const $CHO_CAUGHT_UP = 700
Global Const $CHO_DOOR_MS = 240000
Global Const $CHO_DOOR_GAIN = 250 ; got this much nearer in 4 s: the door is open
Global Const $g_af_ChoRoute[141][3] = [ _
		[6588, -8028, 0], [6286, -7624, 0], [5748, -7627, 0], [5304, -7900, 0], [4954, -8258, 0], [4541, -8543, 0], _
		[4144, -8851, 0], [3749, -9159, 0], [3326, -9429, 0], [2839, -9629, 0], [2321, -9725, 0], [1820, -9677, 0], _
		[1315, -9522, 0], [867, -9251, 0], [596, -8997, 0], [221, -8665, 1], [-124, -8252, 0], [-390, -7807, 0], _
		[29, -7528, 0], [476, -7300, 0], [922, -7022, 0], [1219, -6610, 0], [1586, -6249, 0], [1974, -5870, 0], _
		[2161, -5687, 0], [2633, -5433, 2], [3155, -5577, 0], [3655, -5775, 0], [4101, -5969, 0], [4163, -5932, 0], _
		[4599, -5687, 0], [4812, -5209, 0], [4542, -4742, 0], [4416, -4256, 0], [4284, -3772, 0], [4302, -3247, 0], _
		[4521, -2761, 0], [4925, -2420, 0], [5326, -2118, 0], [5759, -1860, 0], [6203, -1619, 0], [5731, -1839, 0], _
		[5569, -1349, 0], [5463, -841, 0], [5205, -393, 0], [4740, -195, 0], [4252, 3, 0], [3780, 178, 0], _
		[3318, 375, 0], [3821, 237, 0], [3314, 321, 0], [2897, 649, 0], [2521, 1006, 0], [2173, 1385, 0], _
		[1866, 1534, 0], [1420, 1825, 3], [934, 1663, 0], [590, 1297, 0], [236, 937, 0], [-163, 635, 0], _
		[-414, 177, 0], [-624, -310, 0], [-969, -688, 0], [-1320, -1059, 0], [-1670, -1430, 0], [-1701, -1463, 0], _
		[-1868, -1938, 4], [-1678, -2417, 0], [-1543, -2925, 0], [-1654, -3439, 0], [-1948, -3849, 0], [-2288, -4249, 0], _
		[-2748, -4459, 0], [-3102, -4621, 0], [-3507, -4956, 5], [-3871, -5305, 0], [-4208, -5705, 0], [-4471, -6162, 0], _
		[-4834, -6507, 0], [-5206, -6845, 0], [-5679, -7083, 0], [-6164, -7215, 0], [-6657, -7301, 0], [-7134, -7479, 0], _
		[-7648, -7508, 0], [-7772, -7002, 0], [-7983, -6546, 0], [-8203, -6084, 0], [-8329, -5559, 0], [-8358, -5314, 0], _
		[-8828, -5297, 6], [-9161, -5035, 0], [-9065, -4619, 0], [-9077, -4202, 0], [-9188, -3715, 0], [-9306, -3219, 0], _
		[-9142, -2818, 0], [-8774, -2480, 0], [-8399, -2152, 0], [-8036, -1800, 0], [-7784, -1374, 0], [-7593, -922, 0], _
		[-7407, -459, 0], [-7126, -522, 0], [-7026, -522, 0], [-6951, -508, 0], [-6876, -435, 0], [-6626, -407, 0], _
		[-6650, -267, 0], [-6932, -120, 0], [-7248, -52, 0], [-7125, 149, 0], [-7002, 638, 0], [-7000, 1143, 0], _
		[-7100, 1663, 0], [-7252, 1860, 0], [-7537, 1938, 0], [-8008, 2132, 0], [-8348, 1750, 0], [-8687, 2154, 0], _
		[-9195, 2082, 0], [-9712, 2157, 0], [-10104, 1839, 0], [-10201, 1657, 0], [-10389, 1408, 0], [-10774, 1749, 0], _
		[-10976, 2238, 0], [-11412, 1987, 0], [-11811, 1625, 0], [-12315, 1427, 0], [-12813, 1336, 0], [-13277, 1128, 0], _
		[-13779, 1130, 0], [-14289, 1186, 0], [-14580, 1609, 0], [-14650, 2117, 0], [-14876, 2278, 0], [-15088, 2374, 0], _
		[-15588, 2384, 0], [-16089, 2423, 0], [-16215, 2434, 0] _
		]

#EndRegion Minister Cho's Estate

#Region Zen Daijun
; Jaya Bluffs from the Seitung Harbor entrance through the Haiju Lagoon portal.
; Points sit in the middle of the narrow passes. The portal itself is 23361, 1590.
Global Const $g_af_JayaRoute[53][2] = [ _
		[10322, -13004], [9922, -12311], [9522, -11618], [9722, -11156], [10122, -10464], [10672, -9857], _
		[11172, -9280], [11622, -8558], [12472, -8472], [13322, -8385], [14222, -8385], [15122, -8385], _
		[16022, -8385], [16922, -8385], [17822, -8385], [18472, -7779], [18922, -7000], [19422, -6307], _
		[19592, -5900], [19742, -5700], [19777, -5455], [19860, -5200], [19985, -4900], [20160, -4700], _
		[20190, -4600], [20162, -4517], [20182, -4400], [20200, -4200], [20150, -4080], [20100, -4000], _
		[19820, -3880], [19700, -3700], [19615, -3600], [19457, -3400], [19465, -3200], [19530, -3100], _
		[19872, -2525], [20272, -2005], [20655, -1800], [20800, -1700], [20965, -1600], [21087, -1500], _
		[21472, -851], [21772, -100], [22122, 679], [22372, 1054], [22582, 1200], [22767, 1300], _
		[23100, 1550], [23400, 1590], [23616, 1587], [23850, 1700], [24050, 1900] _
		]

; Jaya Bluffs from the Seitung Harbor entrance to the foot of Sizhou Hall's east bridge.
; Passes the first Looking For Trouble marker, -1111, 3946. The hall island is at -6679, 4487.
; The bridge is mesh layer 21, and a road hop only uses the plane the character is on, so the
; crossing is left to the mesh walk.
Global Const $g_af_JayaSizhouRoute[67][2] = [ _
		[10322, -13004], [9972, -12744], [9622, -12715], [9222, -12715], [8822, -12542], [8622, -12196], _
		[8572, -11763], [8422, -11445], [8222, -11099], [8122, -10752], [7922, -10406], [7822, -10059], _
		[7622, -9713], [7422, -9367], [7222, -9020], [7022, -8674], [6972, -8241], [7172, -7894], _
		[7222, -7461], [7222, -7115], [7022, -6826], [6822, -6480], [6622, -6134], [6522, -5729], _
		[6322, -5383], [5922, -5210], [5572, -5008], [5322, -4748], [5122, -4401], [4872, -4142], _
		[4672, -3795], [4472, -3449], [4272, -3102], [4072, -2756], [3872, -2410], [3472, -2410], _
		[3072, -2236], [2672, -2063], [2322, -1977], [1922, -1977], [1672, -1717], [1472, -1370], _
		[1272, -1024], [1122, -706], [922, -360], [672, -100], [472, 246], [272, 593], _
		[72, 881], [-128, 1228], [-328, 1574], [-528, 1921], [-728, 2267], [-928, 2613], _
		[-1128, 2960], [-1328, 3306], [-1228, 3710], [-1078, 3970], [-1478, 3970], [-1678, 3624], _
		[-1878, 3277], [-2078, 2931], [-2278, 2584], [-2478, 2238], [-2878, 2065], [-3278, 1892], _
		[-3478, 1892] _
		]

; Haiju Lagoon from the Jaya Bluffs entrance, past Linkei Township, to Brother Hanjui.
; The shortest mesh path cuts the entrance bridge and the bends south of the lagoon.
; To the Rescue leaves this road on the Linkei spur. The last point is the Zen Daijun gate.
Global Const $g_af_HaijuRoute[115][2] = [ _
		[-13532, -7605], [-13232, -7605], [-12932, -7316], [-12682, -7056], [-12432, -6739], [-12182, -6681], _
		[-11782, -6479], [-11682, -6306], [-11532, -5873], [-11332, -5527], [-11182, -5151], [-10982, -4805], _
		[-10782, -4458], [-10582, -4112], [-10382, -3766], [-10157, -3434], [-9907, -3174], [-9532, -3067], _
		[-9182, -2842], [-8782, -3015], [-8532, -3159], [-8232, -3448], [-7932, -3794], [-7682, -4112], _
		[-7532, -4141], [-7157, -4386], [-6782, -4632], [-6432, -4660], [-6082, -4949], [-5957, -5339], _
		[-5957, -5512], [-6282, -5786], [-6582, -6133], [-6932, -6393], [-7007, -6551], [-6932, -6623], _
		[-6532, -6739], [-6082, -6826], [-5632, -6912], [-5282, -6999], [-4932, -7259], [-4732, -7432], _
		[-4332, -7605], [-3932, -7663], [-3532, -7663], [-3132, -7663], [-2732, -7663], [-2382, -7692], _
		[-1982, -7865], [-1632, -8009], [-1232, -8182], [-982, -8558], [-782, -8904], [-482, -9106], _
		[-182, -9308], [118, -9655], [318, -10001], [518, -10347], [718, -10694], [918, -11040], _
		[1118, -11387], [1368, -11762], [1568, -12108], [1768, -12455], [2018, -12743], [2418, -12917], _
		[2498, -12992], [2668, -13378], [2918, -13754], [3168, -14014], [3318, -14129], [3618, -14447], _
		[3918, -14793], [4268, -15053], [4668, -15226], [5018, -15486], [5318, -15832], [5718, -16005], _
		[6068, -16265], [6368, -16612], [6488, -16739], [6518, -16698], [6668, -16843], [6968, -16843], _
		[7368, -16843], [7768, -16843], [8168, -16843], [8618, -16871], [9018, -16871], [9418, -16871], _
		[9818, -16871], [10218, -16871], [10618, -16929], [10943, -17030], [11168, -17189], [11418, -17564], _
		[11668, -17824], [12068, -17997], [12418, -18257], [12668, -18517], [13068, -18719], [13393, -18849], _
		[13768, -19065], [14118, -19262], [14518, -19470], [14968, -19556], [15368, -19758], [15693, -20061], _
		[16068, -20307], [16418, -20538], [16618, -20913], [16718, -21202], [16718, -21548], [16618, -21952], _
		[16468, -22212] _
		]

; Linkei Township from the Haiju road. The quest marker 3190, -8323 sits across a hole in the mesh,
; so a straight walk from 318, -10001 stops at the gap. This spur goes east, then north into the village.
Global Const $g_af_HaijuLinkeiSpur[23][2] = [ _
		[318, -10001], [518, -10001], [718, -10001], [918, -10001], [1118, -10001], [1368, -10030], _
		[1568, -10030], [1818, -9943], [1868, -9886], [2143, -9842], [2218, -9828], [2388, -9810], _
		[2498, -9874], [2593, -9756], [2593, -9669], [2593, -9409], [2668, -9222], [2768, -9048], _
		[2868, -8875], [2968, -8702], [3068, -8471], [3168, -8298], [3190, -8323] _
		]

; Route recorded by ZaishenRunner (ZenDaijun.au3), a point about every 600, north way past the waterfall.
; Column 2 is the Shrine of Zunraa (1-3) rung after reaching this point, else 0.
; Ringing calls Zunraa, who cures the Miasma. The first is always rung, the others only if he died.
Global Const $MODEL_AFFLICTED_YIJO = 3831
Global Const $MODEL_AFFLICTED_XENG_JO = 3834
Global Const $MODEL_AFFLICTED_KANA = 3832
Global Const $ZEN_SHRINE_GADGET = 2890 ; Shrine of Zunraa
Global Const $ZEN_BOSS_MS = 300000
Global Const $g_af_ZenShrines[3][2] = [[11665, 11386], [9632, 8058], [4754, 1451]]
; Model, x, y where each temple boss died in the recorded run. Kana's death ends the mission.
Global Const $g_av_ZenBosses[3][4] = [ _
		[$MODEL_AFFLICTED_YIJO, -9820, -180, "Afflicted Yijo"], _
		[$MODEL_AFFLICTED_XENG_JO, -9639, 3, "Afflicted Farmer Xeng Jo"], _
		[$MODEL_AFFLICTED_KANA, -7276, -2300, "The Afflicted Kana"]]
Global Const $g_af_ZenRoute[107][3] = [ _
		[16209, 11436, 0], [15770, 11022, 0], [15282, 10611, 0], [14811, 10216, 0], [14194, 10219, 0], [13591, 10346, 0], _
		[12994, 10549, 0], [12406, 10769, 1], [12547, 10259, 0], [12526, 9652, 0], [12691, 9061, 0], [12330, 8572, 0], _
		[11781, 8252, 0], [11172, 8172, 0], [10307, 8130, 0], [9714, 8301, 2], [9776, 8070, 0], [9649, 7692, 0], _
		[9863, 7724, 0], [10376, 7782, 0], [10476, 7608, 0], [10476, 7377, 0], [10026, 7147, 0], [9751, 7103, 0], _
		[9386, 7150, 0], [9648, 7094, 0], [9851, 7103, 0], [10126, 7175, 0], [10476, 7377, 0], [10476, 7551, 0], _
		[10476, 7608, 0], [10406, 7741, 0], [10376, 7782, 0], [10246, 7741, 0], [10004, 7614, 0], [9764, 7501, 0], _
		[9109, 6612, 0], [8748, 6108, 0], [8359, 5640, 0], [8168, 5055, 0], [7875, 4512, 0], [7602, 3945, 0], _
		[7322, 3409, 0], [6971, 2912, 0], [6456, 2568, 0], [5854, 2481, 3], [5195, 2973, 0], [5076, 3221, 0], _
		[4976, 3394, 0], [4711, 3360, 0], [4224, 2978, 0], [3813, 2518, 0], [3210, 2328, 0], [2586, 2265, 0], _
		[2019, 2522, 0], [1525, 2872, 0], [1093, 3300, 0], [694, 3791, 0], [647, 4424, 0], [715, 5025, 0], _
		[501, 5619, 0], [180, 6168, 0], [-72, 6728, 0], [-509, 7187, 0], [-952, 7638, 0], [-1410, 8027, 0], _
		[-1969, 8330, 0], [-2545, 8588, 0], [-3137, 8824, 0], [-3712, 9036, 0], [-4008, 9583, 0], [-4624, 9567, 0], _
		[-5154, 9242, 0], [-5741, 9052, 0], [-5991, 9617, 0], [-6539, 9334, 0], [-7158, 9243, 0], [-7788, 9255, 0], _
		[-8352, 9049, 0], [-8762, 8571, 0], [-9238, 8182, 0], [-9774, 7908, 0], [-10261, 7533, 0], [-10535, 6971, 0], _
		[-10814, 6396, 0], [-11145, 5870, 0], [-10986, 5284, 0], [-11012, 4665, 0], [-11059, 4051, 0], [-11174, 3827, 0], _
		[-11124, 3625, 0], [-11265, 3478, 0], [-11665, 2987, 0], [-12024, 2492, 0], [-12266, 1924, 0], [-12124, 1662, 0], _
		[-11888, 1428, 0], [-11674, 1229, 0], [-11396, 1036, 0], [-10959, 646, 0], [-10381, 396, 0], [-9905, -7, 0], _
		[-9365, -335, 0], [-8829, -670, 0], [-8303, -990, 0], [-7881, -1599, 0], [-7282, -2067, 0] _
		]


; Road routes for leveler walks whose shortest mesh path leaves the road.
; Each hop stays on the pathing mesh. Walked with Leveler_WalkRouteTo.
Global Const $g_af_LinnokTogoRoute[9][2] = [ _
		[-3528, 9442], [-2967, 9443], [-2722, 9383], [-1667, 9381], [-1118, 9352], [-892, 9274], _
		[-666, 9210], [-159, 9174], [-92, 9217] _
		]
Global Const $g_af_BukdekMoxRoute[82][2] = [ _
		[14048, 5142], [13174, 5125], [12674, 5067], [12324, 4807], [11424, 3248], [11474, -129], _
		[11249, -923], [11249, -1096], [11174, -1313], [10904, -1648], [10724, -1775], [10474, -1861], _
		[9974, -1861], [8974, -1861], [7324, -2294], [6874, -2381], [6374, -2381], [5874, -2381], _
		[5674, -2381], [5574, -2381], [5524, -2154], [4954, -961], [4426, -335], [4053, -175], _
		[3641, -46], [3374, 44], [3374, 390], [3520, 1042], [3524, 1170], [3524, 1228], _
		[3574, 1285], [3974, 1314], [4524, 1516], [5811, 1860], [7024, 2238], [7674, 2325], _
		[7874, 2353], [7924, 2440], [7883, 2846], [7915, 3106], [7964, 3365], [7924, 3893], _
		[7905, 4132], [7874, 4778], [7899, 5139], [7799, 5486], [7774, 5644], [7624, 5673], _
		[7274, 5760], [6482, 5923], [3989, 6232], [3687, 6279], [2774, 6279], [2374, 6279], _
		[2174, 6279], [2024, 6539], [1574, 7319], [1474, 7492], [1449, 7737], [1449, 8170], _
		[1274, 8531], [1224, 8964], [1174, 9801], [329, 11436], [-818, 12159], [-2026, 13439], _
		[-2276, 13872], [-2626, 14074], [-3226, 14824], [-3726, 15690], [-3976, 16094], [-4376, 16268], _
		[-5527, 17808], [-5720, 18046], [-6244, 18530], [-6251, 18649], [-6076, 18721], [-5803, 18952], _
		[-7815, 18009], [-7999, 17871], [-8444, 17470], [-10103, 16493] _
		]
Global Const $g_af_BukdekFarmRoute[7][2] = [ _
		[-6677, 20382], [-6556, 20188], [-5803, 18952], [-7815, 18009], [-7999, 17871], [-8444, 17470], _
		[-10103, 16493] _
		]
Global Const $g_af_IceNorthRoute[25][2] = [ _
		[2825, -481], [2381, 6598], [2549, 7266], [1537, 8386], [930, 8793], [680, 9053], _
		[530, 9486], [530, 10987], [1234, 13803], [734, 15016], [980, 17194], [880, 17713], _
		[805, 17987], [830, 18319], [335, 19521], [979, 21837], [-520, 23082], [-1762, 24834], _
		[-2770, 26402], [-3195, 27081], [-3370, 27153], [-3470, 27153], [-3620, 27239], [-3876, 27657], _
		[-4031, 27872] _
		]
Global Const $g_af_IceJoraRoute[5][2] = [ _
		[-641, 2069], [848, 873], [1062, 699], [1966, 10], [2825, -481] _
		]
Global Const $g_af_MarketplaceBukdekRoute[18][2] = [ _
		[11646, 15383], [12186, 16060], [12566, 16467], [12629, 16891], [12541, 17136], [12423, 17803], _
		[11952, 18645], [11850, 18794], [12109, 18720], [13785, 18561], [15622, 18645], [15835, 18648], _
		[16016, 18800], [16256, 18891], [16379, 19128], [16511, 19449], [16563, 19684], [16640, 19882] _
		]
Global Const $g_af_MarketplaceDocksRoute[12][2] = [ _
		[11646, 15383], [12186, 16060], [12566, 16467], [12629, 16891], [12541, 17136], [12423, 17803], _
		[12250, 18236], [11979, 18653], [11802, 18814], [11514, 19122], [10467, 20209], [10343, 20329] _
		]
Global Const $g_af_MarketplaceWajjunRoute[20][2] = [ _
		[16640, 19882], [16551, 19638], [16502, 19403], [16289, 18920], [16068, 18821], [15859, 18662], _
		[15497, 18621], [13685, 18561], [12785, 18561], [11886, 18791], [11850, 18794], [11968, 18622], _
		[12455, 17747], [12631, 16928], [12585, 16682], [12585, 16483], [12403, 16327], [12134, 16010], _
		[11614, 15345], [11430, 15200] _
		]
Global Const $g_af_MarketplaceBukdekDocksRoute[16][2] = [ _
		[16640, 19882], [16551, 19638], [16502, 19403], [16289, 18920], [16068, 18821], [15859, 18662], _
		[15497, 18621], [13685, 18561], [12835, 18648], [12335, 18706], [12135, 18706], [11886, 18791], _
		[11705, 18948], [11514, 19122], [10467, 20209], [10343, 20329] _
		]
Global Const $g_af_MarketplaceDocksBukdekRoute[11][2] = [ _
		[11850, 18794], [12109, 18720], [13785, 18561], [15622, 18645], [15835, 18648], [16016, 18800], _
		[16256, 18891], [16379, 19128], [16511, 19449], [16563, 19684], [16640, 19882] _
		]
Global Const $g_af_BejunkanRoute[21][2] = [ _
		[-2184, 1395], [-2996, 2077], [-3224, 2088], [-4618, 2098], [-5121, 2317], [-5434, 2319], _
		[-5684, 2676], [-5896, 2899], [-6259, 3262], [-6484, 3445], [-6634, 3705], [-6938, 4287], _
		[-6064, 5300], [-4244, 5235], [-3044, 5235], [-2396, 5261], [-4541, 5903], [-5032, 6002], _
		[-5626, 7017], [-5262, 7037], [-4661, 7480] _
		]
Global Const $g_af_BejunkanSunspearsRoute[2][2] = [ _
		[-5032, 6002], [-5900, 7240] _
		]
Global Const $g_af_KainengChaosRoute[37][2] = [ _
		[3139, -4695], [3066, -4552], [3041, -4364], [3041, -4191], [3041, -4017], [3041, -3844], _
		[3041, -3671], [3016, -3483], [3066, -3224], [3066, -3050], [3066, -2877], [3066, -2704], _
		[3066, -2531], [3066, -2300], [3016, -2098], [3049, -2021], [2966, -2424], [2841, -3218], _
		[2777, -3469], [2739, -3711], [2241, -3606], [1979, -3570], [1128, -3550], [833, -3487], _
		[-648, -3494], [-900, -2857], [-909, -2553], [-909, -2199], [-909, -2026], [-951, -1807], _
		[-1284, -1174], [-1662, -636], [-1334, 441], [-1132, 818], [-2067, 1190], [-2226, 1369], _
		[-2439, 1732] _
		]
Global Const $g_af_KainengCrafterRoute[14][2] = [ _
		[1592, -796], [545, -1504], [302, -1626], [-372, -1657], [-669, -1861], [-713, -2096], _
		[-709, -2632], [-538, -3212], [-749, -3780], [-878, -3994], [-1195, -4211], [-1682, -3970], _
		[-891, -5382], [-700, -5156] _
		]
Global Const $g_af_KainengMichikoRoute[16][2] = [ _
		[2492, -3991], [2829, -3281], [2841, -2998], [2941, -2362], [2962, -2119], [2959, -734], _
		[2816, 105], [2766, 298], [2616, 385], [2375, 597], [1226, 587], [1169, 611], _
		[816, 847], [374, 926], [323, 1168], [413, 1312] _
		]
Global Const $g_af_KainengSunspearsRoute[46][2] = [ _
		[-2184, 1395], [-2107, 1142], [-1834, 587], [-1784, 154], [-1712, -700], [-1534, -914], _
		[-1384, -1001], [-1334, -1145], [-914, -1873], [-908, -2862], [-634, -3166], [-484, -3281], _
		[-160, -3382], [742, -4168], [966, -3916], [1353, -3695], [2206, -3685], [2547, -3668], _
		[2550, -3463], [2591, -3159], [2542, -2583], [2373, -2369], [1990, -1636], [2386, -2392], _
		[2562, -3385], [2632, -3626], [2651, -3751], [2829, -3281], [3062, -2658], [3066, -2406], _
		[3116, -2271], [3216, -2213], [3356, -2152], [3954, -2014], [4174, -1891], [4565, -1631], _
		[4359, -1487], [3366, -1048], [3009, -765], [2951, -724], [2816, 105], [2850, 385], _
		[2876, 488], [2327, 483], [2105, 570], [1355, 583] _
		]
Global Const $g_af_BloodstoneRoute[46][2] = [ _
		[5117, 10515], [5208, 10382], [5458, 10354], [5658, 10354], [5858, 10354], [6058, 10354], _
		[6158, 10180], [6308, 10094], [6508, 10065], [6658, 10007], [6808, 9863], [7058, 9834], _
		[7258, 9834], [7408, 9747], [7583, 9675], [7733, 9589], [7883, 9502], [8058, 9430], _
		[8258, 9430], [8408, 9343], [8518, 9310], [8313, 7275], [8008, 6456], [8067, 5703], _
		[6758, 5273], [6558, 5273], [6408, 5186], [6158, 4926], [5657, 4486], [5358, 3887], _
		[5383, 3526], [5383, 3353], [5258, 3194], [4908, 2617], [4708, 2300], [4708, 1953], _
		[4462, -711], [5058, -385], [5558, 77], [6758, 827], [7808, 1722], [8308, 2271], _
		[8558, 2502], [8909, 2376], [9145, 2213], [10750, 2100] _
		]
; Rest of the Unwelcome Guest tour. Used when a mesh path leaves this corridor.
; The tour visits -8655, -770 twice, so the fallback walks this road forward.
Global Const $g_af_ZenGuestRestRoute[316][2] = [ _
		[-5038, 2977], [-5374, 3018], [-5474, 3134], [-5424, 3278], [-5724, 4087], [-5774, 4375], _
		[-5774, 4548], [-5924, 4664], [-6174, 4924], [-6613, 5113], [-6906, 5278], [-7766, 6069], _
		[-8963, 6932], [-9644, 7760], [-8874, 8850], [-8724, 9110], [-8574, 9254], [-8544, 9410], _
		[-8294, 10062], [-7924, 9629], [-7474, 9254], [-6473, 8771], [-6365, 10234], [-8117, 7957], _
		[-10424, 6338], [-10774, 6281], [-10874, 6136], [-10799, 5977], [-11024, 5299], [-11183, 3853], _
		[-11149, 3726], [-11124, 3625], [-11199, 3553], [-11374, 3307], [-11724, 2759], [-12074, 2326], _
		[-12174, 2095], [-12224, 1893], [-12129, 1672], [-11674, 1229], [-11116, 907], [-8732, -696], _
		[-8655, -770], [-8466, -912], [-8116, -1172], [-6745, -1843], [-7721, -905], [-8061, -852], _
		[-8532, -643], [-8825, -459], [-10174, 363], [-10924, 622], [-11324, 680], [-11474, 565], _
		[-11524, 334], [-11874, -1138], [-12024, -1456], [-12124, -1629], [-12174, -1716], [-12174, -1889], _
		[-12004, -2738], [-11904, -3084], [-11874, -3275], [-11774, -3448], [-11574, -3765], [-11174, -3967], _
		[-10724, -4689], [-10024, -5036], [-9024, -6421], [-8424, -6999], [-7932, -7797], [-7324, -8153], _
		[-7074, -8413], [-6924, -8557], [-6687, -8584], [-6100, -8745], [-5624, -8846], [-5017, -8801], _
		[-4184, -8846], [-3945, -8825], [-3374, -8615], [-2774, -8586], [-1574, -8586], [-1024, -8500], _
		[-774, -8442], [-524, -8557], [-280, -9667], [-199, -9871], [-24, -10059], [426, -10203], _
		[626, -10203], [826, -10030], [1176, -9712], [2101, -9611], [2501, -9438], [2794, -8880], _
		[2745, -8649], [2826, -7374], [2851, -7100], [2876, -6941], [2976, -6768], [3269, -6119], _
		[4426, -6335], [4926, -6219], [5026, -6190], [5176, -6075], [5376, -5786], [5626, -5642], _
		[5776, -5382], [5826, -5324], [5851, -5194], [5776, -4862], [6426, -3621], [6651, -3116], _
		[6776, -2842], [6826, -2582], [6826, -2524], [6676, -2495], [6276, -2437], [5576, -2403], _
		[3808, -830], [537, 2452], [322, 3872], [526, 4404], [626, 4693], [676, 4953], _
		[676, 5472], [526, 5963], [1726, 8041], [2026, 8561], [2076, 8792], [2126, 8907], _
		[2076, 9110], [1926, 9600], [1926, 9889], [1926, 9947], [1826, 10120], [599, 12089], _
		[1926, 10062], [2576, 7782], [3626, 5559], [4051, 4419], [4226, 3885], [4301, 3639], _
		[4326, 3480], [4285, 3247], [4226, 2961], [4051, 2773], [3606, 2337], [4726, 3365], _
		[4926, 3365], [4976, 3221], [5226, 2788], [5376, 2412], [5509, 1979], [6876, 3221], _
		[8113, 4864], [8276, 4981], [8476, 5010], [8976, 5010], [9576, 4318], [9726, 4173], _
		[9976, 4087], [10451, 4072], [11313, 3755], [12426, 5732], [12626, 6656], [12876, 7204], _
		[12876, 7297], [12856, 7481], [12835, 7774], [12443, 8302], [11818, 7921], [11593, 7744], _
		[10526, 7349], [10026, 7147], [9751, 7103], [9450, 7161], [8133, 7541], [9176, 8648], _
		[9526, 9254], [9826, 9427], [10363, 9454], [11426, 9716], [12626, 9947], [13101, 10134], _
		[13376, 10206], [13776, 10206], [15030, 10188], [14476, 11592], [14062, 13089], [13526, 12689], _
		[13226, 12487], [12926, 12198], [11775, 11311], [12955, 9288], [12507, 11451], [10239, 9429], _
		[9926, 9427], [9651, 9355], [9501, 9182], [9726, 8850], [9876, 8648], [9876, 8301], _
		[9556, 7689], [8992, 6462], [7709, 4550], [8113, 4864], [9334, 5747], [7555, 6160], _
		[9242, 6127], [7993, 4840], [7476, 3971], [6876, 3221], [5475, 1969], [5018, 1686], _
		[4856, 1521], [5158, 1814], [5373, 1971], [5426, 2095], [5382, 2223], [5376, 2528], _
		[5226, 2788], [4926, 3365], [4176, 4260], [2958, 6411], [2684, 8036], [3326, 6252], _
		[4326, 4346], [4526, 3885], [4876, 3451], [5426, 2499], [5626, 2095], [5726, 1922], _
		[5776, 1662], [5480, 635], [5826, -503], [5996, -1006], [6276, -1629], [6576, -2149], _
		[6726, -2409], [6826, -2524], [6826, -2697], [6376, -3708], [5776, -4862], [5826, -5122], _
		[5851, -5194], [5826, -5324], [5676, -5555], [5376, -5786], [5026, -6190], [4426, -6335], _
		[3367, -5996], [1867, -5455], [3323, -5703], [1856, -5377], [1627, -4286], [1476, -4054], _
		[1326, -3967], [989, -3883], [-124, -3477], [-674, -3448], [-974, -3390], [-1294, -3473], _
		[-2024, -3534], [-2424, -3534], [-2824, -3650], [-3524, -3708], [-3874, -3765], [-3999, -3895], _
		[-4103, -4100], [-4324, -4747], [-4399, -5021], [-4440, -5316], [-4624, -6479], [-4499, -7706], _
		[-4499, -7792], [-4574, -7893], [-4874, -7951], [-5274, -8413], [-5474, -8644], [-5724, -8846], _
		[-6323, -8674], [-6811, -8560], [-6999, -8485], [-7124, -8355], [-7374, -8124], [-8013, -7704], _
		[-8424, -6999], [-8974, -6508], [-9824, -5093], [-10224, -5036], [-10474, -4776], [-10874, -4083], _
		[-11499, -3809], [-11649, -3722], [-11724, -3534], [-11824, -3361], [-11904, -3084], [-12004, -2738], _
		[-11974, -2351], [-12149, -1990], [-12199, -1817], [-12124, -1629], [-11374, -157], [-11524, 161], _
		[-11524, 507], [-11424, 651], [-11249, 608], [-10874, 392], [-9577, -408], [-8959, -754], _
		[-8655, -770], [-8466, -912], [-8116, -1172], [-7453, -1484] _
		]
Global Const $g_af_TunnelsRunRoute[52][2] = [ _
		[10134, 16742], [9973, 16349], [9917, 16093], [9917, 15593], [9742, 15040], [9742, 14866], _
		[9717, 14794], [9667, 14736], [9567, 14736], [8499, 14582], [8227, 14563], [7831, 14595], _
		[6717, 14621], [5596, 14691], [5032, 14746], [4523, 15448], [4167, 16151], [3892, 16425], _
		[3669, 16840], [3149, 17258], [2892, 17356], [2480, 17476], [2167, 17479], [1767, 17537], _
		[1267, 17998], [-44, 18365], [-768, 18384], [-1773, 18403], [-2012, 18423], [-2250, 18412], _
		[-2783, 18316], [-2883, 18258], [-2983, 18085], [-3133, 17825], [-3683, 16930], [-5883, 16873], _
		[-10235, 16692], [-11183, 17277], [-11733, 17363], [-11933, 17479], [-12251, 17765], [-12509, 17871], _
		[-12659, 18025], [-12983, 18114], [-13383, 18143], [-14058, 18403], [-14570, 18429], [-14908, 18489], _
		[-17918, 18481], [-18365, 18930], [-18597, 19056], [-18775, 19097] _
		]
Global Const $g_af_ShingXunlaiRoute[43][2] = [ _
		[-9204, 3927], [-9229, 4086], [-9304, 4274], [-9404, 4505], [-9504, 4678], [-9604, 4851], _
		[-9629, 5039], [-9604, 5198], [-9554, 5400], [-9454, 5573], [-9454, 5746], [-9354, 5919], _
		[-9254, 6092], [-9154, 6266], [-9054, 6439], [-8954, 6612], [-8854, 6843], [-8829, 7031], _
		[-8854, 7189], [-8904, 7391], [-8804, 7622], [-8704, 7767], [-8604, 7911], [-8504, 8084], _
		[-8354, 8200], [-8154, 8229], [-7904, 8315], [-7704, 8431], [-7554, 8575], [-7404, 8662], _
		[-7304, 8835], [-7204, 9008], [-7104, 9181], [-6854, 9441], [-6654, 9441], [-6454, 9441], _
		[-6254, 9441], [-6054, 9441], [-5854, 9441], [-5654, 9441], [-5454, 9412], [-5254, 9441], _
		[-4958, 9472] _
		]
Global Const $g_af_ShingCrafterRoute[41][2] = [ _
		[-9204, 3927], [-9229, 4086], [-9279, 4259], [-9354, 4418], [-9454, 4591], [-9554, 4765], _
		[-9629, 4952], [-9604, 5140], [-9579, 5299], [-9604, 5486], [-9704, 5659], [-9804, 5890], _
		[-9804, 6064], [-9704, 6237], [-9604, 6410], [-9504, 6583], [-9404, 6756], [-9354, 6958], _
		[-9329, 7204], [-9354, 7363], [-9404, 7565], [-9504, 7738], [-9604, 7911], [-9704, 8142], _
		[-9804, 8315], [-9904, 8488], [-10004, 8662], [-10104, 8835], [-10054, 9037], [-9954, 9268], _
		[-9954, 9441], [-9954, 9614], [-9929, 9802], [-9904, 9990], [-10054, 10076], [-10204, 10163], _
		[-10354, 10249], [-10504, 10394], [-10604, 10567], [-10704, 10740], [-10897, 10808] _
		]
Global Const $g_af_ShingArmorRoute[8][2] = [ _
		[-10897, 10808], [-9829, 10235], [-9022, 10834], [-8787, 10942], [-8304, 11029], [-8104, 11029], _
		[-7803, 11126], [-6519, 12335] _
		]
Global Const $g_af_ShingMonasteryArmorRoute[49][2] = [ _
		[-9204, 3927], [-9229, 4086], [-9279, 4259], [-9354, 4418], [-9454, 4591], [-9554, 4765], _
		[-9629, 4952], [-9604, 5140], [-9579, 5299], [-9504, 5486], [-9504, 5659], [-9404, 5890], _
		[-9304, 6064], [-9304, 6237], [-9204, 6410], [-9204, 6583], [-9304, 6756], [-9354, 6958], _
		[-9329, 7204], [-9354, 7363], [-9304, 7565], [-9204, 7738], [-9104, 7911], [-9004, 8084], _
		[-8904, 8258], [-8804, 8431], [-8704, 8604], [-8604, 8777], [-8504, 9008], [-8404, 9181], _
		[-8304, 9354], [-8204, 9528], [-8104, 9701], [-8004, 9874], [-7904, 10047], [-7804, 10221], _
		[-7804, 10394], [-7704, 10567], [-7604, 10740], [-7554, 10942], [-7454, 11173], [-7504, 11375], _
		[-7604, 11548], [-7579, 11707], [-7504, 11895], [-7404, 12068], [-7304, 12299], [-7204, 12472], _
		[-7115, 12636] _
		]
Global Const $g_af_ShingTrainerRoute[46][2] = [ _
		[-9204, 3927], [-9229, 4086], [-9279, 4259], [-9354, 4418], [-9454, 4591], [-9554, 4765], _
		[-9629, 4952], [-9604, 5140], [-9579, 5299], [-9604, 5486], [-9704, 5659], [-9804, 5890], _
		[-9804, 6064], [-9704, 6237], [-9604, 6410], [-9504, 6583], [-9404, 6756], [-9354, 6958], _
		[-9329, 7204], [-9354, 7363], [-9404, 7565], [-9504, 7738], [-9604, 7911], [-9704, 8142], _
		[-9804, 8315], [-9904, 8488], [-10004, 8662], [-10104, 8835], [-10054, 9037], [-9954, 9268], _
		[-9954, 9441], [-9954, 9614], [-9929, 9802], [-9904, 9990], [-10054, 10076], [-10204, 10163], _
		[-10354, 10249], [-10504, 10394], [-10604, 10567], [-10704, 10740], [-10897, 10808], [-9954, 10278], _
		[-9704, 10221], [-9404, 10221], [-9104, 10221], [-8790, 10366] _
		]
Global Const $g_af_ShingLinnokRoute[50][2] = [ _
		[-9204, 3927], [-9229, 4086], [-9304, 4274], [-9404, 4505], [-9504, 4678], [-9604, 4851], _
		[-9629, 5039], [-9604, 5198], [-9554, 5400], [-9454, 5573], [-9454, 5746], [-9354, 5919], _
		[-9254, 6092], [-9154, 6266], [-9054, 6439], [-8954, 6612], [-8854, 6843], [-8829, 7031], _
		[-8854, 7189], [-8904, 7391], [-8804, 7622], [-8704, 7767], [-8604, 7911], [-8504, 8084], _
		[-8354, 8200], [-8154, 8229], [-7904, 8258], [-7704, 8431], [-7554, 8575], [-7404, 8662], _
		[-7304, 8835], [-7204, 9008], [-7104, 9181], [-6854, 9441], [-6654, 9441], [-6454, 9441], _
		[-6254, 9441], [-6054, 9441], [-5854, 9441], [-5604, 9470], [-5404, 9470], [-5204, 9470], _
		[-5004, 9470], [-4754, 9441], [-4504, 9470], [-4304, 9470], [-4104, 9470], [-3904, 9470], _
		[-3704, 9470], [-3480, 9460] _
		]
Global Const $g_af_DocksBurdenRoute[88][2] = [ _
		[9064, -20030], [8942, -19813], [8635, -19255], [8585, -19024], [8310, -18779], [7293, -17995], _
		[5147, -17553], [4944, -17337], [3385, -16426], [3135, -16340], [2985, -16195], [2835, -16109], _
		[2735, -15820], [2285, -14840], [2085, -14175], [2035, -14030], [1885, -14001], [1535, -13742], _
		[364, -12719], [-386, -12575], [-565, -12500], [-615, -12385], [-590, -12111], [-601, -11614], _
		[-665, -11086], [-690, -10552], [-740, -9512], [-765, -9354], [-715, -9094], [-715, -8805], _
		[-565, -8661], [506, -8389], [1235, -8199], [1635, -8199], [1935, -7853], [2335, -6342], _
		[2354, -5824], [2404, -3832], [2385, -3436], [2535, -3118], [2935, -2285], [3235, -1559], _
		[3235, -1213], [3235, -1040], [3335, -924], [3360, -766], [3485, -607], [3685, -260], _
		[3885, 86], [4079, 364], [4435, 1039], [4430, 1894], [4985, 3204], [4985, 4532], _
		[4785, 5109], [4860, 5816], [4737, 7213], [4179, 9529], [4235, 11325], [4110, 11792], _
		[4335, 12239], [4385, 12672], [4635, 13163], [4885, 13596], [5085, 13740], [5360, 13784], _
		[6285, 14087], [6685, 14289], [7235, 14318], [8285, 14289], [8760, 14303], [9335, 14491], _
		[10417, 14491], [10853, 14926], [11044, 15156], [11467, 15287], [11685, 15386], [12186, 16060], _
		[12566, 16467], [12135, 17609], [11860, 18200], [11785, 18446], [11835, 18648], [11726, 18852], _
		[11600, 19055], [10467, 20209], [10135, 20207], [9955, 20033] _
		]
Global Const $g_af_BorealIceRoute[102][2] = [ _
		[-3762, 27665], [-3775, 27362], [-2620, 25334], [-1670, 23342], [-620, 21466], [-70, 20513], _
		[230, 19994], [379, 19418], [780, 18348], [855, 17814], [980, 17194], [724, 14987], _
		[830, 14798], [880, 14538], [880, 13933], [880, 13672], [780, 13383], [584, 12818], _
		[430, 9139], [80, 8302], [-170, 7898], [-120, 7812], [30, 7725], [230, 7523], _
		[780, 6628], [930, 6484], [1010, 6241], [1224, 5634], [1630, 4405], [1680, 3799], _
		[1630, 3597], [1580, 3453], [1430, 3048], [2430, 652], [5130, -4255], [5480, -4861], _
		[5630, -5121], [5760, -5277], [5730, -5467], [5180, -6767], [5355, -8080], [5455, -8340], _
		[5705, -8600], [6180, -9134], [6880, -10346], [7280, -10866], [7630, -11530], [7680, -11789], _
		[7680, -12136], [7655, -12237], [7530, -12396], [7330, -12684], [6730, -12858], [6330, -12858], _
		[6130, -12915], [5988, -13108], [5480, -14214], [5360, -14434], [5080, -14705], [4680, -15254], _
		[4530, -15456], [4280, -15571], [3980, -15571], [3630, -15485], [2530, -14994], [80, -14561], _
		[-1320, -14561], [-2020, -14561], [-2245, -14402], [-2395, -14402], [-2577, -14558], [-3345, -15181], _
		[-3770, -15513], [-3770, -15687], [-3720, -15773], [-3570, -16033], [-2970, -17014], [-2720, -17159], _
		[-2770, -17361], [-2965, -17928], [-2971, -18255], [-2870, -18573], [-2433, -18658], [1180, -20103], _
		[2280, -22009], [2830, -22903], [3280, -23221], [3380, -23221], [3460, -23267], [3480, -23336], _
		[3480, -23679], [3380, -23885], [3210, -24151], [3109, -24432], [3080, -25299], [3030, -25502], _
		[3005, -25574], [3080, -25761], [3325, -26241], [3730, -27291], [4130, -27580], [4684, -27869] _
		]
; Eye of the North from the Hall portal, along the Ice Cliff exit.
; The outpost floor is mesh layer 22. The client plane there is 18, so a mesh
; query locked to the client plane misses the floor, and a move sent on layer 22
; crashes the client. Walk this road, and move on the client plane.
Global Const $g_af_EotnIceRoute[15][2] = [ _
		[-4579, 5060], [-1814, 2917], [-964, 2270], [-770, 2038], [-620, 1778], _
		[-370, 1692], [-120, 1576], [110, 1391], [380, 1201], [655, 1013], _
		[787, 1053], [880, 855], [1080, 681], [1380, 508], [1522, 464] _
		]
; Gunnar's Hold, from inside the Norrhart entrance to Kilroy Stonekin.
; 15204, -6425 and 15417, -6540 sit on the Norrhart portal. Walking there leaves the hold,
; and Tracking the Nornbear then meets the Savage Nornbear outside. 15886, -6688 stays inside.
Global Const $g_af_GunnarKilroyRoute[4][2] = [ _
		[15886, -6688], [16530, -5908], [16980, -5417], [17341, -4796] _
		]
Global Const $g_af_LionsArchFigoRoute[12][2] = [ _
		[253, 12387], [174, 12160], [568, 11442], [718, 11125], [768, 10750], [1413, 9256], _
		[219, 6825], [243, 6131], [18, 4889], [-282, 4197], [-282, 3504], [-1137, 2501] _
		]
Global Const $g_af_LionsArchEastFigoRoute[13][2] = [ _
		[10414, 1497], [8687, 3773], [8050, 4409], [6818, 6275], [6443, 6694], [6018, 6997], _
		[5096, 7569], [4693, 7819], [4368, 8325], [3726, 9383], [3478, 9393], [2187, 9413], _
		[1413, 9256] _
		]
Global Const $g_af_GtobPurveyorRoute[48][2] = [ _
		[-428, -11136], [-628, -10906], [-778, -10703], [-878, -10530], [-978, -10357], [-1128, -10097], _
		[-1103, -9852], [-1103, -9679], [-1103, -9505], [-1103, -9332], [-1103, -9072], [-1128, -8827], _
		[-1228, -8654], [-1353, -8553], [-1478, -8452], [-1678, -8452], [-1878, -8452], [-2078, -8452], _
		[-2278, -8452], [-2478, -8452], [-2778, -8394], [-3028, -8307], [-3203, -8120], [-3378, -7932], _
		[-3528, -7788], [-3628, -7615], [-3728, -7441], [-3828, -7268], [-3928, -7095], [-4028, -6922], _
		[-4178, -6835], [-4378, -6720], [-4528, -6633], [-4678, -6547], [-4828, -6402], [-5003, -6215], _
		[-5228, -6114], [-5328, -5940], [-5478, -5854], [-5678, -5854], [-5828, -5709], [-5978, -5623], _
		[-6128, -5536], [-6378, -5334], [-6528, -5190], [-6678, -5103], [-6878, -5103], [-6937, -4998] _
		]
Global Const $g_af_SeitungBurdenRoute[5][2] = [ _
		[16600, 13150], [16737, 11142], [16887, 10016], [17259, 9097], [16927, 9004] _
		]
Global Const $g_af_LionsGateRoute[4][2] = [ _
		[-1712, 1386], [-1562, 1299], [-1362, 1184], [-1181, 1038] _
		]
Global Const $g_af_WajjunTogoRoute[34][2] = [ _
		[11646, 15383], [11413, 15268], [10954, 15084], [10815, 14860], [10585, 14635], [10310, 14491], _
		[9335, 14491], [8835, 14375], [8760, 14303], [8585, 14289], [8285, 14289], [7235, 14318], _
		[6735, 14318], [6285, 14087], [5360, 13784], [5185, 13769], [5085, 13740], [4935, 13625], _
		[4635, 13163], [4385, 12730], [4335, 12239], [4110, 11792], [4235, 11291], [4141, 9378], _
		[4435, 7909], [4535, 7592], [4485, 7534], [4435, 7447], [4335, 7274], [4185, 6956], _
		[4085, 6783], [3747, 6757], [935, 6754], [-1893, 6922] _
		]

#EndRegion Zen Daijun

#Region Quest Flags
; Sticky during a run; rebuilt on Refresh.
Global Enum $LEVELER_Q_FORMING, $LEVELER_Q_SECONDARY, $LEVELER_Q_FORMAL, $LEVELER_Q_LOST, _
		$LEVELER_Q_TENGU, $LEVELER_Q_THREAT, $LEVELER_Q_JOURNEY, $LEVELER_Q_ROAD, _
		$LEVELER_Q_LOOKING, $LEVELER_Q_RESCUE, $LEVELER_Q_TO_ZEN, _
		$LEVELER_Q_CURE, $LEVELER_Q_TOSAI, $LEVELER_Q_BURDEN, $LEVELER_Q_EARTH, _
		$LEVELER_Q_DESTROYERS, $LEVELER_Q_VANGUARD, $LEVELER_Q_ALLIES, $LEVELER_Q_ASURA, _
		$LEVELER_Q_UNWELCOME, $LEVELER_Q_NORNBEAR, $LEVELER_Q_PUNCH, $LEVELER_Q_CHAOS, _
		$LEVELER_Q_SUNSPEARS, $LEVELER_Q_OLIAS, $LEVELER_Q_COUNT
Global $g_ab_QuestDone[$LEVELER_Q_COUNT]

#EndRegion Quest Flags

#Region Runtime State
; Active step index in the GUI / dispatcher.
Global $g_i_Step = $LEVELER_STEP_OVERLOOK
; When True, the loop reads the character progress log and resumes after the last completed step.
Global $g_b_NeedProgressResume = False
; True while the Progress list is being redrawn, so that redraw is not a new resume point.
Global $g_b_RefreshingStepList = False
; False until the window has opened, so the initial list selection is not a resume pick.
Global $g_b_AcceptStepPick = False
; Step chosen in the list. Applied from the main loop, never from the list notification.
Global $g_i_PendingStepPick = -1
Global $g_b_LevelerPaused = False
; Watch for spirit rift / farm-loop side effects.
Global $g_b_SpiritRiftWatch = False
; Level-20 Punch-Out Extravaganza farm loop.
Global $g_b_FarmMode = False
; A Kilroy walk left Gunnar's Hold, loaded, or came back while the old path was still running.
Global $g_b_LevelerWalkLeft = False
Global $g_i_LevelerWalkMap = 0
Global $g_b_LevelerWalkFight = False
Global $g_i_LevelerWalkDepth = 0
; Kilroy punch-out / Fronis fight loop.
Global $g_b_KilroyMode = False
; Set after the one Punch the Clown dialog. Stops that dialog from being sent again.
Global $g_b_PunchClownSettled = False
Global $g_h_RiftCooldown = 0
; Current step title shown in the GUI / logs.
Global $g_s_CurrentHeader = ""
; UtilityAI skill-bar cache is valid for $g_i_LastUAIMap.
Global $g_b_UAIReady = False
Global $g_i_LastUAIMap = 0
; Punch-out slots resolved from UtilityAI Cache_SkillBar (STAND UP + fight order).
Global $g_i_KilroyStandUpSlot = 8
; [0]=count, [1..n]=slots in Punch_Out cast order (1,2,3,5,6,4).
Global $g_ai_KilroyFightSlots[7]
; Energy at 0 starts Stand Up. Skill 8 stays on until energy is 100% of the current maximum.
Global $g_b_KilroyRecovery = False
; Client disconnect / lost map detected this run.
Global $g_b_ConnectionLost = False
; Map ID where the Zen template was already applied this run.
Global $g_i_ZenBarLoadedMap = 0
; Next Minister Cho's Estate waypoint in this mission instance. 0 when the mission is entered.
Global $g_i_ChoLeg = 0
; True after the one Sunqua Vale Master Togo dialog has been sent this run.
Global $g_b_FormalTogoSpoken = False
; Set when the Sunqua escort was restarted, so Master Togo is spoken to again in the new instance.
Global $g_b_FormalTogoRetry = False
; Escort NPC that combat stays beside. 0 when no escort is running.
Global $g_i_EscortAgent = 0
Global $g_f_EscortEnemyRange = 0
; Next Zen Daijun waypoint in this mission instance. 0 when the mission is entered.
Global $g_i_ZenLeg = 0
; Set on Start only. Stay in an explorable after a client/script restart; do not block the next quest.
Global $g_b_ExplorableResume = False
; Map and position captured when the script starts or resumes.
Global $g_i_StartResumeMap = 0
Global $g_f_StartResumeX = 0
Global $g_f_StartResumeY = 0
; Once The Search for a Cure is the live step, earlier steps stay closed for this run.
Global $g_b_CureStepLocked = False
; Sticky after this character has entered Gunnar's Hold.
Global $g_b_ReachedGunnar = False
; GUI option. One trip to The Purveyor once the Great Temple of Balthazar is unlocked.
Global $g_h_InfKitCheckbox = 0
; GUI option. Sell merchant-sellable drops. Materials and equipped armor or weapons stay.
Global $g_h_AutoSellCheckbox = 0
; Outpost map where drops were already offered to the merchant this visit.
Global $g_i_WhiteSellMap = -1
; True while Seitung Harbor is walking off the spawn so Travel does not start that walk again.
Global $g_b_SeitungLeavingSpawn = False
; True after a full-bag loot skip has already been logged.
Global $g_b_LootFullLogged = False
Global $g_b_InfKitsClaimed = False
Global $g_i_InfKitTravelFails = 0
Global $g_b_InfKitsNoSpace = False
; Sticky after Bloodstone Fen for All for One and One for Justice.
Global $g_b_OliasFenDone = False
; Sticky after Olias is in the party or can be added.
Global $g_b_OliasUnlocked = False
; Sticky after the Bukdek dialog actually puts Mox on the hero list.
Global $g_b_MoxUnlocked = False
; Sticky after this character pays the Xunlai agent. Not the same as account Storage1Ptr.
Global $g_b_XunlaiUnlocked = False
; Sticky after GToB trainer dialogs.
Global $g_b_SecondaryProfsTalked = False
; Last cinematic skip packet. Zero until the first skip of this run.
Global $g_h_CinematicSkip = 0
; True after the current cinematic has already been logged.
Global $g_b_CinematicSkipLogged = False
; Map id for the cached enemy names used to ignore Destroyers.
Global $g_i_DestroyerNameMap = 0
; Agent id to decoded name. Name reads decode on every call, so each enemy is read once per map.
Global $g_o_DestroyerName = 0
; Last map and XY accepted as the character's live position. A portal can change the map id
; while XY is still the previous map, and a path built then aims at the wrong place.
Global $g_b_LevelerRoadWalk = False ; True while a fixed road route is walking, so MoveTo does not start the same route again.
Global $g_b_LevelerHaijuSpur = False ; True while the Linkei spur is walking, so the Haiju road does not start that spur again.
Global $g_i_ZenGuestLeg = -1 ; Forward index on the Unwelcome Guest road. The tour revisits one point.
Global $g_b_ZenGuestActive = False ; True during the Zen Daijun tour, so MoveTo does not pull later legs onto the first shrine road.
Global $g_b_LevelerHaveLivePos = False
Global $g_i_LevelerLiveMap = 0
Global $g_b_LevelerLiveFight = False
Global $g_f_LevelerLiveX = 0
Global $g_f_LevelerLiveY = 0
; Outpost stall timer. Zero until a walk starts commanding movement.
Global $g_h_OutpostStuck = 0
Global $g_f_OutpostStuckX = 0
Global $g_f_OutpostStuckY = 0
Global $g_i_OutpostUnstickTries = 0
Global $g_b_OutpostUnsticking = False
#EndRegion Runtime State
