//Scripts by CobaltBW, with some code borrowed from TehRealSalt
//Updated by Zippy_Zolton to utilize SPR2.
// Modified by Ova Pico for the scrapped molotov mod.

//Define air shooting sprites
// May remove later for freeslot purposes
/*
freeslot("SPR2_FAIR","S_PLAY_AIRFIRE1","S_PLAY_AIRFIRE2")
*/
-- all freeslots moved to dedicated states

local PS = PicoSonics



states[S_PLAY_AIRFIRE1] = {
        sprite = SPR_PLAY,
        frame = SPR2_FAIR,
        tics = -1,
}
states[S_PLAY_AIRFIRE2] = {
        sprite = SPR_PLAY,
        frame = SPR2_FAIR,
        tics = -1,
}

local function P_CheckMomDown(mo, speed, equal)
	// check if the coder missed any values...
	if equal == nil
		equal = false
	end
	if speed == nil
		speed = 0*FRACUNIT
	end
	
	if equal
		if mo.flags2 & MF2_OBJECTFLIP
			if mo.momz >= speed
				return true
			end
		else
			if mo.momz <= speed
				return true
			end
		end
	else
		if mo.flags2 & MF2_OBJECTFLIP
			if mo.momz > speed
				return true
			end
		else
			if mo.momz < speed
				return true
			end
		end
	end
	return false // if all our checks fail, we stop here...
end

local function P_CheckMomUp(mo, speed, equal)
	// check if the coder missed any values...
	if equal == nil
		equal = false
	end
	if speed == nil
		speed = 0*FRACUNIT
	end
	
	if equal
		if mo.flags2 & MF2_OBJECTFLIP
			if mo.momz <= speed
				return true
			end
		else
			if mo.momz >= speed
				return true
			end
		end
	else
		if mo.flags2 & MF2_OBJECTFLIP
			if mo.momz < speed
				return true
			end
		else
			if mo.momz > speed
				return true
			end
		end
	end
	return false // if all our checks fail, we stop here...
end


local refiretime = 36
local refiretimeground = 24
local airstate1 = S_PLAY_AIRFIRE1
local airstate2 = S_PLAY_AIRFIRE2
local thebutton = BT_JUMP // bt_use
local thegroundbutton = BT_USE
local yoffset = 30*FRACUNIT
local IsFang = function(player)
	return player.mo and player.mo.skin == "bombsonic" // not really fang now are we but whatever
end

