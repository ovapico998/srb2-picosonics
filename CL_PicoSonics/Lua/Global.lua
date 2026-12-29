local PS = PicoSonics

PS.warntime = TICRATE/2

local CrawlaMsg = {}

CrawlaMsg[0] = "You feel an odd feeling wash around you..."
CrawlaMsg[1] = "You regret doing that..."
CrawlaMsg[2] = "Someone's quite mad... You don't know why."
CrawlaMsg[3] = "Doomed to death of CRAWLA!"
CrawlaMsg[4] = "You got your animal. Happy?"
CrawlaMsg[5] = "You feel your sins crawling on your back..."
CrawlaMsg[6] = "You feel a gold hued disturbance."
CrawlaMsg[7] = "You feel a strange feeling flood your mind..."
CrawlaMsg[8] = "You feel something interesting..."
CrawlaMsg[9] = "Sweat floods your forehead."
CrawlaMsg[10] = "You feel a nasty feeling in your chest."
CrawlaMsg[11] = "Doomed to death of DILLA!"
CrawlaMsg[12] = "You feel a disgusting feeling in your chest."
CrawlaMsg[13] = "Something is wrong."
CrawlaMsg[14] = "You hear a noise behind you."
CrawlaMsg[15] = "Do you know its rage?"
CrawlaMsg[16] = "How much longer now?"
CrawlaMsg[17] = "It's here."
CrawlaMsg[18] = "You feel a sickening feeling in your chest."
CrawlaMsg[19] = "You feel an evil feeling in your chest."
CrawlaMsg[20] = "You sense an evil presence nearby."
CrawlaMsg[21] = "You fool. You poor, poor fool."

PS.VersionNumber = "8.5"

addHook("ThinkFrame", function()
	if PS.warntime > 0
		PS.warntime = $ - 1
		if not PS.warntime
			S_StartSound(nil, sfx_s3k46)
			print("\131Welcome to PicoSonics!\130",
			"\131Current version is v"..tostring(PS.VersionNumber).."... give or take.\130",
			"\131In multiplayer, hold Custom 1 (or enable ps_bouncywaiting) to switch characters as Bouncy Sonic.\130",
			"\131Check out Ringslinger NEO and Fang's Heist, because I put the most mod support into those!\130")
		end
	end
end)

local function CheckBouncySkin(mo)
	if mo.skin == "bouncesonic"
	or (mo.skin == "picoyonic" and mo.player.becomebouncysonic)
		return true
	end
	return false
end

// spritescale fixing when bouncy sonic
// first check for what skin you were on prethink

// also includes momentum checks for bouncy sonic
addHook("PreThinkFrame", function()
	for player in players.iterate do
		if player.mo and player.mo.valid
			if player.iswappedskins == nil
				player.iswappedskins = 0
			end
			if player.myoldskin != player.mo.skin
			and player.myoldskin != nil
				player.iswappedskins = 1
			else
				player.iswappedskins = 0
			end
			player.myoldskin = player.mo.skin
			
			if CheckBouncySkin(player.mo)
				if player.mo.bouncemom == nil
					player.mo.bouncemom = 0
				end
				
				if player.mo.momz != 0
					player.mo.bouncemom = player.mo.momz
					if player.mo.skin == "picoyonic"
						player.mo.bouncemom = min(40*FRACUNIT, abs(player.mo.bouncemom))
					end
				end
			end
		end
	end
end)

// execute on post think so you always have a skin!
addHook("PostThinkFrame", function()
	for player in players.iterate do
		if not (player.mo and player.mo.valid) return end
		if not player.iswappedskins return end
		if not multiplayer return end // this is only for multiplayer, singleplayer-ers stay out!
		if player.myoldskin == "bouncesonic"
			player.mo.spriteyscale = FRACUNIT
			player.mo.spritexscale = FRACUNIT
			player.mo.spriteyoffset = 0
		elseif player.myoldskin == "lilsonic"
			if FangsHeist
			and FangsHeist.isMode()
			and multiplayer // simple fang heist fix
				player.mo.scale = FRACUNIT
			end
		end
	end
end)

local function checkFloors(mo)
   if not (mo and mo.valid and mo.health) return end
    for x=mo.x, mo.x+mo.radius, mo.radius do
        for y=mo.y, mo.y+mo.radius, mo.radius do
            local ss = R_PointInSubsector(x,y)
            for fof in ss.sector.ffloors() do
                if (fof.flags & FOF_EXISTS)
				and (fof.flags & FOF_SWIMMABLE)
				and (fof.flags & FOF_RENDERALL)
				and (fof.flags & FOF_CUTEXTRA)
				and (fof.flags & FOF_ALLSIDES)
                //and (mo.z==fof.topheight or mo.z+mo.height==fof.bottomheight
                //or (mo.eflags & MFE_VERTICALFLIP and (mo.z==fof.bottomheight or mo.z-mo.height==fof.topheight)))
					if mo.player
						CONS_Printf(mo.player, (fof.flags))
					end
				end
			end
		end
	end
