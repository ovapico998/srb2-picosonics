local function safefreeslot(...)
	for _,slot in ipairs({...})
		if not rawget(_G, slot) freeslot(slot) end
	end
end

// all freeslots moved here so that we can use the new function
// if there's a freeslot here that already exists, we say no no!
// load before all other scripts for obvious reasons

// legacy sound effects
// mostly bouncy, a bit of ronic
safefreeslot(
"sfx_20bnc",
"sfx_20thok",
"sfx_20zoom",
"sfx_20spng",
"sfx_20nbm",
"sfx_20fbrs"
)

// lil sonic
// base
safefreeslot("sfx_lsjpre", "sfx_lsjhol", "sfx_lsjrel", 
"S_PLAY_LILSUPERJUMP"
)
// dropdash
safefreeslot("sfx_drpdsh", "S_PLAY_LILDROPDASH", "SPR2_LRPD")
// instashield
safefreeslot(
	"MT_LILINSTASHIELD",
	"S_LILINSTASHIELD",
	"S_LILINSTASHIELD1A",
	"S_LILINSTASHIELD1B",
	"S_LILINSTASHIELD2A",
	"S_LILINSTASHIELD2B",
	"S_LILINSTASHIELD3A",
	"S_LILINSTASHIELD3B",
	"S_LILINSTASHIELD4A",
	"S_LILINSTASHIELD4B",
	"S_LILINSTASHIELD5A",
	"S_LILINSTASHIELD5B",
	"S_LILINSTASHIELD6A",
	"S_LILINSTASHIELD6B",
	"SPR_LWSP"
)

// unmetal sonic
safefreeslot(
	"SPR2_MSPL",
	"S_PLAY_UNMETAL_SUPERDASH"
)

// big sonic
safefreeslot("MT_BIGSONIC", "S_BIGSON_HURTGOOF", "sfx_bshit", "sfx_gfbig1", "sfx_gfbig2", "sfx_gfbig3", "sfx_gfbig4", "sfx_gfbig5")

sfxinfo[sfx_gfbig1].caption = "Shoot!"
sfxinfo[sfx_gfbig2].caption = "Noooo!"
sfxinfo[sfx_gfbig3].caption = "Huagh!"
sfxinfo[sfx_gfbig4].caption = "Uuaow!"
sfxinfo[sfx_gfbig5].caption = "AAAAAAAAAAAAA-"

// vvv sonic
safefreeslot("MT_LEMONVVV", "S_LEMONVVV", "S_SOUNDPLAYERLMNVVV", "SPR_PLSV", "sfx_plamav", "sfx_firxpv")

// ronic
safefreeslot("sfx_prstpn", "sfx_prstpw")

// bomb sonic
safefreeslot(
	"MT_BOMBSONICMOLOTOV",
	"MT_BOMBSONICMOLOTOVFLAME",
	"MT_BOMBSONICMOLOTOVFLAMEREST",
	"S_NBOMB1",
	"S_NBOMB2",
	"S_NBOMB_EXPL1",
	"S_NBOMB_EXPL2",
	"S_NBOMB_EXPL3",
	"S_NBOMB_EXPL4",
	"S_NBOMB_EXPL5",
	"S_NBOMB_EXPL6",
	"S_NBOMB_EXPL7",
	"S_NBOMB_EXPL8",
	"S_NBOMB_EXPL3A",
	"S_NBOMB_EXPL4A",
	"S_NFLAME_DIE",
	"S_NFLAME_REST",
	"S_NFLAME_REST_SET",
	"S_NFLAME_FLY",
	"SPR_NBOM",
	"SPR_NARX",
	"SPR_NFLM",
	"SPR_NFLA",
	"sfx_dltex",
	"sfx_mltw",
	"sfx_nkit1",
	"sfx_nkit2",
	"sfx_nkit3",
	"sfx_nkit4",
	"sfx_nkit5",
	"sfx_nkht",
	"sfx_nknuk"
)

// although this is unused i still gotta do it
safefreeslot("SPR2_FAIR","S_PLAY_AIRFIRE1","S_PLAY_AIRFIRE2")

// platformer sonic
safefreeslot("SPR2_DAIR", "S_PLAY_PLATDASH", "S_PLAY_PLATDRILL", "sfx_marble", "sfx_ptpunc")

// standing sonic
safefreeslot("S_STANDINGDIEBOOM", "sfx_pcsplt", "sfx_stndhl")
sfxinfo[sfx_pcsplt].caption = "Splat"
sfxinfo[sfx_stndhl].caption = "Heal"

// goofy sonic
safefreeslot(
	"sfx_gofrun",
	"sfx_gofrn2",
	"sfx_gofspg",
	"sfx_gofskd",
	"sfx_gofjmp",
	"sfx_goffr1",
	"sfx_goffr2"
)

