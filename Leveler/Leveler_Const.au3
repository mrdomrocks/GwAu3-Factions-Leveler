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
Global Const $g_af_SunquaZuiRoute[98][2] = [ _
		[20324, -8138], [20074, -8225], [19924, -8485], [19674, -8745], [19374, -8745], [19074, -8918], _
		[18774, -9149], [18474, -9120], [18174, -8975], [17874, -8975], [17574, -8975], [17274, -8975], _
		[16974, -8975], [16724, -8716], [16524, -8485], [16374, -8225], [16224, -7965], [16074, -7705], _
		[15874, -7359], [15724, -7099], [15574, -6839], [15374, -6551], [15224, -6291], [15074, -6031], _
		[14924, -5771], [14774, -5511], [14574, -5165], [14424, -4905], [14274, -4645], [14074, -4299], _
		[13924, -4039], [13774, -3779], [13574, -3433], [13424, -3173], [13274, -2856], [13124, -2596], _
		[12974, -2336], [12824, -2076], [12674, -1816], [12474, -1470], [12324, -1210], [12174, -950], _
		[11974, -604], [11774, -315], [11624, -55], [11474, 262], [11324, 522], [11174, 782], _
		[11024, 1042], [10824, 1388], [10674, 1648], [10624, 1908], [10724, 2254], [10824, 2543], _
		[10849, 2875], [10774, 3149], [10624, 3409], [10424, 3755], [10274, 4015], [10124, 4275], _
		[9974, 4592], [9824, 4852], [9974, 5112], [10124, 5372], [10249, 5732], [10124, 6007], _
		[9974, 6267], [9874, 6613], [9724, 6873], [9574, 7133], [9724, 7623], [9624, 7912], _
		[9524, 8258], [9324, 8663], [9074, 8865], [8874, 9096], [8574, 9269], [8374, 9557], _
		[8124, 9817], [8074, 10135], [7974, 10481], [7824, 10741], [7774, 11116], [7774, 11463], _
		[7774, 11809], [7724, 12127], [7524, 12473], [7424, 12762], [7274, 13079], [7124, 13339], _
		[6974, 13599], [6899, 13960], [6774, 14292], [6724, 14667], [6574, 14927], [6524, 15360], _
		[6574, 15677], [6624, 15879] _
		]

; Panjiang Peninsula from the Tsumei Village gate to Sister Tai.
; The shortest path leaves the peninsula road.
Global Const $g_af_PanjiangTaiRoute[116][2] = [ _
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
		[-4207, 6688], [-3907, 6688], [-3607, 6688], [-3257, 6544], [-2957, 6428], [-2657, 6255], _
		[-2357, 6255], [-2057, 6255], [-1757, 6255], [-1457, 6197], [-1132, 6096], [-807, 5966], _
		[-507, 5793], [-157, 5707], [143, 5533], [443, 5505], [743, 5505], [1043, 5505], _
		[1343, 5505], [1643, 5505], [1943, 5505], [2243, 5505], [2543, 5505], [2843, 5505], _
		[3143, 5505], [3443, 5505], [3743, 5505], [4093, 5418], [4443, 5389], [4743, 5187], _
		[4993, 5274], [5268, 5490], [5543, 5678], [5843, 5880], [6173, 6065], [6393, 6284], _
		[6643, 6544], [6918, 6789], [7093, 7034], [7343, 7237], [7593, 7352], [7943, 7468], _
		[8293, 7554], [8543, 7756], [8793, 7901], [9093, 7901], [9393, 7901], [9693, 7901], _
		[9993, 7901], [10093, 8074] _
		]