end

// debug thingy used for multiple purposes, including techno retro and this mod
// cool stuff lol

/*
	trz dev stuff
	water (linedef 121) fof flags:
FOF_EXISTS|FOF_SWIMMABLE|FOF_RENDERALL|FOF_INTANGIBLEFLATS|FOF_CUTSPRITES|FOF_NOSHADE|FOF_EXTRA|FOF_CUTEXTRA|FOF_TRANSLUCENT|FOF_RIPPLE|FOF_ALLSIDES|FOF_BOTHPLANES
*/
addHook("PlayerThink", function(player)
	if not (player.mo and player.mo.valid and player.valid) return end
	
	
	if player.cmd.buttons & BT_CUSTOM2
	and leveltime % 5 == 0
		/*
		CONS_Printf(player, R_GetNameByColor(ColorOpposite(player.skincolor)))
		CONS_Printf(player, R_GetNameByColor(ColorOpposite(player.mo.color)))
		player.powers[pw_underwater] = TICRATE
		*/
		checkFloors(player.mo)
	end
end)

// debug stuff

/*
hud.add(function(v, player)
--	if (player.mo)
--		if player.myoldskin == "bouncesonic"
--			v.drawNum(18, 170, 1)
--		elseif player.myoldskin == "lilsonic"
--			v.drawNum(18, 170, 1)
--		else
--			v.drawNum(18, 170, 0)
--		end
--	end
end)
*/

/*
hud.add(function(v, player)
	if (player.mo)
		if player.mo.skin == "copysonic"
		or player.myoldskin == "copysonic"
			if player.unmetalruntimer ~= nil
				v.drawNum(18, 170, player.unmetalruntimer)
			end
			if player.superdashmode ~= nil
				v.drawNum(18, 150, player.superdashmode)
			end
		end
		if player.mo.skin == "metsonsonic"
		or player.myoldskin == "metsonsonic"
			if player.superdashmode ~= nil
				v.drawNum(18, 170, player.superdashmode)
			end
			if player.dashmode ~= nil
				v.drawNum(18, 150, player.dashmode)
			end
		end
	end
end)
*/

addHook("PlayerSpawn", function(player)
	if not (player.mo and player.mo.valid) return end
	
	if player.mo.crawlakills == nil
		player.mo.crawlakills = 0
	end
end)

local function IAmAPicoSonic(mo)
if not (mo and mo.valid) return end
if not (mo.player and mo.player.valid) return end

	if mo.skin == "bouncesonic"
	or mo.skin == "metsonsonic"
	or mo.skin == "tailssonic"
	or mo.skin == "vvvsonic"
	or mo.skin == "picoronic"
	or mo.skin == "bombsonic"
	or mo.skin == "standingsonic"
	or mo.skin == "platformersonic"
	or mo.skin == "copysonic"
	or mo.skin == "lilsonic"
	or mo.skin == "knuxsonic"
	or mo.skin == "picoslammyt"
	or mo.skin == "picodssonic"
	or mo.skin == "goofysonic"
	or mo.skin == "picoyonic"
	or mo.skin == "picojohnic"
		return true
	end
	return false
end

