local PS = PicoSonics

addHook("MobjDeath", function(target, infl, src)
	if not (target and target.valid) return end
	if not (target.player and target.player.valid) return end
	if target.skin != "goofysonic" return end
	
	//target.deathflyangle = L_Choose(target.angle+ANGLE_90, target.angle-ANGLE_90, target.angle+ANGLE_180, target.ang)
	target.imfirebutting = 0
	target.deathflyangle = PS.Random_Range(0, ANGLE_MAX)
	target.imdead = 1
end, MT_PLAYER)

local function FireButt(targ, dmgtype, speed)
	if not (targ and targ.valid) return end
	if not (targ.player and targ.player.valid) return end
	//if dmgtype == DMG_FIRE
		P_SetObjectMomZ(targ, speed)
		targ.imfirebutting = 1
		targ.state = S_PLAY_PAIN
		targ.player.pflags = $ & ~PF_SPINNING
		S_StopSoundByID(targ, sfx_goffr1)
		S_StartSound(targ, sfx_goffr1)
		if not S_SoundPlaying(targ, sfx_goffr2)
			S_StartSound(targ, sfx_goffr2)
		end
		targ.player.firebuttcount = $ + 1
		//return false
	//end
	//return
end

addHook("ShouldDamage", function(targ, infl, src, dmg, dmgtype)
	if not (targ and targ.valid) return end
	if not (targ.player and targ.player.valid) return end
	if targ.skin != "goofysonic" return end
	if dmgtype == DMG_FIRE
	if not (infl and infl.valid)
		//FireButt(targ, infl, src, dmg, dmgtype)
		//targ.state = S_PLAY_PAIN
		targ.player.gooflegacyfirebuttcheck = 1
		return false
		end
	end
end)