sfxinfo[sfx_gofrun].caption = "Hilarious running"
sfxinfo[sfx_gofrn2].caption = "Immeasurable running"
sfxinfo[sfx_gofspg].caption = "Amusing spring"
sfxinfo[sfx_gofskd].caption = "Funny skid"
sfxinfo[sfx_gofjmp].caption = "Witty jump"
sfxinfo[sfx_goffr1].caption = "Hot-hot-hot!"
sfxinfo[sfx_goffr2].caption = "Roasted hedgehog sounds"

// character colors
safefreeslot(
// normal skin colors
// alt bouncy sonic color
// springy & velveeta - two bonus colors
"SKINCOLOR_BOUNCESPRINGY",
"SKINCOLOR_BOUNCEVELVEETA",
// exploding sonic
"SKINCOLOR_PICOEXPLOSIVE",
// ronic's colors
"SKINCOLOR_RONICZARQA",
"SKINCOLOR_AIRONIC1", // retro orange
"SKINCOLOR_AIRONIC2", // retro red
"SKINCOLOR_AIRONIC3", // retro purple
"SKINCOLOR_AIRONIC4", // retro dark purple
// unmetal sonic's color
"SKINCOLOR_PICOFALSECOPY",
// standing sonis
"SKINCOLOR_PICOTRUEFORM",
// lil sonic
"SKINCOLOR_PICOLILWARRIOR",
// vvvsonic
"SKINCOLOR_PICOVIRIDIAN",
// tails sonic
"SKINCOLOR_PICOPERSIMMON",
// platformer sonic
"SKINCOLOR_PICOJUMPYHOG",
// copy sonic's colors
// specifically ctf stuff mostly
"SKINCOLOR_COPY_CTFRED",
"SKINCOLOR_COPY_CTFBLUE",
"SKINCOLOR_COPY_PAINTGREEN",
"SKINCOLOR_COPY_PAINTPINK",
"SKINCOLOR_COPY_PAINTGOLD",
"SKINCOLOR_COPY_PAINTORANGE",
"SKINCOLOR_COPY_PAINTBLACK",
// chucklehog
"SKINCOLOR_PICOCHUCKLEHOG",
// grove
"SKINCOLOR_PICOGREENGROVE",
// sludge
"SKINCOLOR_PICOSLUDGE",
// coldblood
"SKINCOLOR_PICOCOLDBLOOD",
// puke mk.ii (splatter)
"SKINCOLOR_PICOPUKEMKII",
// dark knight
"SKINCOLOR_PICODARKKNIGHT",
"SKINCOLOR_PICODARKKNIGHTFIRE",
"SKINCOLOR_PICOLIGHTCREATOR",
"SKINCOLOR_PICOLIGHTCREATORFIRE",
// dss
"SKINCOLOR_PICODASTUPIDCOLOR",
"SKINCOLOR_PICODASMARTCOLOR",
// cape coded
"SKINCOLOR_PICOCAPECODED",
// yonic's color (unreleased as of 3/4/2026)
"SKINCOLOR_PICOJONQUIL",
// goofy sonic's slightly different blue
"SKINCOLOR_PICOHYDRANGEA",
// super colors
// bouncy sonic
"SKINCOLOR_SUPER_BOUNCYRADN1",
"SKINCOLOR_SUPER_BOUNCYRADN2",
"SKINCOLOR_SUPER_BOUNCYRADN3",
"SKINCOLOR_SUPER_BOUNCYRADN4",
"SKINCOLOR_SUPER_BOUNCYRADN5",
// ronic
// grape
"SKINCOLOR_SUPER_RONICGRAPE1",
"SKINCOLOR_SUPER_RONICGRAPE2",
"SKINCOLOR_SUPER_RONICGRAPE3",
"SKINCOLOR_SUPER_RONICGRAPE4",
"SKINCOLOR_SUPER_RONICGRAPE5",
// hallowed (sol form)
"SKINCOLOR_SUPER_RONICHALLOWED1",
"SKINCOLOR_SUPER_RONICHALLOWED2",
"SKINCOLOR_SUPER_RONICHALLOWED3",
"SKINCOLOR_SUPER_RONICHALLOWED4",
"SKINCOLOR_SUPER_RONICHALLOWED5",
// copy sonic
"SKINCOLOR_COPY_SUPERSLATE1",
"SKINCOLOR_COPY_SUPERSLATE2",
"SKINCOLOR_COPY_SUPERSLATE3",
"SKINCOLOR_COPY_SUPERSLATE4",
"SKINCOLOR_COPY_SUPERSLATE5",
// dss
"SKINCOLOR_SUPER_DSSPRISMARINE1",
"SKINCOLOR_SUPER_DSSPRISMARINE2",
"SKINCOLOR_SUPER_DSSPRISMARINE3",
"SKINCOLOR_SUPER_DSSPRISMARINE4",
"SKINCOLOR_SUPER_DSSPRISMARINE5",
"SKINCOLOR_SUPER_DSSRADISH1",
"SKINCOLOR_SUPER_DSSRADISH2",
"SKINCOLOR_SUPER_DSSRADISH3",
"SKINCOLOR_SUPER_DSSRADISH4",
"SKINCOLOR_SUPER_DSSRADISH5",
// goofy sonic
"SKINCOLOR_SUPER_GOOFYTERRARIA1",
"SKINCOLOR_SUPER_GOOFYTERRARIA2",
"SKINCOLOR_SUPER_GOOFYTERRARIA3",
"SKINCOLOR_SUPER_GOOFYTERRARIA4",
"SKINCOLOR_SUPER_GOOFYTERRARIA5"
)

