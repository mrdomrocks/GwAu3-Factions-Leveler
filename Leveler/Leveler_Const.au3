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
Global Const $TSUKARO_LINNOK_X = 538.00
Global Const $TSUKARO_LINNOK_Y = 10125.00
Global Const $DIALOG_BURDEN_ACCEPT = 0x815D01
Global Const $DIALOG_BURDEN_STEP2 = 0x815D04
Global Const $DIALOG_BURDEN_COMPLETE = 0x815D07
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
Global Const $DIALOG_KEIRAN_BOW = 0x8A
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
Global Const $MODEL_KEIRAN_BOW = 35829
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
Global Const $g_af_ChoRoute[130][3] = [ _
		[6588, -8028, 0], [6286, -7624, 0], [5748, -7627, 0], [5304, -7900, 0], [4954, -8258, 0], [4541, -8543, 0], _
		[4144, -8851, 0], [3749, -9159, 0], [3326, -9429, 0], [2839, -9629, 0], [2321, -9725, 0], [1820, -9677, 0], _
		[1315, -9522, 0], [867, -9251, 0], [596, -8997, 0], _
		[221, -8665, 1], [-124, -8252, 0], [-390, -7807, 0], [29, -7528, 0], [476, -7300, 0], [922, -7022, 0], _
		[1219, -6610, 0], [1586, -6249, 0], [1974, -5870, 0], [2161, -5687, 0], _
		[2633, -5433, 2], [3155, -5577, 0], [3655, -5775, 0], [4163, -5932, 0], [4599, -5687, 0], [4812, -5209, 0], _
		[4542, -4742, 0], [4416, -4256, 0], [4284, -3772, 0], [4302, -3247, 0], [4521, -2761, 0], [4925, -2420, 0], _
		[5326, -2118, 0], [5759, -1860, 0], [6203, -1619, 0], [5731, -1839, 0], [5569, -1349, 0], [5463, -841, 0], _
		[5205, -393, 0], [4740, -195, 0], [4252, 3, 0], [3780, 178, 0], [3318, 375, 0], [3821, 237, 0], _
		[3314, 321, 0], [2897, 649, 0], [2521, 1006, 0], [2173, 1385, 0], [1866, 1534, 0], _
		[1420, 1825, 3], [934, 1663, 0], [590, 1297, 0], [236, 937, 0], [-163, 635, 0], [-414, 177, 0], _
		[-624, -310, 0], [-969, -688, 0], [-1320, -1059, 0], [-1670, -1430, 0], [-1701, -1463, 0], _
		[-1868, -1938, 4], [-1678, -2417, 0], [-1543, -2925, 0], [-1654, -3439, 0], [-1948, -3849, 0], [-2288, -4249, 0], _
		[-2748, -4459, 0], [-3102, -4621, 0], _
		[-3507, -4956, 5], [-3871, -5305, 0], [-4208, -5705, 0], [-4471, -6162, 0], [-4834, -6507, 0], [-5206, -6845, 0], _
		[-5679, -7083, 0], [-6164, -7215, 0], [-6657, -7301, 0], [-7134, -7479, 0], [-7648, -7508, 0], [-7772, -7002, 0], _
		[-7983, -6546, 0], [-8203, -6084, 0], [-8329, -5559, 0], [-8358, -5314, 0], _
		[-8828, -5297, 6], [-9161, -5035, 0], [-9065, -4619, 0], [-9077, -4202, 0], [-9188, -3715, 0], [-9306, -3219, 0], _
		[-9142, -2818, 0], [-8774, -2480, 0], [-8399, -2152, 0], [-8036, -1800, 0], [-7784, -1374, 0], [-7593, -922, 0], _
		[-7407, -459, 0], [-7248, -52, 0], [-7125, 149, 0], _
		[-7002, 638, 0], [-7000, 1143, 0], [-7100, 1663, 0], [-7537, 1938, 0], [-8008, 2132, 0], [-8348, 1750, 0], _
		[-8687, 2154, 0], [-9195, 2082, 0], [-9712, 2157, 0], [-10104, 1839, 0], [-10389, 1408, 0], [-10774, 1749, 0], _
		[-10976, 2238, 0], [-11412, 1987, 0], [-11811, 1625, 0], [-12315, 1427, 0], [-12813, 1336, 0], [-13277, 1128, 0], _
		[-13779, 1130, 0], [-14289, 1186, 0], [-14580, 1609, 0], [-14650, 2117, 0], [-15088, 2374, 0], [-15588, 2384, 0], _
		[-16089, 2423, 0], [-16215, 2434, 0]]