addHook("PlayerThink", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	if player.mo.skin ~= "goofysonic"
	and player.mo.skin ~= "goofymetalsonic"
		return
	end
	
	if player.mo.pizzadeathtics == nil
		player.mo.pizzadeathtics = 0
	end
	
	if player.mo.deathslowdown == nil
		player.mo.deathslowdown = 0
	end
	
	if player.mo.deathspeedup == nil
		player.mo.deathspeedup = 0
	end
	
	if player.mo.imfirebutting == nil
		player.mo.imfirebutting = 0
	end
	
	if player.firebuttcount == nil
		player.firebuttcount = 0
	end
	
	if player.gooffloortimer == nil
		player.gooffloortimer = 0
	end
	
	local AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.floorz == player.mo.z)
	if player.mo.eflags & MFE_VERTICALFLIP
		AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.ceilingz == player.mo.z)
	end
	
	if AmIFloored
		player.gooffloortimer = $ + 1
	else
		player.gooffloortimer = 0
	end
	
	if AmIFloored
	or player.powers[pw_justsprung]
	or player.exiting
	or player.pflags & PF_SLIDING
	or P_PlayerInPain(player)
		player.mo.imfirebutting = 0
		if player.gooffloortimer >= 2
			player.firebuttcount = 0
		end
	end
	
	if player.mo.imfirebutting == 1
		player.mo.state = S_PLAY_PAIN
	end
	
	if player.mo.imdead
		local speedoffset = player.mo.deathspeedup - player.mo.deathslowdown
		P_InstaThrust(player.mo, player.mo.deathflyangle, max(0, (20*FRACUNIT + speedoffset)))
		player.mo.rollangle = $ + ANG20
		player.mo.flags = $|MF_NOCLIPHEIGHT|MF_NOCLIPTHING
		local imonfloor = player.mo.z <= player.mo.floorz
		if player.mo.eflags & MFE_VERTICALFLIP
			imonfloor = player.mo.z >= player.mo.ceilingz
		end
		if imonfloor
			player.mo.flags = $|MF_NOCLIP
		end
		if player.mo.deathspeedup <= 0
			player.mo.pizzadeathtics = $ + 1
		end
		if player.mo.pizzadeathtics >= TICRATE
		and player.mo.deathspeedup <= 0
			player.mo.deathslowdown = $ + FRACUNIT/7
		end
		player.mo.deathspeedup = $ - FRACUNIT/7
	end
	if player.playerstate == PST_REBORN
	and player.mo.imdead
		player.mo.imfirebutting = 0
		player.mo.pizzadeathtics = 0
		player.mo.deathspeedup = 0
		player.mo.deathslowdown = 0
		player.mo.rollangle = 0
		player.mo.flags = $ & ~(MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING)
	end
	
	if player.mo.imfirebutting
		player.mo.state = S_PLAY_PAIN
	end
	
	-- checks for ceiling/floor flags on non fof sectors...
	-- but didn't work! oh well
	//local floorflags = (player.mo.subsector.sector.flags & MSF_FLIPSPECIAL_FLOOR or player.mo.subsector.sector.flags & MSF_FLIPSPECIAL_BOTH)
	//local ceilingflags = (player.mo.subsector.sector.flags & MSF_FLIPSPECIAL_CEILING or player.mo.subsector.sector.flags & MSF_FLIPSPECIAL_BOTH)
	
	local floorsector = (player.mo.floorrover and player.mo.floorrover.sector) or (player.mo.subsector.sector)
	local ceilingsector = (player.mo.ceilingrover and player.mo.ceilingrover.sector) or (player.mo.subsector.sector)
	local special = GetSecSpecial(floorsector.special, 1)
	local ceilingspecial = GetSecSpecial(ceilingsector.special, 1)
	local firebutt = (special == 3)
	local firebuttceiling = (ceilingspecial == 3)
	local firebuttspeed = ((79*FRACUNIT)/4 + (min(20*FRACUNIT, player.firebuttcount * FRACUNIT/2)))
	if firebutt
	or firebuttceiling
		player.gooflegacyfirebuttcheck = 0
		if player.mo.eflags & MFE_VERTICALFLIP
			if player.mo.z + player.mo.height == player.mo.ceilingz
			and firebuttceiling
				FireButt(player.mo, nil, firebuttspeed)
				player.mo.state = S_PLAY_PAIN
			elseif player.mo.z == player.mo.floorz
			and firebutt
				FireButt(player.mo, nil, -(firebuttspeed))
				player.mo.state = S_PLAY_PAIN
			end
		else
			if player.mo.z == player.mo.floorz
			and firebutt
				FireButt(player.mo, nil, firebuttspeed)
				player.mo.state = S_PLAY_PAIN
			elseif player.mo.z + player.mo.height == player.mo.ceilingz
			and firebuttceiling
				FireButt(player.mo, nil, -(firebuttspeed))
				player.mo.state = S_PLAY_PAIN
			end
		end
	end
	
	if player.gooflegacyfirebuttcheck
	and (player.mo.eflags & MFE_UNDERWATER or player.mo.eflags & MFE_TOUCHWATER)
	//or player.mo.eflags & MFE_TOUCHLAVA
		//print("final demo ahh lava?")
		FireButt(player.mo, nil, firebuttspeed)
		player.mo.state = S_PLAY_PAIN
	end
	
	player.gooflegacyfirebuttcheck = 0
	
	local eviljumpnoise = skins[player.mo.skin].soundsid[SKSJUMP]
	
	/*
	if player.cmd.buttons & BT_SPIN
	and P_IsObjectOnGround(player.mo)
	and player.speed >= 6*FRACUNIT
		if player.machrollangle == nil
			player.machrollangle = player.mo.angle
		end
		
		if player.machrollspeed == nil
			player.machrollspeed = player.speed
		end
		
		player.mo.drawangle = player.mo.angle
		player.mo.state = S_PLAY_ROLL
		player.pflags = $ & ~(PF_SPINNING)
		player.pflags = $|PF_JUMPSTASIS
		
		if player.pflags & PF_APPLYAUTOBRAKE
			player.pflags = $ & ~PF_APPLYAUTOBRAKE
		end
		player.skidtime = 0
		
		P_InstaThrust(player.mo, player.mo.angle, player.machrollspeed)
	elseif player.machrollangle
		player.mo.state = S_PLAY_STND
		player.machrollangle = nil
		player.machrollspeed = nil
	end
	*/
	
	if player.mo.state == S_PLAY_JUMP
	and S_SoundPlaying(player.mo, eviljumpnoise)
		S_StopSoundByID(player.mo, eviljumpnoise)
		S_StopSoundByID(player.mo, sfx_jump)
		S_StartSound(player.mo, sfx_gofjmp)
	end
	
	if AmIFloored
	and (player.panim == PA_RUN or player.panim == PA_DASH)
		if player.dashmode < 3*TICRATE
			if not S_SoundPlaying(player.mo, sfx_gofrun)
				S_StartSound(player.mo, sfx_gofrun)
			end
			if S_SoundPlaying(player.mo, sfx_gofrn2)
				S_StopSoundByID(player.mo, sfx_gofrn2)
			end
		else
			if S_SoundPlaying(player.mo, sfx_gofrun)
				S_StopSoundByID(player.mo, sfx_gofrun)
			end
			if not S_SoundPlaying(player.mo, sfx_gofrn2)
				S_StartSound(player.mo, sfx_gofrn2)
			end
		end
	else
		S_StopSoundByID(player.mo, sfx_gofrun)
		S_StopSoundByID(player.mo, sfx_gofrn2)
	end
	
	if AmIFloored
	and player.mo.state == S_PLAY_SKID
		S_StopSoundByID(player.mo, sfx_skid)
		if not S_SoundPlaying(player.mo, sfx_gofskd)
		and player.goofskidded <= 0
			S_StartSound(player.mo, sfx_gofskd)
			player.goofskidded = 1
		end
	/*
	elseif player.panim == PA_JUMP
	and player.goofskidded > 0
		S_StopSoundByID(player.mo, sfx_gofskd)
		S_StopSoundByID(player.mo, eviljumpnoise)
		//S_StopSoundByID(player.mo, sfx_gofjmp)
		S_StartSound(player.mo, sfx_gofjmp)
		player.goofskidded = 0
	*/
	else
		S_StopSoundByID(player.mo, sfx_gofskd)
		player.goofskidded = 0
	end
	
	if player.cmd.buttons & BT_SPIN
		if player.mo.imfirebutting
			P_SetObjectMomZ(player.mo, -((3*FRACUNIT)/2), true)
		end
	end