// special ones
//... or other stuff
safefreeslot(
"MT_BLUECRAWLACLASSIC", // past/trz
"MT_REDCRAWLACLASSIC", // past/trz
"MT_GREENCRAWLACLASSIC", // xmasified 6/trz
"MT_GRAYCRAWLACLASSIC", // xmasified 6
"MT_SONICEXE", // 2011x support
"sfx_omno",
"sfx_20omno",
"sfx_utsave",
"sfx_homifr",
"sfx_homitg",
"sfx_homiwn",
"sfx_rs_bom",
"sfx_rs_pmg",
"sfx_gofexp",
"sfx_gofrai",
"sfx_gofra2",
"sfx_csthkb",
"MT_JOHNICJOHNSON",
"S_JOHNICJOHNSON_STND",
"SPR_JOHNSONSTND",
"sfx_jntnt1",
"sfx_jntnt2",
"sfx_jntnt3",
"sfx_jntnt4",
"sfx_jntnt5",
"sfx_jntnt6",
"sfx_jntnt7",
"sfx_jntnt8",
"sfx_jntnt9",
"sfx_jntnta",
"sfx_jntntb",
"sfx_jntntc",
"sfx_jnpop",
"sfx_jnstar",
"S_PLAY_ROARINGRUN",
"SPR2_RKNI"
)

sfxinfo[sfx_jntnt1].caption = "Heheh!"
sfxinfo[sfx_jntnt2].caption = "Catch me if you can!"
sfxinfo[sfx_jntnt3].caption = "Better luck next time!"
sfxinfo[sfx_jntnt4].caption = "Oh god, this hurts!"
sfxinfo[sfx_jntnt5].caption = "Hmmm... Pinball!"
sfxinfo[sfx_jntnt6].caption = "Hooray!"
sfxinfo[sfx_jntnt7].caption = "I got it!"
sfxinfo[sfx_jntnt8].caption = "Woah!"
sfxinfo[sfx_jntnt9].caption = "Naaugh!"
sfxinfo[sfx_jntnta].caption = "Woohoo!"
sfxinfo[sfx_jntntb].caption = "#HILPYSOT!"
sfxinfo[sfx_jntntb].caption = "Where does this end?"
sfxinfo[sfx_jnpop].caption = "Pop"
sfxinfo[sfx_jnstar].caption = "You done did it!"

safefreeslot(
	"SPR_DSSFOOT_STND",
	"SPR_DSSFOOT_WAIT",
	"SPR_DSSFOOT_WALK",
	"SPR_DSSFOOT_SPNG",
	"SPR_DSSFOOT_PAIN",
	"SPR_DSSFOOT_DEAD",
	"SPR_DSSFOOT_RUN",
	"SPR_DSSFOOT_EDGE",
	"SPR_DSSFOOT_RIDE",
	"SPR_DSSFOOT_SUPERTRANS",
	"SPR_DSSFOOT_FALL",
	"SPR_DSSFOOT_ROLL",
	"SPR_DSSFOOT_GASP",
	"SPR_DSSFOOT_SUPERRUN",
	"SPR_DSSFOOT_SUPERFLOAT",
	"SPR_DSSFOOT_SUPEREDGE",
	"SPR_DSSFOOT_SUPERGUARD",
	"SPR_DSSFOOT_SHIT",
	// shoe states
	"S_DSSSHOE_STND",
	"SPR_DASTUPIDSHOTGUNBASE",
	"SPR_DASTUPIDSHOTGUNFLASH"
)

sfxinfo[sfx_omno].caption = "Discovery...?"
sfxinfo[sfx_20omno].caption = "Discovery...?"
sfxinfo[sfx_utsave].caption = "Save"

// mod support (outside of sol forms)

safefreeslot("SPR2_FKIK", "SPR2_SHIT")

