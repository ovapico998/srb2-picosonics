local myskin = "picoslammyt"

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

local function P_CompareZUp(mo, var1, var2, equal) // used for comparing z's mostly
	if var1 == nil
		var1 = 0
	end
	if var2 == nil
		var2 = 0
	end
	if equal == nil
		equal = false
	end
	
	if equal
		if mo.flags2 & MF2_OBJECTFLIP
			if var1 <= var2
				return true
			end
		else
			if var1 >= var2
				return true
			end
		end
	else
		if mo.flags2 & MF2_OBJECTFLIP
			if var1 < var2
				return true
			end
		else
			if var1 > var2
				return true
			end
		end
	end
end

local function P_SpawnSlammySkidDust(player, radius, sound) -- source code conversion; i assume i'm (EeveeEuphoria) the one that did this since i didn't credit anyone lol. sorry if i stole this from you
    local particle = P_SpawnMobjFromMobj(player.mo, 0, 0, 0, MT_SPINDUST)
    local xn = P_RandomChance(FRACUNIT/2)
    local yn = P_RandomChance(FRACUNIT/2)
    if xn then xn = -1 else xn = 1 end
    if yn then yn = -1 else yn = 1 end

    local x = particle.x + (xn * (FixedMul(radius,P_RandomFixed()) << FRACBITS))
    local y = particle.y + (yn * (FixedMul(radius,P_RandomFixed()) << FRACBITS))
    local z = particle.z --+ (PS.Random_Range(0, FRACUNIT-1))
    P_MoveOrigin(particle, x, y, z)
    particle.tics = 10
    particle.scale = (2*player.mo.scale)/3
    particle.momx = player.mo.momx/4
    particle.momy = player.mo.momy/4
    P_SetScale(particle, particle.destscale)
    P_SetObjectMomZ(particle, FRACUNIT, false)
    if player.powers[pw_super] then
        P_SetObjectMomZ(particle, FRACUNIT*3, false)
    end

    if player.mo.eflags & (MFE_UNDERWATER|MFE_TOUCHWATER) then -- smoke looks weird underwater
        particle.state = S_SPLISH1
    end

    if sound then
        S_StartSound(player.mo, sfx_s3k7e)
    end
    return particle -- the one thing the original version of this didn't do, smh smh
end

