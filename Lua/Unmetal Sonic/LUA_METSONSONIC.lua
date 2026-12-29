states[S_PLAY_UNMETAL_SUPERDASH] = {
        sprite = SPR_PLAY,
        frame = SPR2_MSPL,
		tics = 1,
		nextstate = S_PLAY_UNMETAL_SUPERDASH
}

local function CheckAndCrumble(mo, sec)
	for fof in sec.ffloors()
		if not (fof.flags & FF_EXISTS) continue end -- Does it exist?
		if not (fof.flags & FF_BUSTUP) continue end -- Is it bustable?
    
		if mo.z + mo.height < fof.bottomheight continue end -- Are we too low?
		if mo.z > fof.topheight continue end -- Are we too high?

		-- Check for whatever else you may want to    

		EV_CrumbleChain(fof) -- Crumble
	end
end

local function AmIUnMetal(player)
	if player.mo and player.mo.valid
	and player and player.valid
		if player.mo.skin == "metsonsonic"
		or player.mo.skin == "copysonic" and player.skincolor == SKINCOLOR_PICOFALSECOPY
			return true
		end
	end
	return false
end

/*
local function MetSonStupidFix(player, mo, domath)
	if player and player.valid
	and mo and mo.valid
	and AmIUnMetal(player)
		
		if player.superdashmode == nil
			player.superdashmode = 0
		end
		
		if player.unmetalruntimer == nil
			player.unmetalruntimer = 0
		end
		
		local keepsuperdash
		if not P_IsObjectOnGround(player.mo)
			if (player.mo.state == S_PLAY_SPRING or player.mo.state == S_PLAY_FALL or player.spinabilityused or player.powers[pw_carry] ~= CR_PLAYER)
				keepsuperdash = 1
			else
				keepsuperdash = 0
			end
		end
		if player.exiting
			keepsuperdash = 0
		end
		
		if domath
			if player.speed >= FixedMul(player.runspeed, player.mo.scale)
				player.unmetalruntimer = $ + 1
			else
				player.unmetalruntimer = 0
			end

			if (player.dashmode >= 3*TICRATE and player.mo.skin == "metsonsonic")
			or (player.unmetalruntimer >= 3*TICRATE and (player.mo.skin == "copysonic" and player.skincolor == SKINCOLOR_PICOFALSECOPY))
				player.superdashmode = $ + 1
			elseif not keepsuperdash
				player.superdashmode = 0
			end
		end
		
		if player.superdashmode >= 3*TICRATE
		and keepsuperdash
			if player.dashmode < 5*TICRATE
				print("dash: 5 ticrate weirdthink")
				player.dashmode = 5*TICRATE
			end
		end
		
		if player.dashmode < 5*TICRATE
		and (player.superdashmode >= 3*TICRATE)
		and abs(player.speed) > 0*player.mo.scale
			print("dash: 5 ticrate 2 weirdthink")
			player.dashmode = 5*TICRATE
		end
	end
end

addHook('PreThinkFrame', do
	//if multiplayer return end
	for player in players.iterate do
		MetSonStupidFix(player, player.mo, true)
	end
end)

addHook('ThinkFrame', do
	//if multiplayer return end
	for player in players.iterate do
		MetSonStupidFix(player, player.mo, false)
	end
end)

addHook('PostThinkFrame', do
	//if multiplayer return end
	for player in players.iterate do
		MetSonStupidFix(player, player.mo, false)
	end
end)
*/