if not PlayerAnimInfo
	rawset(_G, "PlayerAnimInfo", {})
end
// footsteps support
// only for copy sonic, because he spooky like dat

PlayerAnimInfo["copysonic"] = {
	["runFrames"] = {0, 2},
	["dashFrames"] = {-1},
	["walkFrames"] = {3, 7},
	["waitFrames"] = {0},
	["milnekickFrames"] = {0, 4},
	["run"] = true,
	["dash"] = false,
	["walk"] = true,
	["idle"] = true,
	["wait"] = true,
	["milnekick"] = true,
	["superRun"] = false,
	["superDash"] = false,
	["superWalk"] = true,
	["superIdle"] = true,
	["superWait"] = false
}
PlayerAnimInfo["metsonsonic"] = {
	["runFrames"] = {0, 2},
	["dashFrames"] = {0, 2},
	["walkFrames"] = {3, 7},
	["waitFrames"] = {0},
	["milnekickFrames"] = {0, 4},
	["run"] = true,
	["dash"] = true,
	["walk"] = true,
	["idle"] = true,
	["wait"] = true,
	["milnekick"] = true,
	["superRun"] = false,
	["superDash"] = false,
	["superWalk"] = true,
	["superIdle"] = true,
	["superWait"] = false
}

PlayerAnimInfo["picoronic"] = {
	["runFrames"] = {0, 2},
	["dashFrames"] = {-1},
	["walkFrames"] = {3, 7},
	["waitFrames"] = {0},
	["milnekickFrames"] = {0, 4},
	["run"] = true,
	["dash"] = false,
	["walk"] = true,
	["idle"] = true,
	["wait"] = true,
	["milnekick"] = true,
	["superRun"] = false,
	["superDash"] = false,
	["superWalk"] = false,
	["superIdle"] = true,
	["superWait"] = false
}

sfxinfo[sfx_csthkb].caption = "Slash"

// sugoi support
// for bouncy sonic basically
if not sugoi
	rawset(_G, "sugoi", {});
end

if not RSR then
	rawset(_G, "RSR", {})
end

if not RSR.MOBJ_INFO
	RSR.MOBJ_INFO = {}
end

if not PicoFDChar then rawset(_G, "PicoFDChar", {}) end

PicoFDChar["picojohnic"] = {
	taunts = {
	sfx_jntnt1,
	sfx_jntnt1,
	sfx_jntnt5,
	sfx_jntnt5,
	sfx_jntnt2,
	sfx_jntnt2,
	sfx_jntnt2,
	sfx_jntnt3,
	sfx_jntnt3,
	sfx_jntnt3,
	sfx_jntnt6,
	sfx_jntnt6,
	sfx_jntnt6,
	sfx_jntnt7,
	sfx_jntnt7,
	sfx_jntnt7,
	sfx_jntnt8,
	sfx_jntnt8,
	sfx_jntnt8,
	sfx_jntnt9,
	sfx_jntnt9,
	sfx_jntnt9,
	sfx_jntnta,
	sfx_jntnta,
	sfx_jntnta,
	sfx_jntntb,
	sfx_jntntb,
	sfx_jntntb,
	sfx_jntntc,
	sfx_jntntc,
	sfx_jntntc,
	sfx_jntnt4
	}
}

// rsr mobj damage
// for bomb sonic's bombs
RSR.MOBJ_INFO[MT_BOMBSONICMOLOTOV] = {damage = 45}
RSR.MOBJ_INFO[MT_BOMBSONICMOLOTOVFLAMEREST] = {damage = 5}
RSR.MOBJ_INFO[MT_BOMBSONICMOLOTOVFLAME] = {damage = 5}

mobjinfo[MT_JOHNICJOHNSON] = {
	//$Name Johnson The Johnson
	//$Sprite BCRWA1
	//$Category PicoSonics
	doomednum = -1,
	spawnstate = S_JOHNICJOHNSON_STND,
	seestate = S_JOHNICJOHNSON_STND,
	painstate = S_JOHNICJOHNSON_STND,
	spawnhealth = 1,
	reactiontime = 32,
	painchance = 200,
	deathstate = S_XPLD_FLICKY,
	deathsound = sfx_pop,
	speed = 3,
	radius = 18*FRACUNIT,
	height = 32*FRACUNIT,
	flags = MF_SCENERY
}

states[S_JOHNICJOHNSON_STND] =	{SPR_JOHNSONSTND,	A,	-1,	nil,	0,	0,	S_JOHNICJOHNSON_STND}

// dastupidinfo
// basically everything dss will be here...
PicoSonics.DaStupidInfo = {
	skinofchoice = "picodssonic", // skin name (if i wanna use dss
	// max bob for dss hands
	MAXBOB = 16*FRACUNIT,
	LEVELTIMEBOB = 192
}