addHook("PlayerThink", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	if not (player.mo.skin == "picoslammyt") return end
	if player.exiting return end
	if player.playerstate ~= PST_LIVE
	or player.spectator
	or player.mo.health <= 0
		player.picoslampogo = false
		player.picoslammyspring_twirl = false
		player.picoslamdashed = false
		player.picoslamdive = false
		player.picoslaminstashielded = 0
		return
	end
	
	if player.picoslammylastframe == nil
		player.picoslammylastframe = 0
	end
	
	if player.picoslampogo == nil
		player.picoslampogo = false
	end
	
	if player.picoslamdive == nil
		player.picoslamdive = false
	end
	
	if player.picoslamdashed == nil
		player.picoslamdashed = false
	end
	
	if player.myspringvalue == nil
		player.myspringvalue = 0*FRACUNIT
	end
	
	if player.picoslamattractcharge == nil
		player.picoslamattractcharge = false
	end
	
	if player.picoslamattracttime == nil
		player.picoslamattracttime = 0*TICRATE
	end
	
	if player.forcespring == nil
		player.forcespring = 0
	end
	
	if player.picoslaminstashielded == nil
		player.picoslaminstashielded = 0
	end
	
	if player.picoslammymomentum == nil
		player.picoslammymomentum = 0
	end
	
	local AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.floorz == player.mo.z)
	if player.mo.eflags & MFE_VERTICALFLIP
		AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.ceilingz == player.mo.z)
	end
	
	local slamgrav = 6*FRACUNIT
	local slamterm = 60*FRACUNIT
	local jumpspd = ((39*FRACUNIT)/4)+(13*FRACUNIT)/2
	if player.powers[pw_shield] & SH_NOSTACK == SH_WHIRLWIND
		jumpspd = $ + (13*FRACUNIT)/2
	end
	if player.mo.eflags & MFE_UNDERWATER
		jumpspd = FixedMul($, FixedDiv(117*FRACUNIT, 200*FRACUNIT))
	end
	if player.picoslamattractcharge == true
		if player.cmd.buttons & BT_SPIN
			L_DoBrakes(player.mo, player.mo.friction)
			if player.picoslamattracttime == 0
				S_StartSound(player.mo, sfx_s3kb3)
			end
			player.picoslamattracttime = $ + 1
			player.mo.momz = 0*FRACUNIT
			player.mo.state = S_PLAY_ROLL
			/*
			if player.picoslamattracttime == 1*TICRATE
			or player.picoslamattracttime == 2*TICRATE
			or player.picoslamattracttime == 3*TICRATE
				S_StartSound(player.mo, sfx_s3kb3)
			end
			*/
			player.powers[pw_nocontrol] = 1
		else
			player.picoslamattractcharge = false
			player.picoslamattracttime = 0
			S_StartSound(player.mo, sfx_s3k40)
			player.pflags = $|PF_SHIELDABILITY
			player.mo.state = S_PLAY_ROLL
			P_InstaThrust(player.mo, player.mo.angle, 70*FRACUNIT)
		end
	else
		if AmIFloored
		or P_PlayerInPain(player)
			player.picoslaminstashielded = 0
			if P_PlayerInPain(player)
				player.picoslampogo = false
				player.picoslammyspring_twirl = false
				player.picoslamdashed = false
				player.picoslaminstashielded = 0
				player.picoslamdive = false
			end
		end
		
		if player.picoslampogo
			if AmIFloored
				player.picoslampogo = false
				player.picoslammyspring_twirl = false
				player.picoslamdashed = false
				player.picoslaminstashielded = 0
			end
		end
		
		if player.picoslamdive
			P_SetObjectMomZ(player.mo, -slamgrav, true)
			if P_CheckMomDown(player.mo, -slamterm, true)
				P_SetObjectMomZ(player.mo, -slamterm)
			end
			if AmIFloored
				S_StartSound(player.mo, sfx_s3kae)
				if player.powers[pw_shield] & SH_NOSTACK == SH_WHIRLWIND
					S_StartSound(player.mo, sfx_wdjump)
				end
				player.mo.state = S_PLAY_SPRING
				player.picoslammyspring_twirl = true
				P_SetObjectMomZ(player.mo, jumpspd)
				player.pflags = $|P_GetJumpFlags(player)
				player.pflags = $ & ~PF_SPINNING
				player.picoslamdive = false
				player.picoslampogo = true
			end
		end
		
		/*
		if (player.powers[pw_justsprung])
		or player.forcespring
			if player.picoslamdive
				S_StartSound(player.mo, sfx_sprong)
				player.pflags = $|P_GetJumpFlags(player)
				player.pflags = $ & ~PF_SPINNING
				if player.mo.momz ~= 0
					P_SetObjectMomZ(player.mo, player.myspringvalue + 10*FRACUNIT)
					player.picoslamdive = false
					player.picoslammyspring_twirl = true
					player.picoslampogo = true
				else
					P_InstaThrust(player.mo, player.mo.angle, player.speed+10*FRACUNIT)
				end
			else
				player.picoslammyspringtwirl = false
			end
		end
		*/
		
		if AmIFloored
		or P_PlayerInPain(player)
		or player.powers[pw_carry]
			player.picoslaminstashielded = 0
			if P_PlayerInPain(player)
			or player.powers[pw_carry]
				player.picoslampogo = false
				player.picoslammyspring_twirl = false
				player.picoslamdashed = false
				player.picoslaminstashielded = 0
				player.picoslamdive = false
			end
		end
	end
	
	if player.picoslamdive
		P_SpawnThokMobj(player)
	end
	
	if player.picoslamdashed
		P_SpawnSpinMobj(player, player.spinitem)
	end
	
	local imonwater = player.mo.eflags & MFE_TOUCHWATER
	local imrunningonwater = player.mo.eflags & MFE_TOUCHWATER and player.panim == PA_RUN and P_IsObjectOnGround(player.mo)
	local mysfx = sfx_prstpn
	
	if P_IsObjectOnGround(player.mo)
		if (player.speed > player.runspeed) and player.mo.state == S_PLAY_RUN and not imonwater then
			local part = P_SpawnSlammySkidDust(player, player.mo.radius/FRACUNIT, false)
			part.destscale = (player.mo.scale/4)+(player.mo.scale/2)
			part.scalespeed = FRACUNIT/19
		end
		
		if imonwater
		or player.mo.eflags & MFE_UNDERWATER
			mysfx = sfx_prstpw
		end
		
		if player.mo.frame ~= player.picoslammylastframe
		and not imrunningonwater
		and player.picoronicfootsteps
			if player.panim == PA_WALK
				if (player.mo.frame == 3 or player.mo.frame == 7)
					S_StartSound(player.mo, mysfx)
				end
			elseif player.panim == PA_RUN
				if (player.mo.frame == 0 or player.mo.frame == 2)
					S_StartSound(player.mo, mysfx)
				end
			end
		end
	end
	
	player.picoslammylastframe = player.mo.frame
	player.forcespring = 0