local function newGunLook(player) 
	local twod = (twodlevel or player.mo.flags2 & MF2_TWOD)
	local ringdist, span
	
	local isitmultiplayer = (multiplayer or G_RingSlingerGametype())
	
	local itsringsling = isitmultiplayer and G_RingSlingerGametype() and ps_bombmatchbombs.value
	local itsringslingrevolution = 0
	if player.rsrinfo and isitmultiplayer and G_RingSlingerGametype() and ps_bombmatchbombs.value
		itsringslingrevolution = 1
	end
	if player.rsrinfo and mapheaderinfo[gamemap].ringslingerrev and ps_bombmatchbombs.value
		itsringslingrevolution = 1
	end
	// check for rs
	// also check for bomb's match weapon changes
	if (itsringsling)
		if (player.currentweapon == WEP_RAIL and itsringsling)
		or (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_RAIL)
			if not(twod)
				ringdist = RING_DIST*4
				span = ANGLE_45
			else
				ringdist = RING_DIST*2
				span = ANG30
			end
		elseif (player.currentweapon == WEP_SCATTER and itsringsling)
		or (itsringslingrevolution and (player.rsrinfo.readyWeapon == RSR.WEAPON_SCATTER or player.rsrinfo.readyWeapon == RSR.WEAPON_PICOSUPERSCATTER))
			if not(twod)
				ringdist = RING_DIST*2
				span = ANGLE_180
			else
				ringdist = RING_DIST
				span = ANGLE_180
			end
		else
			if not(twod)
				ringdist = RING_DIST*2
				span = ANG30
			else
				ringdist = RING_DIST
				span = ANG20
			end
		end
	else
		if not(twod)
			ringdist = RING_DIST*2
			span = ANG30
		else
			ringdist = RING_DIST
			span = ANG20
		end
	end

	local maxdist = FixedMul(ringdist, player.mo.scale)
	local closestdist = 0
	local closestmo = nil
	local nonenemiesdisregard = MF_SPRING
	searchBlockmap("objects",function(pmo,mo)
		if (mo.flags & MF_NOCLIPTHING) return end
		if (mo.health <= 0) return end -- dead

		if not(mo.player)
		and (!((mo.flags & (MF_ENEMY|MF_BOSS|MF_MONITOR)
		and (mo.flags & MF_SHOOTABLE)) or (mo.flags & MF_SPRING)) == !(mo.flags2 & MF2_INVERTAIMABLE)) -- allows if it has the flags desired XOR it has the invert aimable flag
			return -- not a valid target
		end
		//CTF monitor 
		if mo.type == MT_RING_REDBOX and not(G_GametypeHasTeams() and player.ctfteam == 1) then return end
		if mo.type == MT_RING_BLUEBOX and not(G_GametypeHasTeams() and player.ctfteam == 2) then return end

		if (mo == pmo) return end
		if (mo.flags2 & MF2_FRET) return end
		if (mo.flags & nonenemiesdisregard) return end
		if mo.player and 
			(
			mo.player.spectator
			or gametyperules & GTR_FRIENDLY
			or G_GametypeHasTeams() and mo.player.ctfteam == player.ctfteam
			)
		then return end //Disallow targeting teammates


		//Do angle/distance checks
		local zdist = (pmo.z + pmo.height/2) - (mo.z + mo.height/2)
		local dist = P_AproxDistance(pmo.x-mo.x, pmo.y-mo.y)
		//CBW: 	Made the angle checks their own locals, for readability purposes
		//		I also unsigned the angle checks, which appears to correct failed OutOfBounds checks above the player.
		local xyz_angle = abs(R_PointToAngle2(0, 0, dist, zdist))
		local xy_angle = abs(R_PointToAngle2(
				pmo.x + P_ReturnThrustX(pmo, pmo.angle, pmo.radius),
				pmo.y + P_ReturnThrustY(pmo, pmo.angle, pmo.radius),
				mo.x, mo.y
			) - pmo.angle)
			
			
		dist = P_AproxDistance(dist, zdist)
		if (dist > maxdist)
			return -- out of range
		end
		if (xyz_angle > span)
			return -- Don't home outside of desired angle!
		end


		if (twod
		and abs(pmo.y-mo.y) > pmo.radius)
			return -- not in your 2d plane
		end

		if ((closestmo and closestmo.valid) and (dist > closestdist))
			return
		end
		if (xy_angle > span)
			return -- behind back
		end

		if not (P_CheckSight(pmo, mo))
			return -- out of sight
		end

		closestmo = mo
		closestdist = dist
	end,player.mo,player.mo.x-maxdist,player.mo.x+maxdist,player.mo.y-maxdist,player.mo.y+maxdist)
	return closestmo
end

local function zpos(posmo, item)
	//if posmo.eflags & MFE_VERTICALFLIP
	//	return (posmo.z - (posmo.height - mobjinfo[item].height)/2)
	//else
		return (posmo.z + (posmo.height - mobjinfo[item].height)/2)
	//end
end