end)

/*
addHook("JumpSpecial", function(player)
	local AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.floorz == player.mo.z)
	if player.mo.eflags & MFE_VERTICALFLIP
		AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.ceilingz == player.mo.z)
	end
	if player.mo.skin == "goofysonic"
	and AmIFloored
	and player.mo.state ~= S_PLAY_JUMP
		S_StopSoundByID(player.mo, sfx_jump)
		S_StartSound(player.mo, sfx_gofjmp)
	end
end)
*/

/*
addHook("MobjMoveBlocked", function(mo,mobj,line)
	if mo and mo.valid
	and not (mobj and mobj.valid and mobj.flags & (MF_MONITOR|MF_ENEMY|MF_BOSS))
		if line and line.valid
			if PTR_GlideClimbTraverse(mo,line)
			and mo.player and mo.player.valid
				local real,ang = PTR_GlideClimbTraverse(mo,line,ANGLE_270)
				if (P_IsClimbingValid(mo.player,ang) or (mobj and mobj.valid))
					if mobj and mobj.valid then ang = R_PointToAngle2(mo.x,mo.y,mobj.x,mobj.y) end
					mo.deathflyangle = ang + ANGLE_180
					mo.deathslowdown = 0
					mo.pizzadeathtics = 0
					print("boing")
				end
			end
		elseif mobj and mobj.valid
			local ang = R_PointToAngle2(mo.x,mo.y,mobj.x,mobj.y)
			mo.deathflyangle = ang + ANGLE_180
			mo.deathslowdown = 0
			mo.pizzadeathtics = 0
			print("boing 2")
		end
	end
end,MT_PLAYER)
*/