end)

addHook("AbilitySpecial", function(player)
	if player.mo.skin != "picoslammyt"
		return 
	end
	if player.picoslamdive
	or player.picoslaminstashielded
	or player.pflags & PF_SHIELDABILITY
	or player.pflags & PF_THOKKED
		return true
	end
	
	if not player.picoslampogo
		player.picoslamdive = true
		player.pflags = $ & ~PF_SPINNING
		S_StartSound(player.mo, sfx_spin)
		player.mo.state = S_PLAY_ROLL
	elseif not player.picoslamdashed
		S_StartSound(player.mo, sfx_zoom)
		P_InstaThrust(player.mo, player.mo.angle, min(max(player.speed + 25*FRACUNIT, 70*FRACUNIT), 150*FRACUNIT))
		player.pflags = $|PF_SPINNING
		player.mo.state = S_PLAY_ROLL
		player.picoslamdashed = true
	end
end)

addHook("ShieldSpecial", function(player)
	if not (player and player.valid and player.mo and player.mo.valid) return end
	if player.picoslamdive
	or player.picoslampogo
	or player.picoslamdashed
		return true
	end
	
	if player.powers[pw_shield] & SH_NOSTACK == SH_ATTRACT
		if player.picoslamdive
		or player.picoslampogo
		or player.picoslamdashed
			player.pflags = $|PF_SHIELDABILITY
			return
		else
			player.picoslamattractcharge = true
			S_StartSound(player.mo, sfx_s3ka4)
			return true
		end
	end
end)

local function slammyspring_twirl(mo)
	//assign player to a variable to make our lives a little bit easier (and our code a little bit readable)
	local player = mo.player
	//is player.picoslammytwirl_angle assigned? if not, create it.
	if player.picoslammytwirl_angle == nil then
		player.picoslammyspring_twirl = false
		player.picoslammytwirl_angle = 0	//starts at 0
	end
	//clear the spring twirl flag when we are at 0 momz...?
	if mo.skin != "picoslammyt" -- if we're not lil sonic...
		player.picoslammyspring_twirl = false -- no twirls allowed. because this script is for our boy only.
	end
	if mo.momz == 0 and player.picoslammyspring_twirl == true then
		player.picoslammyspring_twirl = false
	end
	//are we currently in the spring animation?
	if mo.state == S_PLAY_SPRING and player.picoslampogo and player.picoslammyspring_twirl == true then
		//add to our twirl angle
		player.picoslammytwirl_angle = player.picoslammytwirl_angle + FixedAngle(abs(mo.momz * 4))
		//make our draw angle twirl angle, therefore showing us spinning when we hit a spring
		player.drawangle = player.picoslammytwirl_angle
	end
end

addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) return end
	if not (mo.player and mo.skin == "picoslammyt") return end

	slammyspring_twirl(mo)
	
end, MT_PLAYER)