local function FDCrawlaKill(mo, infl, src, dmg)
	if not (mo and mo.valid) return end
	if not (infl and infl.valid and infl.player) return end
	if infl.crawlakills == nil
		infl.crawlakills = 0
	end
	if infl.crawlalaps == nil
		infl.crawlalaps = 0
	end
	infl.crawlakills = $ + 1
	
	local youreweird = 0
	if P_RandomRange(0, 225) == 12
	and infl.crawlakills < 25
		youreweird = 1
	elseif P_RandomRange(0, 150) == 3
	and infl.crawlakills < 85
		youreweird = 1
	elseif P_RandomRange(0, 75) == 6
	and infl.crawlakills < 125
		youreweird = 1
	elseif P_RandomRange(0, 50) == 2
		youreweird = 1
	end
	if youreweird == 1
		if infl.crawlalaps <= 10
			if infl.crawlakills <= 45
				infl.crawlakills = -100
			elseif infl.crawlakills <= 85
				infl.crawlakills = -75
			elseif infl.crawlakills > 85
				infl.crawlakills = -25
			end
		else
			if infl.crawlakills <= 70
				infl.crawlakills = -50
			elseif infl.crawlakills > 70
				infl.crawlakills = -25
			end
		end
	end
	// a real complicated math thing i guess
	// basically, if you kill less than 70 final demo crawlas, the weird route noise is less likely to play
	// if you kill more than 70 of them in a single session, you get the jingle
	
	//youreweird = 1 -- debug
	
	if youreweird == 0
	return end

	if not (IAmAPicoSonic(infl)) return end // if we're not any picosonic, stop this script

	local player = infl.player

	if PS.legacysupport
		S_StartSound(infl, sfx_20omno, player)
	else
		S_StartSound(infl, sfx_omno, player)
	end
	
	local choice = P_RandomKey(#CrawlaMsg)
	
	//CONS_Printf(infl.player, choice) -- debug
	CONS_Printf(infl.player, CrawlaMsg[choice])
	if P_RandomRange(0, 10) < 2
		infl.crawlalaps = $ + 1
	end
end

addHook("MobjDeath", FDCrawlaKill, MT_BLUECRAWLACLASSIC)
addHook("MobjDeath", FDCrawlaKill, MT_REDCRAWLACLASSIC)
addHook("MobjDeath", FDCrawlaKill, MT_GREENCRAWLACLASSIC)
addHook("MobjDeath", FDCrawlaKill, MT_GRAYCRAWLACLASSIC)

/*
addHook("MobjDeath", function(mo)
	if not (mo and mo.valid) return end
	if not (mo.player and mo.player.valid) return end
	if not (IAmAPicoSonic(mo)) return end
	if not (gamemap and mapheaderinfo[gamemap].picosonicsdeathsecret) return end
	if not (mapheaderinfo[gamemap].picosonicsdeathsecrettag) return end
	// if not multiplayer return end
	
	local mytag = mapheaderinfo[gamemap].picosonicsdeathsecrettag
	
	-- don't use
	mo.height = FixedMul(mo.scale, mo.info.height)
	mo.radius = FixedMul(mo.scale, mo.info.radius)
	mo.flags = mo.info.flags
	mo.health = mo.info.spawnhealth
	mo.player.playerstate = PST_LIVE
	mo.fuse = -1
	if mo.subsector.sector ~= nil
		P_LinedefExecute(mytag, mo, mo.subsector.sector)
	end
	-- don't use
	
	local player = mo.player
	local ss = R_PointInSubsector(mo.x, mo.y)
	
	if R_PointInSubsector(mo.x, mo.y) ~= nil
		print("done")
		player.playerstate = PST_REBORN
		P_LinedefExecute(mytag, mo, ss.sector)
	end
end, MT_PLAYER)
*/

local ArchiColors = ps_randompicocolors.value

local ColorList =
{
SKINCOLOR_MOONSTONE,
SKINCOLOR_PICOFALSECOPY,
SKINCOLOR_BLUE,
SKINCOLOR_ORANGE,
SKINCOLOR_PEPPER,
SKINCOLOR_RED,
SKINCOLOR_EMERALD,
SKINCOLOR_SHAMROCK,
SKINCOLOR_RONICZARQA,
SKINCOLOR_PICOJUMPYHOG,
SKINCOLOR_PICODASTUPIDCOLOR,
SKINCOLOR_PICODASMARTCOLOR,
SKINCOLOR_PICOCAPECODED,
SKINCOLOR_BOUNCESPRINGY,
SKINCOLOR_BOUNCEVELVEETA,
SKINCOLOR_PICOEXPLOSIVE,
SKINCOLOR_GALAXY,
SKINCOLOR_BLACK,
SKINCOLOR_JET,
SKINCOLOR_ISLAND,
SKINCOLOR_PICOTRUEFORM,
SKINCOLOR_AIRONIC1,
SKINCOLOR_AIRONIC2,
SKINCOLOR_AIRONIC3,
SKINCOLOR_AIRONIC4,
SKINCOLOR_PICOCHUCKLEHOG,
SKINCOLOR_PICOPUKEMKII,
SKINCOLOR_ROSY,
SKINCOLOR_TAFFY,
SKINCOLOR_EGGPLANT,
SKINCOLOR_LAVENDER,
SKINCOLOR_APPLE,
SKINCOLOR_PEACHY,
SKINCOLOR_AQUAMARINE,
SKINCOLOR_MAGENTA,
SKINCOLOR_VOLCANIC,
SKINCOLOR_MAUVE,
SKINCOLOR_AQUA,
SKINCOLOR_GREEN,
SKINCOLOR_PICOCOLDBLOOD,
SKINCOLOR_LEMON,
SKINCOLOR_SANDY,
SKINCOLOR_GOLD,
SKINCOLOR_TOPAZ,
SKINCOLOR_NOBLE,
SKINCOLOR_SANGRIA,
SKINCOLOR_DAYBREAK,
SKINCOLOR_MARINE,
SKINCOLOR_WAVE,
SKINCOLOR_JADE,
SKINCOLOR_PERIDOT,
SKINCOLOR_LIME,
}

addHook("PlayerSpawn", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	
	if multiplayer return end
	
	if ArchiColors
		local mycolor = ColorList[P_RandomRange(0, #ColorList-1)]
		//print(tostring(mycolor))
		player.mo.color = mycolor
	end
end)