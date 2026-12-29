freeslot("S_PLAY_KNUXSONDIG", "SPR2_KSON")
states[S_PLAY_KNUXSONDIG] = {
	sprite = SPR_PLAY,
	frame = SPR2_KSON,
	tics = 1,
	nextstate = S_PLAY_KNUXSONDIG
}

addHook("PlayerThink", function(player)
	if not (player.mo and player.mo.valid and player.mo.skin == "knuxsonic") return end
	
	local mo = player.mo

	if mo.state == S_PLAY_GLIDE_LANDING
		mo.state = S_PLAY_STND
	end
	if mo.state != S_PLAY_GLIDE
		player.pflags = $ & ~PF_THOKKED
	end
	
	if mo.knuximdigging == nil
		mo.knuximdigging = 0
	end
	
	if player.knuxnodiggingforyou == nil
		player.knuxnodiggingforyou = 0
	end
	
	if player.playerstate ~= PST_LIVE
		mo.knuximdigging = 0
		return
	end
	
	// No skid
	if P_IsObjectOnGround(mo) and player.pflags & PF_GLIDING
		player.pflags = $ & ~(PF_GLIDING|PF_JUMPED|PF_NOJUMPDAMAGE)
		mo.state = S_PLAY_WALK
		player.skidtime = 0
	end
	
	if not (mo.eflags & MFE_VERTICALFLIP)
		if mo.state == S_PLAY_KNUXSONDIG
		or P_PlayerShouldUseSpinHeight(player)
			mo.height = P_GetPlayerSpinHeight(player)
		else
			mo.height = P_GetPlayerHeight(player)
		end
	end
	
	if player.powers[pw_justsprung] and mo.momz ~= 0
		mo.knuximdigging = 0
		player.knuxgroundpound = 0
		S_StopSoundByID(mo, sfx_mindig)
	end
	
	if player.mo.state == S_PLAY_CLIMB
	or player.mo.state == S_PLAY_CLING
		player.knuxnodiggingforyou = 1
	end
	
	if P_IsObjectOnGround(player.mo)
	or player.mo.eflags & MFE_JUSTHITFLOOR
		player.knuxnodiggingforyou = 0
	end
	
	if not (P_PlayerInPain(player))
	and not (player.powers[pw_justsprung] and mo.momz == 0)
	and not player.climbing
	and not player.glidetime
	and not (player.pflags & PF_GLIDING)
	and not P_IsObjectInGoop(mo)
	and not player.knuxnodiggingforyou
		if mo.knuximdigging
			mo.state = S_PLAY_KNUXSONDIG
			player.pflags = $ & ~(PF_SPINNING)
			player.pflags = $|PF_JUMPSTASIS
		end
		if mo.knuximdigging
			if (not (leveltime & 15))
				S_StartSound(mo, sfx_mindig)
			end
			if player.pflags & PF_APPLYAUTOBRAKE
				player.pflags = $ & ~PF_APPLYAUTOBRAKE
			end
			player.skidtime = 0
			player.pflags = $|PF_JUMPED
			player.pflags = $ & ~(PF_SPINNING)
			if not (player.cmd.buttons & BT_SPIN)
			and P_IsObjectOnGround(mo)
				mo.state = S_PLAY_SPRING
				P_SetObjectMomZ(mo, 12*FRACUNIT)
				player.pflags = $|PF_JUMPED|PF_THOKKED
				S_StopSoundByID(mo, sfx_mindig)
				mo.knuximdigging = 0
				S_StartSound(mo, sfx_s3k82)
				player.knuxgroundpound = 0
			end
		elseif player.knuxgroundpound // if we're groundpounding and not digging
		and P_IsObjectOnGround(mo) // and in ground
			player.pflags = $ & ~(PF_SPINNING)
			mo.state = S_PLAY_KNUXSONDIG
			mo.knuximdigging = 1
		end
	end
		
	if mo.state == S_PLAY_KNUXSONDIG
		P_SpawnGhostMobj(mo)
	end
	
	if not (mo.eflags & MFE_VERTICALFLIP)
		if mo.state == S_PLAY_KNUXSONDIG
		or P_PlayerShouldUseSpinHeight(player)
			mo.height = P_GetPlayerSpinHeight(player)
		else
			mo.height = P_GetPlayerHeight(player)
		end
	end
end)

