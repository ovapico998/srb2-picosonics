// this script has a buncha comments!
// if you get ANYTHING from datamining, it's this here script!
// hopefully

local PS = PicoSonics
local DSS = PS.DaStupidInfo

local function DoIDaStupid(player)
	if player.mo.skin == DSS.skinofchoice // if we're dss...
	or (player.mo.skin == "copysonic" and (player.skincolor == SKINCOLOR_PICODASMARTCOLOR or player.skincolor == SKINCOLOR_PICODASTUPIDCOLOR or player.skincolor == SKINCOLOR_PICOCAPECODED))
	// or we're a user colored with a right paintbrush...
		return true // we're very stupid!
	end
	return false // otherwise we aren't
end

local function DoDSSBob(player)
	// var setup!
	local mymomx = max(min(player.rmomx, DSS.MAXBOB), -DSS.MAXBOB) // momx, don't go above or below the max! use rmom because conveyors dont move your hands!
	local mymomy = max(min(player.rmomy, DSS.MAXBOB), -DSS.MAXBOB) // momy... same deal here
	
	local thebob = FixedMul(mymomx, mymomx) + FixedMul(mymomy, mymomy) >> 2 // fracunit removal, doing >> 2 for some reason
	if thebob > DSS.MAXBOB then thebob = DSS.MAXBOB end // if we go over the speed limit... slow that back down!
	return thebob // our result, a nice bobbin' good time!
end

addHook("PlayerThink", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end // no player or it's mo, kill this script!!
	if not DoIDaStupid(player) then return end // kill if we're not dastupid either
	
	/*
	// old version, mainly taken from skatenic
	// reduced to the DoDSSBob function above
	player.dssbob = FixedMul(player.rmomx, player.rmomx) + FixedMul(player.rmomy, player.rmomy)
	// skate uses player.mo.momz and player.mo.momy but we use player.rmom because it's the "real" momentum from the player without conveyors and whatnot
	player.dssbob = player.dssbob >> 2
	if player.dssbob > DSS.MAXBOB then
		player.dssbob = DSS.MAXBOB
	end
	*/
	player.dssbob = DoDSSBob(player) // do the dssbob function above to get our values here
	local bobAngle = ((DSS.LEVELTIMEBOB * leveltime) & 8191) << 19 // something something more <<, skateboard sonic has it at 256 but doom has it at 128... made a merge between them
	player.picodss_doombobx = FixedMul((player.dssbob), cos(bobAngle)) // skateboard has "or 0" here... dunno why
	bobAngle = ((DSS.LEVELTIMEBOB * leveltime) & 4095) << 19
	player.picodss_doomboby = FixedMul((player.dssbob), sin(bobAngle))
	// and boom, doom bobbing
end)

local function DSSDrawSplitHud(v, player)
// nothing here...
// maybe come back later?
	return
end

local function DSSDrawHud(v, player)
	/*
	if splitscreen
		DSSDrawSplitHud(v, player) // different draw function when in splitscreen, due to weird stuff
		return
	end
	*/
	
	local dssbobx = player.picodss_doombobx / FRACUNIT
	local dssboby = player.picodss_doomboby / FRACUNIT
	if player.mo.skin == "copysonic" // copy sonic accuracy... his hands are ALL color!
		// "DSSCRAFTC" like dsscraftcopy? or dsscraftc since it's the third one i made? you decide...
		v.draw(dssbobx, dssboby, v.cachePatch("DSSCRAFTC"), V_SNAPTOBOTTOM|V_PERPLAYER, v.getColormap(player.mo.skin, player.mo.color))
	elseif player.dssboomhands // boom sonic has blue arms?!
		v.draw(dssbobx, dssboby, v.cachePatch("DSSCRAFT"), V_SNAPTOBOTTOM|V_PERPLAYER, v.getColormap(player.mo.skin, player.mo.color))
	else // now, this is classics...
		v.draw(dssbobx, dssboby, v.cachePatch("DSSCRAFTB"), V_SNAPTOBOTTOM|V_PERPLAYER, v.getColormap(player.mo.skin, player.mo.color))
	end
end

local function DSSDrawWeapons(v, ply, cam, xoff, yoff, flags)
	return // nothing...
end

hud.add(function(v, player)
	if camera.chase then return end // if we're in third person, why draw?
	if not (player and player.valid) return end // if no player... why draw??
	if not (player.mo and player.mo.valid) return end // if no player mobj... WHERE'S THE HANDS TO DRAW?!?!
	if not DoIDaStupid(player) then return end // if we're not stupid, or copy, we don't have visible hands...
	
	// both rsr and rsneo have little fps hands that overlap dss', so we check for those and disable them here
	// because it'd be redundant...
	local itsringslingneo = RingSlinger and multiplayer and gametyperules & GTR_RINGSLINGER 
	local itsringslingrevolution = 0
	if player.rsrinfo and multiplayer and gametyperules & GTR_RINGSLINGER
		itsringslingrevolution = 1
	end
	if player.rsrinfo and mapheaderinfo[gamemap].ringslingerrev
		itsringslingrevolution = 1
	end
	
	if not itsringslingneo // no rsneo
	and not itsringslingrevolution // no rsr
	and player.visibledsshands // and be sure the user want hands
		DSSDrawHud(v, player)
	end
end, "game")

// all of this stuff sourced from skateboard sonic by team saltshakers and valus