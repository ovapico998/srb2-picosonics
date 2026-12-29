local PS = PicoSonics
local DSS = PS.DaStupidInfo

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

local function TheJumpPart(player)
	local jumpformula = FixedMul(((39*FRACUNIT)/4), player.mo.scale)
	
	if player.powers[pw_super]
	or player.solchar and player.solchar.istransformed
		jumpformula = FixedMul(13*FRACUNIT, player.mo.scale)
	end
	
	local jumpspeed = FixedMul(jumpformula, player.jumpfactor)
	
	if player.mo.eflags & MFE_UNDERWATER
		jumpspeed = FixedMul($, FixedDiv(117*FRACUNIT, 200*FRACUNIT))
	end
	
	P_SetObjectMomZ(player.mo, jumpspeed)
	player.jumpthokked = 1
end

addHook("AbilitySpecial", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	if not (player.mo.skin == DSS.skinofchoice) return end
	
	if player.pflags & PF_THOKKED
		return
	end
	
	local actionspd = FixedMul(player.mo.scale, player.actionspd)
	
	if player.mo.eflags & MFE_UNDERWATER
		actionspd = $/2
	end
	
	S_StartSound(player.mo, sfx_thok)
	P_InstaThrust(player.mo, player.mo.angle, actionspd)
	if (ps_dastupidpersonalization.value and (player.dastupidmajorversionnumber < 3 or player.dastupidmajorversionnumber >= 7))
	or (not ps_dastupidpersonalization.value)
		P_SpawnThokMobj(player)
	end
	//TheJumpPart(player)
	if (player.powers[pw_super] >= 1 or (player.solchar and player.solchar.istransformed))
	and player.secondjump == 1
		player.pflags = $ & ~PF_THOKKED
		player.pflags = $ & ~PF_SPINNING
		player.ijumpedafterthok = 0
	else
		player.pflags = $|PF_THOKKED
		player.pflags = $ & ~PF_SPINNING
		player.ijumpedafterthok = 1
	end
end)

local function ImSuperTransforming(player)
	if player.mo.state == S_PLAY_SUPER_TRANS1
	or player.mo.state == S_PLAY_SUPER_TRANS2
	or player.mo.state == S_PLAY_SUPER_TRANS3
	or player.mo.state == S_PLAY_SUPER_TRANS4
	or player.mo.state == S_PLAY_SUPER_TRANS5
	or player.mo.state == S_PLAY_SUPER_TRANS6
		return true
	end
	return false
end

addHook("PlayerThink", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	if not (player.mo.skin == DSS.skinofchoice) return end
	
	if player.pflags & PF_THOKKED
	and P_CheckMomDown(player.mo, 0, false)
	and (player.mo.state ~= S_PLAY_FALL and player.mo.state ~= S_PLAY_FLOAT and player.mo.state ~= S_PLAY_FLOAT_RUN)
	and not ImSuperTransforming(player)
	and (player.jumpdown >= 5)
	and ((player.dastupidmajorversionnumber >= 6 and player.dastupidminorversionnumber >= 4) or (not ps_dastupidpersonalization.value))
		if player.powers[pw_super] >= 1
		or (player.solchar and player.solchar.istransformed)
			player.mo.state = S_PLAY_FLOAT
		else
			player.mo.state = S_PLAY_FALL
		end
	end
	
	
	if player.jumpdown == nil
		player.jumpdown = 0
	end
	
	if player.jumpthokked == nil
		player.jumpthokked = 0
	end

	if player.jumpthokked == nil
	or not (player.cmd.buttons & BT_JUMP)
		player.ijumpedafterthok = 0
	end

	if player.powers[pw_super] >= 1
	or (player.solchar and player.solchar.istransformed)
		if not P_IsObjectOnGround(player.mo)
			if player.speed > 5*player.mo.scale
			and (P_MobjFlip(player.mo)*player.mo.momz <= 0)
			and (player.cmd.buttons & BT_SPIN and player.pflags & PF_JUMPED)
				if (player.panim != PA_RUN and player.panim != PA_WALK)
					if (player.speed >= FixedMul(player.runspeed, player.mo.scale))
						player.mo.state = S_PLAY_FLOAT_RUN
					else
						player.mo.state = S_PLAY_FLOAT
					end
				end
				P_SetObjectMomZ(player.mo, 0*FRACUNIT)
				player.pflags = $ & ~(PF_STARTJUMP|PF_SPINNING)
				player.secondjump = 1
				player.jumpthokked = 0
				player.jumpdown = 0
				player.ijumpedafterthok = 0
			end
		end
	end
	
	local AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.floorz == player.mo.z)
	if player.mo.eflags & MFE_VERTICALFLIP
		AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.ceilingz == player.mo.z)
	end
	
	if player.cmd.buttons & BT_JUMP
	and not player.secondjump
	and player.pflags & PF_THOKKED
	and player.ijumpedafterthok == 1
	and (player.mo.state == S_PLAY_JUMP or player.mo.state == S_PLAY_ROLL)
		player.jumpdown = $ + 1
	else
		player.jumpdown = 0
	end
	
	if AmIFloored
	or P_PlayerInPain(player)
	or player.powers[pw_carry]
		player.jumpdown = 0
		player.jumpthokked = 0
	end
	
	if player.jumpdown >= 4
	and not player.jumpthokked
	and not P_PlayerInPain(player)
	and (player.dastupidmajorversionnumber > 0 or not ps_dastupidpersonalization.value)
		TheJumpPart(player)
	end
	
	if player.powers[pw_super] >= 1
	or (player.solchar and player.solchar.istransformed)
		if player.mo.state == S_PLAY_FALL // missing sprites
		or player.mo.state == S_PLAY_SPRING // same
			player.mo.state = S_PLAY_FLOAT
		end
	end
	
	if player.powers[pw_carry] == CR_ROLLOUT
	and player.mo.tracer and player.mo.tracer.valid
		// first check
		if player.mo.tracer.z < player.mo.tracer.watertop
			player.mo.tracer.z = player.mo.tracer.watertop
		end
		if player.cmd.buttons & BT_SPIN
			P_SpawnThokMobj(player)
			S_StartSound(player.mo, sfx_thok)
			P_InstaThrust(player.mo.tracer, player.mo.angle, 40*FRACUNIT)
		end
		// second check
		if player.mo.tracer.z < player.mo.tracer.watertop
			player.mo.tracer.z = player.mo.tracer.watertop
		end
	end
end)