; Saoshang Trail from the Linnok gate, past the quest step, to Seitung Harbor.
; The shortest path leaves the trail.
Global Const $g_af_SaoshangRoute[68][2] = [ _
		[496, 10336], [746, 10596], [1096, 10682], [1296, 10856], [1621, 10755], [1896, 10538], _
		[2246, 10249], [2596, 10163], [2896, 9990], [3196, 10047], [3396, 10336], [3596, 10567], _
		[3846, 10827], [4046, 11115], [4246, 11346], [4396, 11606], [4546, 11866], [4746, 12155], _
		[4896, 12414], [5046, 12674], [5321, 12920], [5571, 13179], [5821, 13439], [6196, 13454], _
		[6496, 13546], [6796, 13685], [7096, 13829], [7396, 13829], [7646, 13598], [7896, 13338], _
		[8046, 13021], [8146, 12674], [8296, 12414], [8496, 12068], [8546, 11693], [8396, 11433], _
		[8246, 11115], [8146, 10769], [8296, 10509], [8446, 10278], [8746, 10423], [9046, 10596], _
		[9346, 10798], [9596, 11029], [9796, 11260], [10021, 11534], [10296, 11722], [10596, 11895], _
		[10946, 12039], [11296, 12126], [11596, 12126], [11896, 12126], [12196, 12126], [12546, 12155], _
		[12846, 12212], [13146, 12328], [13446, 12386], [13746, 12501], [14096, 12617], [14396, 12761], _
		[14696, 12761], [14996, 12761], [15396, 12934], [15646, 13078], [15946, 13194], [16246, 13252], _
		[16546, 13194], [16596, 13165] _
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
Global Const $g_af_BukdekRoute[216][2] = [ _
		[14024, 5154], [13674, 5125], [13374, 5125], [13074, 5067], [12724, 5038], [12474, 4894], _
		[12224, 4663], [12024, 4345], [11874, 4086], [11724, 3826], [11574, 3508], [11424, 3248], _
		[11424, 2902], [11499, 2541], [11499, 2195], [11499, 1848], [11499, 1502], [11449, 1155], _
		[11499, 809], [11499, 463], [11499, 116], [11424, -216], [11299, -490], [11274, -822], _
		[11224, -1197], [11074, -1457], [10824, -1717], [10524, -1890], [10224, -1890], [9924, -1890], _
		[9624, -1890], [9324, -1890], [9024, -1890], [8724, -1890], [8424, -1919], [8074, -1977], _
		[7774, -2034], [7424, -2121], [7124, -2294], [6774, -2381], [6474, -2381], [6174, -2381], _
		[5874, -2381], [5574, -2381], [5274, -2381], [4974, -2381], [4674, -2381], [4374, -2381], _
		[4074, -2381], [3674, -2381], [3374, -2381], [3074, -2381], [2774, -2381], [2474, -2381], _
		[2174, -2381], [1874, -2381], [1574, -2381], [1274, -2381], [974, -2381], [674, -2381], _
		[374, -2381], [74, -2381], [-226, -2381], [-526, -2381], [-726, -2208], [-876, -1890], _
		[-1026, -1630], [-1126, -1284], [-1126, -937], [-1101, -577], [-1101, -230], [-1101, 203], _
		[-1176, 535], [-1276, 823], [-1426, 1083], [-1576, 1343], [-1726, 1661], [-1926, 2007], _
		[-2076, 2267], [-2176, 2556], [-2126, 2873], [-2126, 3162], [-2001, 3494], [-1951, 3840], _
		[-1926, 4201], [-1976, 4519], [-1976, 4865], [-1976, 5211], [-1976, 5558], [-2026, 5933], _
		[-2176, 6193], [-2476, 6193], [-2776, 6222], [-3076, 6251], [-3376, 6251], [-3676, 6222], _
		[-3976, 6193], [-4276, 6193], [-4406, 5887], [-4526, 5587], [-4526, 5240], [-4626, 4952], _
		[-4676, 4634], [-4826, 4374], [-4876, 3999], [-4826, 3681], [-4776, 3306], [-4876, 2960], _
		[-4926, 2642], [-4926, 2296], [-4956, 1967], [-5026, 1603], [-5051, 1329], [-5076, 997], _
		[-5176, 708], [-5126, 390], [-5176, 15], [-5126, -245], [-5226, -591], [-5376, -909], _
		[-5476, -1197], [-5576, -1544], [-5626, -1861], [-5726, -2150], [-5876, -2410], [-6126, -2669], _
		[-6426, -2843], [-6726, -2843], [-7026, -2843], [-7326, -2843], [-7626, -2843], [-8076, -2756], _
		[-8276, -2467], [-8476, -2121], [-8626, -1861], [-8776, -1601], [-8976, -1370], [-9326, -1284], _
		[-9576, -1163], [-9826, -1342], [-10126, -1515], [-10276, -1775], [-10151, -1356], [-10126, -995], _
		[-10126, -649], [-10126, -302], [-10126, 44], [-10126, 390], [-10126, 737], [-10176, 1054], _
		[-10276, 1343], [-10626, 1603], [-10926, 1776], [-11176, 1920], [-11376, 2094], [-11576, 2440], _
		[-11626, 2700], [-11776, 2960], [-11826, 3335], [-11826, 3681], [-11876, 3941], [-11726, 4259], _
		[-11726, 4605], [-11726, 4952], [-11676, 5327], [-11676, 5673], [-11701, 6005], [-11701, 6352], _
		[-11676, 6712], [-11626, 6972], [-11476, 7290], [-11426, 7665], [-11476, 7983], [-11476, 8329], _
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
Global Const $g_af_WajjunBurdenRoute[155][2] = [ _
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
		[2735, 6697], [2435, 6697], [2135, 6754], [1835, 6928], [1535, 7101], [1235, 7101], _
		[935, 7101], [635, 7101], [335, 7101], [35, 7101], [-265, 7101], [-565, 7101], _
		[-865, 7101], [-1165, 7101], [-1465, 7101], [-1615, 7014], [-1315, 6841], [-1015, 6841], _
		[-715, 6841], [-415, 6841], [-115, 6841], [185, 6783], [535, 6754], [835, 6754], _
		[1135, 6754], [1435, 6754], [1735, 6697], [1960, 6422], [2285, 6264], [2585, 6264], _
		[2885, 6264], [3185, 6264], [3485, 6264], [3785, 6264], [4135, 6235], [4335, 6004], _
		[4485, 5744], [4635, 5484], [4785, 5224], [4835, 4849], [4685, 4532], [4535, 4272], _
		[4585, 4012], [4735, 3752], [4885, 3492], [4885, 3146], [4835, 2886], [4735, 2540], _
		[4635, 2251], [4485, 1991], [4435, 1674], [4460, 1313], [4385, 952], [4335, 692], _
		[4485, 432], [4685, 86], [4835, -174], [4985, -434], [5185, -780], [5335, -1040], _
		[5485, -1300], [5685, -1646], [5805, -1923], [5835, -2252], [5685, -2512], [5535, -2772], _
		[5385, -3032], [5235, -3349], [5135, -3638], [4985, -3898], [4935, -4158], [4785, -4475], _
		[4635, -4735], [4685, -4995], [5035, -5024], [5285, -5168], [5635, -5254], [5935, -5254], _
		[6285, -5283], [6585, -5283], [6885, -5283], [7185, -5283], [7435, -5370], [7735, -5399], _
		[8035, -5428], [8335, -5428], [8685, -5457], [8985, -5514], [9335, -5543], [9685, -5630], _
		[9985, -5630], [10335, -5745], [10485, -6034], [10585, -6323], [10785, -6669] _
		]

; Ice Cliff Chasms from the entry, past Jora, to Eye of the North.
; The shortest path leaves the cliff road.
Global Const $g_af_IceCliffRoute[155][2] = [ _
		[4780, -27898], [4530, -27753], [4205, -27652], [3930, -27436], [3730, -27234], [3580, -26974], _
		[3505, -26613], [3380, -26339], [3230, -26021], [3080, -25761], [3030, -25386], [3080, -25069], _
		[3080, -24780], [3130, -24347], [3280, -24029], [3480, -23683], [3460, -23290], [3330, -22961], _
		[3280, -22701], [3380, -22355], [3530, -22095], [3480, -21835], [3280, -21489], [3130, -21229], _
		[2980, -20969], [2780, -20738], [2530, -20479], [2180, -20450], [1855, -20291], [1630, -20017], _
		[1330, -20017], [980, -19930], [630, -19843], [330, -19613], [80, -19410], [-270, -19266], _
		[-570, -19122], [-870, -18920], [-1170, -18804], [-1470, -18804], [-1770, -18804], [-2120, -18718], _
		[-2420, -18660], [-2770, -18602], [-2920, -18371], [-3020, -18025], [-2870, -17736], [-2820, -17447], _
		[-2720, -17159], [-3020, -16928], [-3170, -16668], [-3370, -16379], [-3570, -16033], [-3720, -15773], _
		[-3770, -15513], [-3470, -15282], [-3220, -15051], [-2920, -14878], [-2670, -14647], [-2395, -14402], _
		[-2120, -14561], [-1770, -14590], [-1470, -14590], [-1170, -14590], [-870, -14590], [-570, -14590], _
		[-270, -14590], [30, -14590], [330, -14590], [630, -14590], [930, -14590], [1180, -14734], _
		[1480, -14849], [1780, -14849], [2030, -14994], [2380, -15023], [2680, -15023], [3030, -15167], _
		[3180, -15427], [3330, -15687], [3630, -15860], [3880, -15773], [4180, -15600], [4530, -15456], _
		[4755, -15181], [4930, -14936], [5130, -14647], [5360, -14434], [5480, -14157], [5630, -13897], _
		[5755, -13623], [5830, -13262], [6080, -13002], [6330, -12858], [6480, -12598], [6780, -12482], _
		[7130, -12396], [7380, -12309], [7655, -12237], [7680, -11963], [7680, -11616], [7530, -11299], _
		[7380, -11039], [7230, -10779], [6930, -10664], [6630, -10635], [6430, -10433], [6280, -10173], _
		[6130, -9913], [5830, -9913], [5630, -9624], [5430, -9278], [5180, -9018], [4930, -8758], _
		[4655, -8513], [4380, -8296], [4230, -8008], [4030, -7719], [3880, -7459], [3680, -7113], _
		[3530, -6853], [3480, -6593], [3280, -6247], [3230, -5987], [3330, -5641], [3360, -5277], _
		[3230, -4948], [3180, -4688], [3030, -4428], [2880, -4168], [2680, -3822], [2530, -3562], _
		[2480, -3302], [2280, -2956], [2130, -2696], [1980, -2436], [1780, -2090], [1630, -1830], _
		[1780, -1570], [1980, -1224], [2130, -964], [2280, -704], [2480, -358], [2280, -185], _
		[2030, -40], [1780, 162], [1510, 352], [1205, 580], [880, 855], [580, 1057], _
		[305, 1273], [30, 1461], [-270, 1634], [-520, 1894], [-620, 2067] _
		]

; Tunnels Below Cantha along the recorded walk to the Boreal Station portal.
; The shortest path leaves the tunnel road.
Global Const $g_af_TunnelsRoute[248][2] = [ _
		[2367, -2613], [2367, -2209], [2367, -1862], [2467, -1574], [2467, -1227], [2617, -968], _
		[2767, -708], [2967, -477], [3192, -203], [3367, 43], [3617, 274], [3867, 505], _
		[4217, 649], [4517, 822], [4867, 944], [5167, 1024], [5467, 1024], [5767, 1024], _
		[6067, 1024], [6367, 1082], [6667, 1024], [6967, 1024], [7267, 1024], [7567, 1082], _
		[7817, 1342], [8067, 1602], [8167, 1890], [8317, 2150], [8467, 2410], [8617, 2670], _
		[8767, 2930], [8967, 3276], [9117, 3536], [9417, 3767], [9717, 3882], [10067, 3969], _
		[10317, 4229], [10567, 4373], [10867, 4373], [11267, 4200], [11567, 4142], [11847, 3900], _
		[12167, 3853], [12467, 3853], [12817, 3709], [13117, 3594], [13417, 3594], [13717, 3594], _
		[14017, 3594], [14317, 3536], [14592, 3348], [15017, 3189], [15367, 3161], [15667, 3161], _
		[15967, 3161], [16267, 3161], [16617, 3074], [16517, 3074], [16267, 3276], [15967, 3449], _
		[15667, 3449], [15417, 3536], [15117, 3709], [14667, 3853], [14467, 4027], [14217, 4229], _
		[13967, 4546], [13767, 4835], [13617, 5095], [13417, 5441], [13267, 5701], [13117, 5961], _
		[12917, 6307], [12767, 6567], [12617, 6827], [12467, 7087], [12317, 7404], [12167, 7664], _
		[12267, 8010], [12267, 8357], [12167, 8703], [12167, 9050], [11942, 9324], [11617, 9483], _
		[11317, 9483], [11017, 9483], [10667, 9569], [10317, 9425], [10017, 9425], [9717, 9252], _
		[9467, 9050], [9167, 9050], [9017, 8790], [8717, 8790], [8417, 8790], [8167, 8703], _
		[7867, 8530], [7567, 8472], [7217, 8386], [6917, 8386], [6567, 8357], [6217, 8386], _
		[5917, 8386], [5617, 8443], [5317, 8443], [4917, 8616], [4717, 8905], [4567, 9165], _
		[4417, 9425], [4267, 9685], [4117, 10002], [3967, 10262], [4067, 10551], [4217, 10868], _
		[4317, 11215], [4417, 11561], [4467, 11936], [4617, 12254], [4767, 12514], [4917, 12889], _
		[4917, 13235], [5067, 13495], [5267, 13726], [5567, 13842], [5917, 13928], [6217, 13928], _
		[6517, 13928], [6817, 13928], [7117, 13928], [7417, 14130], [7717, 14159], [8067, 14188], _
		[8417, 14332], [8667, 14592], [8967, 14708], [9267, 14708], [9567, 14708], [9742, 14953], _
		[9867, 15285], [9917, 15718], [9917, 16064], [10017, 16526], [10117, 16699], [9967, 16324], _
		[9917, 16007], [9917, 15660], [9917, 15314], [9767, 15054], [9667, 14736], [9317, 14679], _
		[9017, 14679], [8717, 14679], [8367, 14563], [8067, 14563], [7717, 14621], [7367, 14592], _
		[7017, 14621], [6717, 14621], [6417, 14621], [6117, 14621], [5817, 14621], [5467, 14708], _
		[5167, 14708], [4917, 14852], [4767, 15112], [4567, 15400], [4417, 15718], [4267, 15978], _
		[4117, 16238], [3892, 16425], [3717, 16757], [3517, 16965], [3267, 17190], [2867, 17363], _
		[2517, 17392], [2217, 17392], [1867, 17479], [1667, 17710], [1417, 17970], [1217, 18258], _
		[967, 18345], [667, 18345], [367, 18345], [67, 18345], [-233, 18345], [-533, 18345], _
		[-833, 18403], [-1133, 18403], [-1433, 18403], [-1833, 18403], [-2333, 18403], [-2633, 18345], _
		[-2933, 18172], [-3083, 17912], [-3233, 17652], [-3383, 17392], [-3533, 17132], [-3833, 16959], _
		[-4133, 16959], [-4483, 16930], [-4783, 16930], [-5083, 16930], [-5383, 16930], [-5683, 16930], _
		[-5983, 16930], [-6283, 16930], [-6583, 16930], [-6883, 16930], [-7183, 16930], [-7483, 16930], _
		[-7783, 16873], [-8103, 16826], [-8383, 16757], [-8683, 16757], [-8983, 16757], [-9283, 16757], _
		[-9583, 16757], [-9883, 16757], [-10183, 16757], [-10383, 16873], [-10733, 16959], [-10883, 17219], _
		[-11233, 17306], [-11533, 17363], [-11883, 17450], [-12133, 17652], [-12608, 17897], [-12783, 18085], _
		[-13083, 18114], [-13383, 18114], [-13633, 18229], [-13933, 18403], [-14233, 18403], [-14583, 18431], _
		[-14983, 18489], [-15283, 18489], [-15583, 18489], [-15883, 18489], [-16183, 18489], [-16483, 18489], _
		[-16783, 18489], [-17083, 18489], [-17383, 18489], [-17683, 18489], [-17983, 18605], [-18283, 18836], _
		[-18533, 19038], [-18783, 19124] _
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
Global Const $g_af_ShingSunquaRoute[24][2] = [ _
		[-8754, 8402], [-8904, 8662], [-9104, 9008], [-9304, 9297], [-9454, 9557], [-9654, 9903], _
		[-9904, 9990], [-10204, 10163], [-10554, 10307], [-10854, 10307], [-11154, 10307], [-11454, 10278], _
		[-11804, 10221], [-12154, 10134], [-12404, 10336], [-12654, 10480], [-12954, 10480], [-13254, 10480], _
		[-13554, 10480], [-13829, 10668], [-14104, 10913], [-14304, 11202], [-14579, 11447], [-14954, 11462] _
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
; A shortest path between those points leaves the ruin paths.
Global Const $g_af_ZenGuestRoute[175][2] = [ _
		[-17924, 5645], [-17674, 5443], [-17374, 5443], [-17074, 5443], [-16824, 5299], [-16474, 5443], _
		[-16324, 5703], [-16024, 5819], [-15824, 6050], [-15524, 6223], [-15224, 6223], [-14924, 6223], _
		[-14624, 6223], [-14324, 6223], [-14024, 6223], [-13974, 6309], [-14124, 5992], [-14074, 5732], _
		[-13924, 5472], [-13924, 5126], [-13824, 4837], [-13874, 4520], [-13924, 4144], [-14074, 3827], _
		[-14224, 3567], [-14374, 3307], [-14524, 3047], [-14624, 2701], [-14774, 2441], [-14824, 2181], _
		[-14624, 1835], [-14374, 1748], [-14074, 1748], [-13724, 1719], [-13474, 1806], [-13174, 1806], _
		[-12874, 1806], [-12624, 1893], [-12424, 2239], [-12274, 2268], [-12199, 1994], [-12124, 1662], _
		[-12224, 1373], [-12374, 1113], [-12424, 853], [-12224, 507], [-12074, 247], [-12224, 507], _
		[-12374, 767], [-12424, 1027], [-12224, 1373], [-12124, 1662], [-12199, 1994], [-12074, 2326], _
		[-11824, 2585], [-11549, 2773], [-11174, 2845], [-10874, 2845], [-10624, 3105], [-10424, 3394], _
		[-10274, 3654], [-10074, 4000], [-10024, 4260], [-10174, 4520], [-10374, 4866], [-10524, 5184], _
		[-10724, 5530], [-10749, 5804], [-10874, 6136], [-10599, 6324], [-10324, 6569], [-10174, 6829], _
		[-10024, 7089], [-9874, 7349], [-9674, 7695], [-9524, 7955], [-9224, 7955], [-8924, 7955], _
		[-8624, 7955], [-8324, 7955], [-8004, 8001], [-7724, 8128], [-7374, 8215], [-7024, 8336], _
		[-6824, 8590], [-6674, 8850], [-6524, 9167], [-6324, 9456], [-6174, 9716], [-5874, 9716], _
		[-5574, 9716], [-5299, 9961], [-5024, 10206], [-4774, 10409], [-4474, 10640], [-4124, 10697], _
		[-3774, 10784], [-3424, 10842], [-3074, 10928], [-2824, 11073], [-2624, 11361], [-2374, 11448], _
		[-2074, 11621], [-1724, 11765], [-1424, 11939], [-1124, 11939], [-724, 12054], [-374, 12025], _
		[-74, 12025], [226, 12025], [26, 12025], [-274, 12025], [-624, 12054], [-924, 11939], _
		[-1224, 11939], [-1524, 11910], [-1824, 11708], [-2124, 11881], [-2299, 12126], [-2574, 12198], _
		[-2874, 12198], [-3174, 12198], [-3474, 12198], [-3774, 12198], [-4074, 12198], [-4324, 12285], _
		[-4624, 12285], [-4924, 12285], [-5224, 12285], [-5524, 12285], [-5824, 12285], [-6124, 12285], _
		[-6474, 12314], [-6824, 12227], [-7174, 12198], [-7474, 12198], [-7774, 12198], [-8074, 12198], _
		[-8174, 11967], [-7974, 11621], [-7974, 11332], [-8024, 11015], [-8174, 10755], [-8324, 10495], _
		[-8474, 10235], [-8549, 9961], [-8544, 9583], [-8574, 9254], [-8774, 9023], [-8974, 8734], _
		[-9124, 8474], [-9324, 8128], [-9474, 7868], [-9424, 7608], [-9224, 7262], [-9074, 7002], _
		[-8799, 6757], [-8524, 6540], [-8249, 6324], [-7974, 6136], [-7674, 5963], [-7424, 5703], _
		[-7124, 5501], [-6824, 5184], [-6524, 5010], [-6174, 4924], [-5924, 4664], [-5774, 4375], _
		[-5724, 4087], [-5574, 3827], [-5424, 3567], [-5424, 3278], [-5474, 2961], [-5174, 2961], _
		[-5074, 2961] _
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

; Jaya Bluffs from the Seitung Harbor entrance northwest to Sizhou Hall.
; The shortest mesh path cuts the narrow passes, and a simplified click leaves the road.
; The last point is on the hall island. Looking For Trouble walks this road to the marker.
Global Const $g_af_JayaSizhouRoute[102][2] = [ _
		[10322, -13004], [10072, -12629], [9622, -12542], [9222, -12542], [9022, -12369], [8772, -12051], _
		[8572, -11705], [8372, -11359], [8122, -10983], [7872, -10723], [7522, -10579], [7172, -10377], _
		[6972, -10031], [6672, -9684], [6472, -9338], [6172, -8991], [5772, -8991], [5372, -8991], _
		[4972, -8991], [4622, -8905], [4222, -8732], [3822, -8732], [3372, -8645], [3122, -8501], _
		[2872, -8125], [2672, -7779], [2472, -7433], [2272, -7086], [1822, -7000], [1422, -7000], _
		[1047, -6927], [822, -6797], [422, -6797], [247, -6841], [22, -7115], [-328, -7259], _
		[-728, -7259], [-1128, -7433], [-1553, -7534], [-1928, -7606], [-2378, -7635], [-2578, -7692], _
		[-2978, -7692], [-3378, -7692], [-3728, -7606], [-4178, -7519], [-4578, -7461], [-4978, -7461], _
		[-5378, -7461], [-5778, -7461], [-6028, -7606], [-6478, -7692], [-6748, -7998], [-7053, -8226], _
		[-7278, -8385], [-7428, -8414], [-7828, -8241], [-8028, -7894], [-8228, -7548], [-8428, -7202], _
		[-8678, -6826], [-8878, -6480], [-9078, -6134], [-9278, -5787], [-9478, -5383], [-9678, -5037], _
		[-9878, -4690], [-10078, -4344], [-10278, -3997], [-10478, -3651], [-10678, -3304], [-10878, -2958], _
		[-11078, -2612], [-11278, -2265], [-11478, -1919], [-11628, -1544], [-11803, -1125], [-11978, -735], _
		[-12028, -331], [-12228, 15], [-12428, 362], [-12628, 708], [-12828, 1112], [-12678, 1545], _
		[-12728, 1978], [-12878, 2354], [-13028, 2787], [-12998, 3173], [-12928, 3537], [-12878, 3970], _
		[-12878, 4317], [-12953, 4764], [-12978, 4952], [-12978, 5356], [-13128, 5789], [-13128, 6135], _
		[-13378, 6256], [-13828, 6308], [-14128, 6597], [-14378, 6915], [-14678, 6684], [-15028, 6597] _
		]

; Haiju Lagoon from the Jaya Bluffs entrance, past Linkei Township, to Brother Hanjui.
; The shortest mesh path cuts the entrance bridge and the bends south of the lagoon.
; To the Rescue walks this road to the marker. The last point is the Zen Daijun gate.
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
; Last map and XY accepted as the character's live position. A portal can change the map id
; while XY is still the previous map, and a path built then aims at the wrong place.
Global $g_b_LevelerHaveLivePos = False
Global $g_i_LevelerLiveMap = 0
Global $g_b_LevelerLiveFight = False
Global $g_f_LevelerLiveX = 0
Global $g_f_LevelerLiveY = 0
#EndRegion Runtime State