local function newGunslinger(player)
	local mo = player.mo
	local onground = P_IsObjectOnGround(mo)
	local canstand = true
	
	local isitmultiplayer = (multiplayer or G_RingSlingerGametype())
	
	local itsringsling = isitmultiplayer and G_RingSlingerGametype() and ps_bombmatchbombs.value
	local itsringslingrevolution = 0
	if player.rsrinfo and isitmultiplayer and G_RingSlingerGametype() and ps_bombmatchbombs.value
		itsringslingrevolution = 1
	end
	if player.rsrinfo and mapheaderinfo[gamemap].ringslingerrev and ps_bombmatchbombs.value
		itsringslingrevolution = 1
	end
	local itsringslingneo = RingSlinger and isitmultiplayer and G_RingSlingerGametype()
	
	//State: ready to gunsling
	if not ((player.pflags & (PF_SLIDING|PF_BOUNCING|PF_THOKKED)) or (player.exiting) or (P_PlayerInPain(player)))
	and not (player.weapondelay)
	and not (player.panim == PA_ABILITY2)
	and (player.pflags&PF_JUMPED or onground)
		local lockon = newGunLook(player)
		if (lockon and lockon.valid)
			if (player.currentweapon == WEP_RAIL or player.currentweapon == WEP_SCATTER)
			and itsringsling
				P_SpawnLockOn(player, lockon, mobjinfo[MT_LOCKON].spawnstate)
			end
		end
		local realbut = thebutton
		if P_IsObjectOnGround(player.mo)
			realbut = thegroundbutton
		end
		if player.legacybombmoveset
			realbut = thegroundbutton
		end
		//Trigger firing action
		local history = player.popgunhistory
		local automatic = false
		if itsringsling
		and player.currentweapon == WEP_AUTO
			automatic = true
		end
		if itsringslingrevolution
		and player.rsrinfo.readyWeapon == RSR.WEAPON_AUTO // if we're rsr auto ring we'll be automatic too
			automatic = true
		end
		if automatic
		and P_IsObjectOnGround(player.mo)
			history = BT_CUSTOM3 // we do this as a useless value - c3's never used here
		end
		if (player.cmd.buttons & realbut)
		and not (history & realbut)
		// and not (player.popgunhistory & realbut)
			local bullet = nil

			//player.panim = PA_ABILITY2
			if P_IsObjectOnGround(mo)
				player.weapondelay = refiretimeground
			else
				player.weapondelay = refiretime
			end
			if itsringsling or itsringslingrevolution
				if (player.currentweapon == WEP_RAIL or (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_RAIL))
				or (player.currentweapon == WEP_SCATTER or (itsringslingrevolution and (player.rsrinfo.readyWeapon == RSR.WEAPON_SCATTER or player.rsrinfo.readyWeapon == RSR.WEAPON_PICOSUPERSCATTER)))
				or (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_HOMING)
					player.weapondelay = ($*3)/2
				elseif (player.currentweapon == WEP_AUTO or (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_AUTO))
				and P_IsObjectOnGround(player.mo)
					player.weapondelay = 5
				end
			end
			if not itsringslingneo
				if (lockon and lockon.valid)
					if ((player.currentweapon == WEP_RAIL or player.currentweapon == WEP_SCATTER) and itsringsling)
					or (itsringslingrevolution and (player.rsrinfo.readyWeapon == RSR.WEAPON_RAIL or (player.rsrinfo.readyWeapon == RSR.WEAPON_SCATTER or player.rsrinfo.readyWeapon == RSR.WEAPON_PICOSUPERSCATTER)))
						mo.angle = R_PointToAngle2(mo.x, mo.y, lockon.x, lockon.y)
					end
					bullet = P_SpawnPointMissile(
						mo, // source
						mo.x + P_ReturnThrustX(nil, mo.angle, FRACUNIT), // dest x
						mo.y + P_ReturnThrustY(nil, mo.angle, FRACUNIT), // dest y
						zpos(mo, player.revitem), // dest z
						player.revitem, // type
						mo.x, mo.y, zpos(mo, player.revitem) // x, y, z
					)
					
					if (bullet and bullet.valid)
					and (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_HOMING)
						bullet.flags = $1|MF_NOGRAVITY
					end

				elseif (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_HOMING)
					bullet = P_SpawnPlayerMissile(player.mo, player.revitem)
					
					if (bullet and bullet.valid)
					and (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_HOMING)
						if mo.eflags & MFE_VERTICALFLIP
							P_SetOrigin(bullet, bullet.x, bullet.y, bullet.z - mo.height/2)
						else
							P_SetOrigin(bullet, bullet.x, bullet.y, bullet.z + mo.height/2)
						end
						bullet.flags = $1|MF_NOGRAVITY
					end
				else
					bullet = P_SpawnPointMissile(
						mo,
						mo.x + P_ReturnThrustX(nil, mo.angle, FRACUNIT),
						mo.y + P_ReturnThrustY(nil, mo.angle, FRACUNIT),
						zpos(mo, player.revitem),
						player.revitem,
						mo.x, mo.y, zpos(mo, player.revitem)
					)

					if (bullet and bullet.valid)
						bullet.flags = $1 & ~MF_NOGRAVITY
					end
				end
				if bullet and bullet.valid
					//bullet.momz = $1 + ((10*FRACUNIT)
					if (player.currentweapon == WEP_RAIL and itsringsling)
					or (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_RAIL)
						if player.mo.eflags & MFE_VERTICALFLIP
							P_SetObjectMomZ(bullet, 5*FRACUNIT)
							P_SetObjectMomZ(bullet, bullet.momz*-1)
						else
							P_SetObjectMomZ(bullet, 5*FRACUNIT, true)
						end
						P_InstaThrust(bullet, bullet.angle, 180*FRACUNIT)
						S_StartSound(player.mo, sfx_rail1)
						S_StartSound(bullet, L_Choose(sfx_nkit1, sfx_nkit2, sfx_nkit3, sfx_nkit4, sfx_nkit5))
					elseif (player.currentweapon == WEP_SCATTER and itsringsling)
					or (itsringslingrevolution and (player.rsrinfo.readyWeapon == RSR.WEAPON_SCATTER or player.rsrinfo.readyWeapon == RSR.WEAPON_PICOSUPERSCATTER))
						local bullet2 = P_SpawnPointMissile(
						mo, // source
						mo.x + P_ReturnThrustX(nil, mo.angle, FRACUNIT), // dest x
						mo.y + P_ReturnThrustY(nil, mo.angle, FRACUNIT), // dest y
						zpos(mo, player.revitem), // dest z
						player.revitem, // type
						mo.x, mo.y, zpos(mo, player.revitem) // x, y, z
						)
						local bullet3 = P_SpawnPointMissile(
						mo, // source
						mo.x + P_ReturnThrustX(nil, mo.angle, FRACUNIT), // dest x
						mo.y + P_ReturnThrustY(nil, mo.angle, FRACUNIT), // dest y
						zpos(mo, player.revitem), // dest z
						player.revitem, // type
						mo.x, mo.y, zpos(mo, player.revitem) // x, y, z
						)
						local bullet4 = P_SpawnPointMissile(
						mo, // source
						mo.x + P_ReturnThrustX(nil, mo.angle, FRACUNIT), // dest x
						mo.y + P_ReturnThrustY(nil, mo.angle, FRACUNIT), // dest y
						zpos(mo, player.revitem), // dest z
						player.revitem, // type
						mo.x, mo.y, zpos(mo, player.revitem) // x, y, z
						)
						local bullet5 = P_SpawnPointMissile(
						mo, // source
						mo.x + P_ReturnThrustX(nil, mo.angle, FRACUNIT), // dest x
						mo.y + P_ReturnThrustY(nil, mo.angle, FRACUNIT), // dest y
						zpos(mo, player.revitem), // dest z
						player.revitem, // type
						mo.x, mo.y, zpos(mo, player.revitem) // x, y, z
						)
						if player.mo.eflags & MFE_VERTICALFLIP
							P_SetObjectMomZ(bullet, 10*FRACUNIT)
							P_SetObjectMomZ(bullet, bullet.momz*-1)
							P_SetObjectMomZ(bullet3, 10*FRACUNIT)
							P_SetObjectMomZ(bullet3, bullet3.momz*-1)
							P_SetObjectMomZ(bullet4, 10*FRACUNIT)
							P_SetObjectMomZ(bullet4, bullet4.momz*-1)
							P_SetObjectMomZ(bullet2, 15*FRACUNIT)
							P_SetObjectMomZ(bullet2, bullet2.momz*-1)
							P_SetObjectMomZ(bullet5, 5*FRACUNIT)
							P_SetObjectMomZ(bullet5, bullet5.momz*-1)
						else
							P_SetObjectMomZ(bullet, 10*FRACUNIT, true)
							P_SetObjectMomZ(bullet2, 15*FRACUNIT, true)
							P_SetObjectMomZ(bullet3, 10*FRACUNIT, true)
							P_SetObjectMomZ(bullet4, 10*FRACUNIT, true)
							P_SetObjectMomZ(bullet5, 5*FRACUNIT, true)
						end
						P_Thrust(bullet, bullet.angle, 30*FRACUNIT)
						P_Thrust(bullet2, bullet2.angle, 30*FRACUNIT)
						P_Thrust(bullet5, bullet5.angle, 30*FRACUNIT)
						P_Thrust(bullet3, bullet3.angle+ANGLE_22h, 30*FRACUNIT)
						P_Thrust(bullet4, bullet4.angle-ANGLE_22h, 30*FRACUNIT)
						// i wish there was a better way to do ts
						S_StartSound(player.mo, sfx_bnce2)
						S_StartSound(bullet, L_Choose(sfx_nkit1, sfx_nkit2, sfx_nkit3, sfx_nkit4, sfx_nkit5))
					elseif (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_HOMING) // homing ring from rsr! might add more homing variations if applicable
						bullet.imhoming = 1
						S_StartSound(bullet, L_Choose(sfx_nkit1, sfx_nkit2, sfx_nkit3, sfx_nkit4, sfx_nkit5))
						S_StartSound(bullet, sfx_homifr)
					else
						if player.mo.eflags & MFE_VERTICALFLIP
							P_SetObjectMomZ(bullet, 10*FRACUNIT)
							P_SetObjectMomZ(bullet, bullet.momz*-1)
						else
							P_SetObjectMomZ(bullet, 10*FRACUNIT, true)
						end
						if ((player.currentweapon == WEP_BOUNCE or player.currentweapon == WEP_GRENADE) and itsringsling)
						or (itsringslingrevolution and (player.rsrinfo.readyWeapon == RSR.WEAPON_BOUNCE or player.rsrinfo.readyWeapon == RSR.WEAPON_GRENADE))
							bullet.flags = $|MF_BOUNCE
							if player.currentweapon == WEP_BOUNCE
								P_Thrust(bullet, bullet.angle, 30*FRACUNIT)
							end
						end
						if ((player.currentweapon == WEP_GRENADE or player.currentweapon == WEP_EXPLODE) and itsringsling)
						or (itsringslingrevolution and ((player.rsrinfo.readyWeapon == RSR.WEAPON_BOMB or player.rsrinfo.readyWeapon == RSR.WEAPON_PICOREDBOMB) or player.rsrinfo.readyWeapon == RSR.WEAPON_GRENADE))
							bullet.imabomb = 1
							if player.currentweapon == WEP_GRENADE
							or (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_PICOREDBOMB)
								P_Thrust(bullet, bullet.angle, 45*FRACUNIT)
							else
								P_Thrust(bullet, bullet.angle, 15*FRACUNIT)
							end
							if (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_PICOREDBOMB)
								bullet.redrsrbombmode = true
							end
						end
						//print("My mom is:"..tostring(bullet.momz/FRACUNIT))
						S_StartSound(bullet, L_Choose(sfx_nkit1, sfx_nkit2, sfx_nkit3, sfx_nkit4, sfx_nkit5))
					end
				end
			end
			player.drawangle = mo.angle
			//Air function
			if not(P_IsObjectOnGround(mo))
				local icanplaynoise = 0
				// player.pflags = $|PF_THOKKED
				if mo.state != S_PLAY_ROLL
					mo.state = S_PLAY_ROLL
					icanplaynoise = 1
				elseif itsringslingneo
					icanplaynoise = 1
				end
				
				if icanplaynoise == 1
					S_StartSound(mo,sfx_mltw,player)
				end
				
				if not (player.popgunhistory & realbut)
					if (player.currentweapon == WEP_RAIL and itsringsling)
					or (itsringslingrevolution and player.rsrinfo.readyWeapon == RSR.WEAPON_RAIL)
						if P_CheckMomUp(mo, speed, true)
							P_SetObjectMomZ(mo,FRACUNIT*12,true)
						else
							P_SetObjectMomZ(mo,FRACUNIT*9,false)
						end
					else
						if P_CheckMomUp(mo, speed, true)
							P_SetObjectMomZ(mo,FRACUNIT*9,true)
						else
							P_SetObjectMomZ(mo,FRACUNIT*9,false)
						end
					end
					//player.airgun = true
				end
			end
		end
	end
	//Running and gunning
	local spd = FixedHypot(player.rmomx,player.rmomy)
	local dir = R_PointToAngle2(0,0,player.rmomx,player.rmomy)
	local thres = mo.scale*4
	if (player.panim == PA_ABILITY2) and spd > thres and P_IsObjectOnGround(player.mo)
		//spd = max(thres,$-FRACUNIT)
		
		mo.momx = player.cmomx+P_ReturnThrustX(nil,dir,spd)
		mo.momy = player.cmomy+P_ReturnThrustY(nil,dir,spd)
		
		//Do "skidding" effects
		if player.weapondelay%3 == 1 then
			S_StartSound(mo,sfx_s3k7e,player)
			local r = mo.radius/FRACUNIT
			P_SpawnMobj(
				PS.Random_Range(-r,r)*FRACUNIT+mo.x,
				PS.Random_Range(-r,r)*FRACUNIT+mo.y,
				mo.z,
				MT_DUST
			)
		end
	end
	//Running and jumping
	if player.panim == PA_ABILITY2 and P_IsObjectOnGround(mo) and player.cmd.buttons&BT_JUMP and not(player.popgunhistory&BT_JUMP)
		mo.state = S_PLAY_WALK
	end
	
	//Air gunning
	if not(P_IsObjectOnGround(mo)) and player.airgun == true and player.weapondelay
		if player.weapondelay < refiretime-1 and player.weapondelay > refiretime-3
			P_SetMobjStateNF(mo,airstate2)
		elseif player.weapondelay < refiretime-4
			P_SetMobjStateNF(mo,airstate1)
		end
		player.pflags = $|PF_JUMPDOWN
	end	
	if P_IsObjectOnGround(mo) and player.airgun == true
		player.airgun = false
		if (player.weapondelay) then
			mo.state = S_PLAY_FIRE_FINISH
			mo.tics = player.weapondelay
		end
	end