addHook("PlayerThink", function(player)
	if not (player and player.valid)
		return
	end
	if not (player.mo and player.mo.valid)
		return
	end
	if not AmIUnMetal(player)
		return
	end
	if player.unmetalruntimer == nil
		player.unmetalruntimer = 0
	end
	
	if player.superdashmode == nil
		player.superdashmode = 0
	end
	
	local keepsuperdash
	if not P_IsObjectOnGround(player.mo)
		if (player.mo.state == S_PLAY_SPRING or player.mo.state == S_PLAY_FALL or player.spinabilityused or player.powers[pw_carry] ~= CR_PLAYER)
			keepsuperdash = 1
		else
			keepsuperdash = 0
		end
	end
	if player.exiting
		keepsuperdash = 0
	end
	
	if (player.mo.skin == "copysonic")
		if player.skincolor == SKINCOLOR_PICOFALSECOPY
			if not (player.charflags & SF_DASHMODE)
				player.charflags = $|SF_DASHMODE
			end
		elseif (player.charflags & SF_DASHMODE)
			player.charflags = $ & ~SF_DASHMODE
		end
	end
	
	local pangle = player.cmd.angleturn<<16 + R_PointToAngle2(0, 0, player.cmd.forwardmove*FRACUNIT, -player.cmd.sidemove*FRACUNIT)
	
	if player.speed >= FixedMul(player.runspeed, player.mo.scale)
		player.unmetalruntimer = $ + 1
	else
		player.unmetalruntimer = 0
	end
	
	if (player.dashmode >= 3*TICRATE and player.mo.skin == "metsonsonic")
	or (player.unmetalruntimer >= 3*TICRATE and (player.mo.skin == "copysonic" and player.skincolor == SKINCOLOR_PICOFALSECOPY))
		player.superdashmode = $ + 1
	elseif not keepsuperdash
		player.superdashmode = 0
	end
	
	if player.superdashmode >= 3*TICRATE
		if player.superdashmode == 3*TICRATE
			S_StartSound(player.mo, sfx_s3k40)
		end
		if player.panim == PA_RUN
		or player.panim == PA_DASH
			if player.mo.state ~= S_PLAY_UNMETAL_SUPERDASH
				player.mo.state = S_PLAY_UNMETAL_SUPERDASH
			end
			player.panim = PA_RUN
		end
		
		if P_IsObjectOnGround(player.mo)
		and player.mo.state == S_PLAY_UNMETAL_SUPERDASH
		and (player.cmd.forwardmove ~= 0 and player.cmd.sidemove ~= 0)
			P_Thrust(player.mo, pangle, 10*player.mo.scale)
			player.mo.momx = min($, 120*player.mo.scale)
			player.mo.momy = min($, 120*player.mo.scale)
		end
	end
	
	if player.superdashmode < 3*TICRATE
		if player.mo.state == S_PLAY_UNMETAL_SUPERDASH
			if player.speed <= 0*FRACUNIT
				player.mo.state = S_PLAY_STND
			else
				player.mo.state = S_PLAY_WALK
			end
		end
	end
	
	
	if player.superdashmode >= 3*TICRATE
	and keepsuperdash
		if player.dashmode < 5*TICRATE
			player.dashmode = 5*TICRATE
		end
	end
	
	if player.spinabilityused
	and P_IsObjectOnGround(player.mo)
		P_NukeEnemies(player.mo, player.mo, 640*FRACUNIT)
		P_StartQuake(16*FRACUNIT, 5, {player.mo.x + player.mo.momx, player.mo.y + player.mo.momy, player.mo.z + player.mo.momz}, 768*FRACUNIT)
		S_StartSound(player.mo, sfx_s3k9b)
		if player.powers[pw_super]
			P_SetObjectMomZ(player.mo, (43/4)*FRACUNIT)
		else
			P_SetObjectMomZ(player.mo, (15/2)*FRACUNIT)
		end
		player.mo.state = S_PLAY_FALL
		player.pflags = $ & ~PF_JUMPED
		player.spinabilityused = 0
		P_InstaThrust(player.mo, player.mo.angle, (player.speed/4))
		player.pflags = $ & ~PF_SPINNING
	end
	
	if player.cmd.buttons & BT_SPIN
	and player.secondjump == 1
	and FixedRound(player.mo.momz) * P_MobjFlip(player.mo) == 0
	and player.superdashmode >= 3*TICRATE
	and player.mo.skin == "metsonsonic"
	and not (player.spinabilityused)
		player.pflags = $ & ~PF_THOKKED
		player.pflags = $|PF_JUMPED
		player.secondjump = 0
		player.spinabilityused = 1
		P_SetObjectMomZ(player.mo, -40*FRACUNIT)
		player.mo.state = S_PLAY_ROLL
		player.pflags = $ & ~PF_SPINNING
	end
	
	if player.dashmode < 5*TICRATE
	and (player.superdashmode >= 3*TICRATE)
	and abs(player.speed) > 0*player.mo.scale
		player.dashmode = 5*TICRATE
	end
	
	if player.exiting
		player.dashmode = 0
		player.superdashmode = 0
	end
end)

addHook("AbilitySpecial", function(player)
	if (player and player.valid and player.mo and player.mo.valid and player.mo.skin == "metsonsonic")
		
		if player.spinabilityused
			return true
		end
		
		if (player.pflags & PF_JUMPED) and not (player.pflags & PF_THOKKED)
			P_SpawnThokMobj(player)
			player.pflags = $|PF_THOKKED
			S_StartSound(player.mo, sfx_thok)
			if player.dashmode >= 3*TICRATE
				if player.superdashmode >= 3*TICRATE
					P_InstaThrust(player.mo, player.mo.angle, min(90*player.mo.scale, 35*player.mo.scale+player.speed))
					S_StartSound(player.mo, sfx_s3ka2)
					S_StartSound(player.mo, sfx_cdfm62)
				else
					P_InstaThrust(player.mo, player.mo.angle, min(60*player.mo.scale, 25*player.mo.scale+player.speed))
					S_StartSound(player.mo, sfx_cdfm62)
				end
			else
				P_InstaThrust(player.mo, player.mo.angle, min(48*player.mo.scale, 20*player.mo.scale+player.speed))
			end
		end
	end
end)

addHook("MobjLineCollide", function(mo, line)
	if not mo.player return end
	if not AmIUnMetal(mo.player) return end
	if mo.player.superdashmode < 3*TICRATE return end

	for _, sec in ipairs({line.frontsector, line.backsector})
		CheckAndCrumble(mo, sec)
	end
end, MT_PLAYER)

addHook("MobjCollide", function(spike, mo)
    if not (mo and mo.player and mo.valid and AmIUnMetal(mo.player)) then return end
    if mo.z + mo.height < spike.z or spike.z + spike.height < mo.z then return end
	if mo.player.dashmode < 3*TICRATE return end
    if not mo.player.exiting then
        P_KillMobj(spike, mo, mo)
    end
end, MT_SPIKE)

addHook("MobjMoveCollide", function(mover, notmover)
	if not (mover and mover.player and mover.valid and AmIUnMetal(mover.player)) then return end
	if not (notmover and notmover.valid) return end
	if (mover.z > notmover.z + notmover.height) then return end
	if (notmover.z > mover.z + mover.height) then return end
	if mover.player.dashmode < 3*TICRATE
	and not mover.player.spinabilityused
		return
	end
	if not mover.player.exiting
	and notmover.flags & MF_ENEMY or notmover.flags & MF_BOSS or notmover.flags & MF_MONITOR then
		if notmover.flags & MF_MONITOR
			P_KillMobj(notmover, mover, mover)
		else
			P_DamageMobj(notmover, mover, mover)
			if notmover.health >= 1
				mover.momx = $*-1
				mover.momy = $*-1
				P_SetObjectMomZ(mover, -mover.momz/2)
			end
		end
	end
end, MT_PLAYER)