#EndRegion Minister Cho's Estate

#Region Zen Daijun
; Jaya Bluffs from the Seitung Harbor entrance through the Haiju Lagoon portal.
; Points sit in the middle of the narrow passes. The last two walk on through the portal.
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
Global Const $g_af_ZenRoute[83][3] = [ _
		[16209, 11436, 0], [15770, 11022, 0], [15282, 10611, 0], [14811, 10216, 0], [14194, 10219, 0], [13591, 10346, 0], _
		[12994, 10549, 0], [12406, 10769, 1], [12547, 10259, 0], [12526, 9652, 0], [12691, 9061, 0], [12330, 8572, 0], _
		[11781, 8252, 0], [11172, 8172, 0], [10307, 8130, 0], [9714, 8301, 2], [9649, 7692, 0], [9386, 7150, 0], _
		[9109, 6612, 0], [8748, 6108, 0], [8359, 5640, 0], [8168, 5055, 0], [7875, 4512, 0], [7602, 3945, 0], _
		[7322, 3409, 0], [6971, 2912, 0], [6456, 2568, 0], [5854, 2481, 3], [5195, 2973, 0], [4711, 3360, 0], _
		[4224, 2978, 0], [3813, 2518, 0], [3210, 2328, 0], [2586, 2265, 0], [2019, 2522, 0], [1525, 2872, 0], _
		[1093, 3300, 0], [694, 3791, 0], [647, 4424, 0], [715, 5025, 0], [501, 5619, 0], [180, 6168, 0], _
		[-72, 6728, 0], [-509, 7187, 0], [-952, 7638, 0], [-1410, 8027, 0], [-1969, 8330, 0], [-2545, 8588, 0], _
		[-3137, 8824, 0], [-3712, 9036, 0], [-4008, 9583, 0], [-4624, 9567, 0], [-5154, 9242, 0], [-5741, 9052, 0], _
		[-5991, 9617, 0], [-6539, 9334, 0], [-7158, 9243, 0], [-7788, 9255, 0], [-8352, 9049, 0], [-8762, 8571, 0], _
		[-9238, 8182, 0], [-9774, 7908, 0], [-10261, 7533, 0], [-10535, 6971, 0], [-10814, 6396, 0], [-11145, 5870, 0], _
		[-10986, 5284, 0], [-11012, 4665, 0], [-11059, 4051, 0], [-11265, 3478, 0], [-11665, 2987, 0], [-12024, 2492, 0], _
		[-12266, 1924, 0], [-11888, 1428, 0], [-11396, 1036, 0], [-10959, 646, 0], [-10381, 396, 0], [-9905, -7, 0], _
		[-9365, -335, 0], [-8829, -670, 0], [-8303, -990, 0], [-7881, -1599, 0], [-7282, -2067, 0]]

#EndRegion Zen Daijun

#Region Quest Flags
; Sticky during a run; rebuilt on Refresh.
Global Enum $LEVELER_Q_FORMING, $LEVELER_Q_SECONDARY, $LEVELER_Q_FORMAL, $LEVELER_Q_LOST, _
		$LEVELER_Q_TENGU, $LEVELER_Q_THREAT, $LEVELER_Q_JOURNEY, $LEVELER_Q_ROAD, _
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
#EndRegion Runtime State
