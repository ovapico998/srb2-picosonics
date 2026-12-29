local folder = ""
local loadedmod = false

local dofolder = function(file)
    dofile(folder.."/"..file)
end

folder = "Bouncy Sonic"

dofolder("LUA_BounceColors")
dofolder("LUA_BounceSonic")
dofolder("LUA_BounceNStretch")
//dofolder("L_WackyStretchyandSquashy")
//dofolder("LUA_Bounce2011X")

// very complicated
// for some reason, bouncy sonic's bouncing inconsistently damages 2011x
// printing does not work for the function, so it's either something else with picosonics, or something in 2011x
// lil sonic's super jump does not work at all
// uncomment to test further, maybe this support will come later on

/*
if PS_CheckFreeslot("MT_SONICEXE")
and PS_CheckFreeslot("sfx_xpain1")
and PS_CheckFreeslot("sfx_xoops")
	--
	if EXE_DoPain == nil then // if we don't have the specific exe pain function...
		dofolder("LUA_Bounce2011XCLASSIC")
	else
	--
		print("EXE won't see this one coming")
		dofolder("LUA_Bounce2011X")
	--end
end
*/

folder = "VVVVVV Sonic"

dofolder("LUA_VVSonic")

folder = "Unmetal Sonic"

dofolder("LUA_METSONSONIC")

folder = "Tails Sonic"

dofolder("LUA_TAILSSONIC")

folder = "Lil Sonic"

dofolder("LUA_LILSONIC")
dofolder("LUA_LILDROPDASH")
dofolder("LUA_LILINST")

// big sonic script

dofolder("LUA_LILBIGSONIC")

folder = "Bomb Sonic"
// Bomb Sonic based on old Niko mod.
// View the MB page here: https://mb.srb2.org/threads/niko-from-oneshot.45500/

dofolder("LUA_BOMBMOLOTOV")
dofolder("LUA_BOMBSONICMAIN")
//dofolder("LUA_BOMBSONICMISC") -- moved to main script

folder = "Ronic"

dofolder("LUA_RONIC")
dofolder("LUA_RONICMOM")
dofolder("LUA_RONICCOLORS")

folder = "Ronic/Pizza Tower Afterimages"

dofolder("LUA_AF")
dofolder("LUA_AF-FUNC")

folder = "Traditional Sonic"

dofolder("LUA_TRADITIONAL")

folder = "Standing Sonic"

dofolder("LUA_HIM")

folder = "Copy Sonic"

dofolder("LUA_COLORS")
dofolder("LUA_ANOTHERHIM")

folder = "Knux Sonic"

dofolder("KnuxSonic")

folder = "Slammy T."

dofolder("Slammy")

folder = "DaStupidSonic"

dofolder("DaStupidScript")
dofolder("DoseStupidHudFunctions")
dofolder("DaStupidCosmetics")
dofolder("DaStupidFeet")
dofolder("DaStupidMusic")
dofolder("DaStupidPersonalization")

folder = "Goofy Sonic"

dofolder("Goof Sonic")

folder = "Yonic"

dofolder("Yonic")

folder = "John Sonic"

dofolder("JohnSonic")
dofile("John Sonic/LUA_Johnson") // for some reason, this one just didn't wanna run! weird

folder = ""