addHook("ShouldDamage", function(mo, infl, source, dmg, dmgt)
	if mo and mo.valid and mo.player and mo.player.valid and mo.skin == "knuxsonic"
		if mo.knuximdigging
			if source and source.valid
				if source.flags & MF_ENEMY
				or source.flags & MF_BOSS
					return false
				end
			end
			if infl and infl.valid
				if source.flags & MF_ENEMY
				or source.flags & MF_BOSS
					return false
				end
			end
		end
	end
end, MT_PLAYER)

addHook("JumpSpinSpecial", function(player)
	if not (player and player.valid and player.mo and player.mo.valid and player.mo.skin == "knuxsonic") return end

	if player.mo.state == S_PLAY_CLIMB
	or player.mo.state == S_PLAY_CLING
		player.knuxnodiggingforyou = 1 // if we're climbing, disable digging
	else
		if not (P_IsObjectOnGround(player.mo))
		and not (player.pflags & PF_THOKKED)
		and not (player.mo.state == S_PLAY_KNUXSONDIG)
		and not (P_PlayerInPain(player))
		and not (player.powers[pw_justsprung] and mo.momz == 0)
		and not player.climbing
		and not (player.pflags & PF_GLIDING)
		and not P_IsObjectInGoop(player.mo)
		and not player.knuxnodiggingforyou
			if player.powers[pw_shield] & SH_NOSTACK == SH_WHIRLWIND
				player.pflags = $|PF_THOKKED
				P_SetObjectMomZ(player.mo, 18*FRACUNIT)
				if not (player.knuxgroundpound)
					S_StartSound(player.mo, sfx_wdjump)
				end
				player.mo.state = S_PLAY_SPRING
				player.knuxgroundpound = 1
			else
				player.pflags = $|PF_THOKKED
				player.mo.state = S_PLAY_ROLL
				P_SetObjectMomZ(player.mo, -50*FRACUNIT, false)
				if not (player.knuxgroundpound)
					S_StartSound(player.mo, sfx_s3k4b)
				end
				player.knuxgroundpound = 1
			end
		end
	end
end)

addHook("ShieldSpecial", function(player)
	if not (player.mo and player.mo.valid and player.mo.skin == "knuxsonic") return end
	
	if player.powers[pw_shield] & SH_NOSTACK == SH_WHIRLWIND		
		return true
	end
	if player.powers[pw_shield] & SH_NOSTACK == SH_THUNDERCOIN
		P_DoJumpShield(player)
		P_SetObjectMomZ(player.mo, (39*FRACUNIT)/4)
		return true
	end
end)

addHook("PlayerHeight", function(player)
	if not (player.mo.eflags & MFE_VERTICALFLIP)
	and player.mo.skin == "knuxsonic"
		if player.mo.state == S_PLAY_KNUXSONDIG
		or P_PlayerShouldUseSpinHeight(player)
			return P_GetPlayerSpinHeight(player)
		else
			return P_GetPlayerHeight(player)
		end
	end
end)

addHook("PlayerCanEnterSpinGaps", function(player)
	if (player and player.valid and player.mo and player.mo.valid)
		local mo = player.mo
		if mo.skin == "knuxsonic"
			if mo.state == S_PLAY_KNUXSONDIG
				mo.state = S_PLAY_KNUXSONDIG
				if not (mo.eflags & MFE_VERTICALFLIP)
					mo.height = P_GetPlayerSpinHeight(player)
				end
				player.pflags = $ & ~(PF_SPINNING)
				if (not (leveltime & 15))
					S_StartSound(player.mo, sfx_mindig)
				end
				return true
			end
		end
	end
end)