end


////
//Hooks

//Input control before movement is handled
addHook("PreThinkFrame",do
	for player in players.iterate
		if not(
			IsFang(player)
			and player.panim == PA_ABILITY2
			)
		return end
		if player.pflags&PF_AUTOBRAKE then
			player.cmd.forwardmove = max(-1,min(1,$))
			player.cmd.sidemove = max(-1,min(1,$))
		else
			player.cmd.forwardmove = 0
			player.cmd.sidemove = 0
			player.cmd.angleturn = player.realmo.angle>>FRACBITS
		end
	end
end)

//Main body for popgun firing control	
addHook("PlayerThink",function(player)
	if not(IsFang(player)) return end
	if player.legacybombmoveset == nil
		player.legacybombmoveset = 0
	end
	//Disallow native CA2_GUNSLINGER functionality
	if player.charability2 == CA2_GUNSLINGER
		player.charability2 = CA2_NONE 
	end
	//Player is damaged
	if P_PlayerInPain(player)
		player.airgun = false
	return end

	//Unable to use gun during certain states
	if player.powers[pw_nocontrol]
	or player.powers[pw_carry]
	or player.actionstate
	or player.pflags & PF_SPINNING
		player.airgun = false
	return end

	if player.popgunhistory == nil
		player.popgunhistory = player.cmd.buttons
	end

	local dogun = 1 // default 1 for gun
	if thebutton == BT_JUMP and player.pflags & PF_STARTJUMP and not P_IsObjectOnGround(player.mo)
		if player.cmd.buttons & BT_USE
			dogun = 1
		else
			dogun = 0
		end
	end
	
	if player.legacybombmoveset
		dogun = 1
	end
	
	if dogun == 0
		player.airgun = false
	return end
	
	//Do Gunslinger
	newGunslinger(player)
	//Make SPR2 behave
	if (player.mo.state == S_PLAY_AIRFIRE1) then
		player.mo.frame = 0
	end
	if (player.mo.state == S_PLAY_AIRFIRE2) then
		player.mo.frame = 1
	end
end)

//Update button history
addHook("PostThinkFrame",do
	for player in players.iterate
		player.popgunhistory = player.cmd.buttons	
	end
end)

//Shield ability regulation
addHook("ShieldSpecial",function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	
	if IsFang(player)
	and player.legacybombmoveset
		return true
	end
end)

// originally a misc script
// now implemented here to include new checks

addHook("PlayerThink", function(player)
	if not (player.mo and player.mo.valid) return end
	if player.mo.skin != "bombsonic" return end // if we aren't valid or bomb sonic we stop
	
	if player.mo.state == S_PLAY_ROLL // if we're rolling
	and not P_IsObjectOnGround(player.mo) // and we're not grounded
		if P_CheckMomDown(player.mo, -2*FRACUNIT, true) // and we're moving down... 2 fracunits
			player.mo.state = S_PLAY_FALL // we fall
		end
	end
end)