addHook("MobjMoveBlocked", function(mo)
	if not (mo and mo.valid) return end
	if not (mo.player and mo.player.valid) return end
	if mo.skin != "goofysonic" return end
	if not mo.imdead return end
	
	local imonfloor = mo.z <= mo.floorz
	if mo.eflags & MFE_VERTICALFLIP
		imonfloor = mo.z >= mo.ceilingz
	end
	
	if not imonfloor
		mo.deathflyangle = mo.deathflyangle + ANGLE_180
		mo.deathslowdown = 0
		mo.pizzadeathtics = 0
		mo.deathspeedup = max(0, $ + 20*FRACUNIT)
		S_StartSound(mo, sfx_s3kaa)
	end
end, MT_PLAYER)

addHook("MobjDamage", function(targ, infl, src, dmgtype)
	if not (targ and targ.valid) return end // we obviously need a target
	if not (infl and infl.valid) return end // we need an inflictor...
	if not (infl.player and infl.player.valid) return end // only players allowed!
	if infl.skin != "goofysonic" return end // and if we're not goofy sonic, stop!
	
	local player = infl.player
	
	if player.speed >= 50*infl.scale
		if multiplayer
			P_InstaThrust(targ, infl.angle, 50*infl.scale)
			P_SetObjectMomZ(targ, 2*FRACUNIT)
		else
			targ.theguywhokilledme = infl
			targ.health = 0
			P_KillMobj(targ, infl, src)
			targ.deadangle = infl.angle
			targ.state = S_CYBRAKDEMON_DIE5
			targ.deadtimes = 3
			targ.imdead = 1
			P_InstaThrust(infl, infl.angle+ANGLE_180, 20*infl.scale)
			P_SetObjectMomZ(infl, 10*FRACUNIT)
			infl.state = S_PLAY_PAIN
		end
	end
end, MT_CYBRAKDEMON)

addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) return end
	
	if mo.deadangle == nil
		mo.deadangle = 0
	end
	
	if mo.deadtimes == nil
		mo.deadtimes = 2
	end
	
	if mo.imdead
		P_InstaThrust(mo, mo.deadangle, 50*mo.scale)
		if mo.deadtimes > 0
			P_SetObjectMomZ(mo, 50*FRACUNIT)
			mo.deadtimes = $-1
		end
		mo.rollangle = $ + ANG30+ANG10
	end
end, MT_CYBRAKDEMON)

// load lil sonic scripting before this!

addHook("MobjDamage", function(targ, infl, src, dmgtype)
	if not (targ and targ.valid) return end // we obviously need a target
	if not (infl and infl.valid) return end // we need an inflictor...
	if not (infl.player and infl.player.valid) return end // only players allowed!
	if infl.skin != "goofysonic" return end // and if we're not goofy sonic, stop!
	
	local player = infl.player
	
	if player.speed >= 50*infl.scale
		if multiplayer
			P_InstaThrust(targ, infl.angle, 50*infl.scale)
			P_SetObjectMomZ(targ, 2*FRACUNIT)
		else
			targ.theguywhokilledme = infl
			targ.health = 0
			P_KillMobj(targ, infl, src)
			targ.deadangle = infl.angle
			targ.state = S_BIGSON_HURTGOOF
			targ.deadtimes = 3
			targ.imdead = 1
			P_InstaThrust(infl, infl.angle+ANGLE_180, 20*infl.scale)
			P_SetObjectMomZ(infl, 10*FRACUNIT)
			S_StartSound(infl, sfx_altdi1)
			S_StartSound(infl, L_Choose(sfx_gfbig1, sfx_gfbig2, sfx_gfbig3, sfx_gfbig4))
			infl.state = S_PLAY_PAIN
		end
	end
end, MT_BIGSONIC)

addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) return end
	
	if mo.deadangle == nil
		mo.deadangle = 0
	end
	
	if mo.deadtimes == nil
		mo.deadtimes = 2
	end
	
	if mo.imdead
		P_InstaThrust(mo, mo.deadangle, 50*mo.scale)
		if mo.deadtimes > 0
			P_SetObjectMomZ(mo, 50*FRACUNIT)
			mo.deadtimes = $-1
		end
		mo.rollangle = $ + ANG30+ANG10
	end
end, MT_BIGSONIC)

local function ImDeadColliding(move, nomove)
	if not (move and move.valid) return end // if we have no moving object, you're cooked, bub!
	if not (nomove and nomove.valid) return end // if we don't have a non-moving object, no no
	if move.type ~= nomove.type return end // if we're not hitting our own bretheren, we kill all functions
	if nomove.z + nomove.height < move.z or move.z + move.height < nomove.z then return end // we're not in z range? WE DIDN'T TOUCH ANYONE, STUPID DOOM CODE!
	if not (move.imdead) return end // move needs to be dead to work like this!

	local mybrand = move.type // set our brand of murder to the mover's type
	local targ = nomove
	local infl = move.theguywhokilledme
	
	targ.theguywhokilledme = infl
	targ.health = 0
	P_KillMobj(targ, infl, src)
	targ.deadangle = infl.angle
	if mybrand == MT_CYBRAKDEMON
		targ.state = S_CYBRAKDEMON_DIE5
	elseif mybrand == MT_BIGSONIC
		targ.state = S_BIGSON_HURTGOOF
	end
	targ.deadtimes = 3
	targ.imdead = 1
	if mybrand == MT_BIGSONIC
		S_StartSound(infl, sfx_altdi1)
		if PS.Random_Range(0, 50) == 0
			S_StartSound(infl, sfx_gfbig5)
		else
			S_StartSound(infl, L_Choose(sfx_gfbig1, sfx_gfbig2, sfx_gfbig3, sfx_gfbig4))
		end
	end
end

addHook("MobjMoveCollide", ImDeadColliding, MT_CYBRAKDEMON)
addHook("MobjMoveCollide", ImDeadColliding, MT_BIGSONIC)

addHook("AbilitySpecial", function(player)
	if player.mo.skin != "goofysonic"
		return 
	end
	if player.pflags & PF_THOKKED
		return true
	end
	local actionspd = FixedMul(player.mo.scale, player.actionspd)
	local downspeed = 40*FRACUNIT
	if player.mo.eflags & MFE_UNDERWATER
		actionspd = $/2
		downspeed = FixedMul($, FixedDiv(117, 200))
	end
	P_InstaThrust(player.mo, player.mo.angle, actionspd)
	if player.cmd.buttons & BT_SPIN
		P_SetObjectMomZ(player.mo, -downspeed)
		player.pflags = $|PF_SPINNING
	end
	P_SpawnThokMobj(player)
	S_StartSound(player.mo, sfx_thok)
	player.pflags = $|PF_THOKKED
	return true
end)

local function SpringSoundReplace(actor)
	if not (actor and actor.valid) return end
	if not (actor.info) return end // we really check this?
	
	if not (actor.flags & MF_SPRING) return end
	if actor.info.painchance > 2 return end
	if actor.info.painchance < 0 return end
	if not actor.info.raisestate return end
	
	if actor.state == actor.info.raisestate
		if actor.info.painsound
		and S_SoundPlaying(actor, actor.info.painsound)
			S_StopSoundByID(actor, actor.info.painsound)
			S_StartSound(actor, sfx_gofspg)
		end
	end
end

addHook("MobjMoveCollide", function(move, nomove)
	if not (move and move.valid) return end
	if not (move.player and move.player.valid) return end
	
	local player = move.player
	
	if player.mo.skin ~= "goofysonic" return end
	SpringSoundReplace(nomove)
end, MT_PLAYER)