local function springdivecollide(move, nomove)
	if not (move and move.valid and move.player and move.player.valid) return end
	if move.skin ~= "picoslammyt" return end
	if not (nomove and nomove.valid and nomove.flags & MF_SPRING) return end
	if nomove.info.painchance == 3
	or nomove.info.painchance == -1
	return end
	//if nomove.z + nomove.height < move.z or move.z + move.height < nomove.z then return end
	if (move.z-FixedMul(36*FRACUNIT, move.scale) > nomove.z+nomove.height) and not (nomove.z-FixedMul(36*FRACUNIT, move.scale) > move.z+move.height) return end
	
	local player = move.player
	
	if player.picoslamdive
		S_StartSound(player.mo, sfx_sprong)
		player.pflags = $|P_GetJumpFlags(player)
		player.pflags = $ & ~PF_SPINNING
		if nomove.info.mass
		and nomove.info.damage
			player.myspringvalue = nomove.info.mass
			P_SetObjectMomZ(player.mo, player.myspringvalue + 10*FRACUNIT)
			P_InstaThrust(player.mo, nomove.angle, nomove.info.damage + 10*FRACUNIT)
			player.picoslamdive = false
			player.picoslamdashed = false
			player.picoslammyspring_twirl = true
			player.picoslampogo = true
			player.mo.state = S_PLAY_SPRING
			player.pflags = $ & ~PF_APPLYAUTOBRAKE
		elseif nomove.info.mass
			player.myspringvalue = nomove.info.mass
			P_SetObjectMomZ(player.mo, player.myspringvalue + 10*FRACUNIT)
			player.picoslamdive = false
			player.picoslamdashed = false
			player.picoslammyspring_twirl = true
			player.picoslampogo = true
			player.mo.state = S_PLAY_SPRING
		elseif nomove.info.damage
			P_InstaThrust(player.mo, nomove.angle, nomove.info.damage + 10*FRACUNIT)
			player.pflags = $ & ~PF_APPLYAUTOBRAKE
		end
		nomove.state = nomove.info.raisestate
		player.forcespring = true
	end
end

local function springcollide(move, nomove)
	if not (move and move.valid and move.player and move.player.valid) return end
	if move.skin ~= "picoslammyt" return end
	if not (nomove and nomove.valid and nomove.flags & MF_SPRING) return end
	if nomove.info.painchance == 3
	or nomove.info.painchance == -1
	return end
	if nomove.z + nomove.height < move.z or move.z + move.height < nomove.z then return end
	
	local player = move.player
	
	if not player.picoslamdive
		player.picoslamdive = false
		player.picoslamdashed = false
		player.picoslammyspring_twirl = false
		player.picoslampogo = false
	end
end

local function steamcollide(move, nomove)
	if not (move and move.valid and move.player and move.player.valid) return end
	if move.skin ~= "picoslammyt" return end
	if not (nomove and nomove.valid and nomove.type == MT_STEAM) return end
	//if nomove.z + nomove.height < move.z or move.z + move.height < nomove.z then return end
	if (move.z-FixedMul(20*FRACUNIT, move.scale) > nomove.z+nomove.height) and not (nomove.z-FixedMul(20*FRACUNIT, move.scale) > move.z+move.height) return end
	
	local player = move.player
	
	player.pflags = $|P_GetJumpFlags(player)
	player.pflags = $ & ~PF_SPINNING
	player.myspringvalue = nomove.info.mass
	player.picoslamdive = false
	player.picoslamdashed = false
	player.picoslammyspring_twirl = true
	player.picoslampogo = true
	player.mo.state = S_PLAY_SPRING
end

addHook("MobjMoveCollide", springdivecollide, MT_PLAYER)
addHook("MobjMoveCollide", springcollide, MT_PLAYER)
addHook("MobjMoveCollide", steamcollide, MT_PLAYER)

addHook("MobjMoveCollide", function(mover, notmover)
	if not (mover and mover.valid and mover.player) return end
	if not (notmover and notmover.valid) return end
	if mover.skin != myskin return end
	if mover.player.picoronicmatchnerfs and ((gametyperules & GTR_RINGSLINGER) or (FangsHeist and FangsHeist.isMode() and multiplayer)) return end // no killing baddies if nerfs are enabled
	if not (mover.player.picoslammymomentum) return end
	
	if (mover.z > notmover.z+notmover.height) then return end
	if (notmover.z > mover.z+mover.height) then return end
	
	local thespeed = mover.player.runspeed + 10*mover.scale
	
	if mover.player.speed >= (thespeed)
		if notmover.flags & MF_ENEMY
		or notmover.flags & MF_MONITOR
			P_DamageMobj(notmover, mover, mover)
		end
		if notmover.flags & MF_BOSS
			if not (notmover.flags2 & MF2_FRET)
				P_DamageMobj(notmover, mover, mover)
				if notmover.health > 0
					P_DamageMobj(notmover, mover, mover)
				end
				mover.momx = -mover.momx
				mover.momy = -mover.momy
				P_SetObjectMomZ(mover, -mover.momz/2)
			end
		end
	end
end, MT_PLAYER)


